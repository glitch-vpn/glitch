// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/features/home/presentation/home_hero.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_server_list.dart';

import 'package:glitch_vpn/features/home/presentation/tv/tv_shelf.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import 'package:glitch_vpn/features/home/presentation/country_server_list.dart';

// K33 and TV14: Favourites is a group like a provider. Its Auto is pinned under
// its head and chosen with OK, and a server chosen from its list leaves the
// Favourites tile checked, not the provider's. A golden shows the check, not
// which choice a key makes.

const _right = LogicalKeyboardKey.arrowRight;
const _left = LogicalKeyboardKey.arrowLeft;
const _down = LogicalKeyboardKey.arrowDown;
const _select = LogicalKeyboardKey.select;

final _labels = AppLocale.en.translations;

String _at(TvZone zone, [Object? key]) => TvSpot(zone, key).toString();

HomeState _home(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(CountryServerList)),
).read(homeControllerProvider);

Set<Object> _checkedTiles(WidgetTester tester) {
  final shelf = find.byType(TvShelf);
  final tiles =
      shelf.evaluate().isNotEmpty
          ? tester.widget<TvShelf>(shelf).tiles
          : tester.widget<TvShelfStrip>(find.byType(TvShelfStrip)).tiles;
  return {
    for (final tile in tiles)
      if (tile.chosen) tile.id,
  };
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('OK on the Auto pinned under Favourites chooses it', (
    tester,
  ) async {
    await pumpHomeOver(tester);
    await pressKeys(tester, [_right, _left]);
    await settleTv(tester);
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _at(TvZone.auto));
    expect(
      find.descendant(
        of: find.byType(TvAutoRow),
        matching: find.text(_labels.serverSelection.auto.title),
      ),
      findsOneWidget,
    );

    await pressKeys(tester, [_select]);
    await settleTv(tester);

    expect(_home(tester).selectedGroupAuto, GroupKey.favourites);
    expect(_checkedTiles(tester), {GroupKey.favourites});
  });

  testWidgets('a server picked from Favourites checks Favourites alone', (
    tester,
  ) async {
    await pumpHomeOver(tester);
    await pressKeys(tester, [_right, _left]);
    await settleTv(tester);
    await pressKeys(tester, [_down]);
    await settleTv(tester);
    await pressKeys(tester, [_down]);
    await settleTv(tester);
    expect(focusedSpot(), _at(TvZone.server, 12));

    await pressKeys(tester, [_select]);
    await settleTv(tester);

    final home = _home(tester);
    expect(home.choosesServerIn(GroupKey.favourites, 12), isTrue);
    expect(home.choosesServerIn(const ProviderGroupKey(2), 12), isFalse);
    expect(_checkedTiles(tester), {GroupKey.favourites});
    expect(
      tester
          .widgetList<TvServerRow>(find.byType(TvServerRow))
          .where((row) => row.selected)
          .map((row) => row.server.id),
      [12],
    );
  });

  testWidgets(
    'the same server picked under its provider checks that provider',
    (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right]);
      await settleTv(tester);
      await pressKeys(tester, [_down]);
      await settleTv(tester);
      await pressKeys(tester, [_down]);
      await settleTv(tester);

      await pressKeys(tester, [_select]);
      await settleTv(tester);

      final home = _home(tester);
      final picked = home.selectedServerId!;
      expect(home.choosesServerIn(const ProviderGroupKey(2), picked), isTrue);
      expect(home.choosesServerIn(GroupKey.favourites, picked), isFalse);
      expect(_checkedTiles(tester), {const ProviderGroupKey(2)});
    },
  );

  testWidgets('the hero names Favourites under its Auto, as SM19 does', (
    tester,
  ) async {
    await pumpHomeOver(
      tester,
      selection: const SelectedBalancer(GroupKey.favourites),
      connected: true,
      liveServerId: 12,
    );

    final hero = find.byType(HomeHero);
    expect(
      find.descendant(
        of: hero,
        matching: find.text(_labels.serverSelection.favourites),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: hero,
        matching: find.text(_labels.serverSelection.auto.allProviders),
      ),
      findsNothing,
    );
  });
}
