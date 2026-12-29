// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/device_network.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/refresh_scheduler.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/retry_holds.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/subscription_refresh_interval.dart';
import 'package:glitch/data/net/subscription_refresher.dart';
import 'package:glitch/data/net/update_route.dart' show ServerSearch;
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';

import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/results.dart';

Subscription _row({
  DateTime? lastFetchAt,
  int? updateIntervalHours,
  int? refreshIntervalHours,
  bool everSucceeded = true,
  SubscriptionState state = SubscriptionState.ok,
}) => Subscription(
  revision: 0,
  providerId: 1,
  url: 'https://panel.example.com/sub',
  state: state,
  hideTraffic: false,
  announceEnabled: true,
  lastFetchAt: lastFetchAt,
  lastSuccessAt: everSucceeded ? lastFetchAt : null,
  updateIntervalHours: updateIntervalHours,
  refreshIntervalHours: refreshIntervalHours,
);

void main() {
  final now = DateTime.utc(2026, 8, 8, 12);
  const fallback = defaultRefreshInterval;
  const debugInterval = Duration(minutes: 2);

  Duration? shortDebugInterval() =>
      debugRefreshInterval(isDebugMode: true, readMinutes: () => 2);

  bool due(Subscription row) => refreshDue(
    row,
    now,
    hasServers: row.lastSuccessAt != null,
    fallbackInterval: fallback,
  );

  group('the debug interval', () {
    test('uses the given minutes in debug mode', () {
      expect(shortDebugInterval(), debugInterval);
    });

    test('ignores a missing or invalid override', () {
      for (final minutes in [0, -2, 1 << 62]) {
        expect(
          debugRefreshInterval(isDebugMode: true, readMinutes: () => minutes),
          isNull,
        );
      }
    });

    test('never reads the override outside debug mode', () {
      expect(
        debugRefreshInterval(
          isDebugMode: false,
          readMinutes: () => throw StateError('read outside debug mode'),
        ),
        isNull,
      );
    });
  });

  group('refreshDue', () {
    test('is due once the fallback interval has elapsed', () {
      expect(
        due(_row(lastFetchAt: now.subtract(const Duration(hours: 13)))),
        isTrue,
      );
    });

    test('is not due before it elapses', () {
      expect(
        due(_row(lastFetchAt: now.subtract(const Duration(hours: 11)))),
        isFalse,
      );
    });

    test('a debug override replaces the intervals for automatic refresh', () {
      final fetched = now.subtract(debugInterval);
      final subscriptions = [
        _row(lastFetchAt: fetched),
        _row(lastFetchAt: fetched, updateIntervalHours: 6),
        _row(lastFetchAt: fetched, refreshIntervalHours: 24),
        _row(lastFetchAt: fetched, everSucceeded: false),
        _row(lastFetchAt: fetched, state: SubscriptionState.rejected),
      ];

      for (final subscription in subscriptions) {
        expect(due(subscription), isFalse);
        expect(
          refreshDue(
            subscription,
            hasServers: subscription.lastSuccessAt != null,
            now.subtract(const Duration(seconds: 1)),
            fallbackInterval: fallback,
            debugInterval: shortDebugInterval,
          ),
          isFalse,
        );
        expect(
          refreshDue(
            subscription,
            hasServers: subscription.lastSuccessAt != null,
            now,
            fallbackInterval: fallback,
            debugInterval: shortDebugInterval,
          ),
          isTrue,
        );
      }
      expect(
        refreshDue(
          _row(lastFetchAt: fetched, state: SubscriptionState.ended),
          now,
          hasServers: true,
          fallbackInterval: fallback,
          debugInterval: shortDebugInterval,
        ),
        isFalse,
      );
    });

    test('a never-fetched subscription is due', () {
      expect(due(_row()), isTrue);
    });

    test("honours the subscription's own interval over the fallback", () {
      expect(
        due(
          _row(
            lastFetchAt: now.subtract(const Duration(hours: 13)),
            updateIntervalHours: 24,
          ),
        ),
        isFalse,
      );
      expect(
        due(
          _row(
            lastFetchAt: now.subtract(const Duration(hours: 25)),
            updateIntervalHours: 24,
          ),
        ),
        isTrue,
      );
    });

    test("the user's interval wins over the provider's", () {
      final fetched = now.subtract(const Duration(hours: 5));
      expect(
        due(
          _row(
            lastFetchAt: fetched,
            updateIntervalHours: 24,
            refreshIntervalHours: 4,
          ),
        ),
        isTrue,
      );
      expect(
        due(
          _row(
            lastFetchAt: fetched,
            updateIntervalHours: 1,
            refreshIntervalHours: 12,
          ),
        ),
        isFalse,
      );
    });

    test('Auto without the interval of a provider is twelve hours', () {
      expect(
        due(_row(lastFetchAt: now.subtract(const Duration(hours: 11)))),
        isFalse,
      );
      expect(
        due(_row(lastFetchAt: now.subtract(const Duration(hours: 12)))),
        isTrue,
      );
    });

    group('before the first success', () {
      test('is retried every hour whatever the interval', () {
        for (final hours in [null, 4, 24]) {
          expect(
            due(
              _row(
                lastFetchAt: now.subtract(const Duration(minutes: 59)),
                refreshIntervalHours: hours,
                updateIntervalHours: 24,
                everSucceeded: false,
                state: SubscriptionState.transient,
              ),
            ),
            isFalse,
          );
          expect(
            due(
              _row(
                lastFetchAt: now.subtract(const Duration(hours: 1)),
                refreshIntervalHours: hours,
                updateIntervalHours: 24,
                everSucceeded: false,
                state: SubscriptionState.transient,
              ),
            ),
            isTrue,
          );
        }
      });

      test('is retried hourly after a 410 or a 403', () {
        final fetched = now.subtract(const Duration(hours: 1));
        expect(
          due(
            _row(
              lastFetchAt: fetched,
              everSucceeded: false,
              state: SubscriptionState.ended,
            ),
          ),
          isTrue,
        );
        expect(
          due(
            _row(
              lastFetchAt: fetched,
              everSucceeded: false,
              state: SubscriptionState.rejected,
            ),
          ),
          isTrue,
        );
      });

      test(
        'stops after a 410 once it has succeeded, and never after a 403',
        () {
          final fetched = now.subtract(const Duration(days: 30));
          expect(
            due(_row(lastFetchAt: fetched, state: SubscriptionState.ended)),
            isFalse,
          );
          expect(
            due(_row(lastFetchAt: fetched, state: SubscriptionState.rejected)),
            isTrue,
          );
        },
      );

      test('follows its interval once it has succeeded', () {
        expect(
          due(
            _row(
              lastFetchAt: now.subtract(const Duration(hours: 2)),
              refreshIntervalHours: 4,
            ),
          ),
          isFalse,
        );
      });
    });

    test('an ended subscription is never due', () {
      expect(
        due(
          _row(
            lastFetchAt: now.subtract(const Duration(days: 30)),
            state: SubscriptionState.ended,
          ),
        ),
        isFalse,
      );
    });

    test('a rejected one waits a day, even when its interval is shorter', () {
      DateTime ago(Duration age) => now.subtract(age);

      expect(
        due(
          _row(
            lastFetchAt: ago(const Duration(hours: 13)),
            state: SubscriptionState.rejected,
          ),
        ),
        isFalse,
      );
      expect(
        due(
          _row(
            lastFetchAt: ago(const Duration(hours: 25)),
            state: SubscriptionState.rejected,
          ),
        ),
        isTrue,
      );
      expect(
        due(
          _row(
            lastFetchAt: ago(const Duration(hours: 5)),
            state: SubscriptionState.rejected,
            refreshIntervalHours: 1,
          ),
        ),
        isFalse,
      );
    });

    test('a rejected one with a longer interval keeps that interval', () {
      expect(
        due(
          _row(
            lastFetchAt: now.subtract(const Duration(hours: 30)),
            state: SubscriptionState.rejected,
            refreshIntervalHours: 48,
          ),
        ),
        isFalse,
      );
    });

    test('a payment-required one keeps refreshing on schedule', () {
      expect(
        due(
          _row(
            lastFetchAt: now.subtract(const Duration(hours: 13)),
            state: SubscriptionState.paymentRequired,
          ),
        ),
        isTrue,
      );
    });
  });

  group('the scheduler', () {
    late AppDatabase db;
    late SubscriptionRepository subscriptions;
    late FakeSubscriptionTransport transport;
    late DateTime clock;

    setUp(() {
      db = AppDatabase.inMemory();
      subscriptions = SubscriptionRepository(db);
      clock = now;
    });

    tearDown(() => db.close());

    /// Both the refresher and the scheduler read [clock], so a test can move
    /// time on and sweep again. [through] replaces the transport the responses
    /// would have been queued in, for a test that needs its own.
    RefreshScheduler schedulerWith({
      List<FetchResponse> responses = const [],
      FakeSubscriptionTransport? through,
      Duration? fallbackInterval,
      Duration? Function() debugInterval = debugRefreshInterval,
      DeviceNetwork network = const UnknownDeviceNetwork(),
      RetryHolds? holds,
    }) {
      transport = through ?? FakeSubscriptionTransport(responses);
      return RefreshScheduler(
        subscriptions: subscriptions,
        refresher: SubscriptionRefresher(
          transport: transport,
          subscriptions: subscriptions,
          configs: ConfigRepository(
            db,
            ActiveConnection(FakeVpnService(), SettingsRepository(db)),
          ),
          settings: SettingsRepository(db),
          active: ActiveConnection(FakeVpnService(), SettingsRepository(db)),
          rules: RuleRepository(db),
          nowUtc: () => clock,
          isOffline: network.isOffline,
        ),
        network: network,
        holds: holds,
        nowUtc: () => clock,
        fallbackInterval: fallbackInterval ?? defaultRefreshInterval,
        debugInterval: debugInterval,
      );
    }

    test(
      'an overtaken update leaves the retry hold and unreadable entries alone',
      () async {
        const host = 'panel.example.com';
        final id =
            valueOf(
              await subscriptions.createSubscription('https://$host/sub'),
            ).providerId;
        final holds = RetryHolds();
        var requests = 0;
        final scheduler = schedulerWith(
          holds: holds,
          through: InterceptingSubscriptionTransport(
            [
              fetchResponse(200, body: '$oneServerLink\nhy://unreadable'),
              fetchResponse(410),
            ],
            host: host,
            onRequest: () async {
              if (++requests == 2) {
                valueOf(
                  await subscriptions.touchFetched(
                    id,
                    clock.add(const Duration(minutes: 1)),
                  ),
                );
              }
            },
          ),
        );
        valueOf(await scheduler.refreshNow(id));
        final entries = scheduler.refusedOf(id);
        expect(entries, isNotEmpty);
        final hold = (until: clock.add(const Duration(hours: 1)), status: 429);
        await holds.replace(id, hold, now: clock);
        expect(valueOf(await scheduler.refreshNow(id)).isOvertaken, isTrue);
        expect(scheduler.refusedOf(id), entries);
        expect(await holds.standing(id, now: clock), hold);
      },
    );

    test('fetches only the subscriptions whose interval has elapsed', () async {
      final recent =
          valueOf(
            await subscriptions.createSubscription(
              'https://recent.example.com/sub',
            ),
          ).providerId;
      final stale =
          valueOf(
            await subscriptions.createSubscription(
              'https://stale.example.com/sub',
            ),
          ).providerId;
      await subscriptions.applySuccess(recent, at: now);

      await schedulerWith(responses: [fetchResponse(200)]).refreshDueNow();

      expect(stale, isNot(recent));
      expect(transport.calls.map((c) => c.url.toString()), [
        'https://stale.example.com/sub',
      ]);
    });

    test('a due sweep fetches at the debug interval', () async {
      final id =
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/sub',
            ),
          ).providerId;
      await subscriptions.applySuccess(id, at: now);
      final scheduler = schedulerWith(
        debugInterval: shortDebugInterval,
        responses: [fetchResponse(200)],
      );

      await scheduler.refreshDueNow();
      expect(transport.calls, isEmpty);

      clock = now.add(debugInterval);
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(1));
    });

    test('sweeps past a provider whose refresh throws', () async {
      final first =
          valueOf(
            await subscriptions.createSubscription(
              'https://broken.example.com/sub',
            ),
          ).providerId;
      final second =
          valueOf(
            await subscriptions.createSubscription(
              'https://healthy.example.com/sub',
            ),
          ).providerId;

      await schedulerWith(
        through: ThrowingSubscriptionTransport([
          fetchResponse(200, body: 'vless://uuid@one.example.com:443#One'),
        ], throwingHost: 'broken.example.com'),
      ).refreshDueNow();

      expect(transport.calls.map((c) => c.url.host), ['healthy.example.com']);
      expect(
        await subscriptions.read(second).then((r) => r!.lastFetchAt),
        isNotNull,
      );
      expect(
        await subscriptions.read(first).then((r) => r!.lastFetchAt),
        isNull,
        reason: 'the thrower records nothing and comes due again',
      );
    });

    test('a manual refresh that meets a thrown error reports a failed '
        'fetch', () async {
      final id =
          valueOf(
            await subscriptions.createSubscription(
              'https://broken.example.com/sub',
            ),
          ).providerId;

      final result = await schedulerWith(
        through: ThrowingSubscriptionTransport([
          fetchResponse(200),
        ], throwingHost: 'broken.example.com'),
      ).refreshNow(id);

      expect(valueOf(result).failure, isNotNull);
    });

    test('tries a subscription with no servers after 1, 5, 15, 30 and 60 '
        'minutes, then hourly, and then follows its interval', () async {
      final providerId =
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/sub',
            ),
          ).providerId;
      final scheduler = schedulerWith(
        responses: [
          for (var failed = 0; failed < 7; failed++) fetchResponse(503),
          fetchResponse(200, body: 'vless://uuid@one.example.com:443#One'),
        ],
      );

      await scheduler.refreshDueNow();
      var calls = 1;
      expect(transport.calls, hasLength(calls));
      for (final minutes in [1, 5, 15, 30, 60, 60, 60]) {
        expect(
          subscriptions.noServersOf(providerId)!.nextTryAt,
          clock.add(Duration(minutes: minutes)),
        );
        clock = clock.add(Duration(minutes: minutes, seconds: -1));
        await scheduler.refreshDueNow();
        expect(transport.calls, hasLength(calls), reason: '$minutes');

        clock = clock.add(const Duration(seconds: 1));
        await scheduler.refreshDueNow();
        expect(transport.calls, hasLength(++calls), reason: '$minutes');
      }
      expect(subscriptions.noServersOf(providerId), isNull);

      clock = clock.add(const Duration(hours: 11, minutes: 59));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(calls));

      clock = clock.add(const Duration(minutes: 1));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(calls + 1));
    });

    test('reads the interval the user chose', () async {
      final providerId =
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/sub',
            ),
          ).providerId;
      final scheduler = schedulerWith(
        responses: [
          fetchResponse(200, body: 'vless://uuid@one.example.com:443#One'),
        ],
      );
      await scheduler.refreshNow(providerId);
      transport.calls.clear();
      await subscriptions.setRefreshInterval(providerId, RefreshInterval.hour4);

      clock = clock.add(const Duration(hours: 3, minutes: 59));
      await scheduler.refreshDueNow();
      expect(transport.calls, isEmpty);

      clock = clock.add(const Duration(minutes: 1));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(1));
    });

    test('holds a provider back for the Retry-After it was handed', () async {
      final providerId =
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/sub',
            ),
          ).providerId;
      await subscriptions.applySuccess(
        providerId,
        at: now.subtract(const Duration(days: 2)),
      );

      // A one-second fallback keeps the schedule from being the gate, so the
      // Retry-After is the only thing that can hold the next fetch back.
      final scheduler = schedulerWith(
        responses: [fetchResponse(429, retryAfter: const Duration(minutes: 5))],
        fallbackInterval: const Duration(seconds: 1),
      );

      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(1));

      clock = clock.add(const Duration(minutes: 1));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(1));

      clock = clock.add(const Duration(minutes: 5));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(2));
    });

    test('a manual refresh hands its outcome back to the caller', () async {
      final id =
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/sub',
            ),
          ).providerId;
      final scheduler = schedulerWith(
        responses: [
          fetchResponse(200, body: '$oneServerLink\nnonsense-not-a-link'),
        ],
      );

      expect(valueOf(await scheduler.refreshNow(id)).refused, hasLength(1));
    });

    test('a second sweep while one is in flight does not fetch again', () async {
      await subscriptions.createSubscription('https://panel.example.com/sub');

      final held = HeldSubscriptionTransport([
        fetchResponse(200, body: oneServerLink),
      ]);
      // Zero fallback keeps the row due after the first sweep, so a later call
      // would fetch again if the flag never cleared.
      final scheduler = schedulerWith(
        through: held,
        fallbackInterval: Duration.zero,
      );

      final first = scheduler.refreshDueNow();
      await held.entered.future;

      final second = scheduler.refreshDueNow();
      await pumpEventQueue();

      held.release();
      await first;
      await second;
      expect(held.calls, hasLength(1));

      await scheduler.refreshDueNow();
      expect(held.calls, hasLength(2));
    });

    test(
      'a manual refresh mid-sweep has the answer of the fetch that is open',
      () async {
        final id =
            valueOf(
              await subscriptions.createSubscription(
                'https://panel.example.com/sub',
              ),
            ).providerId;

        final held = HeldSubscriptionTransport([fetchResponse(200)]);
        final scheduler = schedulerWith(through: held);

        final sweep = scheduler.refreshDueNow();
        await held.entered.future;

        final manual = scheduler.refreshNow(id);

        held.release();
        await sweep;
        expect(held.calls, hasLength(1));
        expect(valueOf(await manual).refused, isEmpty);
      },
    );

    group('a subscription with no servers', () {
      const servers = 'vless://uuid@one.example.com:443#One';
      late _FakeNetwork network;

      setUp(() => network = _FakeNetwork());

      Future<int> stored([String host = 'panel']) async =>
          valueOf(
            await subscriptions.createSubscription(
              'https://$host.example.com/sub',
            ),
          ).providerId;

      /// The store answers on real time, so what a sweep nobody waits for does
      /// is given a moment to end.
      Future<void> settle() =>
          Future<void>.delayed(const Duration(milliseconds: 100));

      test('is tried when a network arrives, though its hour has not come, and '
          'one with servers is not', () async {
        final id = await stored();
        network.offline = true;
        final scheduler = schedulerWith(
          responses: [
            FetchResponse.failed(const TransportFailed(TransportFailure.dns)),
            fetchResponse(200, body: servers),
          ],
          network: network,
        );
        addTearDown(scheduler.stop);
        scheduler.start();
        await settle();
        final offline = subscriptions.noServersOf(id)!;
        expect(offline.reason, NoServersReason.offline);
        expect(offline.nextTryAt, isNull);

        network.arrive();
        await settle();
        expect(transport.calls, hasLength(2));
        expect(subscriptions.noServersOf(id), isNull);

        network.arrive();
        await settle();
        expect(transport.calls, hasLength(2));
      });

      test('is tried as soon as the app returns with a network that arrived '
          'while it was away', () async {
        final id = await stored();
        network.offline = true;
        final scheduler = schedulerWith(
          responses: [
            FetchResponse.failed(const TransportFailed(TransportFailure.dns)),
            fetchResponse(200, body: servers),
          ],
          network: network,
        );
        await scheduler.refreshNow(id);
        clock = clock.add(const Duration(seconds: 5));

        await scheduler.appReturned();
        expect(transport.calls, hasLength(1), reason: 'still no network');

        network.offline = false;
        await scheduler.appReturned();
        expect(transport.calls, hasLength(2));
        expect(subscriptions.noServersOf(id), isNull);
      });

      for (final (name, answer, calls) in [
        (
          'again when the network arrived under a try that reached nobody',
          FetchResponse.failed(const TransportFailed(TransportFailure.dns)),
          2,
        ),
        (
          'once when the provider answered over the network that arrived',
          fetchResponse(404),
          1,
        ),
      ]) {
        test('is tried $name', () async {
          final id = await stored();
          final held = HeldSubscriptionTransport([
            answer,
            fetchResponse(200, body: servers),
          ]);
          final scheduler = schedulerWith(through: held, network: network);
          addTearDown(scheduler.stop);
          final open = scheduler.refreshNow(id);
          await held.entered.future;
          scheduler.start();
          await settle();

          network.arrive();
          await settle();
          held.release();
          await open;
          await settle();

          expect(held.calls, hasLength(calls));
        });
      }

      test('is tried when the app returns, at most once a minute', () async {
        await stored();
        final scheduler = schedulerWith(responses: [fetchResponse(404)]);
        await scheduler.refreshDueNow();
        expect(transport.calls, hasLength(1));

        clock = clock.add(const Duration(seconds: 59));
        await scheduler.appReturned();
        expect(transport.calls, hasLength(1));

        clock = clock.add(const Duration(seconds: 1));
        await scheduler.appReturned();
        expect(transport.calls, hasLength(2));
      });

      test('is tried at once by a process that knows nothing of its last '
          'try', () async {
        final id = await stored();
        await schedulerWith(responses: [fetchResponse(503)]).refreshNow(id);
        subscriptions = SubscriptionRepository(db);

        await schedulerWith(responses: [fetchResponse(503)]).appReturned();

        expect(transport.calls, hasLength(1));
      });

      test(
        'starts the waits over when the person or the network asked',
        () async {
          final id = await stored();
          final scheduler = schedulerWith(responses: [fetchResponse(503)]);
          await scheduler.refreshDueNow();
          clock = clock.add(const Duration(minutes: 1));
          await scheduler.refreshDueNow();
          expect(subscriptions.noServersOf(id)!.scheduledTries, 1);

          await scheduler.refreshNow(id);

          expect(
            subscriptions.noServersOf(id)!.nextTryAt,
            clock.add(const Duration(minutes: 1)),
          );
        },
      );

      test('keeps to a Retry-After whoever asks but the person', () async {
        final id = await stored();
        final scheduler = schedulerWith(
          responses: [
            fetchResponse(429, retryAfter: const Duration(minutes: 20)),
          ],
          network: network,
        );
        addTearDown(scheduler.stop);
        scheduler.start();
        await settle();
        expect(
          subscriptions.noServersOf(id)!.nextTryAt,
          clock.add(const Duration(minutes: 20)),
        );

        clock = clock.add(const Duration(minutes: 19));
        network.arrive();
        await settle();
        await scheduler.appReturned();
        await scheduler.refreshDueNow();
        expect(transport.calls, hasLength(1));

        await scheduler.refreshNow(id);
        expect(transport.calls, hasLength(2));
      });

      test('says who is being fetched, whoever asked', () async {
        final id = await stored();
        final held = HeldSubscriptionTransport([fetchResponse(503)]);
        final scheduler = schedulerWith(through: held);

        final sweep = scheduler.refreshDueNow();
        await held.entered.future;
        expect(scheduler.trying.value, {id});

        held.release();
        await sweep;
        expect(scheduler.trying.value, isEmpty);
      });

      test('an open refresh that brings servers keeps its address', () async {
        final id = await stored();
        final held = HeldSubscriptionTransport([
          fetchResponse(
            200,
            body: servers,
            headers: const {'profile-title': 'Old panel'},
          ),
          fetchResponse(404),
        ]);
        final scheduler = schedulerWith(through: held);
        final first = scheduler.refreshNow(id);
        await held.entered.future;

        final changed = scheduler.changeAddress(
          id,
          () => subscriptions.replaceAddress(id, 'https://new.example.com/sub'),
        );
        await pumpEventQueue();
        expect(
          await subscriptions.subscriptionUrl(id),
          'https://panel.example.com/sub',
          reason: 'the open fetch still writes under the address it asked',
        );
        held.release();
        await first;
        expect(valueOf(await changed), isA<HasServers>());
        final second = await scheduler.refreshNow(id);

        expect(held.calls.map((call) => call.url.host), [
          'panel.example.com',
          'panel.example.com',
        ]);
        expect(valueOf(second).noServers!.reason, NoServersReason.refused);
      });

      test(
        'asked for while its address is being written, is fetched at the new '
        'one',
        () async {
          final id = await stored();
          final scheduler = schedulerWith(responses: [fetchResponse(404)]);
          final writing = Completer<void>();

          final changed = scheduler.changeAddress(id, () async {
            await writing.future;
            return subscriptions.replaceAddress(
              id,
              'https://new.example.com/sub',
            );
          });
          final fetch = scheduler.refreshNow(id);
          await pumpEventQueue();
          expect(transport.calls, isEmpty);
          writing.complete();
          await changed;
          await fetch;

          expect(transport.calls.single.url.host, 'new.example.com');
        },
      );

      test('a new address is not held by what the old one asked', () async {
        final id = await stored();
        final scheduler = schedulerWith(
          responses: [
            fetchResponse(429, retryAfter: const Duration(minutes: 20)),
          ],
        );
        await scheduler.refreshNow(id);
        await scheduler.changeAddress(
          id,
          () => subscriptions.replaceAddress(id, 'https://new.example.com/sub'),
        );

        await scheduler.appReturned();

        expect(transport.calls, hasLength(2));
      });

      test('keeps to a Retry-After after a restart, and says why and until '
          'when', () async {
        final id = await stored();
        final folder = Directory.systemTemp.createTempSync('glitch_holds');
        addTearDown(() => folder.deleteSync(recursive: true));
        RetryHolds holds() => RetryHolds(directory: () async => folder);
        await schedulerWith(
          responses: [
            fetchResponse(429, retryAfter: const Duration(minutes: 20)),
          ],
          holds: holds(),
        ).refreshNow(id);
        final until = clock.add(const Duration(minutes: 20));

        subscriptions = SubscriptionRepository(db);
        clock = clock.add(const Duration(minutes: 5));
        final shown = subscriptions.watchAll().firstWhere(
          (all) => all.single.noServers != null,
        );
        final reopened = schedulerWith(
          responses: [fetchResponse(200, body: servers)],
          holds: holds(),
        );
        addTearDown(reopened.stop);
        reopened.start();

        final waiting = (await shown).single.noServers!;
        expect(waiting.reason, NoServersReason.providerDown);
        expect(waiting.failure!.status, 429);
        expect(waiting.nextTryAt, until);
        expect(transport.calls, isEmpty);

        await settle();
        clock = until;
        await reopened.refreshDueNow();
        expect(transport.calls, hasLength(1));
      });

      test('an answer too large is asked again in a day or by the person, '
          'after a restart too', () async {
        final id = await stored();
        final folder = Directory.systemTemp.createTempSync('glitch_holds');
        addTearDown(() => folder.deleteSync(recursive: true));
        RetryHolds holds() => RetryHolds(directory: () async => folder);
        final tooLarge = FetchResponse.failed(const AnswerTooLarge());
        await schedulerWith(
          responses: [tooLarge],
          holds: holds(),
        ).refreshDueNow();
        final until = clock.add(rejectedRetryInterval);
        expect(subscriptions.noServersOf(id)!.nextTryAt, until);

        subscriptions = SubscriptionRepository(db);
        final reopened = schedulerWith(
          responses: [tooLarge],
          holds: holds(),
          network: network,
        );
        addTearDown(reopened.stop);
        reopened.start();
        await settle();
        network.arrive();
        await settle();
        clock = until.subtract(const Duration(seconds: 1));
        await reopened.appReturned();
        await reopened.refreshDueNow();
        expect(transport.calls, isEmpty);
        final told = subscriptions.noServersOf(id)!;
        expect(told.reason, NoServersReason.unreachable);
        expect(told.nextTryAt, until);

        await reopened.refreshNow(id);
        expect(transport.calls, hasLength(1));
        clock = clock.add(rejectedRetryInterval);
        await reopened.refreshDueNow();
        expect(transport.calls, hasLength(2));
      });

      test('a try that reached nobody leaves the Retry-After standing, and an '
          'answer replaces it', () async {
        final id = await stored();
        final scheduler = schedulerWith(
          responses: [
            fetchResponse(429, retryAfter: const Duration(minutes: 20)),
            FetchResponse.failed(const TransportFailed(TransportFailure.dns)),
            fetchResponse(404),
          ],
        );
        await scheduler.refreshNow(id);
        final until = clock.add(const Duration(minutes: 20));

        clock = clock.add(const Duration(minutes: 1));
        await scheduler.refreshNow(id);
        expect(subscriptions.noServersOf(id)!.nextTryAt, until);

        await scheduler.refreshNow(id);
        final next = subscriptions.noServersOf(id)!.nextTryAt!;
        expect(next, clock.add(const Duration(minutes: 1)));
        clock = next;
        await scheduler.refreshDueNow();
        expect(transport.calls, hasLength(4));
      });

      test(
        'a sweep under way does not ask again one that was answered while it '
        'waited for another',
        () async {
          await stored('slow');
          final other = await stored('other');
          final held = _HeldHostTransport([
            fetchResponse(404),
            fetchResponse(429, retryAfter: const Duration(minutes: 20)),
          ], heldHost: 'slow.example.com');
          final scheduler = schedulerWith(through: held);

          final sweep = scheduler.refreshDueNow();
          await held.entered.future;
          await scheduler.refreshNow(other);
          clock = clock.add(const Duration(minutes: 2));
          held.release();
          await sweep;

          expect(
            held.calls.where((call) => call.url.host == 'other.example.com'),
            hasLength(1),
          );
        },
      );
    });
  });

  group('the scheduler on its timer', () {
    final start = DateTime.utc(2026, 8, 8, 12);

    void run(
      void Function(
        FakeAsync async,
        RefreshScheduler scheduler,
        _CountingRefresher refresher,
      )
      body, {
      Duration? Function() debugInterval = debugRefreshInterval,
    }) {
      fakeAsync((async) {
        final container = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(
              () => async.getClock(start).now().toUtc(),
            ),
          ],
        );
        addTearDown(container.dispose);
        final refresher = _CountingRefresher();
        final scheduler = RefreshScheduler(
          subscriptions: _FakeSubscriptions(),
          refresher: refresher,
          nowUtc: container.read(clockProvider),
          debugInterval: debugInterval,
        );
        body(async, scheduler, refresher);
        scheduler.stop();
      });
    }

    test('start sweeps at once, then on every tick', () {
      run((async, scheduler, refresher) {
        scheduler.start();
        async.flushMicrotasks();
        expect(refresher.refreshes, 1);

        async.elapse(defaultSchedulerTick);
        expect(refresher.refreshes, 2);

        async.elapse(defaultSchedulerTick);
        expect(refresher.refreshes, 3);
      });
    });

    test('the timer ticks at half the debug interval', () {
      run((async, scheduler, refresher) {
        scheduler.start();
        async.flushMicrotasks();
        const oneSecond = Duration(seconds: 1);
        async.elapse(debugInterval ~/ 2 - oneSecond);
        expect(refresher.refreshes, 1);

        async.elapse(oneSecond);
        expect(refresher.refreshes, 2);
      }, debugInterval: shortDebugInterval);
    });

    test('stop ends the timer', () {
      run((async, scheduler, refresher) {
        scheduler.start();
        async.flushMicrotasks();
        scheduler.stop();

        async.elapse(const Duration(hours: 2));
        expect(refresher.refreshes, 1);
      });
    });

    test('start again after stop resumes the ticks', () {
      run((async, scheduler, refresher) {
        scheduler.start();
        scheduler.stop();
        async.flushMicrotasks();
        final before = refresher.refreshes;

        scheduler.start();
        async.elapse(defaultSchedulerTick);
        expect(refresher.refreshes, greaterThan(before));
      });
    });

    group('waiting for the next try', () {
      void waiting(
        void Function(
          FakeAsync async,
          RefreshScheduler scheduler,
          _EmptySubscriptions subscriptions,
          _RefusingRefresher refresher,
        )
        body, {
        DeviceNetwork network = const UnknownDeviceNetwork(),
      }) {
        fakeAsync((async) {
          final clock = async.getClock(start);
          DateTime nowUtc() => clock.now().toUtc();
          final subscriptions = _EmptySubscriptions();
          final refresher = _RefusingRefresher(subscriptions, nowUtc);
          final scheduler = RefreshScheduler(
            subscriptions: subscriptions,
            refresher: refresher,
            nowUtc: nowUtc,
            network: network,
          );
          body(async, scheduler, subscriptions, refresher);
          scheduler.stop();
        });
      }

      test('is not lost when the app is hidden and opened again', () {
        waiting((async, scheduler, subscriptions, refresher) {
          subscriptions.rows[1] = (lastTry: null, noServers: null);
          scheduler.start();
          async.elapse(const Duration(seconds: 20));
          expect(refresher.tried, [1]);

          scheduler.stop();
          async.elapse(const Duration(seconds: 10));
          scheduler.start();
          async.elapse(const Duration(seconds: 29));
          expect(refresher.tried, [1]);

          async.elapse(const Duration(seconds: 3));
          expect(refresher.tried, [1, 1]);
        });
      });

      test('is not lost when the subscription whose hour was nearer is '
          'deleted', () {
        waiting((async, scheduler, subscriptions, refresher) {
          subscriptions.rows[1] = (lastTry: null, noServers: null);
          scheduler.start();
          async.elapse(const Duration(seconds: 30));
          subscriptions.rows[2] = (lastTry: null, noServers: null);
          scheduler.refreshNow(2);
          async.flushMicrotasks();
          subscriptions.rows.remove(1);

          async.elapse(const Duration(seconds: 62));

          expect(refresher.tried, [1, 2, 2]);
        });
      });

      test('is not lost while the try of another one hangs', () {
        waiting((async, scheduler, subscriptions, refresher) {
          subscriptions.rows[1] = (lastTry: null, noServers: null);
          scheduler.start();
          async.elapse(const Duration(seconds: 40));
          subscriptions.rows[2] = (lastTry: null, noServers: null);
          scheduler.refreshNow(2);
          async.flushMicrotasks();
          refresher.hanging.add(1);

          async.elapse(const Duration(seconds: 62));

          expect(refresher.tried, [1, 2, 1, 2]);
        });
      });

      test('a network that comes and goes brings one round of tries at a '
          'time, the last arrival included', () {
        final network = _FakeNetwork();
        waiting((async, scheduler, subscriptions, refresher) {
          subscriptions.rows[1] = (lastTry: null, noServers: null);
          subscriptions.rows[2] = (lastTry: null, noServers: null);
          scheduler.start();
          async.elapse(const Duration(seconds: 20));
          refresher.tried.clear();

          for (var arrival = 0; arrival < 3; arrival++) {
            network.arrive();
            async.elapse(const Duration(seconds: 1));
          }
          expect(refresher.tried, [1, 2]);

          async.elapse(arrivalRetryInterval);
          expect(refresher.tried, [1, 2, 1, 2]);

          async.elapse(arrivalRetryInterval);
          expect(refresher.tried, [1, 2, 1, 2]);
        }, network: network);
      });
    });
  });
}

