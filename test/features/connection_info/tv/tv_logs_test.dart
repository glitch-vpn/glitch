// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart' show Scaffold;
import 'package:flutter/widgets.dart';
import 'package:glitch_vpn/core/layout/tv_layout.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';
import 'package:glitch_vpn/core/ui/tv_more_below.dart';
import 'package:glitch_vpn/core/ui/tv_lazy_list.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn/features/connection_info/presentation/logs_view.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../../support/fake_vpn_service.dart';
import '../../../support/pump_screen.dart';
import '../../../support/ring_clip.dart';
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
      expect(focusedSpot(), tvScreenBackLabel);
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

      // The list opens on the newest lines, so the rows above the one ↓ entered
      // on are walked before the level.
      await pressKeys(tester, [_up]);
      expect(_focusedLine(), same(first));
      for (var step = 0; step < 20 && focusedSpot() != _level; step++) {
        await pressKeys(tester, [_up]);
      }
      expect(focusedSpot(), _level);
    });
  });

  testWidgets('Back returns to Info on the Logs row, then to the navigation', (
    tester,
  ) async {
    await underAndroid(() async {
      await _openLogs(tester);
      await pressKeys(tester, [_down]);

      await popTvRoute(tester);
      expect(find.byType(LogRow), findsNothing);
      expect(focusedSpot(), _logsRow);

      await popTvRoute(tester);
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

  testWidgets('the ring of a row stands whole at the sides of the table', (
    tester,
  ) async {
    await underAndroid(() async {
      await _openLogs(tester);
      await pressKeys(tester, [_down]);

      final row = tester.getRect(
        find
            .descendant(
              of: find.byType(TvLazyRow),
              matching: find.byType(LogRow),
            )
            .first,
      );
      final reach = GlitchFocusRing.reach(
        tester.element(find.byType(LogRow).first).tokens.metrics,
      );
      await pumpFrames(tester, frames: 3);
      final clip = ringClip(tester);
      expect(clip.left, lessThanOrEqualTo(row.left - reach));
      expect(clip.right, greaterThanOrEqualTo(row.right + reach));
    });
  });

  testWidgets('the ring of the first row stands whole above the list', (
    tester,
  ) async {
    await underAndroid(() async {
      await _openLogs(tester);
      await scrollListToStart(tester);
      await pressKeys(tester, [_down]);

      final row = tester.getRect(find.byType(LogRow).first);
      final reach = GlitchFocusRing.reach(
        tester.element(find.byType(LogRow).first).tokens.metrics,
      );
      await pumpFrames(tester, frames: 3);
      expect(ringClip(tester).top, lessThanOrEqualTo(row.top - reach));
    });
  });

  // A golden never scrolls to the end of the list, so the clearance of the last
  // row from the fade is read off the geometry here.
  testWidgets('the focused last visible row stands clear of the fade', (
    tester,
  ) async {
    await underAndroid(() async {
      await _openLogs(tester);
      await pressKeys(tester, [for (var i = 0; i < 12; i++) _down]);
      await pumpFrames(tester, frames: 20);

      final focused = tester.getRect(
        find.byWidgetPredicate((w) => w is LogRow && w.lifted),
      );
      final fade = tester.getRect(find.byType(TvMoreBelow));
      expect(focused.bottom, lessThanOrEqualTo(fade.top));
    });
  });

  testWidgets('the D-pad keeps its row while lines arrive at the end', (
    tester,
  ) async {
    await underAndroid(() async {
      VpnLog line(int second, String message) => VpnLog(
        at: DateTime(2026, 11, 11, 12, 0, second),
        level: VpnLogLevel.info,
        component: 'proxy',
        message: message,
      );
      final vpn = await pumpTvInfo(
        tester,
        lines: [
          for (var index = 0; index < 40; index++) line(index, 'a$index'),
        ],
      );
      await pressKeys(tester, [_select, _down]);
      await settleTv(tester);
      expect(_focusedLine(), isNotNull);

      for (var round = 0; round < 4; round++) {
        for (var index = 0; index < 10; index++) {
          vpn.emitLog(line(round * 10 + index, 'b$round-$index'));
          if (round.isEven) await settleTv(tester);
        }
        await settleTv(tester);
        expect(_focusedLine(), isNotNull, reason: 'round $round');
        expect(focusedSpot(), isNot(_level));
      }
    });
  });
}
