// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/cause_notice.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_search_field.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/play_button.dart';
import 'package:glitch/core/utils/timestamp_format.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/vpn/vpn_service.dart' show NoEngineCarriesGroup;
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/pasted_link_reader.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/home/presentation/add_config_stepper.dart';
import 'package:glitch/features/home/presentation/no_servers_notice.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/home/presentation/subscription_details_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/empty_subscription_home.dart';
import '../../support/fake_device_network.dart';
import '../../support/first_run_host.dart';
import '../../support/fixtures.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/no_servers_store.dart';
import '../../support/pump_screen.dart';
import '../../support/recording_url_launcher.dart';

final _t = AppLocale.en.translations;
const _windows = TargetPlatformVariant({TargetPlatform.windows});

typedef _Home = ({ShellMode mode, HomeStyle style});

const _homes = <String, _Home>{
  'the phone': (mode: ShellMode.mobile, style: HomeStyle.button),
  'the window': (mode: ShellMode.desktopSimple, style: HomeStyle.button),
  'the phone\'s List': (mode: ShellMode.mobile, style: HomeStyle.list),
  'the window\'s List': (mode: ShellMode.desktopSimple, style: HomeStyle.list),
  'the table': (mode: ShellMode.desktopAdvanced, style: HomeStyle.button),
  'the tablet': (mode: ShellMode.tablet, style: HomeStyle.button),
};

/// Records what Home asks for, and answers of servers that came.
class _Controller extends HomeController {
  _Controller(
    this.asked, {
    this.chosen,
    this.refreshOutcome,
    this.refusesLinks = false,
  });

  final List<String> asked;
  final ServerSelection? chosen;
  final Future<Result<RefreshRefusals, RepositoryFailure>>? refreshOutcome;

  /// The kill switch holds a new link's first fetch.
  final bool refusesLinks;

  @override
  HomeState build() =>
      chosen == null ? super.build() : HomeState(selection: chosen);

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
  }) async {
    asked.add('update $providerId');
    return refreshOutcome ?? const Ok(RefreshRefusals(fetchFailed: true));
  }

  @override
  Future<void> disconnect() async => asked.add('disconnect');

  @override
  Future<Result<FirstFetch, RepositoryFailure>> replaceSubscriptionLink(
    int providerId,
    String url, {
    void Function(int providerId)? onCreated,
    bool Function()? cancelled,
    FetchLeave? letThrough,
  }) async {
    asked.add('replace $providerId $url');
    if (refusesLinks) return const Err(KillSwitchHolding());
    return Ok(FirstFetchFailed(providerId, unreachable));
  }

  @override
  Future<AddedSubscription?> arrivedSubscription(int providerId) async =>
      AddedSubscription(
        providerId: providerId,
        name: 'Spellbox VPN',
        serverCount: 3,
      );
}

