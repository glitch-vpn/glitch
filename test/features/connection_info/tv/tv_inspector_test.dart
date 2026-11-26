// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/material.dart' show Scaffold;
import 'package:flutter/widgets.dart';
import 'package:glitch_vpn/core/layout/tv_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';
import 'package:glitch_vpn/core/ui/tv_more_below.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_rows.dart';

import '../../../support/pump_screen.dart';
import '../../../support/ring_clip.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_info_harness.dart';

// K35's Routing Inspector (TV36): the screen opens on the outcome tabs, ← and
// → step them, ↓ walks the rows, and ↑ from the tabs goes to the way back.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

const _tabs = 'Routing Inspector';
const _recordingButton = 'tv inspector recording';
const _inspectorRow = 'tv info inspector';
const _pill = 'pill ShellDestination.info';

List<String> _outbounds(WidgetTester tester) => [
  for (final row in tester.widgetList<InspectorRow>(find.byType(InspectorRow)))
    row.record.event.outbound,
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('OK on Routing Inspector opens the screen on the tabs', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvInspector(tester);

      expect(focusedSpot(), _tabs);
      expect(find.byType(InspectorRow), findsWidgets);
    });
  });

  testWidgets('the table spans the safe area as the band does', (tester) async {
    await underAndroid(() async {
      await pumpTvInspector(tester);

      final head = tester.getRect(find.byType(InspectorTableHead));
      final screen = tester.getRect(find.byType(Scaffold).last);
      expect(head.left, TvLayout.safeHorizontal);
      expect(head.right, screen.right - TvLayout.safeHorizontal);
    });
  });

  testWidgets('the tabs step with the arrows and filter the rows', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvInspector(tester);
      final all = _outbounds(tester).length;

      await pressKeys(tester, [_right, _right]);
      final proxy = _outbounds(tester);
      expect(proxy, isNotEmpty);
      expect(proxy, everyElement(startsWith('proxy')));
      expect(proxy.length, lessThan(all));

      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _tabs, reason: 'reject is the last tab');
      expect(_outbounds(tester), everyElement('block'));

      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _recordingButton, reason: 'then the button');
      await pressKeys(tester, [_left]);
      expect(focusedSpot(), _tabs);

      await pressKeys(tester, [_left, _left, _left, _left]);
      expect(_outbounds(tester).length, all, reason: 'All is the first tab');
    });
  });

  testWidgets('up from the tabs reaches the way back and down returns', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvInspector(tester);

      await pressKeys(tester, [_up]);
      expect(focusedSpot(), tvScreenBackLabel);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _tabs);
    });
  });

  testWidgets('down walks the rows and up returns to the tabs', (tester) async {
    await underAndroid(() async {
      await pumpTvInspector(tester);

      // The list opens at its end, so the first row in view is not the first.
      await pressKeys(tester, [_down, _down]);
      expect(focusedSpot(), isNot(_tabs));
      for (var step = 0; step < 20 && focusedSpot() == null; step++) {
        await pressKeys(tester, [_up]);
      }
      expect(focusedSpot(), _tabs);
    });
  });

  testWidgets('Back returns to Info on its row, then to the navigation', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvInspector(tester);

      await popTvRoute(tester);
      expect(find.byType(InspectorRow), findsNothing);
      expect(focusedSpot(), _inspectorRow);

      await popTvRoute(tester);
      expect(focusedSpot(), _pill);
    });
  });

  testWidgets(
    'the way back to Info closes the screen, and a recording runs on',
    (tester) async {
      await underAndroid(() async {
        final vpn = await pumpTvInspector(tester);

        await pressKeys(tester, [_up, _select]);

        expect(find.byType(InspectorRow), findsNothing);
        expect(vpn.inspectorSwitches, [true]);
      });
    },
  );

  testWidgets('leaving the screen, or the app, leaves a recording running', (
    tester,
  ) async {
    await underAndroid(() async {
      final vpn = await pumpTvInspector(tester);
      expect(vpn.inspectorSwitches, [true]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await pumpFrames(tester, frames: 2);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpFrames(tester, frames: 2);
      await popTvRoute(tester);

      expect(vpn.inspectorSwitches, [true]);
    });
  });

  // A golden never scrolls to the end of the list, so the clearance of the last
  // row from the fade is read off the geometry here.
  testWidgets('the focused last row stands clear of the fade and the ring '
      'whole at the sides', (tester) async {
    await underAndroid(() async {
      await pumpTvInspector(tester);
      await pressKeys(tester, [for (var i = 0; i < 12; i++) _down]);
      await pumpFrames(tester, frames: 20);

      final focused = tester.getRect(
        find.byWidgetPredicate((w) => w is InspectorRow && w.lifted),
      );
      final fade = tester.getRect(find.byType(TvMoreBelow));
      expect(focused.bottom, lessThanOrEqualTo(fade.top));

      final reach = GlitchFocusRing.reach(
        tester.element(find.byType(InspectorRow).first).tokens.metrics,
      );
      final clip = ringClip(tester);
      expect(clip.left, lessThanOrEqualTo(focused.left - reach));
      expect(clip.right, greaterThanOrEqualTo(focused.right + reach));
    });
  });
}
