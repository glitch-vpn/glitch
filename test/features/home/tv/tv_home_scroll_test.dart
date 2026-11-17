// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/tv_layout.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// K32: one focus, always visible, never lost. A list that scrolls keeps the
// focused row on screen, and every row can be reached by the D-pad alone.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;

String _at(TvZone zone, [Object? key]) => TvSpot(zone, key).toString();

void main() {
  setUpAll(loadAppFonts);

  final headInset = TvLayout.countryHead * 1.25;

  testWidgets('20 rows are all reached, and none leaves the screen', (
    tester,
  ) async {
    await pumpTvHome(
      tester,
      groups: glitchWithServers(
        20,
        perCountry: 5,
        countries: const ['nl', 'de', 'fi', 'gb'],
      ),
      subscriptions: const {},
    );
    await pressKeys(tester, [_right, _down, _down]);
    await settleTv(tester);

    final visited = <String?>{};
    for (var step = 0; step < 19; step++) {
      visited.add(focusedSpot());
      expectFocusOnScreen(topInset: headInset);
      await pressKeys(tester, [_down]);
      await settleTv(tester);
    }
    visited.add(focusedSpot());
    expectFocusOnScreen(topInset: headInset);

    expect(visited, hasLength(20));
    expect(focusedSpot(), _at(TvZone.server, 20));

    for (var step = 0; step < 19; step++) {
      await pressKeys(tester, [_up]);
      await settleTv(tester);
      expectFocusOnScreen(topInset: headInset);
    }
    expect(focusedSpot(), _at(TvZone.server, 1));
  });

  testWidgets('11 favourites are all reached, and none leaves the screen', (
    tester,
  ) async {
    final everyServerFavourite = [
      for (final group in tvGroups())
        ProviderWithServers(
          provider: group.provider,
          servers: [
            for (final server in group.servers)
              server.copyWith(favourite: true),
          ],
        ),
    ];
    await pumpTvHome(tester, groups: everyServerFavourite);
    await pressKeys(tester, [_right, _left]);
    await settleTv(tester);
    // Down enters Favourites on its Auto, then the first favourite.
    await pressKeys(tester, [_down, _down]);

    final visited = <String?>{};
    for (var step = 0; step < 10; step++) {
      visited.add(focusedSpot());
      expectFocusOnScreen();
      await pressKeys(tester, [_down]);
      await settleTv(tester);
    }
    visited.add(focusedSpot());
    expectFocusOnScreen();

    expect(visited, hasLength(11));
  });

  testWidgets('12 countries are all reached, and none leaves the screen', (
    tester,
  ) async {
    await pumpTvHome(
      tester,
      groups: glitchWithServers(
        24,
        perCountry: 2,
        countries: const [
          'nl', 'de', 'fi', 'gb', 'fr', 'se', //
          'no', 'dk', 'pl', 'it', 'es', 'pt',
        ],
      ),
      subscriptions: const {},
    );
    await pressKeys(tester, [_right, _down, _down, _left]);
    await settleTv(tester);
    expect(focusedSpot(), _at(TvZone.country, 'nl'));

    for (var step = 0; step < 11; step++) {
      expectFocusOnScreen();
      await pressKeys(tester, [_down]);
      await settleTv(tester);
    }

    expect(focusedSpot(), _at(TvZone.country, 'pt'));
    expectFocusOnScreen();
  });
}
