// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/refresh_lifecycle.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/geo/geo_group_fetcher.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/subscription_body.dart';
import 'package:glitch/data/updates/app_update.dart';
import 'package:glitch/data/updates/app_update_checker.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_transport.dart';
import '../support/fake_vpn_service.dart';
import '../support/fake_windows_service_presence.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';
import '../support/results.dart';

class _RecordingUpdate extends AppUpdate {
  int checks = 0;

  @override
  Future<void> checkDaily() async {
    checks++;
  }
}

/// A refresh leaves the provider's geo files to a run that nobody waits for,
/// and it would read the store after the test has closed it.
class _NoGeoFiles extends Fake implements GeoGroupFetcher {
  @override
  StreamSubscription<void> watchRules() =>
      const Stream<void>.empty().listen(null);

  @override
  void scheduleUserGroups() {}

  @override
  void scheduleProvider(
    int providerId, {
    required bool Function(String url) allowed,
    bool background = false,
  }) {}
}

/// What the kill switch does to the update under way.
enum _Cut {
  none('that fails with the VPN there', isDueAgain: false),
  begunBeforeLink('begun before the link was known', isDueAgain: true),
  forGood('cut off by the kill switch', isDueAgain: true),
  untilBack('cut off until the VPN was back', isDueAgain: true),
  linkLost('cut off by a lost link', isDueAgain: true),
  linkLostUntilBack('cut off until the link was back', isDueAgain: true),
  answered(
    'cut off after the provider answered with an error',
    isDueAgain: false,
    hasAnswer: true,
  );

  const _Cut(this.words, {required this.isDueAgain, this.hasAnswer = false});

  final String words;
  final bool isDueAgain;
  final bool hasAnswer;
}

/// Answers the first download once [answer] is complete.
class _HeldTransport extends FakeSubscriptionTransport {
  _HeldTransport(super.responses);

  final answer = Completer<void>();

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    Duration within = subscriptionTimeout,
  }) async {
    final response = await super.get(
      url,
      owner: owner,
      etag: etag,
      lastModified: lastModified,
      hwid: hwid,
      letThrough: letThrough,
      within: within,
    );
    await answer.future;
    return response;
  }
}