/// Holds the fetches of [heldHost] until [release] and answers the rest.
class _HeldHostTransport extends FakeSubscriptionTransport {
  _HeldHostTransport(super.responses, {required this.heldHost});

  final String heldHost;
  final Completer<void> _hold = Completer<void>();
  final Completer<void> entered = Completer<void>();

  void release() => _hold.complete();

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
    final answer = super.get(
      url,
      owner: owner,
      etag: etag,
      lastModified: lastModified,
      hwid: hwid,
      letThrough: letThrough,
    );
    if (url.host == heldHost) {
      if (!entered.isCompleted) entered.complete();
      await _hold.future;
    }
    return answer;
  }
}

/// Subscriptions with no servers, whose every try is refused.
class _EmptySubscriptions implements SubscriptionRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  final Map<int, ({DateTime? lastTry, NoServers? noServers})> rows = {};

  @override
  Future<List<Subscription>> withoutServers() async => [
    for (final id in rows.keys) (await read(id))!,
  ];

  @override
  NoServers? noServersOf(int providerId) => rows[providerId]?.noServers;

  @override
  Stream<List<SubscriptionWithProvider>> watchAll() => Stream.value([
    for (final id in rows.keys)
      SubscriptionWithProvider(
        providerId: id,
        providerName: 'Panel',
        state: SubscriptionState.transient,
        hideTraffic: false,
        insecure: false,
        subscriptionScheme: 'https',
        subscriptionHost: 'panel.example.com',
        announceEnabled: true,
      ),
  ]);

  @override
  Future<Subscription?> read(int providerId) async =>
      switch (rows[providerId]) {
        null => null,
        final row => _row(
          lastFetchAt: row.lastTry,
          everSucceeded: false,
        ).copyWith(providerId: providerId),
      };
}

