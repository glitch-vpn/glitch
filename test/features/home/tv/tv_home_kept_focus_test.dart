// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/tv_shell.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/tv/tv_server_list.dart';
import 'package:glitch/features/home/presentation/pool_pane_head.dart';
import 'package:glitch/i18n/translations.g.dart';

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
      for (final server in exampleServers())
        server.copyWith(favourite: ids.contains(server.id)),
    ],
  ),
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'the last star stays in reach until the remote leaves Favourites',
    (tester) async {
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
      final ping = find.byTooltip(_labels.serverSelection.pingAll);
      expect(ping, findsOneWidget);
      expect(
        focusedSpot(),
        const TvSpot(TvZone.favourite, 12).toString(),
        reason: 'the D-pad stands on the star of the one favourite',
      );

      final before = tester.getCenter(find.byType(TvServerRow));
      groups.add(_withFavourites({}));
      await settleTv(tester);

      expect(tester.getCenter(find.byType(TvServerRow)), before);
      expect(focusedSpot(), const TvSpot(TvZone.favourite, 12).toString());
      expect(ping, findsNothing);
      await pressBack(tester);
      await pressKeys(tester, [_left]);
      await settleTv(tester);
      expect(find.text(_labels.serverSelection.favourites), findsNothing);
      expect(focusedSpot(), const TvSpot(TvZone.tile, 'auto').toString());
    },
  );

  testWidgets('outlined rows cannot offer a Favourites balancer on TV', (
    tester,
  ) async {
    final groups =
        StreamController<List<ProviderWithServers>>()
          ..add(_withFavourites({12, 15}));
    addTearDown(groups.close);
    await pumpHomeOver(
      tester,
      subscriptions: const {},
      groupsStream: groups.stream,
    );
    await pressKeys(tester, [_right, _left]);
    await settleTv(tester);
    expect(find.byType(TvAutoRow), findsOneWidget);
    groups.add(_withFavourites({12}));
    await settleTv(tester);
    expect(find.text('Frankfurt 1'), findsOneWidget);
    expect(find.byType(TvAutoRow), findsNothing);
    groups.add(_withFavourites({}));
    await settleTv(tester);
    expect(find.byType(TvAutoRow), findsNothing);
  });

  testWidgets('a cold start draws no open tile before the groups arrive', (
    tester,
  ) async {
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    await pumpHomeOver(tester, selection: null, groupsStream: groups.stream);

    expect(find.byType(PoolPaneHead), findsNothing);
    expect(find.text(_labels.serverSelection.favourites), findsNothing);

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
    'a toast with an action keeps the focus over Home, and Back gives '
    'it back',
    (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right]);
      final before = focusedSpot();

      GlitchToastMessenger.maybeOf(tester.element(find.byType(TvShell)))!.show(
        type: GlitchToastType.success,
        message: _labels.settings.routing.removed(n: 1),
        actionLabel: _labels.common.undo,
        onAction: () {},
      );
      await settleTv(tester);
      expect(focusedSpot(), 'toast action');

      await pressBack(tester);
      await settleTv(tester);
      expect(focusedSpot(), before);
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
