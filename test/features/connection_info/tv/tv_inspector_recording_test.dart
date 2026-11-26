// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/time/clock.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_controller.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_recording.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_rows.dart';
import 'package:glitch_vpn/features/connection_info/presentation/recording_status.dart';

import '../../../support/fake_vpn_service.dart';
import '../../../support/inspector_host.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_info_harness.dart';

// TV76 to TV80: the recording on the television's Routing Inspector. Start
// recording stands at the end of the tabs' line, the D-pad reaches it from the
// last tab and keeps it as the button turns into Stop and back, and Info's row
// carries the time left.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

const _tabs = 'Routing Inspector';
const _button = 'tv inspector recording';
const _send = 'tv inspector send';
const _inspectorRow = 'tv info inspector';

final _epoch = DateTime.utc(2026, 11, 26, 12);

/// The moment the recording counts its time from; a test moves it.
var _now = _epoch;

void main() {
  setUpAll(loadAppFonts);

  Future<FakeVpnService> open(WidgetTester tester) async {
    reduceMotion(tester);
    _now = _epoch;
    final vpn = await pumpTvInfo(
      tester,
      extraOverrides: [clockProvider.overrideWithValue(() => _now)],
    );
    await pressKeys(tester, [_down, _select]);
    return vpn;
  }

  testWidgets('before the first recording the D-pad is on Start recording and '
      'the tabs and Send are off', (tester) async {
    await underAndroid(() async {
      await open(tester);

      expect(focusedSpot(), _button);
      expect(find.text('Start recording'), findsOneWidget);
      expect(
        tester
            .widget<GlitchSegmented<InspectorFilter>>(
              find.byType(GlitchSegmented<InspectorFilter>),
            )
            .enabled,
        isFalse,
      );

      await pressKeys(tester, [_left, _right, _down]);
      expect(focusedSpot(), _button, reason: 'nothing else to reach');
      await pressKeys(tester, [_up]);
      expect(
        focusedSpot(),
        tvScreenBackLabel,
        reason: 'Send is off, so up passes it',
      );
    });
  });

  testWidgets('OK starts a recording and the D-pad stays on the button as '
      'Stop, and OK again stops it', (tester) async {
    await underAndroid(() async {
      final vpn = await open(tester);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 3);
      expect(vpn.inspectorSwitches, [true]);
      expect(find.text('Stop'), findsOneWidget);
      expect(find.byType(RecordingClock), findsOneWidget);
      expect(focusedSpot(), _button);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 3);
      expect(vpn.inspectorSwitches, [true, false]);
      expect(find.text('Start recording'), findsOneWidget);
      expect(focusedSpot(), _button);
    });
  });

  testWidgets('a recording that runs out leaves the D-pad on Start recording', (
    tester,
  ) async {
    await underAndroid(() async {
      final vpn = await open(tester);
      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 3);
      vpn.emitConnection(connectionEvent(millisecond: 1));
      await pumpFrames(tester, frames: 3);

      _now = _epoch.add(InspectorRecording.duration);
      await tester.pump(InspectorRecording.duration);
      await pumpFrames(tester, frames: 3);

      expect(vpn.inspectorSwitches, [true, false]);
      expect(find.text('Start recording'), findsOneWidget);
      expect(find.byType(RecordingCount), findsOneWidget);
      expect(focusedSpot(), _button);
    });
  });

  testWidgets('the tabs going off under the D-pad hand it to Start recording', (
    tester,
  ) async {
    await underAndroid(() async {
      await open(tester);
      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 3);
      await popTvRoute(tester);
      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 3);
      expect(focusedSpot(), _tabs, reason: 'a recording is under way');

      _now = _epoch.add(InspectorRecording.duration);
      await tester.pump(InspectorRecording.duration);
      await pumpFrames(tester, frames: 3);

      expect(find.text('Start recording'), findsOneWidget);
      expect(focusedSpot(), _button);
    });
  });

  testWidgets('the D-pad is where it was after another app', (tester) async {
    await underAndroid(() async {
      final vpn = await open(tester);
      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 3);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await pumpFrames(tester, frames: 3);

      expect(focusedSpot(), _button);
      expect(vpn.inspectorSwitches, [true]);
    });
  });

  group('with a recording', () {
    Future<FakeVpnService> openRecording(WidgetTester tester) async {
      final vpn = await pumpTvInspector(tester, onTabs: false);
      expect(focusedSpot(), _button);
      return vpn;
    }

    testWidgets('right from the last tab reaches the button, left returns', (
      tester,
    ) async {
      await underAndroid(() async {
        await openRecording(tester);
        await pressKeys(tester, [_left]);
        expect(focusedSpot(), _tabs);

        await pressKeys(tester, [_right, _right, _right]);
        expect(focusedSpot(), _tabs, reason: 'the third step is reject');
        await pressKeys(tester, [_right]);
        expect(focusedSpot(), _button);
        await pressKeys(tester, [_right]);
        expect(focusedSpot(), _button, reason: 'the button ends the line');
        await pressKeys(tester, [_left]);
        expect(focusedSpot(), _tabs);
      });
    });

    testWidgets('up from the button reaches Send, and down from Send the '
        'button', (tester) async {
      await underAndroid(() async {
        await openRecording(tester);

        await pressKeys(tester, [_up]);
        expect(focusedSpot(), _send);
        await pressKeys(tester, [_down]);
        expect(focusedSpot(), _button);
      });
    });

    testWidgets('down from the button enters the rows and up from the first '
        'returns to it', (tester) async {
      await underAndroid(() async {
        await openRecording(tester);

        await pressKeys(tester, [_down]);
        expect(focusedSpot(), isNot(_button));
        expect(focusedSpot(), isNot(_tabs));
        for (var step = 0; step < 20 && focusedSpot() == null; step++) {
          await pressKeys(tester, [_up]);
        }
        expect(focusedSpot(), _button);
      });
    });

    testWidgets('the list follows its end while the view is there, and holds '
        'where the view was left', (tester) async {
      await underAndroid(() async {
        final vpn = await openRecording(tester);
        List<String> hosts() => [
          for (final row in tester.widgetList<InspectorRow>(
            find.byType(InspectorRow),
          ))
            row.record.event.host,
        ];
        Future<void> report(String host) async {
          vpn.emitConnection(connectionEvent(millisecond: 300, host: host));
          await settleTv(tester);
        }

        for (var index = 0; index < 60; index++) {
          vpn.emitConnection(
            connectionEvent(millisecond: 200 + index, host: 'a$index.test'),
          );
        }
        await settleTv(tester);
        expect(hosts().last, 'a59.test');

        await report('b.test');
        expect(hosts().last, 'b.test', reason: 'the view at the end follows');

        await scrollListToStart(tester);
        final top = hosts().first;
        await report('c.test');
        expect(hosts().first, top, reason: 'the view left above holds');
        expect(hosts(), isNot(contains('c.test')));
      });
    });
  });

  group('with a row in focus while routes arrive', () {
    Future<FakeVpnService> enterRows(WidgetTester tester) async {
      final vpn = await pumpTvInspector(
        tester,
        onTabs: false,
        connections: [
          for (var index = 0; index < 40; index++)
            connectionEvent(millisecond: 100 + index, host: 'a$index.test'),
        ],
      );
      await settleTv(tester);
      await pressKeys(tester, [_down]);
      await settleTv(tester);
      expect(focusedSpot(), isNot(_button));
      return vpn;
    }

    void expectOnARow() {
      expect(
        find.byWidgetPredicate((w) => w is InspectorRow && w.lifted),
        findsOneWidget,
        reason: 'the D-pad keeps its row',
      );
      expect(focusedSpot(), isNot(_button));
      expect(focusedSpot(), isNot(_send));
    }

    testWidgets('one route at a time', (tester) async {
      await underAndroid(() async {
        final vpn = await enterRows(tester);
        for (var index = 0; index < 25; index++) {
          vpn.emitConnection(
            connectionEvent(millisecond: 300 + index, host: 'b$index.test'),
          );
          await settleTv(tester);
          expectOnARow();
        }
      });
    });

    testWidgets('in batches of ten', (tester) async {
      await underAndroid(() async {
        final vpn = await enterRows(tester);
        for (var round = 0; round < 6; round++) {
          for (var index = 0; index < 10; index++) {
            vpn.emitConnection(
              connectionEvent(
                millisecond: 300 + round * 10 + index,
                host: 'b$round-$index.test',
              ),
            );
          }
          await settleTv(tester);
          expectOnARow();
        }
      });
    });

    testWidgets('and the list follows again once the D-pad leaves the rows', (
      tester,
    ) async {
      await underAndroid(() async {
        final vpn = await enterRows(tester);
        for (var index = 0; index < 20; index++) {
          vpn.emitConnection(
            connectionEvent(millisecond: 300 + index, host: 'b$index.test'),
          );
        }
        await settleTv(tester);
        for (var step = 0; step < 60 && focusedSpot() != _button; step++) {
          await pressKeys(tester, [_up]);
        }
        expect(focusedSpot(), _button);

        vpn.emitConnection(connectionEvent(millisecond: 400, host: 'z.test'));
        await settleTv(tester);
        expect(
          find.byWidgetPredicate(
            (w) => w is InspectorRow && w.record.event.host == 'z.test',
          ),
          findsOneWidget,
        );
      });
    });
  });

  testWidgets("Info's Routing Inspector row carries the time left while a "
      'recording runs', (tester) async {
    await underAndroid(() async {
      await open(tester);
      await pressKeys(tester, [_up]);
      await popTvRoute(tester);
      expect(focusedSpot(), _inspectorRow);
      expect(find.byType(RecordingClock), findsNothing);

      await pressKeys(tester, [_select, _select]);
      await pumpFrames(tester, frames: 3);
      await popTvRoute(tester);
      expect(find.byType(RecordingClock), findsOneWidget);
      expect(
        find.textContaining('5:00 left', findRichText: true),
        findsOneWidget,
      );
      expect(focusedSpot(), _inspectorRow);
    });
  });
}
