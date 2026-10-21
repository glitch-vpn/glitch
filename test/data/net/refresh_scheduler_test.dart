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
  SubscriptionState state = SubscriptionState.ok,
  DateTime? rejectedSince,
}) => Subscription(
  providerId: 1,
  url: 'https://panel.example.com/sub',
  state: state,
  hideTraffic: false,
  announceEnabled: true,
  lastFetchAt: lastFetchAt,
  updateIntervalHours: updateIntervalHours,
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

    test('a rejected one refreshes until the retry window is spent', () {
      expect(
        due(
          _row(
            lastFetchAt: now.subtract(const Duration(hours: 13)),
            state: SubscriptionState.rejected,
            rejectedSince: now.subtract(const Duration(days: 2)),
          ),
        ),
        isTrue,
      );
      expect(
        due(
          _row(
            lastFetchAt: now.subtract(const Duration(hours: 13)),
            state: SubscriptionState.rejected,
            rejectedSince: now.subtract(const Duration(days: 4)),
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

    test('holds a provider back for the Retry-After it was handed', () async {
      await subscriptions.createSubscription('https://panel.example.com/sub');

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

      final held = HeldSubscriptionTransport([fetchResponse(200)]);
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
