// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import '../support/connection_info_fixtures.dart';
import '../support/inspector_host.dart';
import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_info_harness.dart';

// Flow T's Info as K35 draws it, at 960x540 in the four themes: the Logs and
// Routing Inspector rows in the lead and K22's card in main (TV31), and the
// Logs screen under it (TV32), and the Routing Inspector screen (TV36) with its
// recording (TV76 to TV80). The recording's dot stands still, as under reduced
// motion, and its clock reads the moment each frame says.

final _epoch = DateTime.utc(2026, 11, 26, 12);
var _now = _epoch;
final _clock = [clockProvider.overrideWithValue(() => _now)];

/// [count] routes, oldest first, a few milliseconds apart.
List<VpnConnEvent> _routes(int count) => [
  for (var index = 0; index < count; index++)
    connectionEvent(
      millisecond: 100 + index * 61,
      engine: 'xray',
      host: tvConnections[index % tvConnections.length].host,
      outbound: tvConnections[index % tvConnections.length].outbound,
    ),
];

/// TV36's stopped buffer: Start recording after a recording that caught
/// [count] routes, the D-pad on the tab in force.
Future<void> _pumpStopped(
  WidgetTester tester,
  ThemeVariant variant, {
  int count = 18,
}) async {
  _still(tester);
  await pumpTvInspector(
    tester,
    variant: variant,
    onTabs: false,
    connections: _routes(count),
    extraOverrides: _clock,
  );
  await pressKeys(tester, [
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.arrowLeft,
  ]);
}

Future<void> _elapse(WidgetTester tester, Duration spent) async {
  _now = _epoch.add(spent);
  await tester.pump(const Duration(seconds: 1));
}

void _still(WidgetTester tester) {
  _now = _epoch;
  reduceMotion(tester);
}

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) => goldenFrames(
  file: 'tv_info',
  name: name,
  label: label,
  pump: pump,
  settleDPad: true,
);

void main() {
  setUpAll(loadAppFonts);

  // TV31: the D-pad on Logs.
  // Design golden: TV31 goldens/tv_info_tv31
  _frames('tv31', 'Info', (tester, variant) async {
    await pumpTvInfo(tester, variant: variant);
  });

  // TV174: TV31 on a server whose certificate is not checked.
  // Design golden: TV174 goldens/tv_info_tv174
  _frames('tv174', 'Info on an unverified server', (tester, variant) async {
    await pumpTvInfo(tester, variant: variant, info: connectedUnverifiedInfo());
  });

  // TV32: Logs opened from Info, the D-pad gone up from the level to the way
  // back.
  // Design golden: TV32 goldens/tv_info_tv32
  _frames('tv32', 'Logs', (tester, variant) async {
    await pumpTvInfo(tester, variant: variant);
    await pressKeys(tester, [
      LogicalKeyboardKey.select,
      LogicalKeyboardKey.arrowUp,
    ]);
  });

  // TV32 with the D-pad on a row among others: the ring stands whole round the
  // row, over the rows above and below it.
  _frames('tv32_row', 'Logs, a row in the list', (tester, variant) async {
    await pumpTvInfo(tester, variant: variant);
    await pressKeys(tester, [
      LogicalKeyboardKey.select,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
    ]);
  });

  // TV32 with the D-pad on the first row of a list scrolled to its start: the
  // ring keeps its top stroke at the list's edge.
  _frames('tv32_first_row', 'Logs, the first row', (tester, variant) async {
    await pumpTvInfo(tester, variant: variant);
    await pressKeys(tester, [LogicalKeyboardKey.select]);
    await scrollListToStart(tester);
    await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
  });

  // TV36: the Routing Inspector with a stopped buffer of 18 routes, the D-pad
  // on the tab in force.
  // Design golden: TV36 goldens/tv_info_tv36
  _frames('tv36', 'Routing Inspector', _pumpStopped);

  // TV36 with the D-pad on a connection among others.
  _frames('tv36_row', 'Routing Inspector, a row in the list', (
    tester,
    variant,
  ) async {
    await _pumpStopped(tester, variant);
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
    ]);
  });

  // TV76: before the first recording, the D-pad on Start recording.
  // Design golden: TV76 goldens/tv_info_tv76
  _frames('tv76', 'Routing Inspector before the first recording', (
    tester,
    variant,
  ) async {
    _still(tester);
    await pumpTvInfo(tester, variant: variant, extraOverrides: _clock);
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.select,
    ]);
  });

  // TV77: a recording that has just started, the D-pad on Stop.
  // Design golden: TV77 goldens/tv_info_tv77
  _frames('tv77', 'Routing Inspector, a recording just started', (
    tester,
    variant,
  ) async {
    _still(tester);
    await pumpTvInspector(
      tester,
      variant: variant,
      onTabs: false,
      connections: _routes(4),
      extraOverrides: _clock,
    );
    await _elapse(tester, const Duration(seconds: 12));
  });

  // TV78: 1,284 routes, stopped, the list at its end, the D-pad on Start
  // recording.
  // Design golden: TV78 goldens/tv_info_tv78
  _frames('tv78', 'Routing Inspector, a stopped buffer', (
    tester,
    variant,
  ) async {
    _still(tester);
    await pumpTvInspector(
      tester,
      variant: variant,
      onTabs: false,
      connections: _routes(1284),
      extraOverrides: _clock,
    );
    await pressKeys(tester, [LogicalKeyboardKey.select]);
  });

  // TV79: back in the app during a recording, the list filled by other apps.
  // Design golden: TV79 goldens/tv_info_tv79
  _frames('tv79', 'Routing Inspector, back during a recording', (
    tester,
    variant,
  ) async {
    _still(tester);
    await pumpTvInspector(
      tester,
      variant: variant,
      onTabs: false,
      connections: _routes(60),
      extraOverrides: _clock,
    );
    await _elapse(tester, const Duration(minutes: 2, seconds: 29));
  });

  // TV80: Info while a recording runs, the D-pad on Routing Inspector.
  // Design golden: TV80 goldens/tv_info_tv80
  _frames('tv80', 'Info during a recording', (tester, variant) async {
    _still(tester);
    await pumpTvInfo(tester, variant: variant, extraOverrides: _clock);
    await startInspectorRecording(tester);
    await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
    await _elapse(tester, const Duration(minutes: 2, seconds: 29));
  });
}
