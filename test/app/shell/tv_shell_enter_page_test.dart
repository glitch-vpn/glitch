// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tv_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

// K32: OK or ↓ in the navigation goes to the page, and Back climbs from the
// body to the lead, from the lead to the navigation, and from it Home.

const _down = LogicalKeyboardKey.arrowDown;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

/// A lead that registers the element the D-pad enters the page on.
class _Lead extends StatefulWidget {
  const _Lead();

  @override
  State<_Lead> createState() => _LeadState();
}

class _LeadState extends State<_Lead> {
  final _node = FocusNode(debugLabel: 'lead entry');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    TvPageScope.of(context).leadEntry.value = _node;
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _node, child: const SizedBox(width: 50, height: 50));
}

Widget _control() => Focus(
  debugLabel: 'body control',
  child: const SizedBox(width: 50, height: 50),
);

Future<List<ShellDestination>> _pump(
  WidgetTester tester, {
  Widget? lead,
  ShellDestination selected = ShellDestination.settings,
}) async {
  final chosen = <ShellDestination>[];
  var current = selected;
  await pumpHome(
    tester,
    root: StatefulBuilder(
      builder:
          (context, setState) => tvShell(
            selected: current,
            lead:
                lead == null || current != ShellDestination.settings
                    ? null
                    : lead,
            body: _control(),
            onSelected: (destination) {
              chosen.add(destination);
              setState(() => current = destination);
            },
          ),
    ),
    mode: ShellMode.television,
    overrides: homeOverrides(db: inMemoryStore(), vpn: FakeVpnService()),
  );
  return chosen;
}

/// Puts the D-pad on [destination]'s item of the navigation.
Future<void> _toThePill(
  WidgetTester tester, [
  ShellDestination destination = ShellDestination.settings,
]) async {
  FocusManager.instance.rootScope.descendants
      .firstWhere((node) => node.debugLabel == 'pill $destination')
      .requestFocus();
  await pumpFrames(tester, frames: 2);
  expect(focusedSpot(), 'pill $destination');
}

void main() {
  setUpAll(loadAppFonts);

  group('with no lead, the page is its first control', () {
    testWidgets('OK on the active item enters the body', (tester) async {
      await _pump(tester);
      await _toThePill(tester);

      await pressKeys(tester, [_select]);

      expect(focusedSpot(), 'body control');
    });

    testWidgets('down enters the body', (tester) async {
      await _pump(tester);
      await _toThePill(tester);

      await pressKeys(tester, [_down]);

      expect(focusedSpot(), 'body control');
    });

    testWidgets('OK on another item opens that page and enters it', (
      tester,
    ) async {
      final chosen = await _pump(tester, selected: ShellDestination.info);
      await _toThePill(tester, ShellDestination.info);

      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester);

      expect(chosen, [ShellDestination.settings]);
      expect(focusedSpot(), 'body control');
    });
  });

  group('with a lead', () {
    testWidgets('OK and down enter the page on the lead\'s entry', (
      tester,
    ) async {
      await _pump(tester, lead: const _Lead());
      await _toThePill(tester);
      await pressKeys(tester, [_select]);
      expect(focusedSpot(), 'lead entry');

      await tester.binding.handlePopRoute();
      await pumpFrames(tester, frames: 2);
      expect(focusedSpot(), contains('pill'));

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), 'lead entry');
    });

    testWidgets('Back climbs from the body to the lead, the navigation, Home', (
      tester,
    ) async {
      final chosen = await _pump(tester, lead: const _Lead());
      await _toThePill(tester);
      await pressKeys(tester, [_select]);
      FocusManager.instance.rootScope.descendants
          .firstWhere((node) => node.debugLabel == 'body control')
          .requestFocus();
      await pumpFrames(tester, frames: 2);
      expect(focusedSpot(), 'body control');

      await tester.binding.handlePopRoute();
      await pumpFrames(tester, frames: 2);
      expect(focusedSpot(), 'lead entry');

      await tester.binding.handlePopRoute();
      await pumpFrames(tester, frames: 2);
      expect(focusedSpot(), contains('pill'));
      expect(chosen, isNot(contains(ShellDestination.home)));

      await tester.binding.handlePopRoute();
      await pumpFrames(tester, frames: 2);
      expect(chosen.last, ShellDestination.home);
    });
  });
}
