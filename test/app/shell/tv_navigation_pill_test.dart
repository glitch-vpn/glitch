// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tv_navigation_pill.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';

import '../../support/pump_screen.dart';

// The pill names the item the D-pad holds, so the item changes width in the
// frame the focus moves. A ring drawn a frame later than that is one frame at
// the old size round a narrowed item. A golden is one settled frame and cannot
// see it.

void main() {
  setUpAll(loadAppFonts);

  final destinations = ShellDestination.of(ShellMode.television);

  Future<void> pumpPill(
    WidgetTester tester,
    ValueNotifier<ShellDestination> focused,
  ) async {
    final nodes = {
      for (final destination in destinations)
        destination: FocusNode(debugLabel: 'pill $destination'),
    };
    addTearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: ValueListenableBuilder<ShellDestination>(
          valueListenable: focused,
          builder:
              (context, focus, _) => TvNavigationPill(
                destinations: destinations,
                selected: ShellDestination.home,
                focused: focus,
                nodeOf: (destination) => nodes[destination]!,
                onKeyEvent: (_, _) => KeyEventResult.ignored,
                onSelected: (_) {},
              ),
        ),
      ),
      mode: ShellMode.television,
      // A held frame is the point: nothing settles the frames under test.
      settle: false,
    );
  }

  testWidgets('the ring and the item it rings change in the same frame', (
    tester,
  ) async {
    final focused = ValueNotifier(ShellDestination.settings);
    addTearDown(focused.dispose);
    await pumpPill(tester, focused);
    await tester.pump();
    await tester.pump();

    final reach = GlitchFocusRing.reach(
      tester.element(find.byType(TvNavigationPill)).tokens.metrics,
    );
    for (final destination in [
      ShellDestination.info,
      ShellDestination.home,
      ShellDestination.settings,
      ShellDestination.info,
    ]) {
      focused.value = destination;
      // One frame, not a settle: the lag is what is tested.
      await tester.pump();

      final item = tester.getRect(
        find
            .descendant(
              of: find.byType(TvNavigationPill),
              matching: find.byType(Focus),
            )
            .at(destinations.indexOf(destination)),
      );
      final rings = find.byType(GlitchFocusRing);
      expect(rings, findsOneWidget, reason: 'one ring, on $destination');
      expect(
        tester.getRect(rings),
        item.inflate(reach),
        reason: 'the ring of $destination, a frame after the focus moved',
      );
    }
  });
}
