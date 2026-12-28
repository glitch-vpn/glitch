// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/layout/tablet_layout.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_home.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_country_column.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_shelf.dart';
import 'package:glitch/features/home/presentation/pool_pane_head.dart';

import 'package:glitch/i18n/translations.g.dart';

import '../../../support/home_harness.dart';
import '../../../support/pump_screen.dart';
import '../../../support/seed_servers.dart';
import '../../../support/tablet_harness.dart';
import '../../../support/tv_harness.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';

// K36: what a finger does on the tablet's Home, where the television has a
// focus. A golden shows none of it.

final _labels = AppLocale.en.translations;

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(TabletHome)));

HomeState _home(WidgetTester tester) =>
    _container(tester).read(homeControllerProvider);

Finder _row(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(ServerChoiceRow));

Finder _toggle(String name, String label) =>
    find.descendant(of: _row(name), matching: find.bySemanticsLabel(label));

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  // TB1: the row bleeds to the screen's edge, and the thumb under it floats, so
  // the head stands one page gap under the tiles whether or not it shows.
  testWidgets('the shelf runs to the screen edge and the head stands one '
      'gap under the tiles', (tester) async {
    await pumpTabletHome(tester);

    final row = tester.getRect(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.byType(ListView),
      ),
    );
    expect(row.right, ShellMode.tablet.frame.width);
    expect(
      tester.getTopLeft(find.byType(PoolPaneHead)).dy,
      row.bottom +
          TabletLayout.of(tester.element(find.byType(TabletHome))).edge,
    );
  });

  testWidgets('a first own server and first star respect the open tile', (
    tester,
  ) async {
    final stream = StreamController<List<ProviderWithServers>>();
    addTearDown(stream.close);
    final own = homeGroups().last;
    final remote = homeGroups().first;
    final plain = ProviderWithServers(
      provider: remote.provider,
      servers: [
        for (final server in remote.servers) server.copyWith(favourite: false),
      ],
    );
    stream.add([
      plain,
      ProviderWithServers(provider: own.provider, servers: const []),
    ]);
    await pumpHomeOver(
      tester,
      groupsStream: stream.stream,
      root: betweenTabletBars(tabletShell()),
      mode: ShellMode.tablet,
    );
    expect(find.text(_labels.serverSelection.myOwnServers), findsNothing);
    expect(find.text(_labels.serverSelection.favourites), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text('Example VPN'),
      ),
    );
    await pumpFrames(tester);
    stream.add([plain, own]);
    await pumpFrames(tester);
    expect(find.text('Amsterdam 1'), findsOneWidget);
    expect(find.text('Home router'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text(_labels.serverSelection.myOwnServers),
      ),
    );
    await pumpFrames(tester);
    expect(find.text('Home router'), findsOneWidget);
    final before = tester.getTopLeft(find.text('Home router'));
    stream.add([remote, own]);
    await pumpFrames(tester);
    expect(find.text(_labels.serverSelection.favourites), findsOneWidget);
    expect(tester.getTopLeft(find.text('Home router')), before);
    stream.add([remote]);
    await pumpFrames(tester);
    expect(_container(tester).read(openProviderTileProvider), 'auto');
    expect(find.text('Home router'), findsNothing);
  });

  testWidgets(
    'the last star stays in reach when Favourites opened from the choice',
    (tester) async {
      final remote = homeGroups().first;
      final stream =
          StreamController<List<ProviderWithServers>>()..add([remote]);
      addTearDown(stream.close);
      await pumpHomeOver(
        tester,
        groupsStream: stream.stream,
        root: betweenTabletBars(tabletShell()),
        mode: ShellMode.tablet,
        selection: const SelectedBalancer(GroupKey.favourites),
      );
      expect(find.text('Amsterdam 2'), findsOneWidget);
      expect(find.byType(ProviderAutoRow), findsOneWidget);
      final ping = find.text(_labels.serverSelection.pingAll);
      expect(ping, findsOneWidget);
      stream.add([
        ProviderWithServers(
          provider: remote.provider,
          servers: [
            for (final server in remote.servers)
              server.copyWith(favourite: false),
          ],
        ),
      ]);
      await pumpFrames(tester);
      expect(
        _container(tester).read(openProviderTileProvider),
        GroupKey.favourites,
      );
      expect(find.byType(ProviderAutoRow), findsNothing);
      expect(ping, findsNothing);
      expect(
        _toggle('Amsterdam 2', _labels.accessibility.addFavourite),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(TabletShelf),
          matching: find.text('Auto'),
        ),
      );
      await pumpFrames(tester);
      expect(find.text(_labels.serverSelection.favourites), findsNothing);
    },
  );

  testWidgets('unmarking the last favourites preserves the filtered list', (
    tester,
  ) async {
    final remote = homeGroups().first;
    final stream = StreamController<List<ProviderWithServers>>()..add([remote]);
    addTearDown(stream.close);
    await pumpHomeOver(
      tester,
      groupsStream: stream.stream,
      root: betweenTabletBars(tabletShell()),
      mode: ShellMode.tablet,
      selection: const SelectedBalancer(GroupKey.favourites),
    );
    await tester.tap(find.byType(EditableText));
    await pumpFrames(tester);
    await typeOnKeyboard(tester, 'amsterdam');
    expect(find.text('Frankfurt 1'), findsNothing);
    stream.add([
      ProviderWithServers(
        provider: remote.provider,
        servers: [
          for (final server in remote.servers)
            server.copyWith(favourite: false),
        ],
      ),
    ]);
    await pumpFrames(tester);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'amsterdam',
    );
    expect(find.text('Amsterdam 2'), findsOneWidget);
    expect(find.text('Frankfurt 1'), findsNothing);
  });

  testWidgets('a tap on a tile opens its servers below the shelf', (
    tester,
  ) async {
    await pumpTabletHome(tester);
    expect(find.text('Amsterdam 1'), findsOneWidget);
    expect(find.text('Home router'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text(_labels.serverSelection.myOwnServers),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('Home router'), findsOneWidget);
    expect(find.text('Amsterdam 1'), findsNothing);
    expect(
      _container(tester).read(openProviderTileProvider),
      isA<GroupKey>().having((key) => key.isBuiltIn, 'built in', isFalse),
    );
  });

  testWidgets('a tap on a row chooses its server', (tester) async {
    await pumpTabletHome(tester);

    await tester.tap(find.text('Amsterdam 2'));
    await pumpFrames(tester);

    expect(_home(tester).choosesServerIn(const ProviderGroupKey(2), 12), true);
  });

  testWidgets('the star and the ping button act on the row, and choose '
      'nothing', (tester) async {
    final store = inMemoryStore();
    final cabin = (await seedServers(store, 1, [('Cabin', null)])).single;
    await pumpTabletHome(
      tester,
      groups: await ownServerGroups(store, withGlitch: false),
      db: store,
      selection: null,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text(_labels.serverSelection.myOwnServers),
      ),
    );
    await pumpFrames(tester);
    final before = _home(tester).selection;

    await tester.tap(_toggle('Cabin', _labels.accessibility.addFavourite));
    await pumpFrames(tester);
    expect(
      (await store.select(store.servers).getSingle()).favourite,
      isTrue,
      reason: 'the star put the server among the favourites',
    );

    await tester.tap(
      _toggle('Cabin', _labels.serverSelection.serverMenu.checkPing),
    );
    expect(
      _home(tester).pingingServers,
      contains(cabin.id),
      reason: 'the pulse started this server\'s ping',
    );
    await pumpFrames(tester);

    expect(_home(tester).selection, before);
  });

  testWidgets('every row carries both buttons', (tester) async {
    await pumpTabletHome(tester);
    final metrics = tester.element(find.byType(TabletHome)).tokens.metrics;

    for (final label in [
      _labels.accessibility.addFavourite,
      _labels.serverSelection.serverMenu.checkPing,
    ]) {
      final button = tester.getSize(
        find
            .descendant(
              of: _row('Amsterdam 1'),
              matching: find.bySemanticsLabel(label),
            )
            .first,
      );
      expect(button.shortestSide, greaterThanOrEqualTo(metrics.iconButton));
    }
    expect(
      tester.getSize(_row('Amsterdam 1')).height,
      metrics.listRowTall,
      reason: 'the row is K11\'s two-line row',
    );
  });

  testWidgets('a long press on a row opens its options', (tester) async {
    await pumpTabletHome(tester);

    await longPress(tester, find.text('Amsterdam 2'));

    expect(
      find.text(_labels.serverSelection.serverMenu.removeFavourite),
      findsOneWidget,
    );
    expect(
      find.text(_labels.serverSelection.serverMenu.checkPing),
      findsOneWidget,
    );
    expect(find.text(_labels.deviceLink.sendToTv), findsNothing);
  });

  testWidgets('an own server offers Send to TV among its options', (
    tester,
  ) async {
    await pumpTabletHome(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text(_labels.serverSelection.myOwnServers),
      ),
    );
    await pumpFrames(tester);

    await longPress(tester, find.text('Home router'));

    for (final item in [
      _labels.home.rename,
      _labels.serverSelection.share,
      _labels.deviceLink.sendToTv,
      _labels.home.delete,
    ]) {
      expect(find.text(item), findsOneWidget, reason: item);
    }
  });

  testWidgets('a tap on a country scrolls the list to it', (tester) async {
    await pumpTabletHome(tester);
    final list = find.descendant(
      of: find.byType(CountryServerList),
      matching: find.byType(Scrollable),
    );
    expect(tester.state<ScrollableState>(list).position.pixels, 0);

    await tester.tap(find.text('Finland'));
    await pumpFrames(tester, frames: 12);

    expect(tester.state<ScrollableState>(list).position.pixels, greaterThan(0));
  });

  // TB3: a country that the list cannot bring to its top is still the one
  // marked, which a list that follows its own offset would hand to the one
  // before it.
  testWidgets('a tap on the last country marks it, not the one before', (
    tester,
  ) async {
    await pumpTabletHome(tester);
    Color? tone(String name) =>
        tester
            .widget<Text>(
              find.descendant(
                of: find.byType(TabletCountryColumn),
                matching: find.text(name),
              ),
            )
            .style
            ?.color;

    await tester.tap(find.text('Finland'));
    await pumpFrames(tester, frames: 30);

    expect(tone('Netherlands'), tone('Germany'));
    expect(tone('Finland'), isNot(tone('Germany')));
  });

  group('a pull down follows the open tile', () {
    setUp(CountingRefresh.reset);
    Future<void> pumpList(WidgetTester tester) => pumpTabletHome(
      tester,
      selection: null,
      extraOverrides: [
        homeControllerProvider.overrideWith(CountingRefresh.new),
      ],
    );

    Future<void> expectPullRefreshes(WidgetTester tester) async {
      final area = tester.getTopLeft(find.byType(RefreshIndicator));
      final gesture = await tester.startGesture(area + const Offset(200, 40));
      for (var step = 0; step < 20; step++) {
        await gesture.moveBy(const Offset(0, 20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    }

    Future<void> openTile(WidgetTester tester, String name) async {
      await tester.tap(
        find.descendant(
          of: find.byType(TabletShelf),
          matching: find.text(name),
        ),
      );
      await pumpFrames(tester);
    }

    for (final name in [
      _labels.serverSelection.myOwnServers,
      _labels.serverSelection.favourites,
    ]) {
      testWidgets('no subscription to pull in $name', (tester) async {
        await pumpList(tester);
        await openTile(tester, name);
        expect(find.byType(RefreshIndicator), findsNothing);
      });
    }

    testWidgets('on Auto', (tester) async {
      await pumpList(tester);
      await openTile(tester, _labels.serverSelection.auto.title);

      await expectPullRefreshes(tester);
      expect(CountingRefresh.refreshedEvery, 1);
      expect(CountingRefresh.refreshed, isEmpty);
    });

    for (final (id, name) in [(2, 'Example VPN'), (3, 'SecureNet VPN')]) {
      testWidgets('on $name', (tester) async {
        await pumpList(tester);
        await openTile(tester, name);

        await expectPullRefreshes(tester);
        expect(CountingRefresh.refreshedEvery, 0);
        expect(CountingRefresh.refreshed, [id]);
      });
    }
  });

  testWidgets('with no server the mascot rests and Add configuration stands '
      'in the main column', (tester) async {
    await pumpTabletHome(tester, groups: const []);

    expect(find.text(_labels.home.empty.action), findsOneWidget);
    expect(find.byType(TabletShelf), findsNothing);
  });
}
