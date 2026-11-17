// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart' show Scaffold;
import 'package:flutter/widgets.dart';
import 'package:glitch_vpn/core/layout/tv_layout.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn/features/connection_info/presentation/logs_view.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../../support/fake_vpn_service.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_info_harness.dart';

// K35's Logs (TV32): the screen opens on the level, ← and → step it, ↓ walks
// the rows, ↑ from the level goes to the way back, and Back returns to Info on
// the row that opened it.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

const _level = 'Log level';
const _backButton = 'tv screen back';
const _logsRow = 'tv info logs';
const _pill = 'pill ShellDestination.info';

Future<FakeVpnService> _openLogs(
  WidgetTester tester, {
  LogLevelChoice level = LogLevelChoice.info,
}) async {
  final vpn = await pumpTvInfo(tester, level: level);
  await pressKeys(tester, [_select]);
  return vpn;
}

/// The line of the row the D-pad stands on, or null off the rows.
VpnLog? _focusedLine() {
  VpnLog? found;
  void visit(Element element) {
    if (element.widget case final LogRow row) found = row.line;
    element.visitChildren(visit);
  }

  (FocusManager.instance.primaryFocus?.context as Element?)?.visitChildren(
    visit,
  );
  return found;
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await pumpFrames(tester, frames: 3);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('OK on Logs opens the screen on the level', (tester) async {
    await underAndroid(() async {
      await _openLogs(tester);

      expect(focusedSpot(), _level);
      expect(find.byType(LogRow), findsWidgets);
    });
  });

  testWidgets('the table spans the safe area and has no Component column', (
    tester,
  ) async {
    await underAndroid(() async {
      await _openLogs(tester);

      final head = tester.getRect(find.byType(LogsTableHead));
      final screen = tester.getRect(find.byType(Scaffold).last);
      expect(head.left, TvLayout.safeHorizontal);
      expect(head.right, screen.right - TvLayout.safeHorizontal);
      expect(
        tester.widget<LogsTableHead>(find.byType(LogsTableHead)).withComponent,
        isFalse,
      );
      expect(
        tester.widget<LogRow>(find.byType(LogRow).first).withComponent,
        isFalse,
      );
    });
  });

  testWidgets('left and right step the level and stop at its ends', (
    tester,
  ) async {
    await underAndroid(() async {
      final vpn = await _openLogs(tester);

      await pressKeys(tester, [_right]);
      expect(vpn.logLevelsSet.last, LogLevelChoice.debug);
      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _level, reason: 'Debug is the last level');

      await pressKeys(tester, [_left, _left, _left, _left]);
      expect(vpn.logLevelsSet.last, LogLevelChoice.off);
      expect(focusedSpot(), _level, reason: 'Off is the first level');
    });
  });

  testWidgets('up from the level reaches the way back and down returns', (
    tester,
  ) async {
    await underAndroid(() async {
      await _openLogs(tester);

      await pressKeys(tester, [_up]);
      expect(focusedSpot(), _backButton);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _level);
    });
  });

  testWidgets('down walks the rows one by one and up returns to the level', (
    tester,
  ) async {
    await underAndroid(() async {
      await _openLogs(tester);

      await pressKeys(tester, [_down]);
      final first = _focusedLine();
      expect(first, isNotNull);
      await pressKeys(tester, [_down]);
      final second = _focusedLine();
      expect(second, isNotNull);
      expect(second, isNot(same(first)));

      await pressKeys(tester, [_up, _up]);
      expect(focusedSpot(), _level);
    });
  });

  testWidgets('Back returns to Info on the Logs row, then to the navigation', (
    tester,
  ) async {
    await underAndroid(() async {
      await _openLogs(tester);
      await pressKeys(tester, [_down]);

      await _back(tester);
      expect(find.byType(LogRow), findsNothing);
      expect(focusedSpot(), _logsRow);

      await _back(tester);
      expect(focusedSpot(), _pill);
    });
  });

  testWidgets('the way back also returns to Info', (tester) async {
    await underAndroid(() async {
      await _openLogs(tester);

      await pressKeys(tester, [_up, _select]);
      expect(find.byType(LogRow), findsNothing);
      expect(focusedSpot(), _logsRow);
    });
  });
}
