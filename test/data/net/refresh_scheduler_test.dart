// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/refresh_scheduler.dart';
import 'package:glitch_vpn/data/net/subscription_client.dart';
import 'package:glitch_vpn/data/net/subscription_refresher.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';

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
  DateTime? rejectedSince,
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
  rejectedSince: rejectedSince,
);

void main() {
  final now = DateTime.utc(2026, 8, 8, 12);
  const fallback = defaultRefreshInterval;

  bool due(Subscription row) =>
      refreshDue(row, now, fallbackInterval: fallback);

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
              rejectedSince: now.subtract(const Duration(days: 10)),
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
            due(
              _row(
                lastFetchAt: fetched,
                state: SubscriptionState.rejected,
                rejectedSince: now.subtract(const Duration(days: 10)),
              ),
            ),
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

    test('a rejected one is still due after weeks of refusals', () {
      expect(
        due(
          _row(
            lastFetchAt: now.subtract(const Duration(days: 2)),
            state: SubscriptionState.rejected,
            rejectedSince: now.subtract(const Duration(days: 60)),
          ),
        ),
        isTrue,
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
        nowUtc: () => clock,
        fallbackInterval: fallbackInterval ?? defaultRefreshInterval,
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
  });
}
