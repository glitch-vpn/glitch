// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

Future<void> _pumpTv(
  WidgetTester tester, {
  List<ProviderWithServers>? groups,
}) => pumpHome(
  tester,
  mode: ShellMode.television,
  overrides: homeOverrides(
    db: inMemoryStore(),
    vpn: FakeVpnService(),
    groups:
        groups ??
        [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A'), savedServer(2, 'B')],
          ),
        ],
  ),
);

/// Where the D-pad stands, by the label the hub gave the node.
String? _focusedLabel() => FocusManager.instance.primaryFocus?.debugLabel;

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await pumpFrames(tester, frames: 2);
}

String _pill(ShellDestination destination) =>
    TvSpot(TvZone.pill, destination).toString();

void main() {
  setUpAll(loadAppFonts);

  testWidgets('opens on the mascot', (tester) async {
    await _pumpTv(tester);

    expect(_focusedLabel(), const TvSpot(TvZone.mascot).toString());
  });

  testWidgets('goes up to the pill on its active item and back down', (
    tester,
  ) async {
    await _pumpTv(tester);

    await _press(tester, LogicalKeyboardKey.arrowUp);
    expect(_focusedLabel(), _pill(ShellDestination.home));

    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedLabel(), const TvSpot(TvZone.mascot).toString());
  });

  testWidgets(
    'walks along the items of the pill, and the last goes on into the shelf',
    (tester) async {
      await _pumpTv(tester);
      await _press(tester, LogicalKeyboardKey.arrowUp);

      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(_focusedLabel(), _pill(ShellDestination.home));

      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focusedLabel(), _pill(ShellDestination.info));
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focusedLabel(), _pill(ShellDestination.settings));
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focusedLabel(), TvSpot(TvZone.tile, 1).toString());
    },
  );

  testWidgets('names only the item the D-pad holds while it is in the pill', (
    tester,
  ) async {
    await _pumpTv(tester);
    expect(find.text(_labels.navigation.home), findsOneWidget);
    expect(find.text(_labels.navigation.settings), findsNothing);

    await _press(tester, LogicalKeyboardKey.arrowUp);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.arrowRight);

    expect(find.text(_labels.navigation.settings), findsOneWidget);
    expect(find.text(_labels.navigation.home), findsNothing);
  });

  testWidgets('Back from the pill goes to the mascot', (tester) async {
    await _pumpTv(tester);
    await _press(tester, LogicalKeyboardKey.arrowUp);

    await tester.binding.handlePopRoute();
    await pumpFrames(tester, frames: 2);

    expect(_focusedLabel(), const TvSpot(TvZone.mascot).toString());
    expect(find.text(_labels.home.exit.title), findsNothing);
  });

  testWidgets('Back from the mascot asks to exit, and a second Back cancels', (
    tester,
  ) async {
    await _pumpTv(tester);

    await tester.binding.handlePopRoute();
    await pumpFrames(tester);
    expect(find.text(_labels.home.exit.title), findsOneWidget);
    expect(find.text(_labels.home.exit.body), findsNothing);

    await tester.binding.handlePopRoute();
    await pumpFrames(tester);
    expect(find.text(_labels.home.exit.title), findsNothing);
    expect(_focusedLabel(), const TvSpot(TvZone.mascot).toString());
  });

  testWidgets('the exit dialog holds Cancel focused', (tester) async {
    await _pumpTv(tester);
    await tester.binding.handlePopRoute();
    await pumpFrames(tester);

    // Enter reaches only the button that holds the focus.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await pumpFrames(tester);
    expect(find.text(_labels.home.exit.title), findsNothing);
  });

  testWidgets('the mascot keeps the focus while the tunnel comes up', (
    tester,
  ) async {
    final vpn = FakeVpnService();
    await pumpHome(
      tester,
      mode: ShellMode.television,
      overrides: homeOverrides(
        db: inMemoryStore(),
        vpn: vpn,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A')],
          ),
        ],
      ),
    );
    expect(_focusedLabel(), const TvSpot(TvZone.mascot).toString());

    vpn.emit(VpnStatus.connecting);
    await pumpFrames(tester);
    expect(_focusedLabel(), const TvSpot(TvZone.mascot).toString());

    vpn.emit(VpnStatus.connected);
    await pumpFrames(tester);
    expect(_focusedLabel(), const TvSpot(TvZone.mascot).toString());
  });

  testWidgets('with nothing to connect to the one button holds the focus', (
    tester,
  ) async {
    await _pumpTv(tester, groups: const []);

    expect(_focusedLabel(), const TvSpot(TvZone.addConfig).toString());
    await _press(tester, LogicalKeyboardKey.arrowUp);
    expect(_focusedLabel(), _pill(ShellDestination.home));
  });
}