void main() {
  setUpAll(loadAppFonts);

  late List<String> asked;
  setUp(() => asked = []);

  Finder update() =>
      find.widgetWithText(GlitchButton, _t.serverSelection.update);

  for (final MapEntry(key: name, value: home) in _homes.entries) {
    group(name, () {
      Future<NoServersStore> pump(
        WidgetTester tester,
        NoServers? noServers,
      ) async {
        final store = NoServersStore(emptySubscription(noServers));
        await pumpEmptySubscriptionHome(
          tester,
          store: store,
          mode: home.mode,
          style: home.style,
          extraOverrides: [
            homeControllerProvider.overrideWith(() => _Controller(asked)),
          ],
        );
        return store;
      }

      testWidgets(
        'keeps the failed proxy in the reason after switching to Direct',
        (tester) async {
          await pump(
            tester,
            const NoServers(
              NoServersReason.unreachable,
              failure: FetchFailure(
                FetchFailureKind.timeout,
                chosenRoute: UpdateRouteChoice.proxy,
              ),
            ),
          );
          expect(find.textContaining(_t.settings.updates.proxy), findsWidgets);
        },
      );

      testWidgets('says why, when it tries, and updates on a press', (
        tester,
      ) async {
        await pump(tester, unreachable);

        expect(
          findOutsideSummary(_t.subscription.noServers.unreachable),
          findsOneWidget,
        );
        expect(find.text(_t.home.empty.description), findsNothing);
        expect(
          find.textContaining(emptyHost, findRichText: true),
          findsWidgets,
        );
        expect(
          find.text(_t.subscription.triedAtNext(time: '13:04', next: '13:09')),
          findsOneWidget,
        );

        await tester.tap(update());
        await pumpFrames(tester);
        expect(asked, ['update 2']);
        expect(find.byType(GlitchToast), findsNothing);
      });

      testWidgets('shows a try of its own without moving the button', (
        tester,
      ) async {
        final store = await pump(tester, unreachable);
        final before = tester.getRect(update());
        store.fetching = {2};
        await pumpFrames(tester);

        expect(find.text(_t.addConfig.fetching), findsOneWidget);
        expect(find.text(_t.subscription.updating), findsOneWidget);
        expect(
          tester.getRect(
            find.descendant(
              of: find.byType(NoServersNotice),
              matching: find.byType(GlitchButton),
            ),
          ),
          before,
        );
      });

      testWidgets('reaches its details and its delete', (tester) async {
        await pump(tester, unreachable);
        await tester.tap(find.byType(GlitchOptionsMenu).last);
        await pumpFrames(tester);
        expect(find.text(_t.home.delete), findsOneWidget);
        await tester.tap(find.text(_t.serverSelection.details));
        await pumpFrames(tester);
        expect(find.byType(SubscriptionDetailsBody), findsOneWidget);
      });

      testWidgets('with no reason known says that there are none, and updates '
          'on a press', (tester) async {
        final store = await pump(tester, null);
        final notice = find.byType(NoServersNotice);
        expect(
          find.descendant(of: notice, matching: find.text(_t.home.empty.title)),
          findsOneWidget,
        );
        expect(find.text(_t.addConfig.fetching), findsNothing);
        expect(
          find.text(_t.subscription.triedAt(time: '13:04')),
          findsOneWidget,
        );
        await tester.tap(update());
        await pumpFrames(tester);
        expect(asked, ['update 2']);

        store.fetching = {2};
        await pumpFrames(tester);
        expect(find.text(_t.addConfig.fetching), findsOneWidget);
      });

      for (final (left, groups) in [
        ('a subscription with none', [spellbox()]),
        ('nothing', <ProviderWithServers>[]),
      ]) {
        for (final phase in [
          ConnectionPhase.connecting,
          ConnectionPhase.connected,
        ]) {
          testWidgets('stops a session that is ${phase.name} over $left', (
            tester,
          ) async {
            await pumpEmptySubscriptionHome(
              tester,
              store: NoServersStore(emptySubscription(unreachable)),
              groups: groups,
              mode: home.mode,
              style: home.style,
              extraOverrides: [
                homeControllerProvider.overrideWith(() => _Controller(asked)),
                connectionPhaseProvider.overrideWithValue(phase),
              ],
            );
            final stop = find.byType(
              home.style == HomeStyle.list ? PlayButton : ConnectButton,
            );
            expect(stop.hitTestable(), findsOneWidget);
            if (home.style != HomeStyle.list) {
              expect(tester.widget<ConnectButton>(stop).dimmed, isFalse);
            }
            await tester.tap(stop);
            await pumpFrames(tester);
            expect(asked, ['disconnect']);
            expect(tester.takeException(), isNull);
          });
        }
      }
    });
  }

  testWidgets('a session that waits for a network and a subscription without '
      'one say no internet once on the window\'s List', (tester) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: NoServersStore(emptySubscription(offline)),
      mode: ShellMode.desktopSimple,
      style: HomeStyle.list,
      extraOverrides: [
        connectionPhaseProvider.overrideWithValue(ConnectionPhase.connected),
        connectCauseProvider.overrideWithValue(const NoNetwork()),
      ],
    );
    expect(find.byType(PlayButton), findsOneWidget);
    expect(find.text(_t.common.noInternet), findsOneWidget);
  });

  for (final style in [HomeStyle.button, HomeStyle.list]) {
    for (final (mode, size) in [
      (ShellMode.mobile, const Size(320, 480)),
      (ShellMode.desktopSimple, null),
    ]) {
      testWidgets(
        'a session can be stopped where the words leave the button no '
        'room, $mode, ${style.name}',
        (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpEmptySubscriptionHome(
            tester,
            store: NoServersStore(emptySubscription(deviceLimit)),
            mode: mode,
            style: style,
            size: size,
            extraOverrides: [
              homeControllerProvider.overrideWith(() => _Controller(asked)),
              connectionPhaseProvider.overrideWithValue(
                ConnectionPhase.connected,
              ),
            ],
          );
          final stop = find.byType(
            style == HomeStyle.list ? PlayButton : ConnectButton,
          );
          await tester.tap(stop);
          await pumpFrames(tester);
          expect(asked, ['disconnect']);

          await tester.ensureVisible(update());
          await pumpFrames(tester);
          await tester.tap(find.text(_t.serverSelection.account));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('the date moves from the next try to the last at midnight', (
    tester,
  ) async {
    var now = DateTime(2026, 8, 12, 23, 59);
    await pumpEmptySubscriptionHome(
      tester,
      store: NoServersStore(
        emptySubscription(
          NoServers(
            NoServersReason.tooLarge,
            failure: const FetchFailure(FetchFailureKind.tooLarge),
            nextTryAt: DateTime(2026, 8, 13, 13, 4).toUtc(),
          ),
        ),
      ),
      clock: () => now,
    );
    expect(find.text('Subscription is too large'), findsOneWidget);
    expect(
      find.text(
        _t.subscription.triedAtNext(time: '13:04', next: '13:04 13.08'),
      ),
      findsOneWidget,
    );

    now = DateTime(2026, 8, 13);
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(
      find.text(
        _t.subscription.triedAtNext(time: '13:04 12.08', next: '13:04'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a refill and an end that come while Home is open are not still '
      'to come', (tester) async {
    var now = DateTime(2026, 8, 12, 13, 5);
    final refillAt = DateTime(2026, 8, 12, 14);
    await pumpEmptySubscriptionHome(
      tester,
      store: NoServersStore(
        subscriptionWithProvider(
          providerId: 2,
          providerName: emptyHost,
          trafficTotal: 100,
          trafficDown: 100,
          refillAt: refillAt,
          expiresAt: DateTime(2026, 8, 12, 18),
          noServers: NoServers(
            NoServersReason.trafficUsed,
            refillAt: refillAt,
            expiresAt: DateTime(2026, 8, 12, 18),
          ),
        ),
      ),
      clock: () => now,
    );
    Future<void> comes(DateTime moment) async {
      now = moment;
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
    }

    final words = _t.subscription.noServers;
    final resets = words.resets(date: formatDayAndMonth(refillAt));
    expect(find.text(words.trafficUsed), findsOneWidget);
    expect(find.text(resets), findsOneWidget);

    await comes(DateTime(2026, 8, 12, 14, 1));
    expect(find.text(words.trafficUsed), findsOneWidget);
    expect(find.text(resets), findsNothing);

    await comes(DateTime(2026, 8, 12, 18, 1));
    expect(find.text(words.expired), findsOneWidget);
  });

  testWidgets('no connect can be pressed over an empty subscription', (
    tester,
  ) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: NoServersStore(emptySubscription(offline)),
    );
    expect(
      tester.widget<ConnectButton>(find.byType(ConnectButton)).onPressed,
      isNull,
    );
  });

  testWidgets('Play leaves a narrow List with nothing to play', (tester) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: NoServersStore(emptySubscription(offline)),
      style: HomeStyle.list,
      size: const Size(320, 640),
    );
    expect(find.byType(PlayButton), findsNothing);
  });

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets('the words come before the picture, $mode', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(deviceLimit)),
        mode: mode,
        size: mode == ShellMode.mobile ? const Size(320, 480) : null,
      );
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(update());
      await tester.ensureVisible(find.byType(GlitchOptionsMenu));
      await pumpFrames(tester);
      expect(find.byType(GlitchOptionsMenu).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('one toast says that the servers are in, and Home has them', (
    tester,
  ) async {
    final store = NoServersStore(emptySubscription(offline));
    final groups = await pumpEmptySubscriptionHome(
      tester,
      store: store,
      extraOverrides: [
        homeControllerProvider.overrideWith(() => _Controller(asked)),
      ],
    );
    store.row = emptySubscription(null);
    groups.add([spellbox(servers: 3)]);
    await pumpFrames(tester);
    expect(find.byType(NoServersNotice), findsNothing);
    expect(find.text(_t.serverSelection.serverCount(n: 3)), findsOneWidget);

    groups.add([spellbox(servers: 4)]);
    await pumpFrames(tester);
    expect(find.byType(GlitchToast), findsOneWidget);
  });

  group('one of two', () {
    testWidgets('leaves Home to the provider that works', (tester) async {
      const chosen = SelectedServer(11);
      final store = NoServersStore(emptySubscription(refused));
      final groups = await pumpEmptySubscriptionHome(
        tester,
        store: store,
        groups: [workingProvider(), spellbox()],
        extraOverrides: [
          homeControllerProvider.overrideWith(
            () => _Controller(asked, chosen: chosen),
          ),
        ],
      );
      expect(find.byType(NoServersNotice), findsNothing);
      expect(find.text('Amsterdam 1'), findsOneWidget);

      store.row = emptySubscription(null);
      groups.add([workingProvider(), spellbox(servers: 3)]);
      await pumpFrames(tester);
      expect(find.text('Amsterdam 1'), findsOneWidget);
    });

    testWidgets('says why in the choice, and in its list\'s place', (
      tester,
    ) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(refused)),
        groups: [workingProvider(), spellbox()],
      );
      showServerSelection(tester.element(find.byType(Overlay).last));
      await pumpFrames(tester);
      final why = _t.addConfig.failure.rejected(status: 404);
      expect(find.text(why), findsOneWidget);
      await tester.tap(find.text(emptyHost));
      await pumpFrames(tester);
      expect(find.byType(NoServersNotice), findsOneWidget);
      expect(find.text(why), findsOneWidget);
    });

    testWidgets('says no internet once on the List', (tester) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(offline)),
        groups: [workingProvider(), spellbox()],
        style: HomeStyle.list,
        network: FakeDeviceNetwork()..offline = true,
        extraOverrides: [
          homeControllerProvider.overrideWith(
            () => _Controller(
              asked,
              chosen: const SelectedBalancer(ProviderGroupKey(2)),
            ),
          ),
        ],
      );
      expect(find.byType(NoServersNotice), findsOneWidget);
      expect(find.text(_t.common.noInternet), findsOneWidget);
    });
  });

  testWidgets('with several and no server, Home speaks for the last added', (
    tester,
  ) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: NoServersStore(emptySubscription(offline, providerId: 3)),
      groups: [spellbox(id: 3), spellbox()],
    );
    expect(find.byType(NoServersNotice), findsOneWidget);
    expect(find.text(_t.common.noInternet), findsOneWidget);
    await tester.tap(find.text(emptyHost));
    await pumpFrames(tester);
    expect(find.byType(ProviderChoiceBody), findsOneWidget);
  });

  group('stays in reach', () {
    testWidgets('the provider picker drops its query with the last server', (
      tester,
    ) async {
      final groups = await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(null)),
        groups: [spellbox(servers: 1)],
        extraOverrides: [
          homeControllerProvider.overrideWith(() => _Controller(asked)),
        ],
      );
      unawaited(showServerSelection(tester.element(find.byType(Overlay).last)));
      await pumpFrames(tester);
      final picker = find.byType(ProviderChoiceBody);
      final search = find.descendant(
        of: picker,
        matching: find.byType(GlitchSearchField),
      );
      await tester.enterText(search, 'zzz');
      await pumpFrames(tester);
      expect(find.text(_t.serverSelection.noResults), findsOneWidget);

      groups.add([spellbox()]);
      await pumpFrames(tester);
      expect(search, findsNothing);
      groups.add([spellbox(servers: 1)]);
      await pumpFrames(tester);
      final field = find.descendant(
        of: search,
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(field).controller.text, isEmpty);
      expect(find.text(_t.serverSelection.noResults), findsNothing);
      expect(
        find.descendant(of: picker, matching: find.text(emptyHost)),
        findsOneWidget,
      );
    });

    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(HomeShell)));

    ProviderWithServers starred() => ProviderWithServers(
      provider: subscriptionProvider(2, emptyHost),
      servers: [savedServer(200, 'Server 0', providerId: 2, favourite: true)],
    );

    for (final others in [0, 1]) {
      testWidgets('when its last server goes from under the window\'s open '
          'Favourites, beside $others more', (tester) async {
        final store = NoServersStore(emptySubscription(null));
        final groups = await pumpEmptySubscriptionHome(
          tester,
          store: store,
          groups: [
            starred(),
            for (var other = 0; other < others; other++) spellbox(id: 1),
          ],
          mode: ShellMode.desktopSimple,
          style: HomeStyle.list,
        );
        containerOf(
          tester,
        ).read(openProviderTileProvider.notifier).open(GroupKey.favourites);
        await pumpFrames(tester);

        store.row = emptySubscription(unreachable);
        groups.add([
          spellbox(),
          for (var other = 0; other < others; other++) spellbox(id: 1),
        ]);
        await pumpFrames(tester);

        expect(
          find.text(_t.subscription.noServers.unreachable),
          findsOneWidget,
        );
        expect(update().hitTestable(), findsOneWidget);
        await tester.tap(find.byType(GlitchOptionsMenu).last);
        await pumpFrames(tester);
        expect(find.text(_t.serverSelection.details), findsOneWidget);
        expect(find.text(_t.home.delete), findsOneWidget);
      });
    }

    testWidgets('when another one is added after it, and Home turns to the new '
        'one', (tester) async {
      final store = NoServersStore(emptySubscription(refused));
      final groups = await pumpEmptySubscriptionHome(
        tester,
        store: store,
        style: HomeStyle.list,
      );
      final container = containerOf(tester);
      container
          .read(openProviderTileProvider.notifier)
          .open(const ProviderGroupKey(2));
      await pumpFrames(tester);

      store.row = emptySubscription(offline, providerId: 3);
      groups.add([spellbox(), spellbox(id: 3)]);
      await pumpFrames(tester);
      expect(find.text(_t.common.noInternet), findsOneWidget);

      container
          .read(openProviderTileProvider.notifier)
          .open(const ProviderGroupKey(2));
      await pumpFrames(tester);
      expect(find.text(_t.common.noInternet), findsNothing);
    });

    for (final fromChoice in [true, false]) {
      testWidgets('and comes back whole after a search, '
          '${fromChoice ? 'in the choice' : 'on the List'}', (tester) async {
        final store = NoServersStore(emptySubscription(null));
        final groups = await pumpEmptySubscriptionHome(
          tester,
          store: store,
          groups: [spellbox(servers: 3), if (fromChoice) workingProvider()],
          style: fromChoice ? HomeStyle.button : HomeStyle.list,
          extraOverrides: [
            homeControllerProvider.overrideWith(() => _Controller(asked)),
          ],
        );
        if (fromChoice) {
          showServerSelection(tester.element(find.byType(Overlay).last));
          await pumpFrames(tester);
          await tester.tap(find.text(emptyHost).last);
        } else {
          containerOf(tester)
              .read(openProviderTileProvider.notifier)
              .open(const ProviderGroupKey(2));
        }
        await pumpFrames(tester);
        await tester.enterText(find.byType(GlitchSearchField).last, 'zzz');
        await pumpFrames(tester);
        expect(find.text(_t.serverSelection.noResults), findsOneWidget);

        store.row = emptySubscription(offline);
        groups.add([spellbox(), if (fromChoice) workingProvider()]);
        await pumpFrames(tester);
        store.row = emptySubscription(null);
        groups.add([spellbox(servers: 3), if (fromChoice) workingProvider()]);
        await pumpFrames(tester);

        expect(find.text(_t.serverSelection.noResults), findsNothing);
        expect(find.text('Server 1'), findsOneWidget);
      });
    }

    testWidgets('folded in the table, with its reason folded away', (
      tester,
    ) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(unreachable)),
        groups: [
          ProviderWithServers(
            provider: subscriptionProvider(2, emptyHost, folded: true),
            servers: const [],
          ),
        ],
        mode: ShellMode.desktopAdvanced,
      );
      expect(find.byType(NoServersNotice), findsNothing);
      expect(
        findOutsideSummary(_t.subscription.noServers.unreachable),
        findsNothing,
      );
      expect(find.byType(GlitchOptionsMenu).hitTestable(), findsOneWidget);
      expect(find.text(emptyHost), findsWidgets);
    });

    testWidgets('a folded group leaves the connection saying No internet', (
      tester,
    ) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(offline)),
        groups: [
          ProviderWithServers(
            provider: subscriptionProvider(2, emptyHost, folded: true),
            servers: const [],
          ),
        ],
        mode: ShellMode.desktopAdvanced,
        network: FakeDeviceNetwork()..offline = true,
      );
      expect(find.byType(NoServersNotice), findsNothing);
      expect(find.text(_t.common.noInternet), findsOneWidget);
    });

    testWidgets(
      'the choice keeps empty subscriptions and omits unusable controls',
      (tester) async {
        await pumpEmptySubscriptionHome(
          tester,
          store: NoServersStore(emptySubscription(offline)),
          groups: [spellbox(), spellbox(id: 3)],
          hold: KillSwitchHold(),
        );
        await tester.tap(find.text(emptyHost).last);
        await pumpFrames(tester);
        final choice = find.byType(ProviderChoiceBody);
        expect(choice, findsOneWidget);
        expect(
          find.descendant(of: choice, matching: find.text(emptyHost)),
          findsNWidgets(2),
        );
        expect(
          find.descendant(of: choice, matching: find.byType(GlitchSearchField)),
          findsNothing,
        );
        expect(find.byTooltip(_t.serverSelection.pingAll), findsNothing);
        expect(find.byTooltip(_t.serverSelection.updateAll), findsOneWidget);
      },
    );

    for (final (name, noServers, lastTryHour, killSwitch) in [
      ('only that there are none, once', noServersInAnswer, null, false),
      ('that there are none beside the last try', noServersInAnswer, 13, false),
      ('the kill switch', noServersInAnswer, null, true),
      ('what the provider said', deviceLimit, null, false),
    ]) {
      testWidgets('in the table under a provider that works, says $name', (
        tester,
      ) async {
        await pumpEmptySubscriptionHome(
          tester,
          store: NoServersStore(
            subscriptionWithProvider(
              providerId: 2,
              providerName: emptyHost,
              noServers: noServers,
              lastTryAt:
                  lastTryHour == null
                      ? null
                      : DateTime(2026, 8, 12, lastTryHour),
            ),
          ),
          groups: [workingProvider(), spellbox()],
          mode: ShellMode.desktopAdvanced,
          hold: killSwitch ? KillSwitchHold() : null,
        );
        expect(find.text(_t.serverSelection.serverCount(n: 0)), findsOneWidget);
        expect(find.text(_t.home.empty.title), findsNothing);
        expect(
          findOutsideSummary(_t.subscription.noServers.killSwitch),
          killSwitch ? findsOneWidget : findsNothing,
        );
        expect(
          findOutsideSummary(_t.subscription.noServers.deviceLimit),
          noServers == deviceLimit ? findsOneWidget : findsNothing,
        );
      }, variant: _windows);
    }

    testWidgets('in the choice with the count of none, as any other', (
      tester,
    ) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(noServersInAnswer)),
        groups: [workingProvider(), spellbox()],
      );
      showServerSelection(tester.element(find.byType(Overlay).last));
      await pumpFrames(tester);
      expect(find.text(_t.serverSelection.serverCount(n: 0)), findsOneWidget);
      expect(find.text(_t.home.empty.title), findsNothing);
    });

    testWidgets(
      'in the table, with no refresh the kill switch would refuse',
      (tester) async {
        Finder refresh() => find.byTooltip(_t.accessibility.update);
        final store = NoServersStore(emptySubscription(unreachable));
        await pumpEmptySubscriptionHome(
          tester,
          store: store,
          mode: ShellMode.desktopAdvanced,
          hold: KillSwitchHold(),
        );
        expect(refresh(), findsNothing);
      },
      variant: _windows,
    );
  });

  for (final home in ['the table', 'the window']) {
    testWidgets('$home leaves Connect nothing to press after a failed '
        'connect', (tester) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(offline)),
        mode: _homes[home]!.mode,
        extraOverrides: [
          connectionPhaseProvider.overrideWithValue(ConnectionPhase.error),
        ],
      );
      expect(
        tester.widget<ConnectButton>(find.byType(ConnectButton)).onPressed,
        isNull,
      );
    });
  }

  group('servers that arrive', () {
    Future<AddConfigFlow> fetchAnother(
      WidgetTester tester,
      Completer<Result<FirstFetch, RepositoryFailure>> fetch,
    ) async {
      final flow = AddConfigFlow(
        addSubscription:
            (_, {onCreated, cancelled, letThrough}) => fetch.future,
        replaceSubscriptionLink:
            (_, _, {onCreated, cancelled, letThrough}) =>
                fail('no link is replaced'),
        deleteSubscription: (_) async => const Ok(null),
        addConfigs: (_, {wireguardConfigName}) => fail('nothing is stored'),
        readLink: (text) async => pastedLinkFrom(text),
      );
      addTearDown(flow.dispose);
      ProviderScope.containerOf(tester.element(find.byType(HomeShell)))
          .read(openAddConfigProvider)
          .flow = flow;
      await flow.load('https://example.com/sub/other');
      unawaited(flow.submit());
      await pumpFrames(tester);
      expect(flow.step, AddConfigStep.fetching);
      return flow;
    }

    for (final summary in [2, 5]) {
      testWidgets(
        summary == 2
            ? 'are told once where the stepper itself fetched them'
            : 'are told while the stepper fetches another subscription',
        (tester) async {
          final store = NoServersStore(emptySubscription(offline));
          final groups = await pumpEmptySubscriptionHome(
            tester,
            store: store,
            extraOverrides: [
              homeControllerProvider.overrideWith(() => _Controller(asked)),
            ],
          );
          final fetch = Completer<Result<FirstFetch, RepositoryFailure>>();
          await fetchAnother(tester, fetch);
          store.row = emptySubscription(null);
          groups.add([spellbox(servers: 3)]);
          await pumpFrames(tester);

          fetch.complete(
            Ok(
              FirstFetchLanded(
                AddedSubscription(
                  providerId: summary,
                  name: 'Added',
                  serverCount: 3,
                ),
              ),
            ),
          );
          await pumpFrames(tester);
          expect(
            find.byType(GlitchToast),
            summary == 2 ? findsNothing : findsOneWidget,
          );
        },
      );
    }
  });

  testWidgets('the first run says why, updates, and goes on with Next', (
    tester,
  ) async {
    await pumpFirstRun(
      tester,
      groups: [spellbox()],
      subscriptions: {2: emptySubscription(offline)},
      overrides: [
        homeControllerProvider.overrideWith(() => _Controller(asked)),
      ],
    );
    expect(find.text(_t.common.noInternet), findsOneWidget);
    expect(find.text(_t.serverSelection.serverCount(n: 0)), findsNothing);
    expect(find.text(_t.common.skip), findsNothing);
    await tester.tap(update());
    await pumpFrames(tester);
    expect(asked, ['update 2']);
  });

  group('the step', () {
    for (final fetchFailed in [false, true]) {
      testWidgets(
        'a refused server shows the update until it finishes (failed: $fetchFailed)',
        (tester) async {
          final outcome =
              Completer<Result<RefreshRefusals, RepositoryFailure>>();
          await pumpEmptySubscriptionHome(
            tester,
            store: NoServersStore(emptySubscription(null)),
            groups: [spellbox(servers: 1)],
            extraOverrides: [
              homeControllerProvider.overrideWith(
                () => _Controller(
                  asked,
                  chosen: const SelectedServer(200),
                  refreshOutcome: outcome.future,
                ),
              ),
            ],
          );
          final standing = ProviderScope.containerOf(
            tester.element(find.byType(Overlay).first),
          ).read(standingConnectFailureProvider.notifier);
          standing.tell(const NoEngineCarriesGroup());
          await pumpFrames(tester);
          final causeButton = find.byType(CauseButton);
          CauseAction action() =>
              tester.widget<CauseButton>(causeButton).action;
          expect(action().label, _t.serverSelection.update);
          await tester.tap(causeButton);
          await pumpFrames(tester);
          expect(action().loading, isTrue);
          await tester.tap(causeButton, warnIfMissed: false);
          expect(asked, ['update 2']);

          outcome.complete(Ok(RefreshRefusals(fetchFailed: fetchFailed)));
          await pumpFrames(tester);
          expect(action().loading, isFalse);
          expect(
            action().label,
            fetchFailed ? _t.serverSelection.update : _t.home.empty.action,
          );
          expect(
            find.text(_t.connectFailure.serverNotSupported),
            findsOneWidget,
          );
          if (fetchFailed) return;
          await tester.tap(causeButton);
          await pumpFrames(tester);
          expect(find.byType(AddConfigStepperBody), findsOneWidget);
        },
      );
    }

    testWidgets(
      'a refused sole subscription server can be updated from the cause',
      (tester) async {
        await pumpEmptySubscriptionHome(
          tester,
          store: NoServersStore(emptySubscription(null)),
          groups: [spellbox(servers: 1)],
          extraOverrides: [
            homeControllerProvider.overrideWith(
              () => _Controller(asked, chosen: const SelectedServer(200)),
            ),
          ],
        );
        ProviderScope.containerOf(tester.element(find.byType(Overlay).first))
            .read(standingConnectFailureProvider.notifier)
            .tell(const NoEngineCarriesGroup());
        await pumpFrames(tester);
        expect(find.text(_t.home.action.changeServer), findsNothing);
        await tester.tap(update());
        await pumpFrames(tester);
        expect(asked, ['update 2']);
      },
    );

    testWidgets(
      'a refused browser launch leaves the provider address readable',
      (tester) async {
        final launcher = RecordingUrlLauncher()..opens = false;
        launcher.install();
        await pumpEmptySubscriptionHome(
          tester,
          store: NoServersStore(
            subscriptionWithProvider(
              providerId: 2,
              noServers: deviceLimit,
              webPageUrl: 'https://$emptyHost/account',
              supportUrl: 'https://$emptyHost/support',
            ),
          ),
          extraOverrides: [
            homeControllerProvider.overrideWith(() => _Controller(asked)),
          ],
        );
        await tester.tap(find.text(_t.serverSelection.account));
        await pumpFrames(tester);
        expect(find.textContaining('$emptyHost/account'), findsOneWidget);
        expect(find.text(_t.serverSelection.support), findsOneWidget);
        await tester.tap(find.text(_t.serverSelection.support));
        await pumpFrames(tester);
        expect(find.textContaining('$emptyHost/support'), findsOneWidget);
        expect(find.text(_t.serverSelection.update), findsOneWidget);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await pumpFrames(tester);
        expect(asked, isEmpty);
        expect(launcher.launched, [
          'https://$emptyHost/account',
          'https://$emptyHost/support',
        ]);
      },
    );

    testWidgets('opens the provider\'s page, and the return asks again', (
      tester,
    ) async {
      final launcher = RecordingUrlLauncher()..install();
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(deviceLimit)),
        extraOverrides: [
          homeControllerProvider.overrideWith(() => _Controller(asked)),
        ],
      );
      await tester.tap(find.text(_t.serverSelection.account));
      await pumpFrames(tester);
      expect(launcher.launched, ['https://$emptyHost/account']);
      expect(asked, isEmpty);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await pumpFrames(tester);
      expect(asked, ['update 2']);
    });

    Future<void> pasteLink(
      WidgetTester tester,
      String text, {
      bool refusesLinks = false,
    }) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async =>
            call.method == 'Clipboard.getData' ? {'text': text} : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(refused)),
        extraOverrides: [
          homeControllerProvider.overrideWith(
            () => _Controller(asked, refusesLinks: refusesLinks),
          ),
          pastedLinkReaderProvider.overrideWithValue(
            (text) async => pastedLinkFrom(text),
          ),
        ],
      );
      await tester.tap(find.text(_t.subscription.pasteLink));
      // The store answers on the real clock.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await pumpFrames(tester);
    }

    testWidgets('puts a pasted link in the refused one\'s place', (
      tester,
    ) async {
      await pasteLink(tester, 'https://spellbox.io/sub/new');
      expect(asked, ['replace 2 https://spellbox.io/sub/new']);
    });

    for (final (address, asks) in [
      ('http://spellbox.io/sub/new', _t.addConfig.insecureLink),
      ('https://192.168.1.10/sub/new', _t.addConfig.localLink),
    ]) {
      testWidgets('asks about $address first, as the add steps do', (
        tester,
      ) async {
        await pasteLink(tester, address);
        expect(asked, isEmpty);
        expect(find.textContaining(asks), findsOneWidget);

        // The stepper opens taking no input.
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(find.text(_t.addConfig.submit).last);
        await pumpFrames(tester);
        expect(asked, ['replace 2 $address']);
      });
    }

    testWidgets('hands a link the kill switch holds to the add stepper', (
      tester,
    ) async {
      const link = 'https://spellbox.io/sub/new';
      await pasteLink(tester, link, refusesLinks: true);
      expect(find.byType(GlitchToast), findsNothing);
      final flow =
          tester
              .widget<AddConfigStepperBody>(find.byType(AddConfigStepperBody))
              .flow;
      expect(flow.input.text, link);
      expect(flow.replacedProviderId, 2);
    });

    testWidgets('hands any other text to the add stepper', (tester) async {
      await pasteLink(tester, 'hello');
      expect(asked, isEmpty);
      expect(find.byType(AddConfigStepperBody), findsOneWidget);
    });
  });
}
