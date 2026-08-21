// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/subscription_client.dart';
import 'package:glitch_vpn/data/net/subscription_refresher.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/data/sources/rule_content.dart';

import '../../support/console.dart';
import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/results.dart';
import '../../support/routing_fixtures.dart';

const _url = 'https://panel.example.com/sub';

/// A profile for the body carrier, named apart from the header fixture so a test
/// reading the stored group can tell which of the two won.
final _bodyRoutingBase64 = base64.encode(
  utf8.encode('{"name": "body-rules", "proxy": ["body.example.com"]}'),
);

void main() {
  final now = DateTime.utc(2026, 8, 8, 12);

  late AppDatabase db;
  late SubscriptionRepository subscriptions;
  late ConfigRepository configs;
  late SettingsRepository settings;
  late RuleRepository rules;
  late ActiveConnection active;
  late FakeSubscriptionTransport transport;

  setUp(() {
    db = AppDatabase.inMemory();
    subscriptions = SubscriptionRepository(db);
    active = ActiveConnection(FakeVpnService());
    configs = ConfigRepository(db, active);
    settings = SettingsRepository(db);
    rules = RuleRepository(db);
  });

  tearDown(() => db.close());

  Future<int> create([String url = _url]) async =>
      valueOf(await subscriptions.createSubscription(url)).providerId;

  SubscriptionRefresher refresherWith(List<FetchResponse> responses) {
    transport = FakeSubscriptionTransport(responses);
    return SubscriptionRefresher(
      transport: transport,
      subscriptions: subscriptions,
      configs: configs,
      settings: settings,
      active: active,
      rules: rules,
      nowUtc: () => now,
    );
  }

  Future<List<SavedServer>> serversOf(int providerId) =>
      (db.select(db.servers)
        ..where((s) => s.providerId.equals(providerId))).get();

  Future<RuleGroup?> groupOf(int providerId) =>
      (db.select(db.ruleGroups)
        ..where((g) => g.providerId.equals(providerId))).getSingleOrNull();

  Future<List<RoutingRule>> rulesOf(int providerId) async {
    final group = await groupOf(providerId);
    if (group == null) return const [];
    return (db.select(db.rules)
          ..where((r) => r.groupId.equals(group.id))
          ..orderBy([(r) => OrderingTerm.asc(r.sortIndex)]))
        .get();
  }

  Future<String> nameOf(int providerId) async =>
      (await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle())
          .name;

  group('the body-bearing outcomes', () {
    test('a 200 replaces the servers and names the subscription', () async {
      final id = await create();

      final result = await refresherWith([
        fetchResponse(200, body: '#profile-title: Remote\n$oneServerLink'),
      ]).refresh(id);

      expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
      expect((await serversOf(id)).map((s) => s.host), ['one.example.com']);
      expect(await nameOf(id), 'Remote');
      final row = (await subscriptions.read(id))!;
      expect(row.state, SubscriptionState.ok);
      expect(row.lastSuccessAt!.isAtSameMomentAs(now), isTrue);
    });

    test('a 402 raises the notice and keeps the servers', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(402, body: oneServerLink),
      ]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.paymentRequired,
      );
    });

    test(
      'a 200 with no links clears the list but keeps the subscription',
      () async {
        final id = await create();
        await configs.addConfigs(oneServerLink, providerId: id);
        expect(await serversOf(id), hasLength(1));

        await refresherWith([fetchResponse(200)]).refresh(id);

        expect(await serversOf(id), isEmpty);
        expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
      },
    );

    test('a body of only unsupported links keeps the previous list', () async {
      final id = await create();
      await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);

      await refresherWith([
        fetchResponse(200, body: 'vmess://unsupported'),
      ]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
    });
  });

  group('the refill date', () {
    final refill = DateTime.fromMillisecondsSinceEpoch(
      1790951622000,
      isUtc: true,
    );

    FetchResponse carrying(Map<String, String> headers) =>
        fetchResponse(200, body: oneServerLink, headers: headers);

    test('is stored as the instant the header names', () async {
      final id = await create();

      await refresherWith([
        carrying(const {'subscription-refill-date': '1790951622'}),
      ]).refresh(id);

      final stored = (await subscriptions.read(id))!.refillAt;
      expect(stored!.isAtSameMomentAs(refill), isTrue);
    });

    test('is cleared by a later response that carries none', () async {
      final id = await create();
      await refresherWith([
        carrying(const {'subscription-refill-date': '1790951622'}),
      ]).refresh(id);

      await refresherWith([carrying(const {})]).refresh(id);

      expect((await subscriptions.read(id))!.refillAt, isNull);
    });

    test('out of range costs the date, not the response', () async {
      final id = await create();

      final result = await refresherWith([
        carrying(const {'subscription-refill-date': '9000000000000000'}),
      ]).refresh(id);

      expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
      expect(await serversOf(id), hasLength(1));
      final row = (await subscriptions.read(id))!;
      expect(row.state, SubscriptionState.ok);
      expect(row.refillAt, isNull);
    });

    test('stands while the traffic block asks to be hidden', () async {
      final id = await create();

      await refresherWith([
        carrying(const {
          'subscription-userinfo': '0',
          'subscription-refill-date': '1790951622',
        }),
      ]).refresh(id);

      final row = (await subscriptions.read(id))!;
      expect(row.hideTraffic, isTrue);
      expect(row.trafficTotal, isNull);
      expect(row.refillAt!.isAtSameMomentAs(refill), isTrue);
    });
  });

  group('a body read on a worker', () {
    test('carries a long list back whole', () async {
      final id = await create();
      final links = [
        for (var i = 0; i < 500; i++) 'vless://uuid@host$i.example.com:443#S$i',
      ];

      final result = await refresherWith([
        fetchResponse(200, body: links.join(String.fromCharCode(10))),
      ]).refresh(id);

      expect(valueOf(result).skipped, 0);
      final stored = await serversOf(id);
      expect(stored, hasLength(500));
      final hosts = stored.map((s) => s.host).toSet();
      expect(hosts, contains('host0.example.com'));
      expect(hosts, contains('host499.example.com'));
    });
  });

  group('the skipped count', () {
    test(
      'reports the entries that did not parse beside the ones that did',
      () async {
        final id = await create();

        final result = await refresherWith([
          fetchResponse(200, body: '$oneServerLink\nnonsense-not-a-link'),
        ]).refresh(id);

        expect(valueOf(result).skipped, 1);
        expect((await serversOf(id)).map((s) => s.host), ['one.example.com']);
      },
    );

    test('is zero for a body that parsed whole', () async {
      final id = await create();

      final result = await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);

      expect(valueOf(result).skipped, 0);
    });
  });

  group('the answered non-body outcomes', () {
    test('a 304 keeps the list and the metadata', () async {
      final id = await create();
      await refresherWith([
        fetchResponse(
          200,
          body:
              '#profile-title: Remote\n#support-url: https://t.me/s\n'
              '#profile-update-interval: 12\n$oneServerLink',
        ),
      ]).refresh(id);

      await refresherWith([fetchResponse(304)]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect(await nameOf(id), 'Remote');
      final row = (await subscriptions.read(id))!;
      expect(row.state, SubscriptionState.ok);
      expect(row.supportUrl, 'https://t.me/s');
      expect(row.updateIntervalHours, 12);
    });

    test('a 401 marks it rejected and opens the retry window', () async {
      final id = await create();

      await refresherWith([fetchResponse(401)]).refresh(id);

      final row = (await subscriptions.read(id))!;
      expect(row.state, SubscriptionState.rejected);
      expect(row.rejectedSince!.isAtSameMomentAs(now), isTrue);
    });

    test('a 410 ends it', () async {
      final id = await create();

      await refresherWith([fetchResponse(410)]).refresh(id);

      expect((await subscriptions.read(id))!.state, SubscriptionState.ended);
    });

    test('a 500 is transient and opens no window', () async {
      final id = await create();

      await refresherWith([fetchResponse(500)]).refresh(id);

      final row = (await subscriptions.read(id))!;
      expect(row.state, SubscriptionState.transient);
      expect(row.rejectedSince, isNull);
    });
  });

  group('the fallback', () {
    Future<void> withFallback(int id, String url) =>
        (db.update(db.subscriptions)..where(
          (s) => s.providerId.equals(id),
        )).write(SubscriptionsCompanion(fallbackUrl: Value(url)));

    test(
      'is fetched on a primary 5xx and its body is the one applied',
      () async {
        final id = await create();
        await withFallback(id, 'https://fallback.example.com/sub');

        await refresherWith([
          fetchResponse(500),
          fetchResponse(200, body: oneServerLink),
        ]).refresh(id);

        expect(transport.calls, hasLength(2));
        expect(
          transport.calls[1].url.toString(),
          'https://fallback.example.com/sub',
        );
        expect(await serversOf(id), hasLength(1));
        expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
      },
    );

    test('is not tried when the primary answers', () async {
      final id = await create();
      await withFallback(id, 'https://fallback.example.com/sub');

      await refresherWith([
        fetchResponse(402, body: oneServerLink),
      ]).refresh(id);

      expect(transport.calls, hasLength(1));
    });
  });

  group('the device identifier', () {
    test('rides only when the user shares it', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);
      expect(transport.calls.single.hwid, isNotNull);
      expect(transport.calls.single.hwid, await settings.hwid());

      await settings.setShareHwid(false);
      await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);
      expect(transport.calls.single.hwid, isNull);
    });
  });

  group('a subscription asking to move', () {
    test('is surfaced without changing the stored address', () async {
      final id = await create();

      final result = await refresherWith([
        fetchResponse(
          200,
          body: '#new-url: https://moved.example.com/sub\n$oneServerLink',
        ),
      ]).refresh(id);

      final move = valueOf(result).move;
      expect(move, isA<PendingMove>());
      expect(move!.newUrl, 'https://moved.example.com/sub');
      expect(await subscriptions.subscriptionUrl(id), _url);
    });
  });

  group('the routing carrier a response delivers', () {
    Future<void> seed(int id) => rules.replaceProviderGroup(
      id,
      const RuleGroupContent(
        name: 'seeded',
        rules: [
          RuleSpec(
            kind: RuleKind.domain,
            value: 'seed.example.com',
            outcome: RuleOutcome.proxy,
          ),
        ],
      ),
    );

    test('a base64 native profile lands as the provider group', () async {
      final id = await create();

      final result = await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': nativeRoutingBase64},
        ),
      ]).refresh(id);

      expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
      expect(await serversOf(id), hasLength(1));
      expect((await groupOf(id))!.name, 'example-rules');
      expect((await rulesOf(id)).map((r) => r.value), ['category-ru', 'ru']);
    });

    test('a routing/add link header lands as the provider group', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': 'glitchvpn://routing/add/$nativeRoutingBase64'},
        ),
      ]).refresh(id);

      expect((await groupOf(id))!.name, 'example-rules');
      expect((await rulesOf(id)).map((r) => r.value), ['category-ru', 'ru']);
    });

    test('a response without the header leaves the group untouched', () async {
      final id = await create();
      await seed(id);

      final result = await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);

      expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
      expect((await groupOf(id))!.name, 'seeded');
      expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
    });

    test('a malformed header leaves the group untouched', () async {
      final id = await create();
      await seed(id);

      final result = await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': 'aGVsbG8='},
        ),
      ]).refresh(id);

      expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
      expect((await groupOf(id))!.name, 'seeded');
      expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
    });

    test('the header on a 304 is not applied', () async {
      final id = await create();
      await seed(id);

      await refresherWith([
        fetchResponse(304, headers: {'routing': nativeRoutingBase64}),
      ]).refresh(id);

      expect((await groupOf(id))!.name, 'seeded');
      expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
    });

    test('autorouting is fetched from the address it names', () async {
      final id = await create();
      final refresher = refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': 'incy://autorouting/add/https://p.example/r'},
        ),
        fetchResponse(200, body: nativeRoutingBase64),
      ]);

      await refresher.refresh(id);

      expect((await groupOf(id))!.name, 'example-rules');
      expect(transport.calls.map((c) => c.url.toString()), [
        _url,
        'https://p.example/r',
      ]);
      expect(
        transport.calls.last.hwid,
        isNull,
        reason: 'the profile fetch identifies nothing',
      );
    });

    test('a plaintext address is refused when the carrier was not', () async {
      final id = await create();
      await seed(id);

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': 'incy://autorouting/add/http://p.example/r'},
        ),
      ]).refresh(id);

      expect((await groupOf(id))!.name, 'seeded');
      expect(
        transport.calls,
        hasLength(1),
        reason: 'a profile fetched in the clear is one an attacker writes',
      );
    });

    test('a plaintext carrier may name a plaintext address', () async {
      final id = await create('http://panel.example.com/sub');
      final refresher = refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': 'incy://autorouting/add/http://p.example/r'},
        ),
        fetchResponse(200, body: nativeRoutingBase64),
      ]);

      await refresher.refresh(id);

      expect((await groupOf(id))!.name, 'example-rules');
    });

    test('an autorouting address the app will not dial is skipped', () async {
      final id = await create();
      await seed(id);

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': 'incy://autorouting/add/file:///etc/passwd'},
        ),
      ]).refresh(id);

      expect((await groupOf(id))!.name, 'seeded');
      expect(transport.calls, hasLength(1));
    });

    test(
      'a refused profile fetch costs the profile, not the refresh',
      () async {
        final id = await create();
        final result = await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {'routing': 'incy://autorouting/add/https://p.example/r'},
          ),
          fetchResponse(500),
        ]).refresh(id);

        expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
        expect(await groupOf(id), isNull);
        expect(await serversOf(id), hasLength(1));
      },
    );

    test(
      'a fetched profile that names another address is not followed',
      () async {
        final id = await create();
        final refresher = refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {'routing': 'incy://autorouting/add/https://p.example/r'},
          ),
          fetchResponse(
            200,
            body: 'incy://autorouting/add/https://p.example/r2',
          ),
        ]);

        await refresher.refresh(id);

        expect(await groupOf(id), isNull);
        expect(transport.calls, hasLength(2));
      },
    );

    test('off takes the delivered group away', () async {
      final id = await create();
      await seed(id);

      final result = await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': 'off'}),
      ]).refresh(id);

      expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
      final group = (await groupOf(id))!;
      expect(await rulesOf(id), isEmpty);
      expect(group.name, isNull);
      expect(group.domainStrategy, isNull);
      expect(group.dnsServers, isNull);
      expect(group.geoipUrl, isNull);
      expect(await serversOf(id), hasLength(1));
    });

    test('routing-enable zero takes it away the same way', () async {
      final id = await create();
      await seed(id);

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing-enable': '0'},
        ),
      ]).refresh(id);

      expect(await rulesOf(id), isEmpty);
    });

    test('a withdrawal beats a profile in the same response', () async {
      final id = await create();
      await seed(id);

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': nativeRoutingBase64, 'routing-enable': '0'},
        ),
      ]).refresh(id);

      expect(await rulesOf(id), isEmpty);
    });

    test('a withdrawal leaves the user group alone', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': 'off'}),
      ]).refresh(id);

      final user =
          await (db.select(db.ruleGroups)
            ..where((g) => g.providerId.isNull())).getSingle();
      expect(user.enabled, isTrue);
    });

    test('a later profile brings the group back', () async {
      final id = await create();
      await seed(id);

      final refresher = refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': 'off'}),
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': nativeRoutingBase64},
        ),
      ]);

      await refresher.refresh(id);
      expect(await rulesOf(id), isEmpty);

      await refresher.refresh(id);
      expect((await groupOf(id))!.name, 'example-rules');
    });

    test('a withdrawal keeps the switch the user set on the group', () async {
      final id = await create();
      await seed(id);
      final group = (await groupOf(id))!;
      await rules.setGroupEnabled(group.id, false);

      final refresher = refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': 'off'}),
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': nativeRoutingBase64},
        ),
      ]);

      await refresher.refresh(id);
      expect((await groupOf(id))!.enabled, isFalse);

      // The provider re-delivering must not launder the refusal back to on.
      await refresher.refresh(id);
      final back = (await groupOf(id))!;
      expect(back.name, 'example-rules');
      expect(back.enabled, isFalse);
    });

    test('a body line lands as the provider group', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(
          200,
          body: '#routing: $_bodyRoutingBase64\n$oneServerLink',
        ),
      ]).refresh(id);

      expect((await groupOf(id))!.name, 'body-rules');
      expect((await rulesOf(id)).map((r) => r.value), ['body.example.com']);
    });

    test('the header profile wins over the one in the body', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(
          200,
          body: '#routing: $_bodyRoutingBase64\n$oneServerLink',
          headers: {'routing': nativeRoutingBase64},
        ),
      ]).refresh(id);

      expect((await groupOf(id))!.name, 'example-rules');
      expect((await rulesOf(id)).map((r) => r.value), ['category-ru', 'ru']);
    });
  });

  group('failures the pipeline propagates', () {
    silenceDebugPrint();

    test('a store that refuses the write comes back as a failure', () async {
      final id = await create();
      await db.customStatement('DROP TABLE servers');

      final result = await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);

      expect(failureOf(result), isA<StoreUnavailable>());
    });

    test('reports a subscription it cannot find', () async {
      expect(
        failureOf(await refresherWith([fetchResponse(200)]).refresh(4242)),
        isA<ProviderMissing>(),
      );
    });
  });
}
