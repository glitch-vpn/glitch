// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/tv_lazy_list.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_rows.dart';
import 'package:glitch_vpn/features/connection_info/presentation/logs_view.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../../support/inspector_host.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_held_arrow.dart';
import '../../../support/tv_info_harness.dart';

// A held arrow on the Logs (TV32) and the Routing Inspector (TV36) walks their
// rows one by one, with Android's key repeats arriving faster than frames: the
// D-pad never leaves the rows but from the first one, and ends in view.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _select = LogicalKeyboardKey.select;

const _lines = 312;
const _connections = 200;

String _lineName(int index) => 'line ${index.toString().padLeft(3, '0')}';
String _hostName(int index) => 'host${index.toString().padLeft(3, '0')}.test';

VpnLog _line(int index) => VpnLog(
  at: DateTime(2026, 11, 11, 12, 47).add(Duration(seconds: index)),
  level: VpnLogLevel.info,
  component: 'proxy',
  message: _lineName(index),
);

/// What the D-pad stands on: an element's label, or the text of the row.
String? _spot() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus?.debugLabel case final label?) return label;
  String? text;
  void visit(Element element) {
    switch (element.widget) {
      case final LogRow row:
        text = row.line.message;
      case final InspectorRow row:
        text = row.record.event.host;
      default:
        element.visitChildren(visit);
    }
  }

  (focus?.context as Element?)?.visitChildren(visit);
  return text;
}

bool _onLogLine(String? spot) => spot != null && spot.startsWith('line ');
bool _onHost(String? spot) =>
    spot != null &&
    spot != 'Routing Inspector' &&
    spot != 'tv screen back' &&
    spot != tvLazyAnchorLabel;

void main() {
  setUpAll(loadAppFonts);

  group('Logs', () {
    Future<void> open(WidgetTester tester) async {
      final vpn = await pumpTvInfo(tester);
      vpn.loggedLines
        ..clear()
        ..addAll([for (var i = 0; i < _lines; i++) _line(i)]);
      await pressKeys(tester, [_select]);
      await settleTv(tester);
    }

    bool inList(String? spot) => _onLogLine(spot) || spot == tvLazyAnchorLabel;

    for (final perFrame in <int?>[null, 1, 3, 10, 40]) {
      testWidgets(
        'held ↑ from the newest line passes the level and the way back '
        'and ends in view (${perFrame ?? 'no'} repeats per frame)',
        (tester) async {
          await underAndroid(() async {
            await open(tester);
            await pressKeys(tester, [_down]);
            final toNewest = await holdArrow(
              tester,
              _down,
              _lines,
              spot: _spot,
              perFrame: perFrame,
            );
            expect(
              toNewest.where((spot) => !inList(spot)),
              isEmpty,
              reason: '$toNewest',
            );
            expect(_spot(), _lineName(_lines - 1));

            final up = await holdArrow(
              tester,
              _up,
              40,
              spot: _spot,
              perFrame: perFrame,
            );
            expect(up.where((spot) => !inList(spot)), isEmpty, reason: '$up');
            expect(_spot(), _lineName(_lines - 1 - 41));
            expectFocusInView(tester);
          });
        },
      );
    }

    testWidgets('held ↑ leaves the lines only from the first, for the level', (
      tester,
    ) async {
      await underAndroid(() async {
        await open(tester);
        await pressKeys(tester, [_down]);
        final up = await holdArrow(tester, _up, 400, spot: _spot, perFrame: 1);
        expect(up.firstWhere((spot) => !inList(spot)), 'Log level');
      });
    });

    testWidgets('↓ from the level enters on a row in view, and the walk ends '
        'on the newest line', (tester) async {
      await underAndroid(() async {
        await open(tester);
        await pressKeys(tester, [_down]);
        expectFocusInView(tester);
        expect(_onLogLine(_spot()), isTrue, reason: '${_spot()}');

        await holdArrow(tester, _down, 400, spot: _spot, perFrame: 7);
        expect(_spot(), _lineName(_lines - 1));
        expectFocusInView(tester);
      });
    });
  });

  group('Routing Inspector', () {
    Future<void> open(WidgetTester tester) async {
      final vpn = await pumpTvInspector(tester);
      for (var i = 0; i < _connections; i++) {
        vpn.emitConnection(
          connectionEvent(
            millisecond: 500 + i,
            engine: 'xray',
            host: _hostName(i),
          ),
        );
      }
      await settleTv(tester);
    }

    bool inList(String? spot) => _onHost(spot) || spot == tvLazyAnchorLabel;

    for (final perFrame in <int?>[null, 1, 3, 10, 40]) {
      testWidgets('held ↓ then ↑ never leaves the rows and ends in view '
          '(${perFrame ?? 'no'} repeats per frame)', (tester) async {
        await underAndroid(() async {
          await open(tester);
          await pressKeys(tester, [_down]);
          final first = _spot();
          expect(_onHost(first), isTrue, reason: '$first');

          final down = await holdArrow(
            tester,
            _down,
            100,
            spot: _spot,
            perFrame: perFrame,
          );
          expect(down.where((spot) => !inList(spot)), isEmpty, reason: '$down');
          expectFocusInView(tester);
          final deep = _spot();

          final up = await holdArrow(
            tester,
            _up,
            60,
            spot: _spot,
            perFrame: perFrame,
          );
          expect(up.where((spot) => !inList(spot)), isEmpty, reason: '$up');
          expect(_spot(), isNot(deep));
          expectFocusInView(tester);
        });
      });
    }

    testWidgets('held ↑ from deep in the list reaches the tabs only from the '
        'first row', (tester) async {
      await underAndroid(() async {
        await open(tester);
        await pressKeys(tester, [_down]);
        await holdArrow(tester, _down, 150, spot: _spot, perFrame: 5);

        final up = await holdArrow(tester, _up, 400, spot: _spot, perFrame: 1);
        expect(up.firstWhere((spot) => !inList(spot)), 'Routing Inspector');
      });
    });
  });
}
