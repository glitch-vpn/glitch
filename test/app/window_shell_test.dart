// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/tablet_shell.dart';
import 'package:glitch/app/window_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_search_field.dart';
import 'package:glitch/core/ui/row_order_move.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/db/tables.dart' show HomeStyle, SubscriptionState;
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/features/home/presentation/shelf_tiles.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_country_column.dart';
import 'package:glitch/features/settings/presentation/notifications_section.dart';
import 'package:glitch/features/settings/presentation/settings_blocks.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart'
    show announcementNotice, subscriptionWithProvider;
import '../support/home_harness.dart';
import '../support/long_list_groups.dart';
import '../support/no_servers_store.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';

// K36: a touch device's window chooses between the phone's shell
// and the tablet's, and follows it as it turns, splits or unfolds, with the
// person's place kept. Nothing a golden draws shows the switch itself.

final _labels = AppLocale.en.translations;

class _PendingUpdate extends CountingRefresh {
  final store = NoServersStore()..rows = homeSubscriptions();
  final result = Completer<RefreshRefusals>();

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
  }) async {
    state = state.copyWith(refreshing: {providerId});
    final outcome = await result.future;
    state = state.copyWith(refreshing: {});
    return Ok(outcome);
  }
}

Future<void> _pump(WidgetTester tester, Size size) => pumpHome(
  tester,
  // The harness puts a `WindowShell` above its `MaterialApp`, as `GlitchApp`
  // does, so a route's overlay sees the shell the window holds.
  windowDevice: ShellMode.mobile,
  size: size,
  overrides: homeOverrides(
    db: inMemoryStore(),
    vpn: FakeVpnService(),
    groups: homeGroups(),
    subscriptions: homeSubscriptions(),
  ),
);

Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  await pumpFrames(tester);
}

/// A server in the list rather than in the hero's name.
Finder _listed(String name) => find.descendant(
  of: find.byType(ServerChoiceRow),
  matching: find.text(name),
);

