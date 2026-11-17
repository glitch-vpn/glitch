// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_summary_card.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_info_harness.dart';

// K35's Info (TV31): the page opens on Logs, ↑↓ walk the two lead rows, ↑ from
// the first goes to the navigation, and Back climbs lead → navigation → Home.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;

const _logs = 'tv info logs';
const _inspector = 'tv info inspector';
const _pill = 'pill ShellDestination.info';

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await pumpFrames(tester, frames: 3);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the page opens on Logs, with the connection card in main', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvInfo(tester);

      expect(focusedSpot(), _logs);
      expect(find.byType(ConnectionSummaryCard), findsOneWidget);
    });
  });

  testWidgets('up and down walk the rows and up from Logs leaves for the '
      'navigation', (tester) async {
    await underAndroid(() async {
      await pumpTvInfo(tester);

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _inspector);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _inspector, reason: 'the last row ends the walk');
      await pressKeys(tester, [_up]);
      expect(focusedSpot(), _logs);
      await pressKeys(tester, [_up]);
      expect(focusedSpot(), _pill);
    });
  });

  testWidgets('left and right stay on the row', (tester) async {
    await underAndroid(() async {
      await pumpTvInfo(tester);

      await pressKeys(tester, [_right, _left]);
      expect(focusedSpot(), _logs);
    });
  });

  testWidgets('down from the navigation lands on Logs', (tester) async {
    await underAndroid(() async {
      await pumpTvInfo(tester);
      await pressKeys(tester, [_up]);
      expect(focusedSpot(), _pill);

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _logs);
    });
  });

  testWidgets('Back climbs from the rows to the navigation, then Home', (
    tester,
  ) async {
    await underAndroid(() async {
      final chosen = <ShellDestination>[];
      await pumpTvInfo(tester, chosen: chosen.add);

      await pressKeys(tester, [_down]);
      await _back(tester);
      expect(focusedSpot(), _pill, reason: 'a row goes up to the navigation');
      expect(chosen, isEmpty);

      await _back(tester);
      expect(chosen, [ShellDestination.home]);
    });
  });
}
