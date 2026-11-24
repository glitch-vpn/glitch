// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/tv_lazy_list.dart' show tvLazyAnchorLabel;
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/diagnostics_run.dart';
import '../../../support/fake_diagnostics_run.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_held_arrow.dart';
import '../../../support/tv_settings_harness.dart';

// A held arrow on the diagnostics result (TV28) walks the servers row by row
// with Android's key repeats arriving faster than frames.

final _labels = AppLocale.en.buildSync();

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _select = LogicalKeyboardKey.select;

const _servers = 200;

bool _onServer(String? spot) => spot != null && spot.startsWith('Server ');

/// On a server, or waiting at the list's anchor for the one the walk is going to.
bool _inList(String? spot) => _onServer(spot) || spot == tvLazyAnchorLabel;

Future<void> _openResult(WidgetTester tester) async {
  late FakeDiagnosticsRun run;
  await pumpTvDiagnostics(
    tester,
    fakeRun: (_) => sampleRun(count: _servers, checked: _servers),
    onStarted: (started) => run = started,
  );
  await downTo(tester, _labels.diagnostics.run);
  await pressKeys(tester, [_select]);
  await run.end();
  await settleTv(tester);
}

void main() {
  setUpAll(loadAppFonts);

  for (final perFrame in <int?>[null, 1, 3, 10, 40]) {
    testWidgets('held ↓ then ↑ never leaves the servers and ends in view '
        '(${perFrame ?? 'no'} repeats per frame)', (tester) async {
      await underAndroid(() async {
        await _openResult(tester);
        // The result opens on Send in the band; the first ↓ enters the servers.
        await pressKeys(tester, [_down, _down]);
        await settleTv(tester);
        expect(_onServer(focusedSpot()), isTrue, reason: '${focusedSpot()}');

        final down = await holdArrow(
          tester,
          _down,
          100,
          spot: focusedSpot,
          perFrame: perFrame,
        );
        expect(down.where((spot) => !_inList(spot)), isEmpty, reason: '$down');
        expect(focusedSpot(), startsWith('Server 102'));
        expectFocusInView(tester);

        final up = await holdArrow(
          tester,
          _up,
          60,
          spot: focusedSpot,
          perFrame: perFrame,
        );
        expect(up.where((spot) => !_inList(spot)), isEmpty, reason: '$up');
        expect(focusedSpot(), startsWith('Server 41'));
        expectFocusInView(tester);
      });
    });
  }
}