ShellMode _held(WidgetTester tester) =>
    tester.element(find.byType(HomeShell)).shellMode;

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting();
  });

  for (final (size, mode, layout) in [
    (const Size(1280, 800), ShellMode.tablet, 'a tablet in landscape'),
    (const Size(960, 600), ShellMode.tablet, 'the smallest landscape'),
    (const Size(840, 480), ShellMode.tablet, 'the window class\'s corner'),
    (const Size(800, 1280), ShellMode.mobile, 'a tablet in portrait'),
    (const Size(840, 390), ShellMode.mobile, 'a phone on its side'),
    (const Size(640, 800), ShellMode.mobile, 'half a split screen'),
    (const Size(390, 844), ShellMode.mobile, 'a phone'),
  ]) {
    testWidgets('$layout (${size.width.toInt()} by ${size.height.toInt()}) '
        'is drawn in the ${mode.name} shell', (tester) async {
      await _pump(tester, size);

      expect(_held(tester), mode);
      expect(
        find.byType(TabletShell),
        mode == ShellMode.tablet ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(GlitchShell),
        mode == ShellMode.mobile ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets(
    'phone and tablet keep the open settings section through resize',
    (tester) async {
      await _pump(tester, ShellMode.mobile.frame);
      tester
          .widget<GlitchShell>(find.byType(GlitchShell))
          .onSelected(ShellDestination.settings);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
      await _resize(tester, ShellMode.tablet.frame);
      expect(_held(tester), ShellMode.tablet);
      expect(find.byType(ConnectionBlock), findsOneWidget);
      await _resize(tester, ShellMode.mobile.frame);
      expect(find.byType(ConnectionBlock), findsOneWidget);
      await _resize(tester, ShellMode.tablet.frame);
      await tester.tap(find.text(_labels.settings.interfaceSection));
      await pumpFrames(tester);
      await _resize(tester, ShellMode.mobile.frame);
      expect(_held(tester), ShellMode.mobile);
      expect(find.byType(InterfaceBlock), findsOneWidget);
      expect(find.byType(GeneralBlock), findsNothing);
    },
  );

  testWidgets('on the desktop «Notification settings» shows the section, over '
      'another tab and from another page', (tester) async {
    await pumpHome(
      tester,
      mode: ShellMode.desktopSimple,
      overrides: homeOverrides(
        db: inMemoryStore(),
        vpn: FakeVpnService(),
        groups: homeGroups(),
        subscriptions: homeSubscriptions(),
        // The centre's menu stands only over a history.
        notices: [
          announcementNotice(
            text: 'Maintenance',
            arrivedAt: DateTime.utc(2026),
          ),
        ],
      ),
    );
    GlitchShell shell() => tester.widget(find.byType(GlitchShell));
    Future<void> follow() async {
      shell().onNotifications!();
      await pumpFrames(tester);
      await tester.tap(find.byType(GlitchOptionsMenu));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.notificationCentre.settings));
      await pumpFrames(tester);
    }

    shell().onSelected(ShellDestination.settings);
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);

    await follow();
    expect(find.byType(NotificationsBlock).hitTestable(), findsOne);

    shell().onSelected(ShellDestination.home);
    await pumpFrames(tester);
    await follow();
    expect(find.byType(NotificationsBlock).hitTestable(), findsOne);
  });

  // TB16: the select button fills the column of 500, where on a phone it holds
  // to its own width.
  testWidgets('in portrait the select button is the column wide', (
    tester,
  ) async {
    await _pump(tester, const Size(800, 1280));
    expect(tester.getSize(find.byType(SelectServerButton)).width, 500);

    await _resize(tester, const Size(390, 844));
    expect(
      tester.getSize(find.byType(SelectServerButton)).width,
      SelectServerButton.maxWidth,
    );
  });

  testWidgets('turning the tablet switches the shell live and keeps the open '
      'tile and the choice', (tester) async {
    await _pump(tester, const Size(1280, 800));
    await tester.tap(find.text(_labels.serverSelection.myOwnServers).first);
    await pumpFrames(tester);
    await tester.tap(find.text('Home router'));
    await pumpFrames(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    final choice = container.read(homeControllerProvider).selection;
    final open = container.read(openProviderTileProvider);
    expect(_listed('Home router'), findsOneWidget);
    expect(open, isA<GroupKey>());

    await _resize(tester, const Size(800, 1280));
    expect(_held(tester), ShellMode.mobile);
    expect(find.byType(TabletShell), findsNothing);
    expect(container.read(homeControllerProvider).selection, choice);

    await _resize(tester, const Size(1280, 800));
    expect(_held(tester), ShellMode.tablet);
    expect(_listed('Home router'), findsOneWidget);
    expect(container.read(openProviderTileProvider), open);
    expect(container.read(homeControllerProvider).selection, choice);
  });

  testWidgets('a split screen narrows the tablet to the phone and the unfolded '
      'screen takes it back', (tester) async {
    await _pump(tester, const Size(1280, 800));

    await _resize(tester, const Size(639, 800));
    expect(_held(tester), ShellMode.mobile);

    await _resize(tester, const Size(1280, 800));
    expect(_held(tester), ShellMode.tablet);
  });

  // The tablet's Home lying and Home with Play upright are two pages.
  group('a turned tablet', () {
    const lying = Size(960, 600);
    const upright = Size(600, 960);

    Future<ProviderContainer> pumpList(
      WidgetTester tester,
      Size size, {
      HomeStyle style = HomeStyle.list,
      Stream<List<ProviderWithServers>>? updates,
      _PendingUpdate? update,
    }) async {
      await pumpHome(
        tester,
        root: const HomeShell(animate: false),
        windowDevice: ShellMode.mobile,
        size: size,
        overrides: [
          ...homeOverrides(
            db: inMemoryStore(),
            vpn: FakeVpnService(),
            groups: longListGroups(),
            groupsStream: updates,
            subscriptions: homeSubscriptions(),
            noServersStore: update?.store,
          ),
          homeStyleProvider.overrideWithValue(style),
          if (update != null) homeControllerProvider.overrideWith(() => update),
        ],
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      );
      container
          .read(openProviderTileProvider.notifier)
          .open(const ProviderGroupKey(2));
      await pumpFrames(tester);
      return container;
    }

    testWidgets('shows a failed update that finishes after the turn', (
      tester,
    ) async {
      final update = _PendingUpdate();
      final container = await pumpList(tester, lying, update: update);
      await tester.tap(find.text(_labels.serverSelection.update).first);
      await pumpFrames(tester);
      expect(container.read(homeControllerProvider).refreshing, contains(2));
      await _resize(tester, upright);
      expect(find.text(_labels.subscription.updateFailed), findsNothing);
      update.store.rows = {
        ...homeSubscriptions(),
        2: subscriptionWithProvider(
          providerId: 2,
          providerName: 'Example VPN',
          state: SubscriptionState.transient,
        ),
      };
      update.result.complete(const RefreshRefusals(fetchFailed: true));
      await pumpFrames(tester);
      expect(find.text(_labels.subscription.updateFailed), findsOneWidget);
      update.store.rows = homeSubscriptions();
      await pumpFrames(tester);
      expect(find.text(_labels.subscription.updateFailed), findsNothing);
    });

    ScrollPosition list(WidgetTester tester) =>
        Scrollable.of(
          tester.element(find.byType(ServerChoiceRow).first),
        ).position;

    Future<void> scrollTo(WidgetTester tester, double offset) async {
      list(tester).jumpTo(offset);
      await pumpFrames(tester);
    }

    /// The first server under the head of its country.
    String firstInSight(WidgetTester tester) {
      final foot =
          tester
              .getRect(
                find
                    .ancestor(
                      of: find.byType(ServerChoiceRow).first,
                      matching: find.byType(CustomScrollView),
                    )
                    .first,
              )
              .top;
      final covered = [
        for (final head in find.byType(CountryHead).evaluate())
          tester.getRect(find.byWidget(head.widget)),
      ].where((head) => (head.top - foot).abs() < 1);
      final top = covered.isEmpty ? foot : covered.first.bottom;
      final rows =
          [
              for (final row in find.byType(ServerChoiceRow).evaluate())
                (
                  (row.widget as ServerChoiceRow).name,
                  tester.getRect(find.byWidget(row.widget)),
                ),
            ].where((row) => row.$2.bottom > top + 1).toList()
            ..sort((a, b) => a.$2.top.compareTo(b.$2.top));
      return rows.first.$1;
    }

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(
        find.descendant(
          of: find.byType(GlitchSearchField),
          matching: find.byType(EditableText),
        ),
        text,
      );
      await pumpFrames(tester);
    }

    Finder typed(String text) => find.descendant(
      of: find.byType(GlitchSearchField),
      matching: find.text(text),
    );

    for (final (name, from, to) in [
      ('upright', lying, upright),
      ('on its side', upright, lying),
    ]) {
      testWidgets('$name keeps the search, its results and the server first in '
          'sight, there and back', (tester) async {
        await pumpList(tester, from);
        await type(tester, 'helsinki');
        await scrollTo(tester, 300);
        final first = firstInSight(tester);
        expect(first, startsWith('Helsinki'));
        expect(first, isNot('Helsinki 1'));

        for (final size in [to, from]) {
          await _resize(tester, size);
          expect(typed('helsinki'), findsOneWidget);
          expect(find.textContaining('Amsterdam 2'), findsNothing);
          expect(firstInSight(tester), first);
        }

        await type(tester, '');
        expect(firstInSight(tester), 'Amsterdam 1');
      });

      testWidgets('$name keeps the server first in sight and its country', (
        tester,
      ) async {
        await pumpList(tester, from);
        await scrollTo(tester, 2500);
        final first = firstInSight(tester);
        expect(first, startsWith('Frankfurt'));

        await _resize(tester, to);
        expect(firstInSight(tester), first);
        expect(
          tester
              .widgetList<CountryColumnItem>(find.byType(CountryColumnItem))
              .where((item) => item.inView)
              .map((item) => item.country.code),
          ['de'],
        );
      });

      for (final single in [false, true]) {
        testWidgets('$name keeps the search and place without starting a move '
            'after a ping, single $single', (tester) async {
          final groups = longListGroups();
          final updates =
              StreamController<List<ProviderWithServers>>()..add(groups);
          addTearDown(updates.close);
          final container = await pumpList(
            tester,
            from,
            updates: updates.stream,
          );
          await type(tester, 'helsinki');
          await scrollTo(tester, 300);
          final first = firstInSight(tester);
          RowOrderClock clock() =>
              RowOrderOwner.clockOver(
                tester.element(find.byType(ServerChoiceRow).first),
              )!;
          final group = groups.single;
          final checked = group.servers.firstWhere(
            (server) => server.name == first,
          );
          if (single) {
            final home = container.read(homeControllerProvider.notifier);
            // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
            home.state = home.state.copyWith(pingingServers: {checked.id});
            // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
            home.state = home.state.copyWith(pingingServers: {});
          }
          updates.add([
            ProviderWithServers(
              provider: group.provider,
              servers: [
                for (final server in group.servers)
                  if (server.id == checked.id)
                    server.copyWith(lastPingMs: const Value(900))
                  else
                    server,
              ],
            ),
          ]);
          await pumpFrames(tester, frames: 3);
          expect(clock().runs, !single);
          final placed = firstInSight(tester);
          expect(placed, single ? equals(first) : isNot(first));
          for (final size in [to, from]) {
            tester.view.physicalSize = size;
            await tester.pump();
            expect(clock().turn, 0);
            expect(typed('helsinki'), findsOneWidget);
            expect(firstInSight(tester), placed);
          }
        });
      }

      testWidgets('$name keeps a list at its top there', (tester) async {
        await pumpList(tester, from);
        await _resize(tester, to);
        expect(list(tester).pixels, 0);
      });
    }

    testWidgets('finds the search again after the Home that lists no servers', (
      tester,
    ) async {
      await pumpList(tester, lying, style: HomeStyle.button);
      await type(tester, 'london');
      await scrollTo(tester, 300);
      final first = firstInSight(tester);

      await _resize(tester, upright);
      expect(find.byType(ServerChoiceRow), findsNothing);
      await _resize(tester, lying);

      expect(typed('london'), findsOneWidget);
      expect(firstInSight(tester), first);
    });

    testWidgets(
      'opens another provider from its first server, with no search',
      (tester) async {
        final container = await pumpList(tester, lying);
        await type(tester, 'berlin');
        final tiles = container.read(openProviderTileProvider.notifier);
        tiles.open(autoTileId);
        await pumpFrames(tester);
        await _resize(tester, upright);
        expect(find.byType(ProviderAutoRow), findsOneWidget);

        tiles.open(const ProviderGroupKey(2));
        await pumpFrames(tester);
        expect(typed('berlin'), findsNothing);
        expect(firstInSight(tester), 'Amsterdam 1');
      },
    );

    testWidgets('keeps Auto and its row upright while its search waits for the '
        'way back', (tester) async {
      final container = await pumpList(tester, lying);
      container.read(openProviderTileProvider.notifier).open(autoTileId);
      await pumpFrames(tester);
      await type(tester, 'london');

      await _resize(tester, upright);
      expect(find.byType(ProviderAutoRow), findsOneWidget);
      await _resize(tester, lying);
      expect(typed('london'), findsOneWidget);
      expect(firstInSight(tester), 'London 1');
    });

    testWidgets('has no search left from before another tab', (tester) async {
      final container = await pumpList(tester, lying);
      await type(tester, 'london');
      final shell = container.read(shellControllerProvider.notifier);
      shell.select(ShellDestination.settings);
      await pumpFrames(tester);
      await _resize(tester, upright);
      shell.select(ShellDestination.home);
      await pumpFrames(tester);
      expect(typed('london'), findsNothing);
      expect(firstInSight(tester), 'Amsterdam 1');
    });
  });

  // Each pass of the builder rebuilds the app's `MaterialApp` with a theme that
  // is new, though equal in what it says: only a change of shell may cost it.
  group('the builder runs again', () {
    Future<int> passesAfterResizes(
      WidgetTester tester,
      ShellMode device,
      List<Size> sizes,
    ) async {
      var passes = 0;
      tester.view.physicalSize = sizes.first;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WindowShell(
          device: device,
          builder: (context, mode) {
            passes++;
            return const SizedBox.shrink();
          },
        ),
      );
      final first = passes;
      for (final size in sizes.skip(1)) {
        tester.view.physicalSize = size;
        await tester.pump();
      }
      return passes - first;
    }

    testWidgets('on a touch window only where the shell changes', (
      tester,
    ) async {
      expect(
        await passesAfterResizes(tester, ShellMode.mobile, const [
          Size(390, 844),
          Size(400, 850),
          Size(420, 880),
        ]),
        0,
      );
      expect(
        await passesAfterResizes(tester, ShellMode.mobile, const [
          Size(390, 844),
          Size(1280, 800),
          Size(1300, 820),
        ]),
        1,
      );
    });

    testWidgets('never on a desktop or a television window', (tester) async {
      for (final device in [
        ShellMode.desktopSimple,
        ShellMode.desktopAdvanced,
        ShellMode.television,
      ]) {
        expect(
          await passesAfterResizes(tester, device, const [
            Size(744, 730),
            Size(1280, 800),
            Size(900, 900),
          ]),
          0,
          reason: device.name,
        );
      }
    });
  });
}
