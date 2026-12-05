// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/time/clock.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/refresh_scheduler.dart';
import 'package:glitch_vpn/data/net/subscription_client.dart';
import 'package:glitch_vpn/data/net/subscription_refresh_interval.dart';
import 'package:glitch_vpn/data/net/subscription_refresher.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';

import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/results.dart';
import '../../support/stored_notices.dart';

Subscription _row({
  DateTime? lastFetchAt,
  int? updateIntervalHours,
  int? refreshIntervalHours,
  bool everSucceeded = true,
  SubscriptionState state = SubscriptionState.ok,
}) => Subscription(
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

  bool due(Subscription row) =>
      refreshDue(row, now, fallbackInterval: fallback);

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
            now.subtract(const Duration(seconds: 1)),
            fallbackInterval: fallback,
            debugInterval: shortDebugInterval,
          ),
          isFalse,
        );
        expect(
          refreshDue(
            subscription,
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
        ),
        notices: NoticeRepository(db, clock: () => clock),
        nowUtc: () => clock,
        fallbackInterval: fallbackInterval ?? defaultRefreshInterval,
        debugInterval: debugInterval,
      );
    }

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

    test('retries a never-fetched subscription hourly, then follows its '
        'interval', () async {
      final providerId =
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/sub',
            ),
          ).providerId;
      final scheduler = schedulerWith(
        responses: [
          fetchResponse(503),
          fetchResponse(503),
          fetchResponse(200, body: 'vless://uuid@one.example.com:443#One'),
        ],
      );

      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(1));

      clock = clock.add(const Duration(minutes: 59));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(1));

      clock = clock.add(const Duration(minutes: 1));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(2));

      clock = clock.add(const Duration(hours: 1));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(3));
      expect((await subscriptions.read(providerId))!.lastSuccessAt, isNotNull);

      clock = clock.add(const Duration(hours: 11, minutes: 59));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(3));

      clock = clock.add(const Duration(minutes: 1));
      await scheduler.refreshDueNow();
      expect(transport.calls, hasLength(4));
    });

    test('reads the interval the user chose', () async {
      final providerId =
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/sub',
            ),
          ).providerId;
      await subscriptions.applySuccess(providerId, at: now);
      await subscriptions.setRefreshInterval(providerId, RefreshInterval.hour4);
      final scheduler = schedulerWith(responses: [fetchResponse(200)]);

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

    test('a manual refresh mid-sweep does not fetch again', () async {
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

      final manual = await scheduler.refreshNow(id);

      held.release();
      await sweep;
      expect(held.calls, hasLength(1));
      expect(valueOf(manual).refused, isEmpty);
    });

    group('the end of a subscription', () {
      setUp(() async {
        await subscriptions.createSubscription('https://panel.example.com/sub');
      });

      FetchResponse expiring(DateTime end) => fetchResponse(
        200,
        body: oneServerLink,
        headers: {
          'subscription-userinfo':
              'upload=0; download=0; total=0; '
              'expire=${end.millisecondsSinceEpoch ~/ 1000}',
        },
      );

      /// Ticks every [step] from [now] for [span], the expiry each fetch sees
      /// being [expiryAt] of the moment it is made.
      Future<List<NoticeKind>> run({
        required Duration span,
        required DateTime Function(DateTime at) expiryAt,
        Duration step = const Duration(hours: 12),
      }) async {
        final moments = [
          for (var t = Duration.zero; t <= span; t += step) now.add(t),
        ];
        final scheduler = schedulerWith(
          responses: [for (final at in moments) expiring(expiryAt(at))],
        );
        for (final at in moments) {
          clock = at;
          await scheduler.refreshDueNow();
        }
        return [for (final n in await storedNotices(db)) n.kind];
      }

      test(
        'a monthly plan notes 3 days, 1 day and the end once each',
        () async {
          final end = now.add(const Duration(days: 30));

          expect(
            await run(span: const Duration(days: 31), expiryAt: (_) => end),
            [
              NoticeKind.subscriptionEnding,
              NoticeKind.subscriptionEnding,
              NoticeKind.subscriptionEnded,
            ],
          );
        },
      );

      test(
        'a plan added 2 days before its end notes 1 day and the end',
        () async {
          final end = now.add(const Duration(days: 2));

          expect(
            await run(span: const Duration(days: 3), expiryAt: (_) => end),
            [NoticeKind.subscriptionEnding, NoticeKind.subscriptionEnded],
          );
        },
      );

      for (final ahead in const [
        Duration(days: 1, seconds: 1),
        Duration(days: 1, hours: 12),
        Duration(hours: 24),
      ]) {
        test('a daily-renewing plan, $ahead ahead, notes nothing', () async {
          expect(
            await run(
              span: const Duration(days: 6),
              expiryAt: (at) => at.add(ahead),
            ),
            isEmpty,
          );
        });
      }

      test('a plan renewed on the tick its 1-day threshold falls on notes '
          'nothing', () async {
        final end = now.add(const Duration(days: 10));
        final renewed = end.add(const Duration(days: 30));
        final scheduler = schedulerWith(
          responses: [expiring(end), expiring(renewed)],
        );
        await scheduler.refreshDueNow();

        clock = end.subtract(const Duration(days: 1));
        await scheduler.refreshDueNow();

        expect(await storedNotices(db), isEmpty);
      });
    });
  });

  group('the scheduler on its timer', () {
    final start = DateTime.utc(2026, 8, 8, 12);

    void run(
      void Function(
        FakeAsync async,
        RefreshScheduler scheduler,
        _CountingRefresher refresher,
        _CountingNotices notices,
      )
      body, {
      DateTime? expiresAt,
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
        final notices = _CountingNotices();
        final scheduler = RefreshScheduler(
          subscriptions: _FakeSubscriptions(expiresAt),
          refresher: refresher,
          notices: notices,
          nowUtc: container.read(clockProvider),
          debugInterval: debugInterval,
        );
        body(async, scheduler, refresher, notices);
        scheduler.stop();
      });
    }

    test('start sweeps at once, then on every tick', () {
      run((async, scheduler, refresher, notices) {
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
      run((async, scheduler, refresher, notices) {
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
      run((async, scheduler, refresher, notices) {
        scheduler.start();
        async.flushMicrotasks();
        scheduler.stop();

        async.elapse(const Duration(hours: 2));
        expect(refresher.refreshes, 1);
      });
    });

    test('start again after stop resumes the ticks', () {
      run((async, scheduler, refresher, notices) {
        scheduler.start();
        scheduler.stop();
        async.flushMicrotasks();
        final before = refresher.refreshes;

        scheduler.start();
        async.elapse(defaultSchedulerTick);
        expect(refresher.refreshes, greaterThan(before));
      });
    });

    test('judges an expiry on every tick', () {
      run((async, scheduler, refresher, notices) {
        scheduler.start();
        async.flushMicrotasks();
        async.elapse(defaultSchedulerTick);

        expect(notices.judged, [start, start.add(defaultSchedulerTick)]);
      }, expiresAt: start.add(const Duration(days: 2)));
    });

    test('judges no subscription that has no expiry', () {
      run((async, scheduler, refresher, notices) {
        scheduler.start();
        async.flushMicrotasks();

        expect(notices.judged, isEmpty);
      });
    });
  });
}

class _FakeSubscriptions implements SubscriptionRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  _FakeSubscriptions(this.expiresAt);

  final DateTime? expiresAt;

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
  Future<Subscription?> read(int providerId) async =>
      _row().copyWith(expiresAt: Value(expiresAt));
}

class _CountingRefresher implements SubscriptionRefresher {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  int refreshes = 0;

  @override
  Future<Result<RefreshOutcome, RepositoryFailure>> refresh(
    int providerId, {
    bool background = false,
  }) async {
    refreshes++;
    return const Ok(RefreshOutcome());
  }
}

class _CountingNotices implements NoticeRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  final judged = <DateTime>[];

  @override
  Future<Result<void, RepositoryFailure>> recordEnding(
    int providerId, {
    required DateTime now,
  }) async {
    judged.add(now);
    return const Ok(null);
  }
}
