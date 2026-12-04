// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';

import '../../support/console.dart';
import '../../support/results.dart';
import '../../support/stored_notices.dart';

const _url = 'https://panel.example.com/sub/token';

void main() {
  late AppDatabase db;
  late SubscriptionRepository repository;

  setUp(() {
    db = AppDatabase.inMemory();
    repository = SubscriptionRepository(db);
  });

  tearDown(() => db.close());

  Future<int> create([String url = _url]) async =>
      valueOf(await repository.createSubscription(url)).providerId;

  group('creating one', () {
    test('adds a subscription group and its row together', () async {
      final providerId = await create();

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle();
      expect(provider.kind, ProviderKind.subscription);

      final subscription = await repository.read(providerId);
      expect(subscription!.url, _url);
      expect(subscription.state, SubscriptionState.ok);
      expect(subscription.lastFetchAt, isNull);
    });

    test('names the group after the host until a fetch retitles it', () async {
      final providerId = await create();

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle();
      expect(provider.name, 'panel.example.com');
    });

    test('refuses an address with no host and stores nothing', () async {
      final result = await repository.createSubscription('not a url');

      expect(failureOf(result), isA<SubscriptionUrlInvalid>());
      expect(await db.select(db.providers).get(), hasLength(1));
      expect(await db.select(db.subscriptions).get(), isEmpty);
    });

    test('the refusal repeats nothing of the address', () async {
      final failure = failureOf(
        await repository.createSubscription('token@secret'),
      );

      expect('$failure', isNot(contains('secret')));
    });

    test('refuses a scheme the app will not dial', () async {
      for (final address in const [
        'ftp://panel.example.com/sub',
        'ws://panel.example.com/sub',
        'file://host/share/servers.txt',
        'javascript://panel.example.com/%0afetch(1)',
      ]) {
        expect(
          failureOf(await repository.createSubscription(address)),
          isA<UrlSchemeUnsupported>(),
          reason: '$address was taken',
        );
      }
      expect(await db.select(db.subscriptions).get(), isEmpty);
    });

    test('refuses a scheme carrying no host at all', () async {
      for (final address in const [
        'file:///etc/passwd',
        'data:text/plain;base64,dmxlc3M6Ly8=',
        'javascript:fetch("http://evil.example")',
      ]) {
        expect(
          failureOf(await repository.createSubscription(address)),
          isA<SubscriptionUrlInvalid>(),
          reason: '$address was taken',
        );
      }
      expect(await db.select(db.subscriptions).get(), isEmpty);
    });

    test('the scheme refusal repeats nothing of the address', () async {
      final failure = failureOf(
        await repository.createSubscription('ftp://user:secret@panel.example'),
      );

      expect('$failure', isNot(contains('secret')));
      expect('$failure', isNot(contains('panel.example')));
    });

    test('takes plain http as well as https', () async {
      expect(
        await repository.createSubscription('http://panel.example.com/sub'),
        isA<Ok<Subscription, RepositoryFailure>>(),
      );
    });
  });

  group('a successful fetch', () {
    test('records what the response carried', () async {
      final providerId = await create();
      final at = DateTime(2026, 8, 5, 12);

      final result = await repository.applySuccess(
        providerId,
        at: at,
        etag: 'W/"abc"',
        lastModified: 'Wed, 05 Aug 2026 10:00:00 GMT',
        title: 'Remote',
        supportUrl: 'https://t.me/support',
        updateIntervalHours: 12,
        trafficUp: 10,
        trafficDown: 20,
        trafficTotal: 100,
        expiresAt: DateTime(2026, 9, 1),
        hideTraffic: true,
      );

      expect(result, isA<Ok<void, RepositoryFailure>>());

      final row = (await repository.read(providerId))!;
      expect(row.state, SubscriptionState.ok);
      expect(row.lastFetchAt, at);
      expect(row.lastSuccessAt, at);
      expect(row.etag, 'W/"abc"');
      expect(row.updateIntervalHours, 12);
      expect(row.trafficTotal, 100);
      expect(row.hideTraffic, isTrue);
    });

    test('retitles the group when a title arrives', () async {
      final providerId = await create();

      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        title: 'Remote',
      );

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle();
      expect(provider.name, 'Remote');
    });

    test('keeps the title the last response gave when none comes', () async {
      final providerId = await create();
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        title: 'Remote',
      );

      await repository.applySuccess(providerId, at: DateTime(2026, 8, 6));

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle();
      expect(provider.name, 'Remote');
    });

    test('un-sets a header that stopped arriving', () async {
      final providerId = await create();
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        etag: 'W/"abc"',
        trafficTotal: 100,
        expiresAt: DateTime(2026, 9, 1),
        hideTraffic: true,
      );

      await repository.applySuccess(providerId, at: DateTime(2026, 8, 6));

      final row = (await repository.read(providerId))!;
      expect(row.etag, isNull);
      expect(row.trafficTotal, isNull);
      expect(row.expiresAt, isNull);
      expect(row.hideTraffic, isFalse);
    });

    Future<List<Notice>> notices(int providerId) =>
        storedNotices(db, providerId: providerId);

    test(
      'records the announcement as a notice, the next one after it',
      () async {
        final providerId = await create();
        await repository.applySuccess(
          providerId,
          at: DateTime(2026, 8, 5),
          announce: 'First',
        );
        await repository.applySuccess(
          providerId,
          at: DateTime(2026, 8, 6),
          announce: 'Second',
        );

        final recorded = await notices(providerId);
        expect(recorded.map((n) => n.body), ['First', 'Second']);
        expect(recorded.map((n) => n.arrivedAt), [
          DateTime(2026, 8, 5),
          DateTime(2026, 8, 6),
        ]);
        expect(recorded.map((n) => n.withdrawnAt), [
          DateTime(2026, 8, 6),
          isNull,
        ]);

        await repository.applySuccess(providerId, at: DateTime(2026, 8, 7));
        expect(
          (await notices(providerId)).last.withdrawnAt,
          DateTime(2026, 8, 7),
        );
      },
    );

    test('keeps the announcement through a 304', () async {
      final providerId = await create();
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        announce: 'First',
      );

      await repository.touchFetched(providerId, DateTime(2026, 8, 6));

      expect((await notices(providerId)).single.withdrawnAt, isNull);
    });

    test('the same text again adds nothing', () async {
      final providerId = await create();
      for (final day in [5, 6]) {
        await repository.applySuccess(
          providerId,
          at: DateTime(2026, 8, day),
          announce: 'First',
        );
      }

      expect(await notices(providerId), hasLength(1));
    });

    test('the announcement is on by default and its switch is the '
        "user's alone", () async {
      final providerId = await create();
      expect(
        (await repository.watchAll().first).single.announceEnabled,
        isTrue,
      );

      await repository.setAnnounceEnabled(providerId, enabled: false);
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        announce: 'Hello',
      );

      expect(
        (await repository.watchAll().first).single.announceEnabled,
        isFalse,
      );
      expect((await notices(providerId)).single.body, 'Hello');
    });

    test('keeps 300 characters whole', () async {
      final providerId = await create();
      final text = 'a' * Subscriptions.announceLimit;
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        announce: text,
      );

      expect((await notices(providerId)).single.body, text);
    });

    test('a 402 notes the end, and a later answer that is not one lets it '
        'be noted again', () async {
      final providerId = await create();
      Future<List<Notice>> ended() async => [
        for (final n in await notices(providerId))
          if (n.kind == NoticeKind.subscriptionEnded) n,
      ];

      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        paymentRequired: true,
      );
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 6),
        paymentRequired: true,
      );
      expect(await ended(), hasLength(1));

      await repository.touchFetched(providerId, DateTime(2026, 8, 7));
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 8),
        paymentRequired: true,
      );

      final recorded = await ended();
      expect(recorded, hasLength(2));
      expect(recorded.first.withdrawnAt, DateTime(2026, 8, 7));
      expect(recorded.last.withdrawnAt, isNull);
    });

    test('a success ends a run of refused updates', () async {
      final providerId = await create();
      await NoticeRepository(db).recordUpdateRefused(
        providerId,
        statusCode: 403,
        at: DateTime(2026, 8, 5),
      );

      await repository.applySuccess(providerId, at: DateTime(2026, 8, 6));

      expect(
        (await notices(providerId)).single.withdrawnAt,
        DateTime(2026, 8, 6),
      );
    });

    group('the expiry the notices judge against', () {
      Future<DateTime?> seen(int providerId) async =>
          (await repository.read(providerId))!.expiresAtSeenAt;

      test('is judged from the first response that names it', () async {
        final providerId = await create();
        await repository.applySuccess(
          providerId,
          at: DateTime(2026, 8, 5),
          expiresAt: DateTime.utc(2026, 8, 6),
        );

        expect(await seen(providerId), DateTime(2026, 8, 5));
      });

      test(
        'starts over when the expiry moves, and not when it stands',
        () async {
          final providerId = await create();
          await repository.applySuccess(
            providerId,
            at: DateTime(2026, 8, 5),
            expiresAt: DateTime.utc(2026, 9, 1),
          );
          await repository.applySuccess(
            providerId,
            at: DateTime(2026, 8, 6),
            expiresAt: DateTime.utc(2026, 9, 1),
          );
          expect(await seen(providerId), DateTime(2026, 8, 5));

          await repository.applySuccess(
            providerId,
            at: DateTime(2026, 8, 7),
            expiresAt: DateTime.utc(2026, 10, 1),
          );
          expect(await seen(providerId), DateTime(2026, 8, 7));
        },
      );
    });

    test('the switch names a provider that is not there', () async {
      final result = await repository.setAnnounceEnabled(99, enabled: false);

      expect(failureOf(result), isA<ProviderMissing>());
    });

    test('carries the refill date to the row the watcher hands out', () async {
      final providerId = await create();

      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        refillAt: DateTime(2026, 9, 1),
      );

      expect(
        (await repository.read(providerId))!.refillAt,
        DateTime(2026, 9, 1),
      );
      expect(
        (await repository.watchAll().first).single.refillAt,
        DateTime(2026, 9, 1),
      );
    });

    test('clears the state it was in', () async {
      final providerId = await create();
      await repository.applyFailure(
        providerId,
        at: DateTime(2026, 8, 1),
        state: SubscriptionState.rejected,
      );

      await repository.applySuccess(providerId, at: DateTime(2026, 8, 5));

      final row = (await repository.read(providerId))!;
      expect(row.state, SubscriptionState.ok);
    });

    test('names the group it could not find', () async {
      final failure = failureOf(
        await repository.applySuccess(4242, at: DateTime(2026, 8, 5)),
      );

      expect(failure, isA<ProviderMissing>());
      expect((failure as ProviderMissing).id, 4242);
    });

    test('truncates a title longer than the column takes', () async {
      final providerId = await create();

      final result = await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        title: 'A' * 200,
      );

      expect(result, isA<Ok<void, RepositoryFailure>>());
      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle();
      expect(provider.name, hasLength(128));
      expect(provider.name, endsWith('…'));
    });

    test('strips what a title uses to reorder the words beside it', () async {
      final providerId = await create();

      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        title: 'Free\u202eVPN\nfor\u0000all',
      );

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle();
      expect(provider.name, 'FreeVPN for all');
    });

    test('keeps ignoring a title that is blank once clamped', () async {
      final providerId = await create();
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        title: 'Remote',
      );

      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 6),
        title: '\u202a \u0007 ',
      );

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle();
      expect(provider.name, 'Remote');
    });

    test('stores a link it would not open as nothing', () async {
      final providerId = await create();

      final result = await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        supportUrl: 'javascript:fetch("http://evil.example")',
        webPageUrl: 'not a url',
      );

      expect(result, isA<Ok<void, RepositoryFailure>>());
      final row = (await repository.read(providerId))!;
      expect(row.supportUrl, isNull);
      expect(row.webPageUrl, isNull);
    });

    test('keeps the links it would open', () async {
      final providerId = await create();

      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        supportUrl: ' https://t.me/support ',
        webPageUrl: 'http://panel.example.com',
      );

      final row = (await repository.read(providerId))!;
      expect(row.supportUrl, 'https://t.me/support');
      expect(row.webPageUrl, 'http://panel.example.com');
    });

    test(
      'stores a fetchable fallback and drops one it could not dial',
      () async {
        final providerId = await create();

        await repository.applySuccess(
          providerId,
          at: DateTime(2026, 8, 5),
          fallbackUrl: ' https://backup.example.com/sub ',
        );
        expect(
          (await repository.read(providerId))!.fallbackUrl,
          'https://backup.example.com/sub',
        );

        await repository.applySuccess(
          providerId,
          at: DateTime(2026, 8, 6),
          fallbackUrl: 'ftp://backup.example.com/sub',
        );
        expect((await repository.read(providerId))!.fallbackUrl, isNull);
      },
    );
  });

  group('a failed fetch', () {
    test('records the state and when it was tried', () async {
      final providerId = await create();
      final at = DateTime(2026, 8, 5);

      await repository.applyFailure(
        providerId,
        at: at,
        state: SubscriptionState.transient,
      );

      final row = (await repository.read(providerId))!;
      expect(row.state, SubscriptionState.transient);
      expect(row.lastFetchAt, at);
      expect(row.lastSuccessAt, isNull);
    });

    group('refusals', () {
      Future<List<Notice>> refusals() =>
          storedNotices(db, kind: NoticeKind.updateRefused);

      Future<void> fail(int providerId, int? status, [String? text]) =>
          repository.applyFailure(
            providerId,
            at: DateTime(2026, 8, 5),
            state: SubscriptionState.rejected,
            statusCode: status,
            responseText: text,
          );

      test('a definitive refusal notes its status and text', () async {
        final providerId = await create();

        await fail(providerId, 403, 'Account blocked');

        final noted = (await refusals()).single;
        expect(noted.statusCode, 403);
        expect(noted.body, 'Account blocked');
      });

      test('a refusal keeps one notice while it repeats', () async {
        final providerId = await create();

        await fail(providerId, 403);
        await fail(providerId, 403);

        expect(await refusals(), hasLength(1));
      });

      test('408, 429, the 5xx and a missing status note nothing', () async {
        final providerId = await create();

        for (final status in [408, 429, 500, 503, null]) {
          await fail(providerId, status);
        }

        expect(await refusals(), isEmpty);
      });

      test('a 402 notes nothing: it is the end, not a refusal', () async {
        final providerId = await create();

        await fail(providerId, 402, 'Pay up');

        expect(await refusals(), isEmpty);
      });

      test('a success ends the refusal, so the next one is new', () async {
        final providerId = await create();
        await fail(providerId, 404);

        await repository.applySuccess(providerId, at: DateTime(2026, 8, 6));
        await fail(providerId, 404);

        expect(await refusals(), hasLength(2));
      });
    });

    test('a success judges the expiry it carried', () async {
      final providerId = await create();
      final end = DateTime.utc(2026, 8, 20, 12);
      await repository.applySuccess(
        providerId,
        at: DateTime.utc(2026, 8, 1),
        expiresAt: end,
      );

      await repository.applySuccess(
        providerId,
        at: end.subtract(const Duration(hours: 20)),
        expiresAt: end,
      );

      expect((await storedNotices(db)).map((n) => n.kind), [
        NoticeKind.subscriptionEnding,
      ]);
    });

    test('reports the group it could not find', () async {
      final failure = failureOf(
        await repository.applyFailure(
          4242,
          at: DateTime(2026, 8, 5),
          state: SubscriptionState.ended,
        ),
      );

      expect(failure, isA<ProviderMissing>());
    });
  });

  group('the interval the user chose', () {
    test('is Auto until one is set', () async {
      await create();

      final row = (await repository.watchAll().first).single;
      expect(row.refreshInterval, RefreshInterval.auto);
    });

    test('is stored, shown, and set back to Auto', () async {
      final providerId = await create();

      for (final interval in RefreshInterval.values) {
        valueOf(await repository.setRefreshInterval(providerId, interval));

        expect(
          (await repository.watchAll().first).single.refreshInterval,
          interval,
        );
        expect(
          (await repository.read(providerId))!.refreshIntervalHours,
          interval.hours,
        );
      }
    });

    test('survives a fetch that names an interval of the provider', () async {
      final providerId = await create();
      valueOf(
        await repository.setRefreshInterval(providerId, RefreshInterval.hour4),
      );

      await repository.applySuccess(
        providerId,
        at: DateTime.utc(2026, 8, 8),
        updateIntervalHours: 24,
      );

      final row = (await repository.read(providerId))!;
      expect(row.refreshIntervalHours, 4);
      expect(row.updateIntervalHours, 24);
    });

    test('is refused for a subscription that is not there', () async {
      expect(
        failureOf(
          await repository.setRefreshInterval(99, RefreshInterval.hour1),
        ),
        isA<ProviderMissing>(),
      );
    });
  });

  group('watching', () {
    test('starts empty rather than never answering', () async {
      expect(await repository.watchAll().first, isEmpty);
    });

    test('lists pinned groups first, then by sort index', () async {
      final first = await create('https://a.example.com/sub');
      final second = await create('https://b.example.com/sub');
      final third = await create('https://c.example.com/sub');

      await (db.update(db.providers)..where(
        (p) => p.id.equals(third),
      )).write(const ProvidersCompanion(pinned: Value(true)));
      await (db.update(db.providers)..where(
        (p) => p.id.equals(second),
      )).write(const ProvidersCompanion(sortIndex: Value(-1)));

      final rows = await repository.watchAll().first;

      expect(rows.map((r) => r.providerId), [third, second, first]);
      expect(rows.first.providerName, 'c.example.com');
    });

    test('a fetch reaches an open watcher', () async {
      final providerId = await create();
      final seen = <SubscriptionState>[];
      final subscription = repository.watchAll().listen(
        (rows) => seen.add(rows.single.state),
      );
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      await repository.applyFailure(
        providerId,
        at: DateTime(2026, 8, 5),
        state: SubscriptionState.paymentRequired,
      );
      await pumpEventQueue();

      expect(seen, [SubscriptionState.ok, SubscriptionState.paymentRequired]);
    });
  });

  group('the address the fetcher dials', () {
    test('is asked for one group at a time rather than watched', () async {
      final providerId = await create();

      expect(await repository.subscriptionUrl(providerId), _url);
    });

    test('never reaches a row the watcher hands out', () async {
      final providerId = await create();
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        title: 'Remote',
        trafficTotal: 100,
        supportUrl: 'https://t.me/support',
        expiresAt: DateTime(2026, 9, 1),
      );

      final row = (await repository.watchAll().first).single;

      expect(row.providerName, 'Remote');
      expect(row.trafficTotal, 100);
      expect(row.supportUrl, 'https://t.me/support');
      expect(row.expiresAt, DateTime(2026, 9, 1));
      expect(row.state, SubscriptionState.ok);
      expect(row.lastSuccessAt, DateTime(2026, 8, 5));
    });
  });

  group('a not-modified fetch', () {
    test('moves the timestamps and leaves the metadata standing', () async {
      final providerId = await create();
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        title: 'Remote',
        supportUrl: 'https://t.me/support',
        updateIntervalHours: 12,
        trafficTotal: 100,
      );

      await repository.touchFetched(providerId, DateTime(2026, 8, 6));

      final row = (await repository.read(providerId))!;
      expect(row.state, SubscriptionState.ok);
      expect(row.lastFetchAt, DateTime(2026, 8, 6));
      expect(row.lastSuccessAt, DateTime(2026, 8, 6));
      expect(row.supportUrl, 'https://t.me/support');
      expect(row.updateIntervalHours, 12);
      expect(row.trafficTotal, 100);

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle();
      expect(provider.name, 'Remote');
    });

    test('clears the state it recovers from', () async {
      final providerId = await create();
      await repository.applyFailure(
        providerId,
        at: DateTime(2026, 8, 1),
        state: SubscriptionState.rejected,
      );

      await repository.touchFetched(providerId, DateTime(2026, 8, 6));

      final row = (await repository.read(providerId))!;
      expect(row.state, SubscriptionState.ok);
    });

    test('names the group it could not find', () async {
      expect(
        failureOf(await repository.touchFetched(4242, DateTime(2026, 8, 5))),
        isA<ProviderMissing>(),
      );
    });
  });

  group('a payment-required success', () {
    test('raises the notice while still storing the metadata', () async {
      final providerId = await create();

      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        title: 'Remote',
        supportUrl: 'https://t.me/support',
        trafficTotal: 100,
        paymentRequired: true,
      );

      final row = (await repository.read(providerId))!;
      expect(row.state, SubscriptionState.paymentRequired);
      expect(row.supportUrl, 'https://t.me/support');
      expect(row.trafficTotal, 100);

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle();
      expect(provider.name, 'Remote');
    });

    test('is cleared by a following plain success', () async {
      final providerId = await create();
      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 5),
        title: 'Remote',
        paymentRequired: true,
      );

      await repository.applySuccess(
        providerId,
        at: DateTime(2026, 8, 6),
        title: 'Remote',
      );

      expect((await repository.read(providerId))!.state, SubscriptionState.ok);
    });
  });

  group('the insecure flag', () {
    test('is raised for a subscription fetched over plain http', () async {
      await create('http://panel.example.com/sub');

      expect((await repository.watchAll().first).single.insecure, isTrue);
    });

    test('is not raised for one fetched over https', () async {
      await create('https://panel.example.com/sub');

      expect((await repository.watchAll().first).single.insecure, isFalse);
    });
  });

  group('a store that refuses a write', () {
    silenceDebugPrint();

    setUp(() => db.customStatement('DROP TABLE subscriptions'));

    test('the failure names the store rather than the statement', () async {
      final failure = failureOf(await repository.createSubscription(_url));

      expect(failure, isA<StoreUnavailable>());
      expect('$failure', isNot(contains(_url)));
    });
  });
}
