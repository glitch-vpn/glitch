// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/tv_layout.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_held_arrow.dart';

// A held arrow on Home's server list (TV8-TV17, K33) walks the rows with
// Android's key repeats arriving faster than frames, and ends on a row in view.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _right = LogicalKeyboardKey.arrowRight;

const _servers = 300;

String _row(int id) => TvSpot(TvZone.server, id).toString();

bool _onRow(String? spot) =>
    spot != null && spot.startsWith('TvSpot(TvZone.server');

/// Opens Home over [_servers] servers of [countries] and puts the D-pad on the
/// first server.
Future<void> _open(WidgetTester tester, List<String> countries) async {
  await pumpHomeOver(
    tester,
    groups: glitchWithServers(
      _servers,
      perCountry: (_servers / countries.length).ceil(),
      countries: countries,
    ),
    subscriptions: const {},
  );
  await pressKeys(tester, [_right, _down, _down]);
  await settleTv(tester);
}

void main() {
  setUpAll(loadAppFonts);

  final lists = <String, List<String>>{
    'with countries': const ['nl', 'de', 'fi', 'gb', 'fr', 'se', 'no', 'dk'],
    'one country': const ['nl'],
  };

  for (final list in lists.entries) {
    for (final perFrame in <int?>[null, 1, 3, 10, 40]) {
      testWidgets('held ↓ then ↑ never leaves the servers and ends in view '
          '(${list.key}, ${perFrame ?? 'no'} repeats per frame)', (
        tester,
      ) async {
        await _open(tester, list.value);
        expect(focusedSpot(), _row(1));

        final down = await holdArrow(
          tester,
          _down,
          100,
          spot: focusedSpot,
          perFrame: perFrame,
        );
        expect(down.where((spot) => !_onRow(spot)), isEmpty, reason: '$down');
        expect(_onRow(focusedSpot()), isTrue);
        expectFocusOnScreen(topInset: TvLayout.countryHead * 1.25);

        final up = await holdArrow(
          tester,
          _up,
          70,
          spot: focusedSpot,
          perFrame: perFrame,
        );
        expect(up.where((spot) => !_onRow(spot)), isEmpty, reason: '$up');
        expect(_onRow(focusedSpot()), isTrue);
        expectFocusOnScreen(topInset: TvLayout.countryHead * 1.25);
      });
    }

    testWidgets('held ↓ to the last row and held ↑ back to the first stay on '
        'the servers (${list.key})', (tester) async {
      await _open(tester, list.value);

      final down = await holdArrow(
        tester,
        _down,
        _servers + 20,
        spot: focusedSpot,
        perFrame: 1,
      );
      expect(down.where((spot) => !_onRow(spot)), isEmpty, reason: '$down');
      expect(focusedSpot(), _row(_servers));
      expectFocusOnScreen(topInset: TvLayout.countryHead * 1.25);

      final up = await holdArrow(
        tester,
        _up,
        _servers - 2,
        spot: focusedSpot,
        perFrame: 1,
      );
      expect(up.where((spot) => !_onRow(spot)), isEmpty, reason: '$up');
      expect(focusedSpot(), _row(1));
      expectFocusOnScreen(topInset: TvLayout.countryHead * 1.25);
    });
  }
}
