// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/subscription_client.dart';
import 'package:glitch_vpn/data/net/subscription_move.dart';
import 'package:glitch_vpn/data/net/subscription_refresher.dart';
import 'package:glitch_vpn/data/net/update_routes.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/store_failure.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/sources/routing_link_import.dart';
import 'package:glitch_vpn/data/sources/routing_profile.dart';
import 'package:glitch_vpn/data/sources/rule_content.dart';

import '../../support/console.dart';
import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/gated_settings.dart';
import '../../support/fixtures.dart';
import '../../support/results.dart';
import '../../support/routing_fixtures.dart';

const _url = 'https://panel.example.com/sub';
const _moveStored = 'https://panel.example.com/sub/token';
const _moveTarget = 'https://moved.example.com/sub/token';

const _autorouting = {'routing': 'incy://autorouting/add/https://p.example/r'};

/// A profile for the body carrier, named apart from the header fixture so a test
/// reading the stored group can tell which of the two won.
final _bodyRoutingBase64 = routingProfile(
  '{"name": "body-rules", "proxy": ["body.example.com"]}',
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
    active = ActiveConnection(FakeVpnService(), SettingsRepository(db));
    configs = ConfigRepository(db, active);
    settings = SettingsRepository(db);
    rules = RuleRepository(db);
  });

  tearDown(() => db.close());

  Future<int> create([String url = _url]) async =>
      valueOf(await subscriptions.createSubscription(url)).providerId;

  SubscriptionRefresher refresherOver(
    FakeSubscriptionTransport fakeTransport, {
    RuleRepository? fakeRules,
    MoveOffers? moveOffers,
  }) {
    transport = fakeTransport;
    return SubscriptionRefresher(
      transport: transport,
      subscriptions: subscriptions,
      configs: configs,
      settings: settings,
      active: active,
      rules: fakeRules ?? rules,
      nowUtc: () => now,
      moveOffers: moveOffers,
    );
  }

  SubscriptionRefresher refresherWith(List<FetchResponse> responses) =>
      refresherOver(FakeSubscriptionTransport(responses));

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

  Future<void> switchGroup(int providerId, {required bool on}) async =>
      valueOf(await rules.setGroupEnabled((await groupOf(providerId))!.id, on));

  Future<void> applyWaiting(int providerId) async =>
      valueOf(await rules.applyPendingProfile((await groupOf(providerId))!.id));

  List<String> dialed() => [for (final c in transport.calls) '${c.url}'];

  group('a refresh at relaunch', () {
    test('waits for the connect’s record before it drops a row', () async {
      final gated = GatedSettings(db);
      active = ActiveConnection(FakeVpnService(), gated);
      final id = await create();
      final refresher = refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]);

      final refreshed = refresher.refresh(id);

      expect(await answeredByNow(refreshed), isFalse);
      expect(transport.calls, isEmpty);

      gated.open();
      await refreshed;
      expect(transport.calls, hasLength(1));
    });
  });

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

    test('a 200 with no links and a subscription header clears the list but '
        'keeps the subscription', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);
      expect(await serversOf(id), hasLength(1));

      await refresherWith([
        fetchResponse(200, headers: {'profile-title': 'Ended'}),
      ]).refresh(id);

      expect(await serversOf(id), isEmpty);
      expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
    });

    test('a 200 with no links and no subscription header keeps the list as a '
        'transient failure', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      final result = await refresherWith([fetchResponse(200)]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.transient,
      );
      expect(valueOf(result).failure?.status, 200);
    });

    test('a 200 of unreadable lines and no subscription header keeps the list '
        'as a transient failure', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([
        fetchResponse(
          200,
          body: '<html><body>Sign in to the network</body></html>',
        ),
      ]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.transient,
      );
    });

    test('a 200 of lines with no scheme and a subscription header keeps '
        'the list and applies the header', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([
        fetchResponse(
          200,
          body: '<html><body>Sign in to the network</body></html>',
          headers: {'profile-title': 'Ended'},
        ),
      ]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
    });

    test('a 200 of malformed links with a subscription header clears the '
        'list', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([
        fetchResponse(
          200,
          body: 'vless://broken',
          headers: {'profile-title': 'Ended'},
        ),
      ]).refresh(id);

      expect(await serversOf(id), isEmpty);
    });

    test('a 200 of malformed links and no subscription header keeps the '
        'list', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([
        fetchResponse(200, body: 'vless://broken'),
      ]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.transient,
      );
    });

    test(
      'an http line in a body nobody vouched for stays unreadable',
      () async {
        final id = await create();
        await configs.addConfigs(oneServerLink, providerId: id);

        await refresherWith([
          fetchResponse(200, body: 'http://192.0.2.1:8080'),
        ]).refresh(id);

        expect(await serversOf(id), hasLength(1));
        expect(
          (await subscriptions.read(id))!.state,
          SubscriptionState.transient,
        );
      },
    );

    test('a web address in a signed body keeps the list as ok', () async {
      for (final line in [
        'https://t.me/@support_bot',
        'https://mastodon.example/@provider',
        'https://pay.example.com:abc/',
      ]) {
        final id = await create();
        await configs.addConfigs(oneServerLink, providerId: id);

        await refresherWith([
          fetchResponse(200, body: '#profile-title: Remote\n$line'),
        ]).refresh(id);

        expect(await serversOf(id), hasLength(1), reason: line);
        expect(
          (await subscriptions.read(id))!.state,
          SubscriptionState.ok,
          reason: line,
        );
      }
    });

    test('an http proxy line in a signed body is a server', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([
        fetchResponse(
          200,
          body: '#profile-title: Remote\nhttp://u:p@192.0.2.1:8080#Proxy',
        ),
      ]).refresh(id);

      final servers = await serversOf(id);
      expect(servers, hasLength(1));
      expect(servers.single.protocol, ServerProtocol.http);
    });

    test('a 200 naming only a web page keeps the list', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      final result = await refresherWith([
        fetchResponse(200, body: 'Moved to https://portal.example.com/login'),
        fetchResponse(200, body: 'https://portal.example.com/login'),
      ]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.transient,
      );
      expect(valueOf(result).refused, isNotEmpty);
    });

    test('a line of a scheme that is no proxy keeps what was stored', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);
      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'fallback-url': 'https://mirror.example.com/sub'},
        ),
      ]).refresh(id);
      final before = (await subscriptions.read(id))!;

      await refresherWith([
        fetchResponse(200, body: 'wss://portal.example.com/socket'),
      ]).refresh(id);

      final after = (await subscriptions.read(id))!;
      expect(after.state, SubscriptionState.transient);
      expect(after.lastSuccessAt, before.lastSuccessAt);
      expect(after.fallbackUrl, 'https://mirror.example.com/sub');
      expect(await serversOf(id), hasLength(1));
    });

    test(
      'a line of a proxy scheme the app cannot read keeps the list as ok',
      () async {
        final id = await create();
        await configs.addConfigs(oneServerLink, providerId: id);

        await refresherWith([
          fetchResponse(200, body: 'ssr://abc'),
        ]).refresh(id);

        expect(await serversOf(id), hasLength(1));
        expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
      },
    );

    test(
      'a bare web address records no success and keeps what was stored',
      () async {
        final id = await create();
        await configs.addConfigs(oneServerLink, providerId: id);
        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {
              'profile-title': 'Kept',
              'fallback-url': 'https://mirror.example.com/sub',
            },
          ),
        ]).refresh(id);
        final before = (await subscriptions.read(id))!;

        await refresherWith([
          fetchResponse(200, body: 'https://portal.example.com/'),
        ]).refresh(id);

        final after = (await subscriptions.read(id))!;
        expect(after.state, SubscriptionState.transient);
        expect(after.lastSuccessAt, before.lastSuccessAt);
        expect(after.fallbackUrl, 'https://mirror.example.com/sub');
        expect(await serversOf(id), hasLength(1));
      },
    );

    test('a Content-Disposition alone does not make an empty answer the '
        "provider's", () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([
        fetchResponse(
          200,
          headers: {'content-disposition': 'attachment; filename="Stub.txt"'},
        ),
      ]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.transient,
      );
    });

    test('a 402 with an empty body clears the list', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([fetchResponse(402)]).refresh(id);

      expect(await serversOf(id), isEmpty);
      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.paymentRequired,
      );
    });

    test('a 402 with a page that cannot be read keeps the list', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([
        fetchResponse(402, body: '<html><body>Payment due</body></html>'),
      ]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.paymentRequired,
      );
    });

    test('a 204 with no subscription header keeps the list', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([fetchResponse(204)]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.transient,
      );
    });

    test('a 204 with a subscription header clears the list', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      await refresherWith([
        fetchResponse(204, headers: {'profile-title': 'Ended'}),
      ]).refresh(id);

      expect(await serversOf(id), isEmpty);
      expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
    });

    test('a body of only unsupported links keeps the previous list', () async {
      final id = await create();
      await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);

      await refresherWith([
        fetchResponse(200, body: 'ssr://unsupported'),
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

    test('stores a limit of zero as none beside the traffic used', () async {
      final id = await create();

      await refresherWith([
        carrying(const {
          'subscription-userinfo': 'upload=5; download=7; total=0',
        }),
      ]).refresh(id);

      final row = (await subscriptions.read(id))!;
      expect(row.trafficTotal, isNull);
      expect(row.trafficUp, 5);
      expect(row.trafficDown, 7);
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

      expect(valueOf(result).refused, isEmpty);
      final stored = await serversOf(id);
      expect(stored, hasLength(500));
      final hosts = stored.map((s) => s.host).toSet();
      expect(hosts, contains('host0.example.com'));
      expect(hosts, contains('host499.example.com'));
    });
  });

  group('the announcement', () {
    test('is kept from the response and replaced by the next', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'announce': 'Maintenance tonight'},
        ),
      ]).refresh(id);
      expect((await subscriptions.read(id))!.announce, 'Maintenance tonight');

      await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);
      expect((await subscriptions.read(id))!.announce, isNull);
    });
  });

  group('the refused entries', () {
    test(
      'names each entry that did not parse beside the ones that did',
      () async {
        final id = await create();

        final result = await refresherWith([
          fetchResponse(200, body: '$oneServerLink\nnonsense-not-a-link'),
        ]).refresh(id);

        expect(valueOf(result).refused, hasLength(1));
        expect((await serversOf(id)).map((s) => s.host), ['one.example.com']);
      },
    );

    test('is empty for a body that parsed whole', () async {
      final id = await create();

      final result = await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);

      expect(valueOf(result).refused, isEmpty);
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
    });
  });

  group('whose servers may carry a download', () {
    test(
      'are the provider\'s, for its subscription and its fallback',
      () async {
        final id = await create();
        await (db.update(db.subscriptions)
          ..where((s) => s.providerId.equals(id))).write(
          SubscriptionsCompanion(
            fallbackUrl: Value('https://fallback.example.com/sub'),
          ),
        );

        await refresherWith([
          fetchResponse(500),
          fetchResponse(200, body: oneServerLink),
        ]).refresh(id);

        expect(transport.calls.map((call) => call.owner), [
          ProviderOwner(id),
          ProviderOwner(id),
        ]);
      },
    );

    test('are the provider\'s, for the profile it names', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: _autorouting),
        fetchResponse(200, body: nativeRoutingBase64),
      ]).refresh(id);

      expect(transport.calls.map((call) => call.owner), [
        ProviderOwner(id),
        ProviderOwner(id),
      ]);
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

    test("is dropped when a response names the user's own network", () async {
      final id = await create();

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'fallback-url': 'http://192.168.1.10/sub'},
        ),
      ]).refresh(id);

      final row = (await subscriptions.read(id))!;
      expect(row.fallbackUrl, isNull);
      expect(row.state, SubscriptionState.ok);
      expect(await serversOf(id), hasLength(1));
    });

    test(
      'is dropped when an https subscription names a cleartext one',
      () async {
        final id = await create();

        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {'fallback-url': 'http://backup.example.com/sub'},
          ),
        ]).refresh(id);

        final row = (await subscriptions.read(id))!;
        expect(row.fallbackUrl, isNull);
        expect(row.state, SubscriptionState.ok);
      },
    );

    test('may be cleartext when the subscription itself is', () async {
      final id = await create('http://panel.example.com/sub');

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'fallback-url': 'http://backup.example.com/sub'},
        ),
      ]).refresh(id);

      expect(
        (await subscriptions.read(id))!.fallbackUrl,
        'http://backup.example.com/sub',
      );
    });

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

  group('a refresh and a move', () {
    late MoveOffers offers;

    setUp(() => offers = MoveOffers());
    tearDown(() => offers.dispose());

    /// A response over a public network, held to https by the stored address.
    FetchResponse named(String header, {bool redirectedOut = false}) =>
        fetchResponse(
          200,
          body: '$header\n$oneServerLink',
          everyHopOnUsersNetwork: false,
          anyHopHttps: redirectedOut,
        );

    Future<RefreshOutcome> refreshWith(
      int id,
      String header, {
      bool redirectedOut = false,
    }) async => valueOf(
      await refresherOver(
        FakeSubscriptionTransport([
          named(header, redirectedOut: redirectedOut),
        ]),
        moveOffers: offers,
      ).refresh(id),
    );

    Future<List<String>> serverHosts() async =>
        (await db.select(db.servers).get()).map((s) => s.host).toList();

    Future<MoveProposal> offered() async => offers.next!.proposal;

    test('offers the move and stores nothing until it is applied', () async {
      final id = await create(_moveStored);

      await refreshWith(id, '#new-url: $_moveTarget');

      expect(offers.next?.providerId, id);
      expect(await subscriptions.subscriptionUrl(id), _moveStored);

      valueOf(await subscriptions.applyMove(id, await offered()));

      expect(await subscriptions.subscriptionUrl(id), _moveTarget);
    });

    test('applying a move changes the address and nothing else', () async {
      final id = await create(_moveStored);
      await refreshWith(id, '#profile-title: Remote\n#new-url: $_moveTarget');
      final before = (await subscriptions.read(id))!;

      valueOf(await subscriptions.applyMove(id, await offered()));

      final after = (await subscriptions.read(id))!;
      expect(after.url, _moveTarget);
      expect(
        after.copyWith(url: before.url, fallbackUrl: const Value(null)),
        before.copyWith(fallbackUrl: const Value(null)),
      );
      expect(await serverHosts(), ['one.example.com']);
      expect(
        (await (db.select(db.providers)
              ..where((p) => p.id.equals(id))).getSingle())
            .name,
        'Remote',
      );
    });

    test('applying a move drops the addresses the old one named', () async {
      final id = await create(_moveStored);
      await refreshWith(
        id,
        '#fallback-url: https://fallback.example.com/sub\n'
        '#routing: https://rules.example.com/profile.json\n'
        '#new-url: $_moveTarget',
      );
      await (db.update(db.subscriptions)
        ..where((row) => row.providerId.equals(id))).write(
        const SubscriptionsCompanion(
          fallbackUrl: Value('https://fallback.example.com/sub'),
          autoroutingUrl: Value('https://rules.example.com/profile.json'),
          etag: Value('"old"'),
        ),
      );

      valueOf(await subscriptions.applyMove(id, await offered()));

      final after = (await subscriptions.read(id))!;
      expect(after.fallbackUrl, isNull);
      expect(after.autoroutingUrl, isNull);
      expect(after.etag, isNull);
    });

    test(
      'a move to a local address is refused and nothing is stored',
      () async {
        final id = await create(_moveStored);
        await refreshWith(id, '#new-url: https://192.168.1.20/sub');

        expect(offers.next?.proposal.refused, isTrue);
        final applied = await subscriptions.applyMove(id, await offered());

        expect(failureOf(applied), isA<SubscriptionUrlInvalid>());
        expect(await subscriptions.subscriptionUrl(id), _moveStored);
      },
    );

    test(
      'a local origin that redirected out cannot name a local address',
      () async {
        final id = await create('https://192.168.1.20/sub');

        await refreshWith(
          id,
          '#new-url: https://192.168.1.99/admin',
          redirectedOut: true,
        );

        expect(offers.next?.proposal.refused, isTrue);
        final applied = await subscriptions.applyMove(id, await offered());
        expect(failureOf(applied), isA<SubscriptionUrlInvalid>());
        expect(
          await subscriptions.subscriptionUrl(id),
          'https://192.168.1.20/sub',
        );
      },
    );

    test('a fallback host that answered cannot name a local address', () async {
      final id = await create('https://192.168.1.20/sub');
      await (db.update(db.subscriptions)
        ..where((row) => row.providerId.equals(id))).write(
        const SubscriptionsCompanion(
          fallbackUrl: Value('https://fallback.example.com/sub'),
        ),
      );

      valueOf(
        await refresherOver(
          FakeSubscriptionTransport([
            fetchResponse(503),
            named('#new-url: https://192.168.1.99/admin'),
          ]),
          moveOffers: offers,
        ).refresh(id),
      );

      expect(offers.next?.proposal.refused, isTrue);
    });

    test(
      'an http address offers a move flagged as arrived over http',
      () async {
        final id = await create('http://panel.example.com/sub');

        await refreshWith(id, '#new-url: $_moveTarget');

        expect(offers.next?.proposal.arrivedOverHttp, isTrue);
      },
    );

    test(
      'an http address redirected to an https host is still flagged',
      () async {
        final id = await create('http://panel.example.com/sub');

        await refreshWith(id, '#new-url: $_moveTarget', redirectedOut: true);

        expect(offers.next?.proposal.arrivedOverHttp, isTrue);
      },
    );

    test(
      'a move offered over http is applied after the judge agrees',
      () async {
        final id = await create('http://panel.example.com/sub');
        await refreshWith(id, '#new-url: $_moveTarget');

        valueOf(await subscriptions.applyMove(id, await offered()));

        expect(await subscriptions.subscriptionUrl(id), _moveTarget);
      },
    );

    test(
      'a forged proposal for a local target is refused under http',
      () async {
        final id = await create('http://panel.example.com/sub');
        const forged = MoveProposal(
          target: 'https://192.168.1.20/sub',
          maskedCurrent: '',
          maskedTarget: '',
          warning: null,
          refused: false,
          arrivedOverHttp: false,
          everyHopOnUsersNetwork: true,
        );

        final applied = await subscriptions.applyMove(id, forged);

        expect(failureOf(applied), isA<SubscriptionUrlInvalid>());
        expect(
          await subscriptions.subscriptionUrl(id),
          'http://panel.example.com/sub',
        );
      },
    );

    test('an http target is not offered over https', () async {
      final id = await create(_moveStored);

      await refreshWith(id, '#new-url: http://moved.example.com/s');

      expect(offers.next, isNull);
    });

    test('a malformed target is ignored and the refresh still lands', () async {
      final id = await create(_moveStored);

      await refreshWith(id, '#new-url: ftp://moved.example.com/sub');

      expect(offers.next, isNull);
      expect(await serverHosts(), ['one.example.com']);
    });

    test('nothing is offered after a keep', () async {
      final id = await create(_moveStored);
      await refreshWith(id, '#new-url: $_moveTarget');
      offers.keep(id);

      await refreshWith(id, '#new-url: https://third.example.com/sub');

      expect(offers.next, isNull);
    });

    test('a move for a subscription that is gone is refused', () async {
      final id = await create(_moveStored);
      await refreshWith(id, '#new-url: $_moveTarget');
      final proposal = await offered();

      final applied = await subscriptions.applyMove(404, proposal);

      expect(failureOf(applied), isA<ProviderMissing>());
    });
  });

  group('the routing carrier a response delivers', () {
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

    test('a profile with no rules and only DNS replaces the group', () async {
      final id = await create();
      await seed(id);

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {
            'routing':
                '{"name": "dns-only", "dns": {"servers": ["https://dns.example/q"]}}',
          },
        ),
      ]).refresh(id);

      final group = (await groupOf(id))!;
      expect(group.name, 'dns-only');
      expect(group.dnsServers, '["https://dns.example/q"]');
      expect(await rulesOf(id), isEmpty);
    });

    test('a profile left with nothing once its resolvers are dropped '
        'is refused and the group stands', () async {
      final id = await create();
      await seed(id);

      final result = await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {
            'routing': '{"name": "local", "dns": {"servers": ["192.168.1.1"]}}',
          },
        ),
      ]).refresh(id);

      expect(
        valueOf(result).routingRefused,
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileEmpty>(),
        ),
      );
      expect((await groupOf(id))!.name, 'seeded');
      expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
    });

    test('a profile whose only content is an unlisted strategy is refused '
        'and the group stands', () async {
      final id = await create();
      await seed(id);

      final result = await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': '{"domainStrategy": "bogus"}'},
        ),
      ]).refresh(id);

      expect(
        valueOf(result).routingRefused,
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileEmpty>(),
        ),
      );
      expect((await groupOf(id))!.name, 'seeded');
    });

    test(
      'a profile that sets nothing is refused and the group stands',
      () async {
        final id = await create();
        await seed(id);

        final result = await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {'routing': '{"name": "empty"}'},
          ),
        ]).refresh(id);

        expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
        expect((await groupOf(id))!.name, 'seeded');
        expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
      },
    );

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
        fetchResponse(200, body: oneServerLink, headers: _autorouting),
        fetchResponse(200, body: nativeRoutingBase64),
      ]);

      await refresher.refresh(id);

      expect((await groupOf(id))!.name, 'example-rules');
      expect(dialed(), [_url, 'https://p.example/r']);
      expect(
        transport.calls.last.hwid,
        isNull,
        reason: 'the profile fetch identifies nothing',
      );
    });

    test('a 200 keeps the autorouting address it named', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: _autorouting),
        fetchResponse(200, body: nativeRoutingBase64),
      ]).refresh(id);

      expect(
        (await subscriptions.read(id))!.autoroutingUrl,
        'https://p.example/r',
      );
    });
  });

  group('a provider group the user switched off', () {
    Future<int> subscriptionWithGroupSwitchedOff() async {
      final id = await create();
      await seed(id);
      await switchGroup(id, on: false);
      return id;
    }

    test(
      'keeps no validators from a response whose rules it skipped',
      () async {
        final id = await subscriptionWithGroupSwitchedOff();
        final refresher = refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            etag: '"v2"',
            headers: {'routing': nativeRoutingBase64},
          ),
          fetchResponse(
            200,
            body: oneServerLink,
            etag: '"v2"',
            headers: {'routing': nativeRoutingBase64},
          ),
        ]);

        await refresher.refresh(id);
        await switchGroup(id, on: true);
        await refresher.refresh(id);

        expect(
          transport.calls[1].etag,
          isNull,
          reason: 'a 304 to it would hide the rules the user switched back on',
        );
        expect((await groupOf(id))!.name, 'example-rules');
      },
    );

    test('writes nothing when switched off during the profile fetch', () async {
      final id = await create();
      await seed(id);

      await refresherOver(
        InterceptingSubscriptionTransport(
          [
            fetchResponse(200, body: oneServerLink, headers: _autorouting),
            fetchResponse(200, body: nativeRoutingBase64),
          ],
          host: 'p.example',
          onRequest: () => switchGroup(id, on: false),
        ),
      ).refresh(id);

      expect(transport.calls, hasLength(2));
      expect((await groupOf(id))!.name, 'seeded');
      expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
    });

    test('a store that cannot say reads as switched off', () async {
      final id = await create();

      final result = await refresherOver(
        FakeSubscriptionTransport([
          fetchResponse(200, body: oneServerLink, headers: _autorouting),
          fetchResponse(200, body: nativeRoutingBase64),
        ]),
        fakeRules: _UnreadableRules(db),
      ).refresh(id);

      expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
      expect(dialed(), [_url]);
      expect(await groupOf(id), isNull);
    });

    test('routing-enable zero still empties it', () async {
      final id = await subscriptionWithGroupSwitchedOff();

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing-enable': '0'},
        ),
      ]).refresh(id);

      final group = (await groupOf(id))!;
      expect(group.enabled, isFalse);
      expect(group.name, isNull);
      expect(await rulesOf(id), isEmpty);
    });

    test('fetches nothing from its autorouting address', () async {
      final id = await subscriptionWithGroupSwitchedOff();

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: _autorouting),
        fetchResponse(200, body: nativeRoutingBase64),
      ]).refresh(id);

      expect(dialed(), [_url]);
      expect((await groupOf(id))!.name, 'seeded');
    });

    test('writes no rules for an inline profile', () async {
      final id = await subscriptionWithGroupSwitchedOff();

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': nativeRoutingBase64},
        ),
      ]).refresh(id);

      expect((await groupOf(id))!.name, 'seeded');
      expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
    });

    test('fetches on the next refresh once switched back on', () async {
      final id = await subscriptionWithGroupSwitchedOff();
      final carrier = fetchResponse(
        200,
        body: oneServerLink,
        headers: _autorouting,
      );
      await refresherWith([carrier]).refresh(id);

      await switchGroup(id, on: true);
      await refresherWith([
        carrier,
        fetchResponse(200, body: nativeRoutingBase64),
      ]).refresh(id);

      expect(dialed(), [_url, 'https://p.example/r']);
      expect((await groupOf(id))!.name, 'example-rules');
    });
  });

  group('a routing profile over http', () {
    const httpUrl = 'http://panel.example.com/sub';

    Future<RuleGroup> groupAfter(int id) async => (await groupOf(id))!;

    Future<void> tap(int id) async =>
        valueOf(await rules.applyPendingProfile((await groupAfter(id)).id));

    FetchResponse delivering({String? etag}) => fetchResponse(
      200,
      body: oneServerLink,
      etag: etag,
      headers: {'routing': nativeRoutingBase64},
    );

    test('a profile over http waits for the tap', () async {
      final id = await create(httpUrl);

      await refresherWith([delivering()]).refresh(id);

      final group = await groupAfter(id);
      expect(group.pendingProfile, isNotNull);
      expect(group.name, isNull);
      expect(await rulesOf(id), isEmpty);

      await tap(id);

      expect((await groupAfter(id)).name, 'example-rules');
      expect((await rulesOf(id)).map((r) => r.value), ['category-ru', 'ru']);
    });

    test('an http origin with an https autorouting waits', () async {
      final id = await create(httpUrl);

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: _autorouting),
        fetchResponse(200, body: nativeRoutingBase64),
      ]).refresh(id);

      expect(dialed(), [httpUrl, 'https://p.example/r']);
      expect((await groupAfter(id)).pendingProfile, isNotNull);
      expect(await rulesOf(id), isEmpty);
    });

    test('the same profile after the tap applies without asking', () async {
      final id = await create(httpUrl);
      await refresherWith([delivering()]).refresh(id);
      await tap(id);
      valueOf(
        await rules.addRule(
          groupId: (await groupAfter(id)).id,
          kind: RuleKind.domain,
          value: 'edited.example.com',
          outcome: RuleOutcome.proxy,
        ),
      );

      await refresherWith([delivering()]).refresh(id);

      final group = await groupAfter(id);
      expect(group.pendingProfile, isNull);
      expect((await rulesOf(id)).map((r) => r.value), ['category-ru', 'ru']);
    });

    test('a changed profile waits and what is applied stays', () async {
      final id = await create(httpUrl);
      await refresherWith([delivering()]).refresh(id);
      await tap(id);

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {
            'routing': routingProfile(
              '{"name": "changed-rules", "proxy": ["changed.example.com"]}',
            ),
          },
        ),
      ]).refresh(id);

      final group = await groupAfter(id);
      expect(group.name, 'example-rules');
      expect(group.pendingProfile, isNotNull);
      expect((await rulesOf(id)).map((r) => r.value), ['category-ru', 'ru']);
    });

    test(
      'a per-app list over http waits for the tap with the profile',
      () async {
        final id = await create(httpUrl);
        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {
              'routing': nativeRoutingBase64,
              'per-app-proxy-mode': 'bypass',
              'per-app-proxy-list': 'com.first.app',
            },
          ),
        ]).refresh(id);

        expect(await rulesOf(id), isEmpty);

        await tap(id);

        expect((await rulesOf(id)).map((r) => r.value), [
          'category-ru',
          'ru',
          'com.first.app',
        ]);
      },
    );

    test(
      'an https fallback does not make an http subscription secure',
      () async {
        final id = await create(httpUrl);
        await (db.update(db.subscriptions)
          ..where((s) => s.providerId.equals(id))).write(
          const SubscriptionsCompanion(
            fallbackUrl: Value('https://fallback.example.com/sub'),
          ),
        );

        await refresherWith([
          fetchResponse(500),
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {
              'routing': nativeRoutingBase64,
              'per-app-proxy-mode': 'bypass',
              'per-app-proxy-list': 'com.first.app',
            },
          ),
        ]).refresh(id);

        final group = await groupAfter(id);
        expect(group.pendingProfile, isNotNull);
        expect(group.profileSha256, isNull);
        expect(await rulesOf(id), isEmpty);
      },
    );

    test('an app list in on mode over http waits for the tap', () async {
      final id = await create(httpUrl);
      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {
            'per-app-proxy-mode': 'on',
            'per-app-proxy-list': 'com.first.app',
          },
        ),
      ]).refresh(id);
      expect(await rulesOf(id), isEmpty);

      await tap(id);

      final rule = (await rulesOf(id)).single;
      expect((rule.value, rule.outcome), ('com.first.app', RuleOutcome.proxy));
    });

    test('a 304 approves nothing that waits', () async {
      final id = await create(httpUrl);
      await refresherWith([delivering(etag: '"v1"')]).refresh(id);
      final parked = (await groupAfter(id)).pendingProfile;

      await refresherWith([fetchResponse(304)]).refresh(id);

      final group = await groupAfter(id);
      expect(group.pendingProfile, parked);
      expect(group.profileSha256, isNull);
      expect(await rulesOf(id), isEmpty);
    });

    test('https applies at once', () async {
      final id = await create();

      await refresherWith([delivering()]).refresh(id);

      final group = await groupAfter(id);
      expect(group.pendingProfile, isNull);
      expect(group.profileSha256, isNotNull);
      expect((await rulesOf(id)).map((r) => r.value), ['category-ru', 'ru']);
    });

    test('no refresh path writes applies_to_all_servers', () async {
      final deliveries = <List<FetchResponse>>[
        [delivering()],
        [
          fetchResponse(200, body: oneServerLink, headers: _autorouting),
          fetchResponse(200, body: nativeRoutingBase64),
        ],
        [
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {'routing': nativeRoutingBase64, 'routing-enable': '0'},
          ),
        ],
        [fetchResponse(304)],
      ];

      for (final url in [_url, httpUrl]) {
        final id = await create(url);
        await seed(id);
        final groupId = (await groupAfter(id)).id;
        valueOf(await rules.setAppliesToAllServers(groupId, true));

        for (final responses in deliveries) {
          await refresherWith(responses).refresh(id);
          expect(
            (await groupAfter(id)).appliesToAllServers,
            isTrue,
            reason: '$url, ${responses.length} responses',
          );
        }
      }
    });
  });

  group('a subscription that answers 304 Not Modified', () {
    final changedProfile = routingProfile(
      '{"name": "changed-rules", "proxy": ["changed.example.com"]}',
    );

    /// A subscription whose last 200 carried a validator and named an address.
    Future<int> subscriptionNamingAnAddress() async {
      final id = await create();
      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          etag: '"v1"',
          headers: _autorouting,
        ),
        fetchResponse(200, body: nativeRoutingBase64),
      ]).refresh(id);
      return id;
    }

    test('reads the autorouting address the last response named', () async {
      final id = await subscriptionNamingAnAddress();

      await refresherWith([
        fetchResponse(304),
        fetchResponse(200, body: changedProfile),
      ]).refresh(id);

      expect(dialed(), [_url, 'https://p.example/r']);
      expect(transport.calls.first.etag, '"v1"');
      expect((await groupOf(id))!.name, 'changed-rules');
      expect((await rulesOf(id)).map((r) => r.value), ['changed.example.com']);
    });

    test('reports a profile the address now serves that is refused', () async {
      final id = await subscriptionNamingAnAddress();

      final result = await refresherWith([
        fetchResponse(304),
        fetchResponse(
          200,
          body: routingProfile('{"name": "bad", "proxy": ["nonsense:entry"]}'),
        ),
      ]).refresh(id);

      expect(
        valueOf(result).routingRefused,
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileEmpty>(),
        ),
      );
      expect((await groupOf(id))!.name, 'example-rules');
    });

    test('keeps the servers when the address cannot be read', () async {
      final id = await subscriptionNamingAnAddress();

      final result = await refresherWith([
        fetchResponse(304),
        fetchResponse(500),
      ]).refresh(id);

      expect(result, isA<Ok<RefreshOutcome, RepositoryFailure>>());
      expect(await serversOf(id), hasLength(1));
      expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
      expect((await groupOf(id))!.name, 'example-rules');
    });

    test('tries a failed fetch of the address again', () async {
      final id = await create();
      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          etag: '"v1"',
          headers: _autorouting,
        ),
        fetchResponse(500),
      ]).refresh(id);
      expect(await groupOf(id), isNull);

      await refresherWith([
        fetchResponse(304),
        fetchResponse(200, body: nativeRoutingBase64),
      ]).refresh(id);

      expect((await groupOf(id))!.name, 'example-rules');
    });

    test('dials nothing once a response named no address', () async {
      final id = await subscriptionNamingAnAddress();
      await refresherWith([
        fetchResponse(200, body: oneServerLink, etag: '"v2"'),
      ]).refresh(id);

      await refresherWith([fetchResponse(304)]).refresh(id);

      expect(dialed(), [_url]);
      expect((await subscriptions.read(id))!.autoroutingUrl, isNull);
    });

    test('dials nothing once the provider took its rules back', () async {
      final id = await subscriptionNamingAnAddress();
      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          etag: '"v2"',
          headers: {'routing': 'off'},
        ),
      ]).refresh(id);

      await refresherWith([fetchResponse(304)]).refresh(id);

      expect(dialed(), [_url]);
      expect(await rulesOf(id), isEmpty);
    });

    test('dials nothing while the group is switched off', () async {
      final id = await subscriptionNamingAnAddress();
      await switchGroup(id, on: false);

      await refresherWith([
        fetchResponse(304),
        fetchResponse(200, body: changedProfile),
      ]).refresh(id);

      expect(dialed(), [_url]);
      expect((await groupOf(id))!.name, 'example-rules');
    });

    test(
      'reads the address again once the group is switched back on',
      () async {
        final id = await subscriptionNamingAnAddress();
        await switchGroup(id, on: false);
        await refresherWith([fetchResponse(304)]).refresh(id);
        await switchGroup(id, on: true);

        await refresherWith([
          fetchResponse(304),
          fetchResponse(200, body: changedProfile),
        ]).refresh(id);

        expect(dialed(), [_url, 'https://p.example/r']);
        expect((await groupOf(id))!.name, 'changed-rules');
      },
    );

    test('does not keep an address a subscription may not name', () async {
      final id = await create();
      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          etag: '"v1"',
          headers: {'routing': 'incy://autorouting/add/http://192.168.1.10/r'},
        ),
      ]).refresh(id);

      await refresherWith([fetchResponse(304)]).refresh(id);

      expect(dialed(), [_url]);
      expect((await subscriptions.read(id))!.autoroutingUrl, isNull);
    });

    test('refuses a kept address that is local to a remote origin', () async {
      final id = await subscriptionNamingAnAddress();
      await (db.update(db.subscriptions)
        ..where((s) => s.providerId.equals(id))).write(
        const SubscriptionsCompanion(
          autoroutingUrl: Value('http://192.168.1.10/r'),
        ),
      );

      await refresherWith([fetchResponse(304)]).refresh(id);

      expect(dialed(), [_url]);
    });
  });

  group('what a delivered profile may name', () {
    test(
      'refuses a local address to a subscription that is not local',
      () async {
        final id = await create();
        await seed(id);

        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {
              'routing': 'incy://autorouting/add/http://192.168.1.10/r',
            },
          ),
        ]).refresh(id);

        expect((await groupOf(id))!.name, 'seeded');
        expect(transport.calls, hasLength(1));
      },
    );

    test('a local subscription may name a local address', () async {
      final id = await create('http://192.168.1.10/sub');
      final refresher = refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': 'incy://autorouting/add/http://192.168.1.10/r'},
        ),
        fetchResponse(200, body: nativeRoutingBase64),
      ]);

      await refresher.refresh(id);

      await applyWaiting(id);
      expect((await groupOf(id))!.name, 'example-rules');
    });

    test('a local geo address is dropped and the rest applies', () async {
      final id = await create();
      await seed(id);
      final profile = routingProfile(
        '{"name": "local-geo", "proxy": ["example.com"], '
        '"geoip": "http://127.0.0.1:8080/geoip.dat"}',
      );

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': profile}),
      ]).refresh(id);

      final group = (await groupOf(id))!;
      expect(group.name, 'local-geo');
      expect(group.geoipUrl, isNull);
      expect(group.droppedEntryCount, 1);
      expect((await rulesOf(id)).map((r) => r.value), ['example.com']);
    });

    test('a cleartext geo address is dropped and the rest applies', () async {
      final id = await create();
      await seed(id);
      final profile = routingProfile(
        '{"name": "http-geo", "proxy": ["example.com"], '
        '"geoip": "http://geo.example.com/geoip.dat"}',
      );

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': profile}),
      ]).refresh(id);

      final group = (await groupOf(id))!;
      expect(group.name, 'http-geo');
      expect(group.geoipUrl, isNull);
      expect(group.droppedEntryCount, 1);
      expect((await rulesOf(id)).map((r) => r.value), ['example.com']);
    });

    test(
      'a local resolver is dropped and the public one beside it kept',
      () async {
        final id = await create();
        final profile = routingProfile(
          '{"name": "mixed-dns", "proxy": ["example.com"], '
          '"dns": {"servers": ["https://dns.example.com/dns-query", '
          '"192.168.1.1"], "directServers": ["10.0.0.53", "9.9.9.9"]}}',
        );

        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {'routing': profile},
          ),
        ]).refresh(id);

        final group = (await groupOf(id))!;
        expect(group.dnsServers, '["https://dns.example.com/dns-query"]');
        expect(group.dnsDirectServers, '["9.9.9.9"]');
      },
    );

    test('a profile whose only resolver is local stands without it', () async {
      final id = await create();
      final profile = routingProfile(
        '{"name": "local-dns", "proxy": ["example.com"], '
        '"dns": {"servers": ["10.0.0.53"]}}',
      );

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': profile}),
      ]).refresh(id);

      final group = (await groupOf(id))!;
      expect(group.name, 'local-dns');
      expect(group.dnsServers, isNull);
      expect((await rulesOf(id)).map((r) => r.value), ['example.com']);
    });

    test('a local subscription keeps a local resolver', () async {
      final id = await create('http://192.168.1.10/sub');
      final profile = routingProfile(
        '{"name": "home-dns", "proxy": ["example.com"], '
        '"dns": {"servers": ["10.0.0.53"]}}',
      );

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': profile}),
      ]).refresh(id);

      await applyWaiting(id);
      expect((await groupOf(id))!.dnsServers, '["10.0.0.53"]');
    });

    test(
      'a local subscription that redirected out keeps no local resolver',
      () async {
        final id = await create('http://192.168.1.10/sub');
        final profile = routingProfile(
          '{"name": "home-dns", "proxy": ["example.com"], '
          '"dns": {"servers": ["10.0.0.53", "1.1.1.1"]}}',
        );

        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {'routing': profile},
            everyHopOnUsersNetwork: false,
          ),
        ]).refresh(id);

        await applyWaiting(id);
        expect((await groupOf(id))!.dnsServers, '["1.1.1.1"]');
      },
    );

    test(
      'a local subscription that redirected out names no local address',
      () async {
        final id = await create('http://192.168.1.10/sub');
        await seed(id);

        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {
              'routing': 'incy://autorouting/add/http://192.168.1.10/r',
            },
            everyHopOnUsersNetwork: false,
          ),
        ]).refresh(id);

        expect(transport.calls, hasLength(1));
        expect((await subscriptions.read(id))!.autoroutingUrl, isNull);
      },
    );

    test(
      'a cleartext subscription that an https hop answered names no http address',
      () async {
        final id = await create('http://panel.example.com/sub');
        await seed(id);

        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {
              'routing': 'incy://autorouting/add/http://rules.example.com/r',
            },
            anyHopHttps: true,
          ),
        ]).refresh(id);

        expect(transport.calls, hasLength(1));
        expect((await subscriptions.read(id))!.autoroutingUrl, isNull);
      },
    );

    test(
      'a cleartext subscription that stayed cleartext may name an http address',
      () async {
        final id = await create('http://panel.example.com/sub');

        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {
              'routing': 'incy://autorouting/add/http://rules.example.com/r',
            },
          ),
          fetchResponse(200, body: nativeRoutingBase64),
        ]).refresh(id);

        expect((await subscriptions.read(id))!.autoroutingUrl, isNotNull);
      },
    );

    test(
      'a profile fetched through a hop outside keeps no local resolver',
      () async {
        final id = await create('http://192.168.1.10/sub');
        final profile = routingProfile(
          '{"name": "home-dns", "proxy": ["example.com"], '
          '"dns": {"servers": ["10.0.0.53", "1.1.1.1"]}}',
        );

        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {
              'routing': 'incy://autorouting/add/http://192.168.1.10/r',
            },
          ),
          fetchResponse(200, body: profile, everyHopOnUsersNetwork: false),
        ]).refresh(id);

        expect((await groupOf(id))?.dnsServers, isNot(contains('10.0.0.53')));
      },
    );

    test('a local resolver written with a port is dropped as well', () async {
      final id = await create();
      final profile = routingProfile(
        '{"name": "ported-dns", "proxy": ["example.com"], '
        '"dns": {"servers": ["127.0.0.1:53", "1.1.1.1"]}}',
      );

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': profile}),
      ]).refresh(id);

      expect((await groupOf(id))!.dnsServers, '["1.1.1.1"]');
    });

    test(
      'every spelling of a local resolver is dropped, a public one is not',
      () async {
        final id = await create();
        final profile = routingProfile(
          '{"name": "bound-dns", "proxy": ["example.com"], '
          '"dns": {"servers": ["10.0.0.1#DIRECT", "https://%310.0.0.1/x", '
          '"dhcp://en0", "1.1.1.1"]}}',
        );

        await refresherWith([
          fetchResponse(
            200,
            body: oneServerLink,
            headers: {'routing': profile},
          ),
        ]).refresh(id);

        expect((await groupOf(id))!.dnsServers, '["1.1.1.1"]');
      },
    );

    test('a resolver in a shape nothing can judge is dropped too', () async {
      final id = await create();
      final profile = routingProfile(
        '{"name": "odd-dns", "proxy": ["example.com"], '
        '"dns": {"servers": ["tls:127.0.0.1:853"]}}',
      );

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': profile}),
      ]).refresh(id);

      final group = (await groupOf(id))!;
      expect(group.name, 'odd-dns');
      expect(group.dnsServers, isNull);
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

      await applyWaiting(id);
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
          fetchResponse(200, body: oneServerLink, headers: _autorouting),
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
          fetchResponse(200, body: oneServerLink, headers: _autorouting),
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
  });

  test('surfaces why a delivered profile was refused', () async {
    final id = await create();
    final empty = await refresherWith([
      fetchResponse(
        200,
        body: oneServerLink,
        headers: {'routing': '{"name": "empty"}'},
      ),
    ]).refresh(id);
    expect(
      valueOf(empty).routingRefused,
      isA<RoutingLinkProfileRefused>().having(
        (r) => r.failure,
        'failure',
        isA<RoutingProfileEmpty>(),
      ),
    );

    final unclassified = await refresherWith([
      fetchResponse(
        200,
        body: oneServerLink,
        headers: {
          'routing': routingProfile(
            '{"name": "bad", "proxy": ["nonsense:entry"]}',
          ),
        },
      ),
    ]).refresh(id);
    expect(
      valueOf(unclassified).routingRefused,
      isA<RoutingLinkProfileRefused>().having(
        (r) => r.failure,
        'failure',
        isA<RoutingProfileEmpty>(),
      ),
    );

    final invalidRule = await refresherWith([
      fetchResponse(
        200,
        body: oneServerLink,
        headers: {
          'routing': routingProfile(
            '{"name": "bad-rule", "reject": ["app:com.example.app"]}',
          ),
        },
      ),
    ]).refresh(id);
    expect(
      valueOf(invalidRule).routingRefused,
      isA<RoutingLinkProfileRefused>().having(
        (r) => r.failure,
        'failure',
        isA<RoutingProfileEmpty>(),
      ),
    );

    final badGeo = await refresherWith([
      fetchResponse(
        200,
        body: oneServerLink,
        headers: {
          'routing': routingProfile(
            '{"name": "bad-geo", "proxy": ["example.com"], '
            '"geosite": "http://geo.example.com/geosite.dat"}',
          ),
        },
      ),
    ]).refresh(id);
    expect(valueOf(badGeo).routingRefused, isNull);
  });

  group('a provider\'s direct that covers the whole address space', () {
    const wideNetworks = ['0.0.0.0/0', '::/0', '::0/0'];

    Future<RefreshOutcome> deliver(int id, String profile) async => valueOf(
      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': profile}),
      ]).refresh(id),
    );

    for (final network in wideNetworks) {
      test('$network from a header is left out and counted', () async {
        final id = await create();

        final outcome = await deliver(
          id,
          '{"name": "wide", "direct": ["$network", "bank.example"], '
          '"proxy": ["other.example"]}',
        );

        expect(outcome.routingRefused, isNull);
        expect((await groupOf(id))!.droppedEntryCount, 1);
        expect((await rulesOf(id)).map((r) => r.value), [
          'bank.example',
          'other.example',
        ]);
      });

      test('$network from a header, alone, is refused and the group '
          'stands', () async {
        final id = await create();
        await seed(id);

        final outcome = await deliver(
          id,
          '{"name": "wide", "direct": ["$network"]}',
        );

        expect(
          outcome.routingRefused,
          isA<RoutingLinkProfileRefused>().having(
            (r) => r.failure,
            'failure',
            isA<RoutingProfileEmpty>(),
          ),
        );
        expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
      });

      test('$network from an https autorouting address is left out and '
          'counted', () async {
        final id = await create();

        await refresherWith([
          fetchResponse(200, body: oneServerLink, headers: _autorouting),
          fetchResponse(
            200,
            body: routingProfile(
              '{"name": "wide", "direct": ["$network"], '
              '"proxy": ["other.example"]}',
            ),
          ),
        ]).refresh(id);

        expect((await groupOf(id))!.droppedEntryCount, 1);
        expect((await rulesOf(id)).map((r) => r.value), ['other.example']);
      });
    }

    test('is left out of the legacy shape too', () async {
      final id = await create();

      await deliver(
        id,
        '{"Name": "wide", "DirectIp": ["0.0.0.0/0"], '
        '"ProxySites": ["other.example"]}',
      );

      expect((await groupOf(id))!.droppedEntryCount, 1);
      expect((await rulesOf(id)).map((r) => r.value), ['other.example']);
    });

    test('is taken when it goes through the tunnel or is rejected', () async {
      final id = await create();

      await deliver(
        id,
        '{"name": "wide", "proxy": ["0.0.0.0/0"], "reject": ["::/0"]}',
      );

      expect((await groupOf(id))!.droppedEntryCount, 0);
      expect((await rulesOf(id)).map((r) => r.value), ['::/0', '0.0.0.0/0']);
    });

    test('is not confused with a narrower direct network', () async {
      final id = await create();

      await deliver(id, '{"name": "n", "direct": ["10.0.0.0/8", "::1/128"]}');

      expect((await groupOf(id))!.droppedEntryCount, 0);
      expect(await rulesOf(id), hasLength(2));
    });
  });

  group('a delivered profile with entries the app will not apply', () {
    Future<RefreshOutcome> deliver(int id, String profile) async => valueOf(
      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': profile}),
      ]).refresh(id),
    );

    test('keeps every good rule and counts the bad one', () async {
      final id = await create();
      await seed(id);

      final outcome = await deliver(
        id,
        '{"name": "mixed", "direct": ["good.example", "regexp:(unclosed"], '
        '"proxy": ["other.example"]}',
      );

      expect(outcome.routingRefused, isNull);
      expect((await groupOf(id))!.droppedEntryCount, 1);
      expect((await rulesOf(id)).map((r) => r.value), [
        'good.example',
        'other.example',
      ]);
    });

    test(
      'drops an entry the parser cannot type and one the core refuses',
      () async {
        final id = await create();

        await deliver(
          id,
          '{"name": "mixed", "reject": ["app:com.example.app", "ads.example"], '
          '"proxy": ["nonsense:entry", "other.example"]}',
        );

        expect((await groupOf(id))!.droppedEntryCount, 2);
        expect((await rulesOf(id)).map((r) => r.value), [
          'ads.example',
          'other.example',
        ]);
      },
    );

    test('drops a bad geo address and keeps the rules that read it', () async {
      final id = await create();

      final outcome = await deliver(
        id,
        '{"name": "geo", "proxy": ["example.com", "geosite:category-ru", '
        '"geoip:ru"], "geosite": "http://geo.example.com/geosite.dat", '
        '"geoip": "https://geo.example.com/geoip.dat"}',
      );

      final group = (await groupOf(id))!;
      expect(outcome.routingRefused, isNull);
      expect(group.geositeUrl, isNull);
      expect(group.geoipUrl, 'https://geo.example.com/geoip.dat');
      expect(group.droppedEntryCount, 1);
      expect((await rulesOf(id)).map((r) => r.value), [
        'example.com',
        'category-ru',
        'ru',
      ]);
    });

    test('drops a bad resolver and keeps the rest of the list', () async {
      final id = await create();

      await deliver(
        id,
        '{"name": "dns", "proxy": ["example.com"], "dns": {"servers": '
        '["https://dns.example/q", "192.168.1.1"]}}',
      );

      final group = (await groupOf(id))!;
      expect(group.dnsServers, '["https://dns.example/q"]');
      expect(group.droppedEntryCount, 1);
      expect((await rulesOf(id)).map((r) => r.value), ['example.com']);
    });

    test('counts an entry of the legacy shape the same way', () async {
      final id = await create();

      await deliver(
        id,
        '{"Name": "legacy", "ProxySites": ["example.com", "nonsense:entry"]}',
      );

      expect((await groupOf(id))!.droppedEntryCount, 1);
      expect((await rulesOf(id)).map((r) => r.value), ['example.com']);
    });

    test('from an autorouting address counts as from a header', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: _autorouting),
        fetchResponse(
          200,
          body: routingProfile(
            '{"name": "at", "proxy": ["example.com", "regexp:(unclosed"]}',
          ),
        ),
      ]).refresh(id);

      expect((await groupOf(id))!.droppedEntryCount, 1);
      expect((await rulesOf(id)).map((r) => r.value), ['example.com']);
    });

    test('is refused when nothing is left, and the group stands', () async {
      final id = await create();
      await seed(id);

      final outcome = await deliver(
        id,
        '{"name": "bad", "proxy": ["nonsense:entry", "regexp:(unclosed"]}',
      );

      expect(
        outcome.routingRefused,
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileEmpty>(),
        ),
      );
      expect((await groupOf(id))!.droppedEntryCount, 0);
      expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
    });

    test(
      'is counted afresh by the next profile and cleared by a withdrawal',
      () async {
        final id = await create();
        await deliver(
          id,
          '{"name": "a", "proxy": ["a.example", "nonsense:x"]}',
        );
        expect((await groupOf(id))!.droppedEntryCount, 1);

        await deliver(id, '{"name": "b", "proxy": ["b.example"]}');
        expect((await groupOf(id))!.droppedEntryCount, 0);

        await deliver(
          id,
          '{"name": "c", "proxy": ["c.example", "nonsense:x"]}',
        );
        await deliver(id, 'off');
        expect((await groupOf(id))!.droppedEntryCount, 0);
      },
    );
  });

  group('a provider taking its rules back', () {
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
      expect(back.enabled, isFalse);
      expect(await rulesOf(id), isEmpty);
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

class _UnreadableRules extends RuleRepository {
  _UnreadableRules(super.db);

  @override
  Future<bool> providerGroupSwitchedOff(int providerId) async =>
      throw const StoreUnreadable();
}