class _RefusingRefresher implements SubscriptionRefresher {
  _RefusingRefresher(this.subscriptions, this.nowUtc);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  final _EmptySubscriptions subscriptions;
  final DateTime Function() nowUtc;
  final List<int> tried = [];

  /// The providers whose tries never end.
  final Set<int> hanging = {};

  @override
  Future<Result<RefreshOutcome, RepositoryFailure>> refresh(
    int providerId, {
    bool background = false,
    int scheduledTries = 0,
    RetryHold? held,
    FetchLeave? letThrough,
    ServerSearch? throughItsServers,
  }) async {
    tried.add(providerId);
    if (hanging.contains(providerId)) await Completer<void>().future;
    final now = nowUtc();
    subscriptions.rows[providerId] = (
      lastTry: now,
      noServers: NoServers(
        NoServersReason.refused,
        nextTryAt: nextNoServersTry(now, scheduledTries: scheduledTries),
        scheduledTries: scheduledTries,
      ),
    );
    return Ok(RefreshOutcome(providerId: providerId));
  }
}

class _FakeNetwork implements DeviceNetwork {
  final _arrivals = StreamController<void>.broadcast(sync: true);
  bool offline = false;

  void arrive() {
    offline = false;
    _arrivals.add(null);
  }

  @override
  Future<bool> isOffline() async => offline;

  @override
  Stream<void> get arrivals => _arrivals.stream;

  @override
  Stream<bool> get offlineChanges => const Stream.empty();
}

class _FakeSubscriptions implements SubscriptionRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<List<Subscription>> withoutServers() async => const [];

  @override
  NoServers? noServersOf(int providerId) => null;

  @override
  Stream<List<SubscriptionWithProvider>> watchAll() => Stream.value([
    const SubscriptionWithProvider(
      providerId: 1,
      providerName: 'Panel',
      state: SubscriptionState.ok,
      hideTraffic: false,
      insecure: false,
      subscriptionScheme: 'https',
      subscriptionHost: 'panel.example.com',
      announceEnabled: true,
    ),
  ]);

  @override
  Future<Subscription?> read(int providerId) async => _row();
}

class _CountingRefresher implements SubscriptionRefresher {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  int refreshes = 0;

  @override
  Future<Result<RefreshOutcome, RepositoryFailure>> refresh(
    int providerId, {
    bool background = false,
    int scheduledTries = 0,
    RetryHold? held,
    FetchLeave? letThrough,
    ServerSearch? throughItsServers,
  }) async {
    refreshes++;
    return Ok(RefreshOutcome(providerId: providerId));
  }
}
