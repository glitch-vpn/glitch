// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/features/home/presentation/pool_pane_head.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// K32: one focus, never lost. What the focus stood on going away leaves it on
// a live element of the same place, and a cold start draws no tile as open
// before the choice in force is known.

const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;

final _labels = AppLocale.en.translations;

List<ProviderWithServers> _withFavourites(Set<int> ids) => [
  ProviderWithServers(
    provider: homeGroups().first.provider,
    servers: [
      for (final server in glitchServers())
        server.copyWith(favourite: ids.contains(server.id)),
    ],
  ),
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the last favourite unmarked leaves the focus on Favourites', (
    tester,
  ) async {
    final groups =
        StreamController<List<ProviderWithServers>>()
          ..add(_withFavourites({12}));
    addTearDown(groups.close);
    await pumpHomeOver(
      tester,
      subscriptions: const {},
      groupsStream: groups.stream,
    );
    await pressKeys(tester, [_right, _left]);
    await settleTv(tester);
    await pressKeys(tester, [_down, _right]);
    expect(
      focusedSpot(),
      const TvSpot(TvZone.favourite, 12).toString(),
      reason: 'the D-pad stands on the star of the one favourite',
    );

    groups.add(_withFavourites({}));
    await settleTv(tester);

    expect(
      focusedSpot(),
      const TvSpot(TvZone.tile, GroupKey.favourites).toString(),
    );
    expect(find.text(_labels.serverSelection.noFavourites), findsNWidgets(2));
  });

  testWidgets('a cold start draws no open tile before the groups arrive', (
    tester,
  ) async {
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    await pumpHomeOver(tester, selection: null, groupsStream: groups.stream);

    expect(find.byType(PoolPaneHead), findsNothing);
    expect(find.text(_labels.serverSelection.noFavourites), findsNothing);

    groups.add(homeGroups());
    await settleTv(tester);

    expect(find.byType(PoolPaneHead), findsOneWidget);
  });

  testWidgets(
    'a cold start whose groups fail draws the failure and holds focus',
    (tester) async {
      final groups = StreamController<List<ProviderWithServers>>();
      addTearDown(groups.close);
      await pumpHomeOver(tester, groupsStream: groups.stream);

      groups.addError(StateError('the store did not open'));
      await settleTv(tester);

      expect(find.text(_labels.storeFailure.title), findsOneWidget);
      expect(focusedSpot(), isNotNull);
    },
  );

  testWidgets(
    'a cold start with no choice yet opens Auto, never the first provider',
    (tester) async {
      await pumpHomeOver(tester, selection: null);

      // The default settles on Auto across every provider; the first provider's
      // tile is never drawn as open meanwhile.
      final heads = <String>{};
      for (var frame = 0; frame < 20; frame++) {
        for (final head in tester.widgetList<PoolPaneHead>(
          find.byType(PoolPaneHead),
        )) {
          heads.add(head.name);
        }
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(heads.difference({_labels.serverSelection.auto.title}), isEmpty);
    },
  );
}