void main() {
  // AppLifecycleListener reaches for WidgetsBinding.instance; a plain test keeps
  // the real async clock, so the scheduler's fetch runs and pumpEventQueue drains
  // it — under testWidgets' fake async pumpEventQueue would never settle.
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Waits until [transport] was asked [count] times: a sweep reads the store
  /// on real time, which a fixed number of event turns may not cover.
  Future<void> fetches(FakeSubscriptionTransport transport, int count) async {
    for (var turn = 0; turn < 200 && transport.calls.length < count; turn++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await pumpEventQueue();
  }

  group('the refresh lifecycle', () {
    for (final platform in [TargetPlatform.windows, TargetPlatform.android]) {
      test(
        'a tunnel retries a failed daily check only once on $platform',
        () async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final db = AppDatabase.inMemory();
          addTearDown(db.close);
          final vpn = FakeVpnService();
          var fetches = 0;
          final container = makeContainer(
            db,
            overrides: [
              vpnServiceProvider.overrideWithValue(vpn),
              windowsAutomaticTrafficAllowedProvider.overrideWithValue(true),
              geoGroupFetcherProvider.overrideWithValue(_NoGeoFiles()),
              appUpdateCheckerProvider.overrideWith(
                (ref) => AppUpdateChecker(
                  runningVersion: '1.0.0',
                  installedFromPlay: () async => false,
                  settings: ref.watch(settingsRepositoryProvider),
                  notices: ref.watch(noticeRepositoryProvider),
                  clock: () => DateTime(2026, 12, 4),
                  throughTunnel: () => ref.read(connectedTunnelProvider),
                  fetch: (_) async {
                    fetches++;
                    throw StateError('unreachable');
                  },
                ),
              ),
            ],
          );
          container.listen(refreshLifecycleProvider, (_, _) {});
          await pumpEventQueue();
          expect(fetches, 1);
          for (final status in [
            VpnStatus.connected,
            VpnStatus.disconnected,
            VpnStatus.connected,
          ]) {
            vpn.emit(status);
            await container.pump();
            await pumpEventQueue();
            expect(fetches, platform == TargetPlatform.windows ? 2 : 1);
          }
        },
      );
    }

    for (final on in [false, true]) {
      test(
        'waits for event 601, then resumes once with the switch ${on ? 'on' : 'off'}',
        () async {
          debugDefaultTargetPlatformOverride = TargetPlatform.windows;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final db = AppDatabase.inMemory();
          addTearDown(db.close);
          final vpn = FakeVpnService();
          // Startup has not finished, so a running service with no 601 still
          // holds automatic traffic. The fetch also waits for startup, so it
          // is released once the report is in.
          final startup = Completer<void>();
          vpn.initializing = startup;
          addTearDown(vpn.blockReports.close);
          final update = _RecordingUpdate();
          final subscriptions = SubscriptionRepository(db);
          final providerId =
              valueOf(
                await subscriptions.createSubscription(
                  'https://panel.example.com/sub',
                ),
              ).providerId;
          final transport = FakeSubscriptionTransport([
            fetchResponse(200, body: oneServerLink),
          ]);
          final container = makeContainer(
            db,
            overrides: [
              geoGroupFetcherProvider.overrideWithValue(_NoGeoFiles()),
              subscriptionTransportProvider.overrideWithValue(transport),
              vpnServiceProvider.overrideWithValue(vpn),
              windowsServicePresenceProvider.overrideWithValue(
                const FakeWindowsServicePresence(
                  WindowsServicePresence.running,
                ),
              ),
              appUpdateProvider.overrideWith(() => update),
            ],
          );

          container.listen(refreshLifecycleProvider, (_, _) {});
          await pumpEventQueue();
          expect(transport.calls, isEmpty);
          expect((await subscriptions.read(providerId))!.lastFetchAt, isNull);
          expect(update.checks, 0);

          vpn.reportBlock(on: on);
          startup.complete();
          await container.pump();
          await pumpEventQueue();
          if (on) {
            expect(transport.calls, isEmpty);
            expect(update.checks, 0);
            vpn.emit(VpnStatus.connecting);
            await pumpEventQueue();
            expect(transport.calls, isEmpty);
            expect(update.checks, 0);
            vpn.emit(VpnStatus.connected);
            await container.pump();
          }
          await fetches(transport, 1);
          expect(transport.calls, hasLength(1));
          expect(update.checks, 1);

          vpn.reportBlock(on: on);
          await pumpEventQueue();
          expect(transport.calls, hasLength(1));
          expect(update.checks, 1);

          vpn.reportBlock(on: true);
          vpn.emit(VpnStatus.disconnected);
          await pumpEventQueue();
          valueOf(
            await subscriptions.createSubscription(
              'https://other.example.com/sub',
            ),
          );
          expect(transport.calls, hasLength(1));
          expect(update.checks, 1);
          vpn.reportBlock(on: false);
          await container.pump();
          await fetches(transport, 2);
          expect(transport.calls, hasLength(2));
          expect(update.checks, 2);
        },
      );
    }

    test('a connect brings in full what a download let past the switch '
        'left', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final startup = Completer<void>();
      final vpn = FakeVpnService()..initializing = startup;
      addTearDown(vpn.blockReports.close);
      const url = 'https://panel.example.com/sub';
      final id =
          valueOf(
            await SubscriptionRepository(db).createSubscription(url),
          ).providerId;
      final answer = fetchResponse(200, body: oneServerLink, etag: 'first');
      final transport = FakeSubscriptionTransport([answer, answer]);
      final container = makeContainer(
        db,
        overrides: [
          geoGroupFetcherProvider.overrideWithValue(_NoGeoFiles()),
          subscriptionTransportProvider.overrideWithValue(transport),
          vpnServiceProvider.overrideWithValue(vpn),
          windowsServicePresenceProvider.overrideWithValue(
            const FakeWindowsServicePresence(WindowsServicePresence.running),
          ),
          appUpdateProvider.overrideWith(_RecordingUpdate.new),
        ],
      );
      container.listen(refreshLifecycleProvider, (_, _) {});
      await pumpEventQueue();
      vpn.reportBlock(on: true);
      startup.complete();
      await pumpEventQueue();
      final leave = FetchLeave({letThroughOriginOf(url)!});
      valueOf(
        await container
            .read(refreshSchedulerProvider)
            .refreshNow(id, letThrough: leave),
      );
      await pumpEventQueue();
      expect(transport.calls.map((call) => call.letThrough), [leave]);

      vpn.emit(VpnStatus.connected);
      await container.pump();
      await fetches(transport, 2);

      expect(transport.calls, hasLength(2));
      expect(transport.calls.last.letThrough, isNull);
      expect(transport.calls.last.etag, isNull);
    });

    for (final cut in _Cut.values) {
      test('an update ${cut.words} is ${cut.isDueAgain ? '' : 'not '}asked for '
          'again before its hour', () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final startup = Completer<void>();
        final vpn = FakeVpnService()..initializing = startup;
        addTearDown(vpn.blockReports.close);
        final subscriptions = SubscriptionRepository(db);
        final id =
            valueOf(
              await subscriptions.createSubscription(
                'https://panel.example.com/sub',
              ),
            ).providerId;
        final lastFetch = DateTime.now().toUtc().subtract(
          const Duration(days: 2),
        );
        valueOf(await subscriptions.applySuccess(id, at: lastFetch));
        final transport = _HeldTransport([
          cut.hasAnswer
              ? fetchResponse(503)
              : FetchResponse.failed(
                const TransportFailed(TransportFailure.timeout),
              ),
          fetchResponse(200, body: oneServerLink),
        ]);
        final container = makeContainer(
          db,
          overrides: [
            geoGroupFetcherProvider.overrideWithValue(_NoGeoFiles()),
            subscriptionTransportProvider.overrideWithValue(transport),
            vpnServiceProvider.overrideWithValue(vpn),
            windowsServicePresenceProvider.overrideWithValue(
              const FakeWindowsServicePresence(WindowsServicePresence.running),
            ),
            appUpdateProvider.overrideWith(_RecordingUpdate.new),
          ],
        );
        valueOf(
          await container
              .read(configRepositoryProvider)
              .refreshServers(
                id,
                parseSubscriptionBody(oneServerLink).servers,
                isConnected: (_) => false,
              ),
        );
        container.listen(refreshLifecycleProvider, (_, _) {});
        // As the interface does: a report made before anyone listens is lost.
        container.listen(reportedStatsProvider, (_, _) {});
        vpn.reportBlock(on: true);
        startup.complete();
        await pumpEventQueue();
        vpn.emit(VpnStatus.connected);
        if (cut != _Cut.begunBeforeLink) {
          vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: true));
        }
        await container.pump();
        await fetches(transport, 1);
        expect(transport.calls, hasLength(1));

        Future<void> report(VpnStatus status) async {
          vpn.emit(status);
          await pumpEventQueue();
        }

        Future<void> reportLink({required bool up}) async {
          vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: up));
          await pumpEventQueue();
        }

        switch (cut) {
          case _Cut.none:
            break;
          case _Cut.forGood || _Cut.answered:
            await report(VpnStatus.disconnected);
          case _Cut.untilBack:
            await report(VpnStatus.disconnected);
            await report(VpnStatus.connected);
            await reportLink(up: true);
          case _Cut.begunBeforeLink:
            await reportLink(up: true);
          case _Cut.linkLost:
            await reportLink(up: false);
          case _Cut.linkLostUntilBack:
            await reportLink(up: false);
            await reportLink(up: true);
        }
        expect(transport.calls, hasLength(1));
        transport.answer.complete();
        final isAskedAtItsEnd =
            cut == _Cut.untilBack ||
            cut == _Cut.begunBeforeLink ||
            cut == _Cut.linkLostUntilBack;
        await fetches(transport, 2);
        expect(transport.calls, hasLength(isAskedAtItsEnd ? 2 : 1));

        if (!isAskedAtItsEnd) {
          final fetchedAt = (await subscriptions.read(id))!.lastFetchAt!;
          expect(
            fetchedAt.difference(lastFetch) < const Duration(minutes: 1),
            cut.isDueAgain,
          );
          // The next connect sweeps what is due.
          await report(VpnStatus.disconnected);
          await report(VpnStatus.connected);
          await fetches(transport, 2);
        }
        expect(transport.calls, hasLength(cut.isDueAgain ? 2 : 1));
      });
    }

    for (final linkReports in [true, false]) {
      test(
        'an update that fails before the link is known is asked for once '
        'more ${linkReports ? 'as the link reports' : 'where it never does'}',
        () async {
          debugDefaultTargetPlatformOverride = TargetPlatform.windows;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final db = AppDatabase.inMemory();
          addTearDown(db.close);
          final startup = Completer<void>();
          final vpn = FakeVpnService()..initializing = startup;
          addTearDown(vpn.blockReports.close);
          final subscriptions = SubscriptionRepository(db);
          final id =
              valueOf(
                await subscriptions.createSubscription(
                  'https://panel.example.com/sub',
                ),
              ).providerId;
          final transport = FakeSubscriptionTransport([
            for (var answer = 0; answer < 4; answer++)
              FetchResponse.failed(
                const TransportFailed(TransportFailure.timeout),
              ),
          ]);
          final container = makeContainer(
            db,
            overrides: [
              geoGroupFetcherProvider.overrideWithValue(_NoGeoFiles()),
              subscriptionTransportProvider.overrideWithValue(transport),
              vpnServiceProvider.overrideWithValue(vpn),
              windowsServicePresenceProvider.overrideWithValue(
                const FakeWindowsServicePresence(
                  WindowsServicePresence.running,
                ),
              ),
              appUpdateProvider.overrideWith(_RecordingUpdate.new),
            ],
          );
          container.listen(refreshLifecycleProvider, (_, _) {});
          vpn.reportBlock(on: true);
          startup.complete();
          await pumpEventQueue();
          vpn.emit(VpnStatus.connected);
          await container.pump();
          final scheduler = container.read(refreshSchedulerProvider);
          Future<void> tries(int count) async {
            await fetches(transport, count);
            for (
              var turn = 0;
              turn < 200 && scheduler.trying.value.isNotEmpty;
              turn++
            ) {
              await Future<void>.delayed(const Duration(milliseconds: 5));
            }
            await pumpEventQueue();
            expect(transport.calls, hasLength(count));
          }

          await tries(1);
          expect((await subscriptions.read(id))!.lastFetchAt, isNull);

          if (linkReports) {
            vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: true));
          } else {
            await scheduler.refreshDueNow();
          }
          await tries(2);
          expect((await subscriptions.read(id))!.lastFetchAt, isNotNull);

          await scheduler.refreshDueNow();
          await tries(2);
        },
      );
    }

    for (final failed in [false, true]) {
      test(
        'a ${failed ? 'failed' : 'finished'} start with no report resumes the sweep',
        () async {
          debugDefaultTargetPlatformOverride = TargetPlatform.windows;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final db = AppDatabase.inMemory();
          addTearDown(db.close);
          final vpn = FakeVpnService()..unavailable = failed;
          addTearDown(vpn.blockReports.close);
          final update = _RecordingUpdate();
          final subscriptions = SubscriptionRepository(db);
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/sub',
            ),
          );
          final transport = FakeSubscriptionTransport([
            fetchResponse(200, body: oneServerLink),
          ]);
          final container = makeContainer(
            db,
            overrides: [
              geoGroupFetcherProvider.overrideWithValue(_NoGeoFiles()),
              subscriptionTransportProvider.overrideWithValue(transport),
              vpnServiceProvider.overrideWithValue(vpn),
              windowsServicePresenceProvider.overrideWithValue(
                const FakeWindowsServicePresence(
                  WindowsServicePresence.running,
                ),
              ),
              appUpdateProvider.overrideWith(() => update),
            ],
          );

          container.listen(refreshLifecycleProvider, (_, _) {});
          await pumpEventQueue();

          expect(transport.calls, hasLength(1));
          expect(update.checks, 1);
        },
      );
    }

    test(
      'a resume checks for an update again while traffic can pass',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final update = _RecordingUpdate();
        final container = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(FakeVpnService()),
            windowsServicePresenceProvider.overrideWithValue(
              const FakeWindowsServicePresence(WindowsServicePresence.absent),
            ),
            appUpdateProvider.overrideWith(() => update),
          ],
        );

        container.listen(refreshLifecycleProvider, (_, _) {});
        await pumpEventQueue();
        expect(update.checks, 1);

        final binding = TestWidgetsFlutterBinding.instance;
        binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await pumpEventQueue();

        expect(update.checks, 2);
      },
    );

    test('sweeps by a chosen server past the switch, and checks for an update '
        'once a VPN is up', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final vpn = FakeVpnService();
      addTearDown(vpn.blockReports.close);
      final update = _RecordingUpdate();
      final transport = FakeSubscriptionTransport([
        fetchResponse(503),
        fetchResponse(200, body: oneServerLink),
      ]);
      final id =
          valueOf(
            await SubscriptionRepository(
              db,
            ).createSubscription('https://panel.example.com/sub'),
          ).providerId;
      final server = await db
          .into(db.servers)
          .insert(
            ServersCompanion.insert(
              providerId: id,
              rawLink: 'trojan://pw@server.test:443',
              protocol: ServerProtocol.trojan,
              name: 'Server',
              host: 'server.test',
              port: 443,
              addedAt: DateTime.utc(2026),
            ),
          );
      valueOf(
        await SettingsRepository(db).setUpdateServer(SelectedServer(server)),
      );
      final container = makeContainer(
        db,
        overrides: [
          geoGroupFetcherProvider.overrideWithValue(_NoGeoFiles()),
          subscriptionTransportProvider.overrideWithValue(transport),
          vpnServiceProvider.overrideWithValue(vpn),
          windowsServicePresenceProvider.overrideWithValue(
            const FakeWindowsServicePresence(WindowsServicePresence.running),
          ),
          appUpdateProvider.overrideWith(() => update),
        ],
      );
      container.listen(refreshLifecycleProvider, (_, _) {});

      vpn.reportBlock(on: true, linkRelay: true);
      await fetches(transport, 1);
      expect(transport.calls, hasLength(1));
      expect(update.checks, 0);

      vpn.emit(VpnStatus.connecting);
      await pumpEventQueue();
      vpn.emit(VpnStatus.connected);
      await container.pump();
      await pumpEventQueue();
      expect(update.checks, 1);
    });

    test('a resume finds the block taken off with the service gone', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final vpn = FakeVpnService();
      addTearDown(vpn.blockReports.close);
      final container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          windowsServicePresenceProvider.overrideWithValue(
            const FakeWindowsServicePresence(WindowsServicePresence.stopped),
          ),
          appUpdateProvider.overrideWith(_RecordingUpdate.new),
        ],
      );
      container.listen(refreshLifecycleProvider, (_, _) {});
      await pumpEventQueue();
      vpn.reportBlock(on: true);
      await pumpEventQueue();
      expect(container.read(windowsKillSwitchProvider).on, isTrue);

      final binding = TestWidgetsFlutterBinding.instance;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpEventQueue();

      expect(container.read(windowsKillSwitchProvider).on, isFalse);
    });

    test('a resume with the sweep running tries a subscription with no servers '
        'again', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      valueOf(
        await SubscriptionRepository(
          db,
        ).createSubscription('https://panel.example.com/sub'),
      );
      final transport = FakeSubscriptionTransport([fetchResponse(404)]);
      var now = DateTime.utc(2026, 12, 24, 12);
      final container = makeContainer(
        db,
        overrides: [
          clockProvider.overrideWithValue(() => now),
          geoGroupFetcherProvider.overrideWithValue(_NoGeoFiles()),
          subscriptionTransportProvider.overrideWithValue(transport),
          vpnServiceProvider.overrideWithValue(FakeVpnService()),
          appUpdateProvider.overrideWith(_RecordingUpdate.new),
        ],
      );
      Future<void> settle() =>
          Future<void>.delayed(const Duration(milliseconds: 100));
      container.listen(refreshLifecycleProvider, (_, _) {});
      await settle();
      expect(transport.calls, hasLength(1));

      now = now.add(const Duration(seconds: 61));
      final binding = TestWidgetsFlutterBinding.instance;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle();

      expect(transport.calls, hasLength(2));
    });

    test(
      'a resume leaves the daily check waiting while the switch holds',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final vpn = FakeVpnService();
        vpn.initializing = Completer<void>();
        addTearDown(vpn.blockReports.close);
        final update = _RecordingUpdate();
        final container = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(vpn),
            windowsServicePresenceProvider.overrideWithValue(
              const FakeWindowsServicePresence(WindowsServicePresence.running),
            ),
            appUpdateProvider.overrideWith(() => update),
          ],
        );

        container.listen(refreshLifecycleProvider, (_, _) {});
        await pumpEventQueue();
        vpn.reportBlock(on: true);
        await pumpEventQueue();
        expect(update.checks, 0);

        final binding = TestWidgetsFlutterBinding.instance;
        binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await pumpEventQueue();

        expect(update.checks, 0);
      },
    );

    test('fetches a due subscription once activated', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      // A fresh subscription has never been fetched, so it is due at once.
      valueOf(
        await SubscriptionRepository(
          db,
        ).createSubscription('https://panel.example.com/sub'),
      );

      final transport = FakeSubscriptionTransport([
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = makeContainer(
        db,
        overrides: [
          geoGroupFetcherProvider.overrideWithValue(_NoGeoFiles()),
          subscriptionTransportProvider.overrideWithValue(transport),
          vpnServiceProvider.overrideWithValue(FakeVpnService()),
          appUpdateProvider.overrideWith(_RecordingUpdate.new),
        ],
      );

      container.read(refreshLifecycleProvider);
      await pumpEventQueue();

      expect(transport.calls, isNotEmpty);
    });
  });
}
