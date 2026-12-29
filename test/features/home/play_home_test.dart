// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/app/shell/bottom_bar.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/play_bar.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/layout/tablet_layout.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/badges/ping_badge.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_content_warning.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glyph_slot.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/core/ui/notice_text.dart';
import 'package:glitch/core/ui/play_button.dart';
import 'package:glitch/core/ui/selectable_button_semantics.dart';
import 'package:glitch/core/ui/server_row_actions.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart'
    show HomeStyle, NoticeKind, SubscriptionState;
import 'package:glitch/data/net/device_network.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/home/presentation/ping_all_button.dart';
import 'package:glitch/features/home/presentation/play_home_desktop.dart';
import 'package:glitch/features/home/presentation/play_status_head.dart';
import 'package:glitch/features/home/presentation/pool_pane_head.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/features/home/presentation/provider_words_card.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_country_column.dart';
import 'package:glitch/features/notifications/application/notices.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_device_network.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart' show CountingRefresh, inMemoryStore;
import '../../support/no_servers_store.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/seed_servers.dart';
import '../../support/tv_harness.dart' show homeGroups, pumpHomeOver;

// K42's Home: what Play does, what the page lists and how it
// answers a tap. The goldens hold how it looks.
Future<void> pressCtrlF(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
    await preloadFlags(const ['nl', 'de', 'fi']);
  });

  final labels = AppLocale.en.translations;

  Finder inHead(String text) => find.descendant(
    of: find.byType(ProviderPaneHead),
    matching: find.textContaining(text),
  );

  testWidgets('Play with nothing chosen connects Auto across every provider', (
    tester,
  ) async {
    final store = inMemoryStore();
    await seedServers(store, 1, [('Amsterdam', 'nl')]);
    final vpn = await pumpPlayHome(tester, selection: null, db: store);

    await tester.tap(find.byType(PlayButton));
    await pumpFrames(tester);

    final home = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(homeControllerProvider);
    expect(home.selectedAllProviders, isTrue);
    expect(vpn.connected, isNotEmpty);
  });

  testWidgets('Stop ends a connect that is still coming up', (tester) async {
    final vpn = await pumpPlayHome(tester);
    vpn.emit(VpnStatus.connecting);
    await pumpFrames(tester);

    await tester.tap(find.byType(PlayButton));
    await pumpFrames(tester);

    expect(vpn.disconnects, 1);
  });

  for (final opened in [true, false]) {
    testWidgets('the page ${opened ? 'open on' : 'following a choice in'} the '
        'younger of two copies turns to the one that stays', (tester) async {
      final db = inMemoryStore();
      for (final id in [2, 3]) {
        await seedSubscription(
          db,
          id: id,
          name: 'Example VPN',
          url: 'https://panel.example.com/sub',
        );
      }
      final [older, younger, own] = homeGroups();
      final groups = StreamController<List<ProviderWithServers>>();
      addTearDown(groups.close);
      groups.add([
        older,
        ProviderWithServers(
          provider: younger.provider,
          servers: [savedServer(21, 'Oslo 1', providerId: 3)],
        ),
        own,
      ]);
      await pumpPlayHome(
        tester,
        db: db,
        groupsStream: groups.stream,
        selection: SelectedServer(opened ? 11 : 21),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      );
      if (opened) {
        container
            .read(openProviderTileProvider.notifier)
            .open(const ProviderGroupKey(3));
        await pumpFrames(tester);
      }
      expect(find.text('Oslo 1'), findsWidgets);

      await container.read(configRepositoryProvider).joinSameAddress();
      groups.add([older, own]);
      await pumpFrames(tester);

      expect(
        container.read(openProviderTileProvider),
        const ProviderGroupKey(2),
      );
      expect(inHead(older.provider.name), findsOneWidget);
    });
  }

  testWidgets('Stop ends a connected session', (tester) async {
    final vpn = await pumpPlayHome(tester, connected: true);

    await tester.tap(find.byType(PlayButton));
    await pumpFrames(tester);

    expect(vpn.disconnects, 1);
  });

  testWidgets('a connected session reads Connected', (tester) async {
    await pumpPlayHome(tester, connected: true);

    expect(
      find.descendant(
        of: find.byType(PlayStatusHead),
        matching: find.text(labels.connectionInfo.state.connected),
      ),
      findsOne,
    );
  });

  testWidgets('a connected session whose link dropped reads Reconnecting', (
    tester,
  ) async {
    await pumpPlayHome(tester, connected: true, linkLost: true);

    final status = find.byType(PlayStatusHead);
    expect(
      find.descendant(
        of: status,
        matching: find.text(labels.connectionInfo.state.reconnecting),
      ),
      findsOne,
    );
    expect(
      find.descendant(
        of: status,
        matching: find.text(labels.connectionInfo.state.connected),
      ),
      findsNothing,
    );
  });

  testWidgets('the status is a band on a ground of its own', (tester) async {
    await pumpPlayHome(tester, size: playPhone360);
    final head = find.byType(PlayStatusHead);
    final colors = tester.element(head).tokens.colors;
    final ground = tester.widget<Material>(
      find.descendant(of: head, matching: find.byType(Material)).first,
    );

    expect(ground.color, colors.surface);
    expect(ground.color, isNot(colors.bg));
    final line = tester.widget<DecoratedBox>(
      find.descendant(of: head, matching: find.byType(DecoratedBox)).first,
    );
    expect(
      (line.decoration as BoxDecoration).border,
      Border(bottom: BorderSide(color: colors.border)),
    );
    expect(tester.getSize(head), const Size(360, 72));
  });

  testWidgets('the status names the choice in every state', (tester) async {
    await pumpPlayHome(tester);
    expect(find.text(labels.home.status.notConnected), findsOne);
    expect(
      find.descendant(
        of: find.byType(Scaffold),
        matching: find.text('Amsterdam 1'),
      ),
      findsWidgets,
    );
  });

  testWidgets('the traffic stands in the status line from 340', (tester) async {
    await pumpPlayHome(tester, connected: true);

    expect(find.text('4.2 MB'), findsOne);
  });

  testWidgets('the traffic leaves the status line under 340', (tester) async {
    await pumpPlayHome(tester, connected: true, size: playPhoneNarrow);

    expect(find.text('4.2 MB'), findsNothing);
  });

  testWidgets('a server row shows its ping and its star, with no ping button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpPlayHome(tester);

    expect(find.textContaining('94'), findsOne);
    expect(find.textContaining('112'), findsWidgets);
    expect(
      find.bySemanticsLabel(labels.serverSelection.serverMenu.checkPing),
      findsNothing,
    );
    semantics.dispose();
  });

  testWidgets('no row reads Connected while the link is down', (tester) async {
    await pumpPlayHome(tester, connected: true);
    expect(find.text(labels.connectionInfo.state.connected), findsNWidgets(2));

    await pumpPlayHome(tester, connected: true, linkLost: true);

    expect(find.text(labels.connectionInfo.state.connected), findsNothing);
  });

  testWidgets('a screen reader hears the status word and not the figures', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpPlayHome(tester, connected: true);

    final status = find.descendant(
      of: find.byType(PlayStatusHead),
      matching: find.bySemanticsLabel(labels.connectionInfo.state.connected),
    );
    expect(
      tester.getSemantics(status).flagsCollection.isLiveRegion,
      isTrue,
      reason: 'the word is a live region',
    );
    expect(
      tester
          .getSemantics(find.byType(PlayStatusHead))
          .flagsCollection
          .isLiveRegion,
      isFalse,
      reason: 'the head, whose time and traffic change every second, is not',
    );
    semantics.dispose();
  });

  testWidgets('a country tab takes a tap from a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPlayHome(tester);

    final tab = tester.getSemantics(find.bySemanticsLabel('Germany'));
    expect(tab.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  testWidgets(
    'the head keeps the traffic over the expiry where both do not fit',
    (tester) async {
      Finder inHeadText(String text) => find.descendant(
        of: find.byType(ProviderPaneHead),
        matching: find.textContaining(text),
      );
      // A fact that does not fit wraps to a line the head clips.
      bool shown(String text) =>
          inHeadText(text).evaluate().isNotEmpty &&
          tester.getRect(inHeadText(text)).top ==
              tester.getRect(find.byType(PoolPaneHead)).bottom -
                  tester.getSize(inHeadText(text)).height;

      await pumpPlayHome(tester);
      expect(shown(' / '), isTrue);
      expect(shown('Expires'), isTrue);

      await pumpPlayHome(tester, size: playPhoneNarrow);
      expect(shown(' / '), isTrue);
      expect(shown('Expires'), isFalse);
    },
  );

  testWidgets(
    'the head puts the name, its arrow and the buttons on one centre',
    (tester) async {
      await pumpPlayHome(tester);

      final centres = [
        for (final slot
            in find
                .descendant(
                  of: find.byType(ProviderPaneHead),
                  matching: find.byType(GlyphSlot),
                )
                .evaluate())
          tester.getCenter(find.byWidget(slot.widget)).dy,
      ];
      // The arrow after the name, then Update, Ping all and Options.
      expect(centres, hasLength(4));
      for (final centre in centres) {
        expect(centre, closeTo(centres.first, 0.5));
      }
    },
  );

  for (final (mode, size) in [
    (ShellMode.mobile, playPhone360),
    (ShellMode.mobile, playTabletPortrait),
    (ShellMode.desktopSimple, ShellMode.desktopSimple.frame),
  ]) {
    testWidgets('pulling a provider list updates only that provider at $size', (
      tester,
    ) async {
      CountingRefresh.reset();
      await pumpPlayHome(
        tester,
        mode: mode,
        size: size,
        selection: null,
        extraOverrides: [
          homeControllerProvider.overrideWith(CountingRefresh.new),
        ],
      );
      ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      ).read(openProviderTileProvider.notifier).open(const ProviderGroupKey(2));
      await pumpFrames(tester);
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await pumpFrames(tester);
      expect(CountingRefresh.refreshedEvery, 0);
      expect(CountingRefresh.refreshed, [2]);
    });
  }

  testWidgets('a tap on a country scrolls the list to it', (tester) async {
    await pumpPlayHome(tester);
    final scroll = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(RefreshIndicator),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scroll.position.pixels, 0);

    await tester.tap(find.text('Germany'));
    await pumpFrames(tester, frames: 12);

    expect(scroll.position.pixels, greaterThan(0));
  });

  testWidgets('the search inside the provider lists its matches alone', (
    tester,
  ) async {
    await pumpPlayHome(tester);
    await tester.enterText(find.byType(EditableText), 'Amst');
    await pumpFrames(tester);

    expect(find.text('Amsterdam 1'), findsWidgets);
    expect(find.text('Amsterdam 3'), findsOne);
    expect(find.text('Frankfurt 1'), findsNothing);
    expect(find.text(labels.serverSelection.auto.title), findsNothing);
    expect(find.text('Germany'), findsNothing);
  });

  testWidgets('a search that matches nothing says so', (tester) async {
    await pumpPlayHome(tester);
    await tester.enterText(find.byType(EditableText), 'Tokyo');
    await pumpFrames(tester);

    expect(find.text(labels.serverSelection.noResults), findsOne);
  });

  testWidgets('another provider starts with no search', (tester) async {
    await pumpPlayHome(tester);
    await tester.enterText(find.byType(EditableText), 'Amst');
    await pumpFrames(tester);
    expect(find.text('Frankfurt 1'), findsNothing);

    await tester.tap(inHead('Example VPN'));
    await pumpFrames(tester, frames: 14);
    await tester.tap(find.text('My own servers'));
    await pumpFrames(tester, frames: 14);
    expect(find.text('Home router'), findsWidgets);
    expect(find.text('Office'), findsWidgets);

    await tester.tap(inHead('My own servers'));
    await pumpFrames(tester, frames: 14);
    await tester.tap(find.text('Example VPN').last);
    await pumpFrames(tester, frames: 14);

    expect(find.text('Frankfurt 1'), findsWidgets);
  });

  testWidgets('the head opens the providers and a pick shows that provider', (
    tester,
  ) async {
    await pumpPlayHome(tester);
    expect(inHead('Example VPN'), findsOne);

    await tester.tap(inHead('Example VPN'));
    await pumpFrames(tester, frames: 14);
    expect(find.text(labels.serverSelection.chooseProvider), findsOne);

    await tester.tap(find.text('My own servers'));
    await pumpFrames(tester, frames: 14);

    expect(find.text(labels.serverSelection.chooseProvider), findsNothing);
    expect(inHead('My own servers'), findsOne);
    expect(find.text('Home router'), findsWidgets);
  });

  testWidgets('a server found across every provider is picked and shown', (
    tester,
  ) async {
    await pumpPlayHome(tester);
    await tester.tap(inHead('Example VPN'));
    await pumpFrames(tester, frames: 14);
    await tester.enterText(find.byType(EditableText).last, 'Helsinki 2');
    await pumpFrames(tester);

    await tester.tap(find.text('Helsinki 2').last);
    await pumpFrames(tester, frames: 4);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    final picked = container.read(homeControllerProvider).selectedServerId;
    expect(picked, 19);
    await tester.tapAt(tester.getCenter(find.text('Amsterdam 2').last));
    await pumpFrames(tester, frames: 10);
    expect(container.read(homeControllerProvider).selectedServerId, picked);

    expect(find.text(labels.serverSelection.chooseProvider), findsNothing);
    expect(find.text('Helsinki 2'), findsWidgets);
  });

  testWidgets('narrow: Play floats over the bar at its right end', (
    tester,
  ) async {
    await pumpPlayHome(tester, size: playPhoneNarrow);

    final play = tester.getRect(find.byType(PlayButton));
    final bar = tester.getRect(find.byType(GlitchBottomBar));
    final metrics = tester.element(find.byType(PlayButton)).tokens.metrics;
    expect(play.right, playPhoneNarrow.width - metrics.spacingMd);
    expect(play.bottom, bar.top - metrics.spacingMd);
  });

  for (final (mode, size) in [
    (ShellMode.mobile, playPhone360),
    (ShellMode.mobile, playTabletPortrait),
    (ShellMode.desktopSimple, ShellMode.desktopSimple.frame),
  ]) {
    testWidgets('the last star leaves no Ping all in the list at $size', (
      tester,
    ) async {
      final remote = homeGroups().first;
      final stream =
          StreamController<List<ProviderWithServers>>()..add([remote]);
      addTearDown(stream.close);
      await pumpPlayHome(
        tester,
        mode: mode,
        size: size,
        groupsStream: stream.stream,
      );
      ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      ).read(openProviderTileProvider.notifier).open(GroupKey.favourites);
      await pumpFrames(tester);
      expect(find.byType(PingAllButton), findsOneWidget);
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
      expect(find.text('Amsterdam 2'), findsOneWidget);
      expect(find.byType(PingAllButton), findsNothing);
    });
  }

  group('a tablet held upright (LB1)', () {
    testWidgets('lists the servers across the width, Play centred in the bar', (
      tester,
    ) async {
      await pumpPlayHome(tester, size: playTabletPortrait);

      final metrics = tester.element(find.byType(PlayButton)).tokens.metrics;
      final head = tester.getRect(find.byType(ProviderPaneHead));
      expect(head.left, metrics.spacingLg);
      expect(head.right, playTabletPortrait.width - metrics.spacingLg);
      final bar = tester.widget<PlayBar>(find.byType(PlayBar));
      final widest = PlayBar.widestPill(
        tester.element(find.byType(PlayBar)),
        bar.destinations,
      );
      final play = tester.getRect(find.byType(PlayButton));
      final rowLeft = play.left - metrics.spacingSm - widest;
      expect(rowLeft, closeTo(playTabletPortrait.width - play.right, 1));
    });

    testWidgets('names Update and Ping all, and keeps the countries column', (
      tester,
    ) async {
      await pumpPlayHome(tester, size: playTabletPortrait);

      expect(find.text(labels.serverSelection.update), findsOne);
      expect(find.text(labels.serverSelection.pingAll), findsOne);
      final column = tester.getRect(find.byType(TabletCountryColumn));
      expect(column.width, TabletLayout.countriesRegular);
    });

    testWidgets('a row keeps its star and its ping button', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPlayHome(tester, size: playTabletPortrait);

      expect(
        find.bySemanticsLabel(labels.serverSelection.serverMenu.checkPing),
        findsWidgets,
      );
      expect(find.textContaining('94'), findsOne);
      semantics.dispose();
    });

    testWidgets('a country in the column brings its head to the top', (
      tester,
    ) async {
      await pumpPlayHome(
        tester,
        size: playTabletPortrait,
        groups: homeGroups(long: true),
      );

      await tester.tap(
        find.descendant(
          of: find.byType(TabletCountryColumn),
          matching: find.text('Germany'),
        ),
      );
      await pumpFrames(tester, frames: 12);

      final head = tester.getTopLeft(find.text('GERMANY').first);
      expect(head.dy, lessThan(playTabletPortrait.height / 2));
    });
  });

  group('the desktop Standard window (LS1)', () {
    Future<void> pumpDesktop(WidgetTester tester, {bool connected = false}) =>
        pumpPlayHome(
          tester,
          mode: ShellMode.desktopSimple,
          connected: connected,
          groups: homeGroups(many: true),
        );

    Finder searchField() => find.descendant(
      of: find.byType(PlayHomeDesktop),
      matching: find.byType(EditableText),
    );

    String searchText(WidgetTester tester) =>
        tester.widget<EditableText>(searchField()).controller.text;

    testWidgets('Play heads the page and the bar has none', (tester) async {
      await pumpDesktop(tester);

      expect(find.byType(PlayButton), findsOne);
      expect(find.byType(GlitchBottomBar), findsNothing);
      final play = tester.getRect(find.byType(PlayButton));
      final status = tester.getRect(find.byType(PlayStatusHead));
      expect(play.left, status.left);
    });

    testWidgets('the traffic and the time are left to the status bar', (
      tester,
    ) async {
      await pumpDesktop(tester, connected: true);

      expect(find.text('4.2 MB'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(PlayStatusHead),
          matching: find.text('23m 58s'),
        ),
        findsNothing,
      );
    });

    testWidgets('the search still shows what filters a replacement server', (
      tester,
    ) async {
      final own = homeGroups().last;
      final stream = StreamController<List<ProviderWithServers>>();
      addTearDown(stream.close);
      void showOnly(int index) => stream.add([
        ProviderWithServers(
          provider: own.provider,
          servers: [own.servers[index]],
        ),
      ]);
      showOnly(0);
      await pumpHomeOver(
        tester,
        mode: ShellMode.desktopSimple,
        groupsStream: stream.stream,
        root: const HomeShell(animate: false),
        extraOverrides: [homeStyleProvider.overrideWithValue(HomeStyle.list)],
      );
      await tester.enterText(searchField(), 'router');
      await pumpFrames(tester);
      expect(find.text('Home router'), findsOneWidget);
      stream.add([]);
      await pumpFrames(tester);
      expect(searchField(), findsNothing);
      showOnly(1);
      await pumpFrames(tester);
      expect(find.text('No servers found'), findsOneWidget);
      expect(searchText(tester), 'router');
      await tester.enterText(searchField(), '');
      await pumpFrames(tester);
      expect(find.text('No servers found'), findsNothing);
    });

    testWidgets('a removed provider gives Auto the keyboard and the list', (
      tester,
    ) async {
      final stream =
          StreamController<List<ProviderWithServers>>()..add(homeGroups());
      addTearDown(stream.close);
      await pumpHomeOver(
        tester,
        mode: ShellMode.desktopSimple,
        groupsStream: stream.stream,
        root: const HomeShell(animate: false),
        extraOverrides: [homeStyleProvider.overrideWithValue(HomeStyle.list)],
      );
      final row = find.text('SecureNet VPN');
      await tester.tap(row);
      await pumpFrames(tester);
      Focus.of(tester.element(row.first)).requestFocus();
      await tester.pump();
      expect(Focus.of(tester.element(row.first)).hasFocus, isTrue);
      stream.add([homeGroups().first, homeGroups().last]);
      await pumpFrames(tester);
      final auto = tester.element(
        find
            .descendant(
              of: find.byType(SelectableButtonSemantics),
              matching: find.text('Auto'),
            )
            .first,
      );
      expect(
        ProviderScope.containerOf(auto).read(openProviderTileProvider),
        'auto',
      );
      expect(Focus.of(auto).hasFocus, isTrue);
    });

    testWidgets('the open provider holds its countries in the tree', (
      tester,
    ) async {
      await pumpDesktop(tester);

      expect(find.byType(TabletCountryColumn), findsNothing);
      expect(
        find.descendant(
          of: find.byType(CountryColumnItem),
          matching: find.text('Germany'),
        ),
        findsOne,
      );
    });

    testWidgets('a second press folds the open provider, a third opens it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpDesktop(tester);
      final row = find.descendant(
        of: find.byType(SelectableButtonSemantics),
        matching: find.text('Example VPN'),
      );
      Finder countries() => find.byType(CountryColumnItem);
      SemanticsData spoken() =>
          tester.getSemantics(row.first).getSemanticsData();

      expect(countries(), findsWidgets);
      expect(spoken().flagsCollection.isExpanded, Tristate.isTrue);

      for (final press in [
        () => tester.tap(row.first),
        () async {
          Focus.of(tester.element(row.first)).requestFocus();
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        },
        () async {
          tester.semantics.tap(
            find.semantics.byPredicate(
              (node) =>
                  node.label == 'Example VPN' &&
                  node.flagsCollection.isExpanded != Tristate.none,
            ),
          );
        },
      ]) {
        await press();
        await pumpFrames(tester);
        expect(countries(), findsNothing);
        expect(spoken().flagsCollection.isExpanded, Tristate.isFalse);
        expect(spoken().flagsCollection.isSelected, Tristate.isTrue);
        expect(inHead('Example VPN'), findsOne);
        expect(find.text('Amsterdam 2'), findsOne);

        await press();
        await pumpFrames(tester);
        expect(countries(), findsWidgets);
        expect(spoken().flagsCollection.isExpanded, Tristate.isTrue);
      }
      semantics.dispose();
    });

    testWidgets('a folded provider shows its countries when opened again '
        'after another', (tester) async {
      await pumpDesktop(tester);
      Finder row(String name) =>
          find
              .descendant(
                of: find.byType(SelectableButtonSemantics),
                matching: find.text(name),
              )
              .first;

      Finder germany() => find.descendant(
        of: find.byType(CountryColumnItem),
        matching: find.text('Germany'),
      );

      await tester.tap(row('Example VPN'));
      await pumpFrames(tester);
      expect(germany(), findsNothing);
      await tester.tap(row('SpeedyVPN'));
      await pumpFrames(tester);
      expect(inHead('SpeedyVPN'), findsOne);
      await tester.tap(row('Example VPN'));
      await pumpFrames(tester);

      expect(germany(), findsOne);
    });

    testWidgets('a provider with no countries has no arrow to turn', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpDesktop(tester);
      final row =
          find
              .descendant(
                of: find.byType(SelectableButtonSemantics),
                matching: find.text('SecureNet VPN'),
              )
              .first;
      Finder arrows() => find.descendant(
        of: find.ancestor(
          of: row,
          matching: find.byType(SelectableButtonSemantics),
        ),
        matching: find.byType(GlyphSlot),
      );

      for (var press = 0; press < 2; press++) {
        await tester.tap(row);
        await pumpFrames(tester);

        expect(
          tester
              .getSemantics(row)
              .getSemanticsData()
              .flagsCollection
              .isExpanded,
          Tristate.none,
        );
        expect(arrows(), findsNothing);
        expect(inHead('SecureNet VPN'), findsOne);
      }
      semantics.dispose();
    });

    testWidgets('Ctrl+F puts the caret in the search and Esc clears it', (
      tester,
    ) async {
      await pumpDesktop(tester);

      await pressCtrlF(tester);
      await pumpFrames(tester);
      expect(
        tester.widget<EditableText>(searchField()).focusNode.hasFocus,
        isTrue,
      );

      await tester.enterText(searchField(), 'Tokyo');
      await pumpFrames(tester);
      expect(find.text(labels.serverSelection.noResults), findsOne);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFrames(tester);
      expect(find.text(labels.serverSelection.noResults), findsNothing);
      expect(searchText(tester), isEmpty);
      expect(find.byType(ProviderPaneHead), findsOne);
    });

    testWidgets('Ctrl+F still puts the caret in the search after a click '
        'elsewhere on the page', (tester) async {
      await pumpDesktop(tester);

      for (final target in [
        find.text('Amsterdam 2'),
        find.descendant(
          of: find.byType(PlayHomeDesktop),
          matching: find.text('Example VPN'),
        ),
      ]) {
        await pressCtrlF(tester);
        await pumpFrames(tester);
        expect(
          tester.widget<EditableText>(searchField()).focusNode.hasFocus,
          isTrue,
        );

        await tester.tapAt(tester.getCenter(target.last));
        await pumpFrames(tester);
        expect(
          tester.widget<EditableText>(searchField()).focusNode.hasFocus,
          isFalse,
        );
      }
    });

    testWidgets('a search lists every provider by country', (tester) async {
      await pumpDesktop(tester);

      await tester.enterText(searchField(), 'vpn');
      await pumpFrames(tester);

      expect(find.byType(ProviderPaneHead), findsNothing);
      expect(find.text('Mug VPN 2'), findsOne);
      expect(find.text('FINLAND'), findsOne);
      expect(find.byType(CountryColumnItem), findsNothing);
    });

    testWidgets('a click on a provider clears the search and opens it', (
      tester,
    ) async {
      await pumpDesktop(tester);
      await tester.enterText(searchField(), 'vpn');
      await pumpFrames(tester);

      await tester.tap(find.text('SpeedyVPN').first);
      await pumpFrames(tester);

      expect(searchText(tester), isEmpty);
      expect(
        find.descendant(
          of: find.byType(ProviderPaneHead),
          matching: find.text('SpeedyVPN'),
        ),
        findsOne,
      );
    });

    testWidgets(
      'a double click picks the found server and opens its provider',
      (tester) async {
        await pumpDesktop(tester);
        await tester.enterText(searchField(), 'vpn');
        await pumpFrames(tester);

        final position = tester.getCenter(find.text('Mug VPN 2'));
        await tester.tapAt(position);
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 285));
        await tester.tapAt(position);
        await pumpFrames(tester);

        final home = ProviderScope.containerOf(
          tester.element(find.byType(HomeShell)),
        ).read(homeControllerProvider);
        expect(home.selectedServerId, 102);
        await tester.tap(find.text('Mug VPN 3'));
        await pumpFrames(tester);
        expect(
          ProviderScope.containerOf(
            tester.element(find.byType(HomeShell)),
          ).read(homeControllerProvider).selectedServerId,
          103,
        );
        expect(searchText(tester), isEmpty);
        expect(
          find.descendant(
            of: find.byType(ProviderPaneHead),
            matching: find.text('Mug VPN'),
          ),
          findsOne,
        );
      },
    );

    testWidgets('the pulse opens without shifting the ping column', (
      tester,
    ) async {
      await pumpDesktop(tester);

      final row = find.ancestor(
        of: find.text('Amsterdam 3'),
        matching: find.byType(ServerChoiceRow),
      );
      final pulse = find.descendant(
        of: row,
        matching: find.byType(GlitchButton),
      );
      final clip = find.ancestor(
        of: pulse.last,
        matching: find.byType(ClipRect),
      );
      expect(tester.getSize(clip.first).width, 0);

      double pingEdge(String name) =>
          tester
              .getRect(
                find.descendant(
                  of: find.ancestor(
                    of: find.text(name),
                    matching: find.byType(ServerChoiceRow),
                  ),
                  matching: find.byType(PingBadge),
                ),
              )
              .right;

      final pingColumn = pingEdge('Amsterdam 2');
      expect(pingEdge('Amsterdam 3'), pingColumn);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Amsterdam 3')));
      await tester.pump();
      await tester.pump(PointerServerRowContent.pulseDuration ~/ 3);
      final opening = tester.getSize(clip.first).width;
      expect(opening, greaterThan(0));
      expect(pingEdge('Amsterdam 3'), pingColumn);
      await pumpFrames(tester, frames: 8);
      expect(tester.getSize(clip.first).width, greaterThan(opening));
      expect(pingEdge('Amsterdam 3'), pingColumn);

      // The clip leaves room for the pulse's keyboard focus ring.
      final metrics = tester.element(pulse.last).tokens.metrics;
      final ring = tester
          .getRect(pulse.last)
          .inflate(GlitchFocusRing.reach(metrics));
      final clipBox = tester.getRect(clip.first);
      final clipper = tester.widget<ClipRect>(clip.first).clipper!;
      final visible = clipper.getClip(clipBox.size).shift(clipBox.topLeft);
      expect(visible.left, lessThanOrEqualTo(ring.left));
      expect(visible.top, lessThanOrEqualTo(ring.top));
      expect(visible.right, greaterThanOrEqualTo(ring.right));
      expect(visible.bottom, greaterThanOrEqualTo(ring.bottom));
    });

    testWidgets('Update and Ping all stand beside Auto', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpDesktop(tester);

      final auto = tester.getRect(
        find.text(labels.serverSelection.auto.title).last,
      );
      final ping = tester.getRect(
        find.bySemanticsLabel(labels.serverSelection.pingAll),
      );
      expect(ping.center.dy, closeTo(auto.center.dy, 4));
      semantics.dispose();
    });
  });

  for (final fromSettings in [false, true]) {
    testWidgets(
      'the bell menu opens the notification switches from ${fromSettings ? "Settings" : "Home"}',
      (tester) async {
        await pumpPlayHome(
          tester,
          destination:
              fromSettings ? ShellDestination.settings : ShellDestination.home,
          extraOverrides: [
            noticesProvider.overrideWithValue([
              NoticeEntry(
                noticeId: 1,
                kind: NoticeKind.announcement,
                arrivedAt: DateTime.utc(2026, 8, 5),
                unread: false,
                providerId: 1,
                providerName: 'Example VPN',
                text: 'Maintenance',
              ),
            ]),
          ],
        );
        if (fromSettings) {
          await tester.tap(find.text(labels.settings.interfaceSection));
          await pumpFrames(tester);
          expect(find.text(labels.settings.homeStyle.title), findsOneWidget);
        }
        tester.widget<GlitchShell>(find.byType(GlitchShell)).onNotifications!();
        await pumpFrames(tester, frames: 30);
        await tester.tap(find.byType(GlitchOptionsMenu).hitTestable());
        await pumpFrames(tester);
        await tester.tap(find.text(labels.notificationCentre.settings));
        await pumpFrames(tester, frames: 30);
        expect(
          find.text(labels.notification.channelUpdates).first.hitTestable(),
          findsOneWidget,
        );
        expect(find.text(labels.settings.language.title), findsNothing);
      },
    );
  }

  testWidgets('Play stands in the same place on Settings', (tester) async {
    await pumpPlayHome(tester, destination: ShellDestination.settings);
    await pumpFrames(tester, frames: 30);

    final play = tester.getRect(find.byType(PlayButton));
    final bar = tester.getRect(find.byType(GlitchBottomBar));
    final metrics = tester.element(find.byType(PlayButton)).tokens.metrics;
    expect(play.left - bar.right, metrics.spacingSm);
    expect(play.center.dy, bar.center.dy);
    await tester.tap(find.text(labels.settings.interfaceSection));
    await pumpFrames(tester);
    expect(find.text(labels.settings.homeStyle.title), findsOneWidget);
    expect(tester.getRect(find.byType(PlayButton)), play);
    expect(tester.getRect(find.byType(GlitchBottomBar)), bar);
    tester
        .widget<GlitchShell>(find.byType(GlitchShell))
        .onSelected(ShellDestination.home);
    await pumpFrames(tester);
    tester
        .widget<GlitchShell>(find.byType(GlitchShell))
        .onSelected(ShellDestination.settings);
    await pumpFrames(tester);
    expect(find.text(labels.settings.language.title), findsOneWidget);
  });

  testWidgets('Play does not move between the tabs', (tester) async {
    // Russian names Home and Settings in labels of different widths.
    await pumpPlayHome(tester, locale: AppLocale.ru);
    final pill =
        find
            .descendant(
              of: find.byType(GlitchBottomBar),
              matching: find.byType(DecoratedBox),
            )
            .first;
    final play = find.byType(PlayButton);
    final playOnHome = tester.getRect(play);
    final pillOnHome = tester.getRect(pill);

    ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(shellControllerProvider.notifier).select(ShellDestination.settings);
    await pumpFrames(tester, frames: 40);

    expect(tester.getRect(pill).width, isNot(pillOnHome.width));
    expect(tester.getRect(play), playOnHome);
    expect(tester.getRect(pill).right, pillOnHome.right);
  });

  group('the warning of a failed update', () {
    final warning = find.byType(GlitchContentWarning);

    Future<void> pumpOver(
      WidgetTester tester,
      SubscriptionWithProvider row, {
      ShellMode mode = ShellMode.mobile,
      DeviceNetwork network = const UnknownDeviceNetwork(),
    }) => pumpPlayHome(
      tester,
      mode: mode,
      network: network,
      noServersStore: NoServersStore(row),
    );

    for (final mode in [
      ShellMode.mobile,
      ShellMode.desktopSimple,
      ShellMode.tablet,
      ShellMode.television,
    ]) {
      for (final (name, expiresAt, used) in [
        ('a lapsed plan', DateTime(2026, 7, 1), 5),
        ('spent traffic', DateTime(2026, 9, 14), 20),
      ]) {
        testWidgets('is not for $name on ${mode.name}', (tester) async {
          await pumpOver(
            tester,
            mode: mode,
            meteredSubscription(
              2,
              'Example VPN',
              used,
              state: SubscriptionState.paymentRequired,
              expiresAt: expiresAt,
            ),
          );
          expect(find.textContaining('20 GB'), findsWidgets);
          expect(warning, findsNothing);
        });
      }

      testWidgets('shows a refusal on ${mode.name}', (tester) async {
        final words = 'Renew at https://pay.example/plan ${'x' * 260}';
        await pumpOver(
          tester,
          mode: mode,
          subscriptionWithProvider(
            providerId: 2,
            state: SubscriptionState.rejected,
            refusalText: words,
          ),
        );
        expect(warning, findsOneWidget);
        if (mode == ShellMode.mobile) {
          expect(find.byType(ProviderWordsCard), findsOneWidget);
          return;
        }
        expect(find.byType(ProviderWordsCard), findsNothing);
        final quote = find.descendant(of: warning, matching: find.text(words));
        expect(tester.widget<Text>(quote).overflow, TextOverflow.ellipsis);
        if (mode != ShellMode.desktopSimple) return;

        final mouse = await hoverOver(tester, warning, settle: false);
        await tester.pump(const Duration(seconds: 1));
        await pumpFrames(tester);
        expect(find.text(words, findRichText: true), findsNWidgets(2));
        await mouse.moveTo(Offset.zero);
        final focus = Focus.of(tester.element(quote));
        for (var step = 0; step < 30 && !focus.hasPrimaryFocus; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(focus.hasPrimaryFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await pumpFrames(tester);
        expect(tester.widget<NoticeText>(find.byType(NoticeText)).text, words);
      });
    }

    testWidgets('a temporary failure replaces the previous refusal', (
      tester,
    ) async {
      await pumpOver(
        tester,
        subscriptionWithProvider(
          providerId: 2,
          state: SubscriptionState.transient,
          refusalText: 'Subscription expired',
        ),
      );
      expect(warning, findsOneWidget);
      expect(find.byType(ProviderWordsCard), findsNothing);
    });

    testWidgets('leaves no internet to Home under an open sheet too', (
      tester,
    ) async {
      final rows = NoServersStore(subscriptionWithProvider(providerId: 2));
      await pumpPlayHome(
        tester,
        network: FakeDeviceNetwork(offline: true),
        noServersStore: rows,
      );
      expect(find.text(labels.common.noInternet), findsOneWidget);
      final context = tester.element(find.byType(PlayButton));
      showServerSelection(context).ignore();
      await pumpFrames(tester);
      rows.row = subscriptionWithProvider(
        providerId: 2,
        state: SubscriptionState.transient,
      );
      await pumpFrames(tester);
      expect(warning, findsNothing);
      Navigator.of(context).pop();
      await pumpFrames(tester, frames: 14);
      expect(warning, findsNothing);
      expect(find.text(labels.common.noInternet), findsOneWidget);
    });

    testWidgets('has the figures in the bar under it, and the bar says the '
        'line under another head and over a search', (tester) async {
      await pumpOver(
        tester,
        mode: ShellMode.desktopSimple,
        meteredSubscription(
          2,
          'Example VPN',
          5,
          state: SubscriptionState.transient,
        ),
      );
      final line = find.text(labels.subscription.updateFailed);
      final bar = find.byType(SubscriptionStatusBar);
      final inBar = find.descendant(of: bar, matching: line);
      expect(line, findsOneWidget);
      expect(find.descendant(of: warning, matching: line), findsOneWidget);
      expect(
        find.descendant(of: bar, matching: find.textContaining('20 GB')),
        findsOneWidget,
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      );
      final open = container.read(openProviderTileProvider.notifier);
      open.open(const ProviderGroupKey(3));
      await pumpFrames(tester);
      expect(warning, findsNothing);
      expect(inBar, findsOneWidget);

      open.open(const ProviderGroupKey(2));
      await pumpFrames(tester);
      expect(inBar, findsNothing);
      await tester.enterText(find.byType(EditableText).first, 'Amsterdam');
      await pumpFrames(tester);
      expect(warning, findsNothing);
      expect(inBar, findsOneWidget);
    });
  });
}
