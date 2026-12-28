// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/background_refresh_host.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart'
    show SubscriptionState, UpdateRouteChoice;
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/features/home/presentation/server_actions.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/copy_button.dart';
import '../../support/fake_notice_push_texts.dart';
import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/no_servers_store.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart' show homeSubscriptions, pumpHomeOver;

final _labels = AppLocale.en.translations;

bool _loading(WidgetTester tester, String label) =>
    tester.widget<GlitchButton>(findIconButton(label)).loading;

void main() {
  setUpAll(loadAppFonts);
  setUp(CountingRefresh.reset);

  for (final mode in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
    group('refused updates on ${mode.name}', () {
      late ProviderContainer container;
      late BuildContext context;
      final count = _labels.serverSelection.updateAllFailed;

      Future<void> open(
        WidgetTester tester,
        List<FetchResponse> answers,
      ) async {
        final store = inMemoryStore();
        for (final subscription in homeSubscriptions().values) {
          await seedSubscription(
            store,
            id: subscription.providerId,
            name: subscription.providerName,
            url: 'https://panel.example/${subscription.providerId}',
          );
        }
        await pumpPlayHome(
          tester,
          mode: mode,
          db: store,
          noticesStream: NoticeRepository(store).watchVisible(),
          extraOverrides: [
            subscriptionTransportProvider.overrideWithValue(
              FakeSubscriptionTransport(answers),
            ),
            noticePushTextsProvider.overrideWithValue(FakeNoticePushTexts()),
            postsNoticesToSystemProvider.overrideWithValue(false),
            appOnScreenProvider.overrideWithValue(() => true),
          ],
        );
        context = tester.element(find.byType(HomeShell));
        container = ProviderScope.containerOf(context)
          ..read(refreshAndPushHostProvider);
        await pumpFrames(tester);
      }

      Future<void> close(WidgetTester tester) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }

      Future<void> waitForUpdate(WidgetTester tester, {int turns = 10}) async {
        for (var turn = 0; turn < turns; turn++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await pumpFrames(tester, frames: 3);
        }
      }

      Future<List<String?>> takeToasts(WidgetTester tester) async {
        await waitForUpdate(tester);
        // On the phone only the front toast has text until it is dismissed.
        final messages = <String?>[];
        final toasts = find.byType(GlitchToast);
        while (toasts.evaluate().isNotEmpty) {
          final toast = tester.widget<GlitchToast>(toasts.first);
          messages.add(toast.title ?? toast.message);
          toast.onDismiss!();
          await pumpFrames(tester);
        }
        return messages;
      }

      testWidgets('a scheduled recovery clears the manual failure', (
        tester,
      ) async {
        final rows = NoServersStore(
          subscriptionWithProvider(
            providerId: 2,
            state: SubscriptionState.transient,
          ),
        );
        await pumpHomeOver(
          tester,
          mode: mode,
          root: const HomeShell(animate: false),
          selection: null,
          noServersStore: rows,
          extraOverrides: [
            homeControllerProvider.overrideWith(() => CountingRefresh()),
          ],
        );
        context = tester.element(find.byType(HomeShell));
        CountingRefresh.fetchFails = true;
        refreshProvider(context, 2).ignore();
        await pumpFrames(tester);
        expect(find.text(count(n: 1)), findsOneWidget);
        rows.row = subscriptionWithProvider(
          providerId: 2,
          state: SubscriptionState.ok,
        );
        await pumpFrames(tester);
        expect(find.byType(GlitchToast), findsNothing);
        await close(tester);
      });

      testWidgets('success clears just that provider’s failure', (
        tester,
      ) async {
        await open(tester, [
          fetchResponse(503),
          fetchResponse(304),
          fetchResponse(304),
        ]);
        for (final (id, visible) in [(2, true), (3, true), (2, false)]) {
          refreshProvider(context, id).ignore();
          await waitForUpdate(tester, turns: 4);
          expect(
            find.text(count(n: 1)),
            visible ? findsOneWidget : findsNothing,
          );
        }
        expect(find.byType(GlitchToast), findsNothing);
        await close(tester);
      });

      testWidgets(
        'Update all clears a refusal toast once that provider answers',
        (tester) async {
          await open(tester, [fetchResponse(403), fetchResponse(304)]);
          refreshProvider(context, 2).ignore();
          await waitForUpdate(tester, turns: 4);
          expect(
            tester.widget<GlitchToast>(find.byType(GlitchToast)).title,
            'Example VPN',
          );
          refreshEverySubscription(
            context,
            container.read(homeControllerProvider.notifier),
          ).ignore();
          await waitForUpdate(tester, turns: 4);
          expect(find.byType(GlitchToast), findsNothing);
          await close(tester);
        },
      );

      testWidgets(
        'a repeat opens the standing refusal with the latest status',
        (tester) async {
          await open(tester, [fetchResponse(403), fetchResponse(404)]);
          refreshProvider(context, 2).ignore();
          expect(await takeToasts(tester), ['Example VPN']);
          final notices = container.read(noticeRepositoryProvider);
          final first = await tester.runAsync(
            () => notices.watchVisible().first,
          );
          refreshProvider(context, 2).ignore();
          await waitForUpdate(tester);
          final toast = find.byType(GlitchToast);
          expect(tester.widget<GlitchToast>(toast).title, 'Example VPN');
          await tester.tap(toast);
          await pumpFrames(tester, frames: 14);
          expect(find.textContaining('404'), findsWidgets);
          final latest = await tester.runAsync(
            () => notices.watchVisible().first,
          );
          expect(latest!.single.id, first!.single.id);
          expect(latest.single.pushedAt, first.single.pushedAt);
          await close(tester);
        },
      );

      testWidgets(
        'a repeat names the provider without restoring a dismissed notice',
        (tester) async {
          await open(tester, [fetchResponse(404)]);
          final notices = container.read(noticeRepositoryProvider);
          Future<void> press(String expected) async {
            await tester.tap(
              findIconButton(
                mode == ShellMode.mobile
                    ? _labels.serverSelection.update
                    : _labels.accessibility.update,
              ).first,
            );
            expect(await takeToasts(tester), [expected]);
          }

          await press('Example VPN');
          await press('Example VPN');
          final visible = await tester.runAsync(
            () => notices.watchVisible().first,
          );
          await notices.dismiss([visible!.single.id]);
          await press('Example VPN');
          expect(
            await tester.runAsync(() => notices.watchVisible().first),
            isEmpty,
          );
          await close(tester);
        },
      );

      testWidgets(
        'Update all names only the provider with unreadable entries',
        (tester) async {
          await open(tester, [
            fetchResponse(
              200,
              body: 'vless://uuid@a.example.com:443#A\nhy://a@b.example:1',
            ),
            fetchResponse(304),
          ]);
          refreshEverySubscription(
            context,
            container.read(homeControllerProvider.notifier),
          ).ignore();
          final messages = await takeToasts(tester);
          expect(
            messages.single,
            startsWith('Example VPN\n${_labels.addConfig.rejected(count: 1)}'),
          );
          await close(tester);
        },
      );

      for (final (other, answer, failures) in [
        (
          'a timeout',
          FetchResponse.failed(const TransportFailed(TransportFailure.timeout)),
          2,
        ),
        ('another refusal', fetchResponse(403), 2),
        ('a success', fetchResponse(304), 1),
      ]) {
        testWidgets('Update all with one refusal and $other', (tester) async {
          await open(tester, [fetchResponse(404), answer]);
          refreshEverySubscription(
            context,
            container.read(homeControllerProvider.notifier),
          ).ignore();
          final messages = await takeToasts(tester);
          expect(
            messages,
            failures == 1 ? equals(['Example VPN']) : contains(count(n: 2)),
          );
          await close(tester);
        });
      }
    });
  }

  group('on the advanced servers table', () {
    Future<int> pumpTable(
      WidgetTester tester, {
      Set<int> Function(int remoteId)? refreshing,
      bool pingingEvery = false,
      UpdateRouteChoice updateRoute = UpdateRouteChoice.directly,
    }) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      final remoteId = store.groups.last.provider.id;
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        preferences: preferences(updateRoute: updateRoute),
        extra: [
          homeControllerProvider.overrideWith(
            () => CountingRefresh(
              refreshing: refreshing?.call(remoteId) ?? const {},
              pingingEvery: pingingEvery,
            ),
          ),
        ],
      );
      return remoteId;
    }

    testWidgets('a subscription group refreshes from its header, an own group '
        'has no such button', (tester) async {
      final remoteId = await pumpTable(tester);

      expect(findIconButton(_labels.accessibility.update), findsOneWidget);
      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshed, [remoteId]);
    });

    testWidgets('a refresh whose fetch fails says one subscription could not '
        'be updated', (tester) async {
      await pumpTable(tester);
      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);
      expect(find.byType(GlitchToast), findsNothing);

      CountingRefresh.fetchFails = true;
      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(
        find.text(_labels.serverSelection.updateAllFailed(n: 1)),
        findsOneWidget,
      );
    });

    testWidgets('a failure names the route the person chose where nothing '
        'answered over it, and not where the provider refused', (tester) async {
      await pumpTable(tester, updateRoute: UpdateRouteChoice.proxy);
      final failed = _labels.serverSelection.updateAllFailed(n: 1);
      final updates = _labels.settings.updates;
      final update = findIconButton(_labels.accessibility.update);

      CountingRefresh.fetchFails = true;
      await tester.tap(update);
      await pumpFrames(tester);
      expect(find.text(failed), findsOneWidget);

      CountingRefresh.refusals = const RefreshRefusals(
        chosenRoute: UpdateRouteChoice.proxy,
      );
      await tester.tap(update);
      await pumpFrames(tester);
      expect(
        find.text('$failed\n${updates.title} · ${updates.proxy}'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Update all names the failed proxy even after a change to Direct',
      (tester) async {
        await pumpTable(tester);
        CountingRefresh.failedToUpdate = 2;
        CountingRefresh.refusals = const RefreshRefusals(
          chosenRoute: UpdateRouteChoice.proxy,
        );
        await tester.tap(findIconButton(_labels.serverSelection.updateAll));
        await pumpFrames(tester);
        final updates = _labels.settings.updates;
        expect(
          find.text(
            '${_labels.serverSelection.updateAllFailed(n: 2)}\n${updates.title} · ${updates.proxy}',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('the group button turns while its refresh runs', (
      tester,
    ) async {
      await pumpTable(tester, refreshing: (remoteId) => {remoteId});
      expect(_loading(tester, _labels.accessibility.update), isTrue);
    });

    testWidgets('the toolbar refreshes every subscription and pings every '
        'server', (tester) async {
      await pumpTable(tester);

      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);
      await tester.tap(findIconButton(_labels.serverSelection.pingAll));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshedEvery, 1);
      expect(CountingRefresh.pingedEvery, 1);
    });

    testWidgets('a running refresh turns and does not start twice, and a '
        'running Ping all is its stop', (tester) async {
      await pumpTable(tester, refreshing: (_) => {99}, pingingEvery: true);

      expect(_loading(tester, _labels.serverSelection.updateAll), isTrue);
      await tester.tap(
        findIconButton(_labels.serverSelection.updateAll),
        warnIfMissed: false,
      );
      final stop = findIconButton(
        _labels.serverSelection.stopPing(measured: '0', total: '0'),
      );
      expect(stop, findsOneWidget);
      await tester.tap(stop);
      await pumpFrames(tester);

      expect(CountingRefresh.refreshedEvery, 0);
      // The controller ends the open run when asked for it again.
      expect(CountingRefresh.pingedEvery, 1);
    });

    testWidgets('says how many subscriptions failed and entries did not read, '
        'and says nothing when none did', (tester) async {
      await pumpTable(tester);
      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);
      expect(find.byType(GlitchToast), findsNothing);

      CountingRefresh.failedToUpdate = 2;
      CountingRefresh.refusals = const RefreshRefusals(
        refused: [MalformedLink('ss://…', 'unreadable link')],
      );
      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);

      expect(
        find.textContaining(
          '${_labels.serverSelection.updateAllFailed(n: 2)}\n'
          '${_labels.addConfig.rejected(count: 1)}',
        ),
        findsOneWidget,
      );
    });
  });

  group('on the phone', () {
    Future<void> openPicker(WidgetTester tester) async {
      await pumpHome(
        tester,
        root: const HomeScreen(),
        overrides: [
          ...homeOverrides(
            vpn: FakeVpnService(),
            subscriptions: {
              2: subscriptionWithProvider(
                providerId: 2,
                providerName: 'Remote',
              ),
            },
            groups: [
              ProviderWithServers(
                provider: subscriptionProvider(2, 'Remote'),
                servers: [savedServer(2, 'B', providerId: 2)],
              ),
            ],
          ),
          homeControllerProvider.overrideWith(CountingRefresh.new),
        ],
      );
      await tester.tap(find.byType(SelectServerButton));
      await pumpFrames(tester);
    }

    testWidgets('the provider list has the two controls at its head', (
      tester,
    ) async {
      await openPicker(tester);

      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);
      await tester.tap(findIconButton(_labels.serverSelection.pingAll));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshedEvery, 1);
      expect(CountingRefresh.pingedEvery, 1);
    });

    testWidgets('a pull down refreshes every subscription', (tester) async {
      await openPicker(tester);

      await tester.fling(find.text('Remote'), const Offset(0, 300), 1000);
      await tester.pump(const Duration(milliseconds: 500));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshedEvery, 1);
    });

    testWidgets('pulling inside a provider refreshes that provider alone', (
      tester,
    ) async {
      await openPicker(tester);
      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);
      await tester.fling(find.text('B'), const Offset(0, 300), 1000);
      await tester.pump(const Duration(milliseconds: 500));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshedEvery, 0);
      expect(CountingRefresh.refreshed, [2]);
    });

    testWidgets('the summary of a provider refreshes that provider alone', (
      tester,
    ) async {
      await openPicker(tester);
      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);

      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshed, [2]);
      expect(CountingRefresh.refreshedEvery, 0);
    });
  });
}
