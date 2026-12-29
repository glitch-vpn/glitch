// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/no_servers_text.dart';
import 'package:glitch/core/l10n/provider_fact_text.dart';
import 'package:glitch/core/l10n/subscription_text.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_group_fetcher.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/subscription_refresher.dart';
import 'package:glitch/data/net/update_route.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/payload_limit.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/sources/routing_profile.dart';
import 'package:glitch/data/sources/rule_content.dart';

import '../../support/base64_text.dart';
import '../../support/console.dart';
import '../../support/ended_leave.dart';
import '../../support/fake_fetch_passes.dart';
import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/gated_settings.dart';
import '../../support/fixtures.dart';
import '../../support/results.dart';
import '../../support/routing_fixtures.dart';
import '../../support/stored_notices.dart';

const _url = 'https://panel.example.com/sub';

const _storedAddress = 'https://panel.example.com/sub/token';

const _autorouting = {'routing': 'incy://autorouting/add/https://p.example/r'};

/// A profile for the body carrier, named apart from the header fixture so a test
/// reading the stored group can tell which of the two won.
final _bodyRoutingBase64 = routingProfile(
  '{"name": "body-rules", "proxy": ["body.example.com"]}',
);

String _servers(int count) =>
    [for (var i = 0; i < count; i++) 'socks://h$i.example:1'].join('\n');

/// Holds what cannot be sent to another isolate.
class _HeadersNoWorkerTakes extends MapView<String, String> {
  _HeadersNoWorkerTakes() : super({});

  final port = ReceivePort()..close();
}

void main() {
  var now = DateTime.utc(2026, 8, 8, 12);

  late AppDatabase db;
  late SubscriptionRepository subscriptions;
  late ConfigRepository configs;
  late SettingsRepository settings;
  late RuleRepository rules;
  late ActiveConnection active;
  late FakeSubscriptionTransport transport;

  void open(AppDatabase store) {
    db = store;
    subscriptions = SubscriptionRepository(db);
    active = ActiveConnection(FakeVpnService(), SettingsRepository(db));
    configs = ConfigRepository(db, active);
    settings = SettingsRepository(db);
    rules = RuleRepository(db);
  }

  setUp(() => open(AppDatabase.inMemory()));

  tearDown(() => db.close());

  Future<int> create([String url = _url]) async =>
      valueOf(await subscriptions.createSubscription(url)).providerId;

  SubscriptionRefresher refresherOver(
    FakeSubscriptionTransport fakeTransport, {
    RuleRepository? fakeRules,
    int? Function()? trafficSpell,
    int maximumServers = maximumAnsweredServers,
    bool recordsNoAnswer = true,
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
      trafficSpell: trafficSpell ?? () => 0,
      maximumServers: maximumServers,
      recordsNoAnswer: recordsNoAnswer,
    );
  }

  SubscriptionRefresher refresherWith(
    List<FetchResponse> responses, {
    int maximumServers = maximumAnsweredServers,
    bool recordsNoAnswer = true,
  }) => refresherOver(
    FakeSubscriptionTransport(responses),
    maximumServers: maximumServers,
    recordsNoAnswer: recordsNoAnswer,
  );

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

  SubscriptionRefresher overHttp({
    UpdateRoutes? routes,
    Duration totalTimeout = const Duration(minutes: 5),
    int maximumServers = maximumAnsweredServers,
  }) {
    final client = HttpSubscriptionTransport(
      version: 'test',
      routes: routes,
      totalTimeout: totalTimeout,
    );
    addTearDown(client.close);
    return SubscriptionRefresher(
      transport: client,
      subscriptions: subscriptions,
      configs: configs,
      settings: settings,
      active: active,
      rules: rules,
      nowUtc: () => now,
      maximumServers: maximumServers,
    );
  }

  /// Relays to loopback that turn every name into this machine.
  Future<RelayedUpdates> relayTo(int port) async {
    final passes = FakeFetchPasses();
    addTearDown(passes.close);
    final pass = await passes.openPass(
      Uri(scheme: 'http', host: 'provider.test', port: port),
      const ProviderOwner(1),
    );
    return RelayedUpdates(valueOf(ProxyAddress.parse(pass.address)));
  }

  /// A provider that answers with [status] and [body], then closes: HTTP/1.0,
  /// with neither a length nor chunks.
  Future<int> unframedHost(
    String Function() body, {
    String status = '200 OK',
  }) async {
    final host = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(host.close);
    host.listen((socket) async {
      await socket.first;
      socket.add(
        utf8.encode(
          'HTTP/1.0 $status\r\nETag: "one"\r\n'
          'Profile-Title: Provider\r\n\r\n${body()}',
        ),
      );
      await socket.flush();
      await socket.close();
    });
    return host.port;
  }

  const secondLink = 'vless://uuid@two.example.com:443?sni=two.example.com#Two';

  test('a provider that names no end of its answer is added, and adds and '
      'changes servers later', () async {
    var body = oneServerLink;
    final port = await unframedHost(() => body);
    final id = await create('http://127.0.0.1:$port/sub');

    final added = valueOf(await overHttp().refresh(id));
    expect(added.failure, isNull);
    expect(await serversOf(id), hasLength(1));
    final row = (await subscriptions.read(id))!;
    expect(row.state, SubscriptionState.ok);
    expect(row.etag, isNull, reason: 'a 304 would keep a cut list for good');

    body = '${oneServerLink.split('#').first}#Renamed\n$secondLink';
    await overHttp().refresh(id);
    expect(
      [for (final server in await serversOf(id)) server.name],
      ['Renamed', 'Two'],
    );
  });

  test('a body cut once takes no server away, and one that is always empty '
      'clears no list', () async {
    var bodies = <String>[];
    var asked = 0;
    final port = await unframedHost(
      () => bodies[asked++ < bodies.length ? asked - 1 : bodies.length - 1],
    );
    final id = await create('http://127.0.0.1:$port/sub');
    const whole = '$oneServerLink\n$secondLink';
    await refresherWith([fetchResponse(200, body: whole)]).refresh(id);
    final before = await serversOf(id);
    expect(before, hasLength(2));

    final nameCut = whole.substring(0, whole.length - 2);
    final addressCut = whole.substring(0, whole.length - 12);
    for (final (answers, requests) in [
      ([''], 1),
      (['$oneServerLink\n', whole], 2),
      (['$oneServerLink\n', ''], 2),
      ([nameCut], 1),
      ([addressCut], 1),
      ([addressCut, '$oneServerLink\n'], 1),
      (['$oneServerLink\n', addressCut], 2),
    ]) {
      bodies = answers;
      asked = 0;
      await overHttp().refresh(id);
      expect(await serversOf(id), before, reason: '$answers');
      expect(asked, requests, reason: '$answers');
    }
  });

  test('a server missing from the page twice in one update goes', () async {
    var body = oneServerLink;
    var asked = 0;
    final port = await unframedHost(() {
      asked++;
      return body;
    });
    final id = await create('http://127.0.0.1:$port/sub');
    await overHttp().refresh(id);
    expect(asked, 1);

    for (final key in ['first', 'second', 'third']) {
      asked = 0;
      body = 'vless://$key@one.example.com:443#One';
      await overHttp().refresh(id);
      expect(
        [for (final server in await serversOf(id)) server.rawLink],
        [body],
      );
      expect(asked, 2);
    }
  });

  test('a link shortened by the first list goes when the whole one '
      'comes, though the page is not heard twice', () async {
    const whole = '$oneServerLink\n$secondLink';
    String? body = whole.substring(0, whole.length - 12);
    final later = [whole, ''];
    final port = await unframedHost(() => body ?? later.removeAt(0));
    final id = await create('http://127.0.0.1:$port/sub');
    await overHttp().refresh(id);
    expect(await serversOf(id), hasLength(2));

    body = null;
    await overHttp().refresh(id);
    expect(
      [for (final server in await serversOf(id)) server.rawLink],
      [oneServerLink, secondLink],
    );
  });

  test('a lapsed plan is told, and its list kept up, by a server and with '
      'no end named', () async {
    final port = await unframedHost(
      () => '$oneServerLink\n$secondLink',
      status: '402 Payment Required',
    );
    final id = await create('http://provider.test:$port/sub');
    await refresherWith([fetchResponse(200, body: oneServerLink)]).refresh(id);

    await overHttp(routes: FixedUpdateRoute(await relayTo(port))).refresh(id);

    expect(
      (await subscriptions.read(id))!.state,
      SubscriptionState.paymentRequired,
    );
    expect(await serversOf(id), hasLength(2));
  });

  test('a refusal by the only road there is ends the subscription as a '
      'direct one does', () async {
    final host = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => host.close(force: true));
    host.listen((request) {
      request.response
        ..statusCode = HttpStatus.gone
        ..write('The plan is over')
        ..close();
    });
    final id = await create('http://provider.test:${host.port}/sub');
    await refresherWith([fetchResponse(200, body: oneServerLink)]).refresh(id);

    final outcome = valueOf(
      await overHttp(
        routes: FixedUpdateRoute(await relayTo(host.port)),
      ).refresh(id),
    );

    expect(outcome.failure?.status, HttpStatus.gone);
    expect(outcome.failure?.chosenRoute, isNull);
    expect((await subscriptions.read(id))!.state, SubscriptionState.ended);
    expect(await serversOf(id), hasLength(1));
  });

  test('the second address has its half of the time when the first '
      'drips', () async {
    final host = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => host.close(force: true));
    final base = 'http://127.0.0.1:${host.port}';
    host.listen((request) async {
      if (request.uri.path == '/other') {
        request.response.write('$oneServerLink\n$secondLink');
        return request.response.close();
      }
      final socket = await request.response.detachSocket(writeHeaders: false);
      unawaited(socket.done.then((_) {}, onError: (_) {}));
      socket.add(
        ascii.encode('HTTP/1.1 200 OK\r\nContent-Length: 40000\r\n\r\n'),
      );
      final drip = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => socket.add([0x61]),
      );
      addTearDown(drip.cancel);
    });
    final id = await create('$base/sub');
    await refresherWith([
      fetchResponse(
        200,
        body: oneServerLink,
        headers: {'fallback-url': '$base/other'},
      ),
    ]).refresh(id);

    final spent = Stopwatch()..start();
    final result = valueOf(
      await overHttp(totalTimeout: const Duration(seconds: 2)).refresh(id),
    );

    expect(result.failure, isNull);
    expect(await serversOf(id), hasLength(2));
    expect(spent.elapsed, lessThan(const Duration(seconds: 2)));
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

    test(
      'a malformed UTF-8 byte in a comment keeps readable servers',
      () async {
        final id = await create();
        final bytes = Uint8List.fromList([
          ...utf8.encode('$oneServerLink\n# '),
          0xff,
        ]);

        await refresherWith([
          FetchResponse(
            status: const StatusCode(200),
            everyHopOnUsersNetwork: false,
            anyHopHttps: true,
            body: bytes,
          ),
        ]).refresh(id);

        expect((await serversOf(id)).map((server) => server.host), [
          'one.example.com',
        ]);
        expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
      },
    );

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

    test('a 200 of plain words and a subscription header keeps the list and '
        'applies the header', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);

      final result = await refresherWith([
        fetchResponse(
          200,
          body: 'Back in an hour',
          headers: {'profile-title': 'Ended'},
        ),
      ]).refresh(id);

      expect(await serversOf(id), hasLength(1));
      expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
      expect(valueOf(result).failure, isNull);
    });

    for (final headers in const [
      {'profile-title': 'Panel'},
      {'subscription-userinfo': 'download=1; total=10; expire=4102444800'},
      {'support-url': 'https://support.example.com'},
    ]) {
      test('a web page over servers that stand is a failed update, with '
          '${headers.keys.single} too', () async {
        final id = await create();
        await configs.addConfigs(oneServerLink, providerId: id);

        final result = await refresherWith([
          fetchResponse(
            200,
            body: '<!doctype html>\n<html><body>Welcome</body></html>',
            headers: headers,
          ),
        ]).refresh(id);

        expect(await serversOf(id), hasLength(1));
        final row = (await subscriptions.read(id))!;
        expect(row.state, SubscriptionState.transient);
        expect(row.lastSuccessAt, isNull);
        expect(valueOf(result).failure?.status, 200);
      });
    }

    for (final line in const [
      'https://panel.example.com:8443',
      'vless://11111111-1111-1111-1111-111111111111@page.example.com:443',
      'ss://broken',
    ]) {
      for (final headers in const [
        <String, String>{},
        {'profile-title': 'Panel'},
      ]) {
        test('a web page with the line $line gives no servers, with '
            '${headers.length} subscription headers', () async {
          final page = '<!doctype html>\n<body>\n$line\n</body>';
          final saved = await create();
          await configs.addConfigs(oneServerLink, providerId: saved);
          final before = (await serversOf(saved)).single.rawLink;

          await refresherWith([
            fetchResponse(200, body: page, headers: headers),
          ]).refresh(saved);

          expect((await serversOf(saved)).single.rawLink, before);
          expect(
            (await subscriptions.read(saved))!.state,
            SubscriptionState.transient,
          );

          final added = await create('https://panel.example.com/added');
          await refresherWith([
            fetchResponse(200, body: page, headers: headers),
          ]).refresh(added);

          expect(await serversOf(added), isEmpty);
          expect(
            subscriptions.noServersOf(added)!.reason,
            NoServersReason.noSubscription,
          );
        });
      }
    }

    test('a list nobody can read leaves the servers, signed or not, and says '
        'why to a subscription without any', () async {
      const signed = {'profile-title': 'Panel'};
      for (final (status, headers, body) in [
        (200, signed, 'vless://example.com'),
        (402, signed, 'vless://example.com'),
        (200, signed, 'vless://example.com\nssr://a'),
        (200, const <String, String>{}, 'vless://example.com\nssr://a'),
      ]) {
        final id = await create(
          'https://panel.example.com/$status/${headers.length}/${body.length}',
        );
        await configs.addConfigs(oneServerLink, providerId: id);
        await refresherWith([
          fetchResponse(status, body: body, headers: headers),
        ]).refresh(id);
        expect(await serversOf(id), hasLength(1), reason: '$status $body');
      }

      final empty = await create('https://panel.example.com/empty');
      await refresherWith([
        fetchResponse(200, body: 'vless://example.com', headers: signed),
      ]).refresh(empty);
      final noServers = subscriptions.noServersOf(empty)!;
      expect(noServers.reason, NoServersReason.unreadable);
      expect(noServers.unreadCount, 1);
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

    test('AmneziaWG links are stored from a signed or unsigned list', () async {
      final config = '''
[Interface]
PrivateKey = $wireguardPrivateKey
Address = 10.24.0.2/32
Jc = 4

[Peer]
PublicKey = $wireguardPublicKey
AllowedIPs = 0.0.0.0/0
Endpoint = awg.example.invalid:51820
''';
      final payload = base64Url.encode(utf8.encode(config)).replaceAll('=', '');
      for (final headers in <Map<String, String>>[
        {},
        {'profile-title': 'Panel'},
      ]) {
        final id = await create();
        await refresherWith([
          fetchResponse(
            200,
            headers: headers,
            body: 'vpn://$payload#Panel\namneziawg://$payload#INCY',
          ),
        ]).refresh(id);

        final servers = await serversOf(id);
        expect(
          servers.map((server) => server.name),
          unorderedEquals(['Panel', 'INCY']),
        );
        expect(
          servers.map((server) => server.rawLink),
          everyElement(startsWith('awg://')),
        );
        expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
      }
    });

    test('a signed list whose only server is broken keeps the last one', () async {
      const direct =
          '{"tag":"direct","protocol":"freedom"},'
          '{"tag":"block","protocol":"blackhole"}';
      for (final body in [
        '{"remarks":"n","outbounds":[{"tag":"proxy","settings":{}},$direct]}',
        '[{"remarks":"n","outbounds":{}},{"remarks":"m","outbounds":[$direct]}]',
        'proxies: [{name: n, type: hysteria2, server: a.test, ports: [443, 444], password: {}}]',
        'proxies: {name: n}',
      ]) {
        final id = await create();
        await configs.addConfigs(oneServerLink, providerId: id);
        await refresherWith([
          fetchResponse(200, headers: {'profile-title': 'Panel'}, body: body),
        ]).refresh(id);

        expect((await serversOf(id)).single.rawLink, oneServerLink);
      }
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
      expect(valueOf(result).refused, isEmpty);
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

    test('a 402 too large to read notes no refusal', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(402, body: 'x' * (maximumPayloadBytes + 1)),
      ]).refresh(id);

      expect(await storedNotices(db, kind: NoticeKind.updateRefused), isEmpty);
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
        fetchResponse(200, body: 'masque://unsupported'),
      ]).refresh(id);

      expect((await serversOf(id)).single.rawLink, oneServerLink);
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

    test('of as many servers as an answer may hold is taken whole', () async {
      final id = await create();

      final result = await refresherWith([
        fetchResponse(200, body: _servers(3)),
      ], maximumServers: 3).refresh(id);

      expect(valueOf(result).failure, isNull);
      expect(await serversOf(id), hasLength(3));
    });

    for (final (what, answer) in [
      ('of one server more', fetchResponse(200, body: _servers(4))),
      (
        'of so many links to nowhere and a server',
        fetchResponse(
          200,
          body: '${'vless://uuid@0.0.0.0:1#Note\n' * 4}$oneServerLink',
        ),
      ),
      ('over the byte cap', FetchResponse.failed(const AnswerTooLarge())),
      (
        'over the byte cap once it is text',
        FetchResponse(
          status: const StatusCode(200),
          everyHopOnUsersNetwork: false,
          anyHopHttps: true,
          body: Uint8List(maximumPayloadBytes ~/ 2)
            ..fillRange(0, maximumPayloadBytes ~/ 2, 0xff),
        ),
      ),
    ]) {
      test(
        '$what is too large: the servers stay, and it waits a day',
        () async {
          final id = await create();
          await configs.addConfigs(oneServerLink, providerId: id);

          final outcome = valueOf(
            await refresherWith(
              [answer],
              maximumServers: 3,
              recordsNoAnswer: false,
            ).refresh(id),
          );

          expect(outcome.failure!.kind, FetchFailureKind.tooLarge);
          expect(outcome.noServers!.reason, NoServersReason.tooLarge);
          final saved =
              (await SubscriptionRepository(db).watchAll().first).single;
          expect(
            saved.line(AppLocale.en.buildSync().subscription, now),
            'Subscription is too large',
          );
          expect(outcome.held!.until, now.add(rejectedRetryInterval));
          final row = (await subscriptions.read(id))!;
          expect(row.state, SubscriptionState.transient);
          expect(row.lastFetchAt!.toUtc(), now);
          expect((await serversOf(id)).map((s) => s.host), ['one.example.com']);
        },
      );
    }

    test(
      'that the worker does not finish may pass, and waits no day',
      () async {
        final id = await create();
        final broken = fetchResponse(
          200,
          body: oneServerLink,
          headers: _HeadersNoWorkerTakes(),
        );

        final outcome = valueOf(await refresherWith([broken]).refresh(id));

        expect(outcome.failure!.kind, FetchFailureKind.other);
        expect(outcome.held, isNull);
      },
    );

    test('too large keeps its wait whatever a backup without servers answers, '
        'and gives none to an address that did not answer', () async {
      final id = await create();
      await subscriptions.applySuccess(
        id,
        at: now,
        fallbackUrl: 'https://backup.example.com/sub',
      );
      final tooLarge = FetchResponse.failed(const AnswerTooLarge());
      Future<RefreshOutcome> after(List<FetchResponse> answers) async =>
          valueOf(await refresherWith(answers).refresh(id));

      expect((await after([tooLarge, fetchResponse(503)])).held, isNotNull);
      final unreachable = FetchResponse.failed(
        const TransportFailed(TransportFailure.dns),
      );
      expect((await after([unreachable, tooLarge])).held, isNull);
      expect(
        (await after([tooLarge, fetchResponse(200, body: oneServerLink)])).held,
        isNull,
      );
    });

    test('lists that may be cut add servers up to what one answer holds, and '
        'take none away', () async {
      var update = 0;
      var asked = 0;
      final port = await unframedHost(
        () =>
            asked++ == 0
                ? [
                  for (var i = 0; i < 2; i++) 'socks://u${update}h$i.example:1',
                ].join('\n')
                : '',
      );
      final id = await create('http://127.0.0.1:$port/sub');
      final held = <String>{};
      for (; update < 4; update++) {
        asked = 0;
        await overHttp(maximumServers: 5).refresh(id);
        final links = {for (final s in await serversOf(id)) s.rawLink};
        expect(links, containsAll(held));
        held.addAll(links);
      }
      expect(held, hasLength(5));
    });
  });

  group('the announcement', () {
    test('is recorded from the response and withdrawn by the next', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'announce': 'Maintenance tonight'},
        ),
      ]).refresh(id);
      final recorded = await db.select(db.notices).getSingle();
      expect(recorded.body, 'Maintenance tonight');
      expect(recorded.withdrawnAt, isNull);

      await refresherWith([
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);
      expect((await db.select(db.notices).getSingle()).withdrawnAt, isNotNull);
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

    test('a refused page leaves only the status in the notice', () async {
      final id = await create();

      await refresherWith([
        fetchResponse(
          403,
          body:
              '<html><head><style>p { color: red }</style></head>\n'
              '<body> <b>Blocked</b>\n  for you <script>x()</script></body></html>',
        ),
      ]).refresh(id);

      final notice =
          (await storedNotices(db, kind: NoticeKind.updateRefused)).single;
      expect(notice.statusCode, 403);
      expect(notice.body, isNull);
    });

    for (final (type, body, expected) in [
      ('text/html; charset=utf-8', 'Account paused', 'Account paused'),
      ('text/html', '{"detail":"Paused"}', 'Paused'),
      ('application/xhtml+xml', '<html>Sign in</html>', null),
      ('application/json', '{"detail":"Device blocked"}', 'Device blocked'),
      ('text/plain', 'Account paused', 'Account paused'),
    ]) {
      test('a $type refusal quotes only the provider message', () async {
        final id = await create();
        valueOf(
          await refresherWith([
            fetchResponse(403, body: body, headers: {'content-type': type}),
          ]).refresh(id),
        );
        expect((await storedNotices(db)).single.body, expected);
        expect(subscriptions.noServersOf(id)!.providerText, expected);
      });
    }

    for (final message in [
      'Cannot GET /sub/token',
      'Expired /sub/token?retry=1',
      'Cannot GET `/sub/token`',
      'Route GET:/sub/token not found',
      '${'Please wait. ' * 22}/sub/token',
    ]) {
      test('a refusal omits the requested address in $message', () async {
        final id = await create(_storedAddress);
        valueOf(
          await refresherWith([
            fetchResponse(
              404,
              body: jsonEncode({'message': message}),
              asked: [Uri.parse(_storedAddress)],
            ),
          ]).refresh(id),
        );
        expect((await storedNotices(db)).single.body, isNull);
        expect(subscriptions.noServersOf(id)!.providerText, isNull);
      });
    }

    test('a refusal omits the address it was redirected to', () async {
      final host = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => host.close(force: true));
      host.listen((request) async {
        final response = request.response;
        if (request.uri.path == '/sub/token') {
          response
            ..statusCode = HttpStatus.found
            ..headers.set(HttpHeaders.locationHeader, '/u/4c1d77e0a9b2');
        } else {
          response
            ..statusCode = HttpStatus.notFound
            ..write('Cannot GET /u/4c1d77e0a9b2');
        }
        await response.close();
      });
      final id = await create('http://127.0.0.1:${host.port}/sub/token');
      valueOf(await overHttp().refresh(id));
      expect((await storedNotices(db)).single.body, isNull);
      expect(subscriptions.noServersOf(id)!.providerText, isNull);
    });

    test('a body and an address at their limits are read in time', () async {
      final id = await create();
      valueOf(
        await refresherWith([
          fetchResponse(
            403,
            body: 'a' * maximumPayloadBytes,
            asked: [Uri.parse('https://panel.example.com/${'a' * 32 * 1024}')],
          ),
        ]).refresh(id),
      );
      expect(subscriptions.noServersOf(id)!.providerText, hasLength(300));
    });

    for (final message in [
      'Renew at https://pay.example/plan',
      'Напишите в https://t.me/support',
      'Неверный логин/пароль',
      'и/или',
      '200 ₽/мес',
      'Send /start to the bot',
      '套餐已过期/未付款',
      'Your subscription has expired, renew at https://panel.example.com/pay',
      'Подписка истекла.\nhttps://pay.example/plan\ntg://resolve?domain=help',
      'https://pay.example/plan?key=9f3kQz71LmXw04Bt',
      'Renew at https://panel.example.com/subscription/9f3kQz71LmXw04Bt',
      'Unknown user 9f3kQz71LmXw04Bt',
      'Send /subscriptions to the bot',
      '[403] Bitte verlängern',
      '#403 Ödeme gerekli',
    ]) {
      test('a provider is quoted whole in $message', () async {
        final whole = message.replaceAll('\n', ' ');
        const address =
            'https://panel.example.com/subscription/9f3kQz71LmXw04Bt';
        final asked = [
          Uri.parse(address),
          Uri.parse('https://backup.example.com/subscription?token=1'),
        ];
        final id = await create(address);
        for (final body in [
          message,
          jsonEncode({'message': message}),
        ]) {
          valueOf(
            await refresherWith([
              fetchResponse(403, body: body, asked: asked),
            ]).refresh(id),
          );
          final bodies = (await storedNotices(db)).map((notice) => notice.body);
          expect(bodies, isNotEmpty);
          expect(bodies, everyElement(whole));
          expect(subscriptions.noServersOf(id)!.providerText, whole);

          for (final code in [200, 402]) {
            valueOf(
              await refresherWith([
                fetchResponse(
                  code,
                  body: body,
                  headers: const {'profile-title': 'Panel'},
                  asked: asked,
                ),
              ]).refresh(id),
            );
            expect(subscriptions.noServersOf(id)!.providerText, whole);
          }
        }
      });
    }

    final unreadList = [
      for (var index = 0; index < 4; index++)
        'newproxy://secret$index@$index.example.com:443#Server',
    ].join('\n');
    final brokenClash =
        'proxies:\n  - {name: A, type: ss, server: a.example.com\n'
        '    password: secret: x\n   - "';
    const brokenWireguard = '[Interface]\nPrivateKey = secret';
    for (final (name, body) in [
      ('a list of a scheme the app does not know', unreadList),
      ('the same list in base64', base64Text(unreadList)),
      ('a broken Clash configuration', brokenClash),
      ('the same configuration in base64', base64Text(brokenClash)),
      ('a broken WireGuard configuration', brokenWireguard),
      ('the same WireGuard one in base64', base64Text(brokenWireguard)),
    ]) {
      test(
        '$name is an unsupported format, and none of it is quoted',
        () async {
          final id = await create();
          for (final headers in [
            const <String, String>{},
            const {'profile-title': 'Panel'},
          ]) {
            for (final code in [200, 402, 403]) {
              valueOf(
                await refresherWith([
                  fetchResponse(code, body: body, headers: headers),
                ]).refresh(id),
              );
              final why = subscriptions.noServersOf(id)!;
              expect(why.providerText, isNull, reason: '$code $headers');
              if (code == 200) {
                expect(why.reason, NoServersReason.unreadable);
              }
            }
          }
          final bodies = (await storedNotices(db)).map((notice) => notice.body);
          expect(bodies, isNotEmpty);
          expect(bodies, everyElement(isNull));
        },
      );
    }

    test('a list of HTTP proxies is not quoted, encoded or not', () async {
      final id = await create();
      const proxies =
          'http://user:secret@a.example.com:8080\n'
          'http://user:secret@b.example.com:8080';
      for (final code in [402, 403]) {
        for (final body in [proxies, base64Text(proxies)]) {
          valueOf(
            await refresherWith([fetchResponse(code, body: body)]).refresh(id),
          );
          expect(subscriptions.noServersOf(id)!.providerText, isNull);
        }
      }
      expect((await storedNotices(db)).last.body, isNull);
    });

    test('a transient page is not kept', () async {
      final id = await create();

      for (final status in const [408, 429, 500]) {
        await refresherWith([
          fetchResponse(status, body: '<html><body>Later</body></html>'),
        ]).refresh(id);
      }
      await refresherWith([
        fetchResponse(200, body: '<html><body>Sign in</body></html>'),
      ]).refresh(id);

      expect(await storedNotices(db, kind: NoticeKind.updateRefused), isEmpty);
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

    test('is asked when the primary sends a web page with a bare address '
        'in it', () async {
      final id = await create();
      await withFallback(id, 'https://fallback.example.com/sub');

      await refresherWith([
        fetchResponse(
          200,
          body: '<html>\nhttps://panel.example.com:8443\n</html>',
          headers: {'profile-title': 'Panel'},
        ),
        fetchResponse(200, body: oneServerLink),
      ]).refresh(id);

      expect(transport.calls, hasLength(2));
      expect((await serversOf(id)).single.rawLink, oneServerLink);
    });

    test('only the primary can replace or withdraw its backup', () async {
      final id = await create();
      const backup = 'https://fallback.example.com/sub';
      const next = 'https://next.example.com/sub';
      await withFallback(id, backup);
      final refresher = refresherWith([
        fetchResponse(503),
        fetchResponse(200, body: oneServerLink),
        fetchResponse(503),
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'fallback-url': next},
        ),
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'fallback-url': next},
        ),
        fetchResponse(200, body: oneServerLink),
      ]);
      for (final expected in [backup, backup, next, null]) {
        valueOf(await refresher.refresh(id));
        expect((await subscriptions.read(id))!.fallbackUrl, expected);
      }
      expect(
        transport.calls.where((call) => call.url.toString() == backup),
        hasLength(2),
      );
    });

    for (final (name, answers, kind) in [
      (
        'the link',
        [
          FetchResponse.failed(const InsecureRedirect()),
          FetchResponse.failed(const TransportFailed(TransportFailure.timeout)),
        ],
        FetchFailureKind.insecureRedirect,
      ),
      (
        'the backup',
        [
          FetchResponse.failed(const TransportFailed(TransportFailure.timeout)),
          FetchResponse.failed(const InsecureRedirect()),
        ],
        FetchFailureKind.timeout,
      ),
    ]) {
      test(
        'a redirect to plain http is told of the link alone: $name',
        () async {
          final id = await create();
          await withFallback(id, 'https://fallback.example.com/sub');
          final outcome = valueOf(await refresherWith(answers).refresh(id));
          expect(outcome.failure!.kind, kind);
        },
      );
    }

    test('a backup list invalidates both marks of the primary', () async {
      final id = await create();
      final refresher = refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          etag: '"1"',
          lastModified: 'yesterday',
          headers: {'fallback-url': 'https://fallback.example.com/sub'},
        ),
        fetchResponse(503),
        fetchResponse(
          200,
          body: oneServerLink,
          etag: '"1"',
          lastModified: 'yesterday',
        ),
        fetchResponse(200, body: oneServerLink),
      ]);
      for (var attempt = 0; attempt < 3; attempt++) {
        valueOf(await refresher.refresh(id));
      }
      expect(transport.calls.map((call) => call.etag), [
        null,
        '"1"',
        null,
        null,
      ]);
      expect(transport.calls.map((call) => call.lastModified), [
        null,
        'yesterday',
        null,
        null,
      ]);
    });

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

    test('that cannot be reached leaves the answer of the primary, its '
        'Retry-After included', () async {
      for (final status in [429, 503]) {
        final id = await create('https://panel.example.com/$status');
        await withFallback(id, 'https://fallback.example.com/sub');

        final outcome = valueOf(
          await refresherWith([
            fetchResponse(status, retryAfter: const Duration(hours: 1)),
            FetchResponse.failed(const TransportFailed(TransportFailure.dns)),
          ]).refresh(id),
        );

        final until = now.add(const Duration(hours: 1));
        expect(transport.calls, hasLength(2));
        expect(outcome.held, (until: until, status: status));
        expect(outcome.noServers!.reason, NoServersReason.providerDown);
        expect(outcome.noServers!.nextTryAt, until);
      }

      final refused = await create('https://panel.example.com/refused');
      await withFallback(refused, 'https://fallback.example.com/sub');
      await refresherWith([
        fetchResponse(404, body: 'No such user'),
        FetchResponse.failed(const TransportFailed(TransportFailure.dns)),
      ]).refresh(refused);
      final noServers = subscriptions.noServersOf(refused)!;
      expect(noServers.reason, NoServersReason.refused);
      expect(noServers.providerText, 'No such user');
    });

    test('that cannot be reached is asked again after a refusal of the '
        'primary, which ends nothing alone', () async {
      for (final (status, state) in [
        (410, SubscriptionState.transient),
        (404, SubscriptionState.rejected),
      ]) {
        final id = await create('https://panel.example.com/$status');
        await refresherWith([
          fetchResponse(200, body: oneServerLink),
        ]).refresh(id);
        await withFallback(id, 'https://fallback.example.com/sub');
        final refresher = refresherWith([
          for (var refresh = 0; refresh < 2; refresh++) ...[
            fetchResponse(status),
            FetchResponse.failed(const TransportFailed(TransportFailure.dns)),
          ],
        ]);

        final outcome = valueOf(await refresher.refresh(id));
        expect(outcome.failure!.status, status);
        expect((await subscriptions.read(id))!.state, state);
        expect(await serversOf(id), hasLength(1));

        await refresher.refresh(id);
        expect(transport.calls.map((call) => call.url.host), [
          'panel.example.com',
          'fallback.example.com',
          'panel.example.com',
          'fallback.example.com',
        ]);
      }
    });

    test('that cannot be reached leaves a subscription without servers its '
        'next try after a 410', () async {
      final id = await create();
      await subscriptions.applySuccess(id, at: now);
      await withFallback(id, 'https://fallback.example.com/sub');

      await refresherWith([
        fetchResponse(410),
        FetchResponse.failed(const TransportFailed(TransportFailure.dns)),
      ]).refresh(id);

      final noServers = subscriptions.noServersOf(id)!;
      expect(noServers.reason, NoServersReason.refused);
      expect(noServers.nextTryAt, now.add(const Duration(minutes: 1)));
    });

    test('that fails as well does not lift the Retry-After of the '
        'primary', () async {
      final id = await create();
      await withFallback(id, 'https://fallback.example.com/sub');

      final outcome = valueOf(
        await refresherWith([
          fetchResponse(429, retryAfter: const Duration(hours: 1)),
          fetchResponse(503),
        ]).refresh(id),
      );

      expect(outcome.held!.until, now.add(const Duration(hours: 1)));
    });

    test(
      'a retired backup cannot cancel the primary’s requested retry',
      () async {
        final id = await create();
        await refresherWith([
          fetchResponse(200, body: oneServerLink),
        ]).refresh(id);
        await withFallback(id, 'https://fallback.example.com/sub');
        final outcome = valueOf(
          await refresherWith([
            fetchResponse(429, retryAfter: const Duration(hours: 1)),
            fetchResponse(410),
          ]).refresh(id),
        );

        expect(
          (await subscriptions.read(id))!.state,
          SubscriptionState.transient,
        );
        expect(outcome.held?.until, now.add(const Duration(hours: 1)));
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
          headers: {'routing': 'glitch://routing/add/$nativeRoutingBase64'},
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

    test(
      'an oversized profile is refused without losing the server update',
      () async {
        final profile = jsonEncode({
          'proxy': [for (var i = 0; i <= maximumProfileRules; i++) 'r$i.b'],
        });
        for (final responses in [
          [
            fetchResponse(
              200,
              body: _servers(2),
              headers: {'routing': profile},
            ),
          ],
          for (final answer in [
            fetchResponse(200, body: profile),
            FetchResponse.failed(const AnswerTooLarge()),
          ])
            [
              fetchResponse(200, body: _servers(2), headers: _autorouting),
              answer,
            ],
        ]) {
          final id = await create();
          await seed(id);
          await configs.addConfigs(oneServerLink, providerId: id);
          final outcome = valueOf(await refresherWith(responses).refresh(id));
          expect(outcome.failure, isNull);
          expect(
            outcome.routingRefused,
            isA<RoutingLinkProfileRefused>().having(
              (refused) => refused.failure,
              'failure',
              isA<RoutingProfileTooLarge>(),
            ),
          );
          expect(
            (await serversOf(id)).map((server) => server.host),
            unorderedEquals(['h0.example', 'h1.example']),
          );
          expect((await rulesOf(id)).map((r) => r.value), ['seed.example.com']);
        }
      },
    );

    test(
      'an oversized profile does not turn a 304 into a failed fetch',
      () async {
        final id = await create();
        final refresher = refresherWith([
          fetchResponse(200, body: oneServerLink, headers: _autorouting),
          fetchResponse(200, body: nativeRoutingBase64),
          fetchResponse(304),
          FetchResponse.failed(const AnswerTooLarge()),
        ]);
        await refresher.refresh(id);

        final outcome = valueOf(await refresher.refresh(id));

        expect(outcome.failure, isNull);
        expect(outcome.held, isNull);
        expect(outcome.routingRefused, isA<RoutingLinkProfileRefused>());
        expect((await subscriptions.read(id))!.state, SubscriptionState.ok);
        expect((await serversOf(id)).single.rawLink, oneServerLink);
        expect((await groupOf(id))!.name, 'example-rules');
      },
    );

    test('an oversized profile does not keep an ended list', () async {
      final id = await create();
      await configs.addConfigs(oneServerLink, providerId: id);
      final expiry = now.subtract(const Duration(days: 1));
      final outcome = valueOf(
        await refresherWith([
          fetchResponse(
            200,
            headers: {
              ..._autorouting,
              'profile-title': 'Ended',
              'subscription-userinfo':
                  'upload=0; download=1; total=1; '
                  'expire=${expiry.millisecondsSinceEpoch ~/ 1000}',
            },
          ),
          FetchResponse.failed(const AnswerTooLarge()),
        ]).refresh(id),
      );

      expect(outcome.failure, isNull);
      expect(outcome.noServers?.reason, NoServersReason.ended);
      expect(await serversOf(id), isEmpty);
      expect((await subscriptions.read(id))!.expiresAt!.toUtc(), expiry);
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

    test('takes the validators of a response whose rules it stored', () async {
      final id = await subscriptionWithGroupSwitchedOff();
      final refresher = refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          etag: '"v2"',
          headers: {'routing': nativeRoutingBase64},
        ),
        fetchResponse(304),
      ]);

      await refresher.refresh(id);
      await refresher.refresh(id);

      expect(transport.calls[1].etag, '"v2"');
    });

    test('stores a profile that arrives while it is switched off', () async {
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

      final group = (await groupOf(id))!;
      expect(group.name, 'example-rules');
      expect(group.enabled, isFalse);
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

    test('reads its autorouting address and stays off', () async {
      final id = await subscriptionWithGroupSwitchedOff();

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: _autorouting),
        fetchResponse(200, body: nativeRoutingBase64),
      ]).refresh(id);

      expect(dialed(), [_url, 'https://p.example/r']);
      final group = (await groupOf(id))!;
      expect(group.name, 'example-rules');
      expect(group.enabled, isFalse);
    });

    test('stores an inline profile and stays off', () async {
      final id = await subscriptionWithGroupSwitchedOff();

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing': nativeRoutingBase64},
        ),
      ]).refresh(id);

      final group = (await groupOf(id))!;
      expect(group.name, 'example-rules');
      expect(group.enabled, isFalse);
      expect(
        (await rulesOf(id)).map((r) => r.value),
        isNot(contains('seed.example.com')),
      );
    });
  });

  group('a routing profile over http', () {
    const httpUrl = 'http://panel.example.com/sub';

    Future<RuleGroup> groupAfter(int id) async => (await groupOf(id))!;

    FetchResponse delivering({String? etag}) => fetchResponse(
      200,
      body: oneServerLink,
      etag: etag,
      headers: {'routing': nativeRoutingBase64},
    );

    test('a profile over http applies at once', () async {
      final id = await create(httpUrl);

      await refresherWith([delivering()]).refresh(id);

      expect((await groupAfter(id)).name, 'example-rules');
      expect((await rulesOf(id)).map((r) => r.value), ['category-ru', 'ru']);
    });

    test('an http origin with an https autorouting applies at once', () async {
      final id = await create(httpUrl);

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: _autorouting),
        fetchResponse(200, body: nativeRoutingBase64),
      ]).refresh(id);

      expect(dialed(), [httpUrl, 'https://p.example/r']);
      expect((await groupAfter(id)).name, 'example-rules');
      expect((await rulesOf(id)).map((r) => r.value), ['category-ru', 'ru']);
    });

    test('a changed profile replaces what is applied', () async {
      final id = await create(httpUrl);
      await refresherWith([delivering()]).refresh(id);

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

      expect((await groupAfter(id)).name, 'changed-rules');
      expect((await rulesOf(id)).map((r) => r.value), ['changed.example.com']);
    });

    test('a per-app list over http applies at once with the profile', () async {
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

      expect((await rulesOf(id)).map((r) => r.value), [
        'category-ru',
        'ru',
        'com.first.app',
      ]);
    });

    test('an app list in on mode over http applies at once', () async {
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

      final rule = (await rulesOf(id)).single;
      expect((rule.value, rule.outcome), ('com.first.app', RuleOutcome.proxy));
      expect((await groupAfter(id)).name, isNull);
      expect((await rules.loadGroups()).last.label, await nameOf(id));
    });

    test('a withdrawal over http clears the group at once', () async {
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

      await refresherWith([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'routing-enable': '0', 'per-app-proxy-list': ''},
        ),
      ]).refresh(id);

      final group = await groupAfter(id);
      expect(group.name, isNull);
      expect(await rulesOf(id), isEmpty);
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

    test('reads the address while the group is switched off', () async {
      final id = await subscriptionNamingAnAddress();
      await switchGroup(id, on: false);

      await refresherWith([
        fetchResponse(304),
        fetchResponse(200, body: changedProfile),
      ]).refresh(id);

      expect(dialed(), [_url, 'https://p.example/r']);
      final group = (await groupOf(id))!;
      expect(group.name, 'changed-rules');
      expect(group.enabled, isFalse);
    });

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

    test('a resolver with a comma in its address is stored whole', () async {
      final id = await create();
      final profile = routingProfile(
        '{"name": "comma-dns", "proxy": ["example.com"], '
        '"dns": {"servers": ["https://dns.example.com/q?tags=a,b"]}}',
      );

      await refresherWith([
        fetchResponse(200, body: oneServerLink, headers: {'routing': profile}),
      ]).refresh(id);

      expect(
        (await groupOf(id))!.dnsServers,
        '["https://dns.example.com/q?tags=a,b"]',
      );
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

      // The provider re-delivering fills the group again and does not switch it on.
      await refresher.refresh(id);
      final back = (await groupOf(id))!;
      expect(back.enabled, isFalse);
      expect(back.name, 'example-rules');
      expect(await rulesOf(id), isNotEmpty);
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

    for (final (carrier, headers, trigger) in [
      ('withdrawal', {'routing': 'off'}, 'UPDATE ON rule_groups'),
      ('withdrawal', {'routing-enable': '0'}, 'UPDATE ON rule_groups'),
      ('profile', {'routing': nativeRoutingBase64}, 'INSERT ON rules'),
    ]) {
      test('a $carrier the store refuses is tried again at the next refresh '
          '(${headers.keys.single})', () async {
        final id = await create();
        await seed(id);
        await db.customStatement(
          'CREATE TRIGGER refuse BEFORE $trigger '
          "BEGIN SELECT RAISE(ABORT, 'refused'); END",
        );
        FetchResponse answer() => fetchResponse(
          200,
          body: oneServerLink,
          headers: headers,
          etag: '"v1"',
        );
        final refresher = refresherWith([answer(), answer()]);

        await refresher.refresh(id);
        expect((await rulesOf(id)).single.value, 'seed.example.com');

        await db.customStatement('DROP TRIGGER refuse');
        await refresher.refresh(id);
        expect(transport.calls.last.etag, isNull);
        expect(
          (await rulesOf(id)).map((rule) => rule.value),
          isNot(contains('seed.example.com')),
        );
      });
    }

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

  group('an answer that brings no servers', () {
    const servers = 'vless://uuid@a.example.com:443#A';

    Future<SubscriptionWithProvider> projected() async =>
        (await subscriptions.watchAll().first).single;

    test(
      'tells when it was tried after a try the kill switch cut off',
      () async {
        final id = await create();
        final refresher = refresherOver(
          FakeSubscriptionTransport([
            fetchResponse(503),
            FetchResponse.failed(
              const TransportFailed(TransportFailure.timeout),
            ),
            fetchResponse(503),
          ]),
          trafficSpell: () => null,
        );
        await refresher.refresh(id);
        final answeredAt = now;
        expect(
          (await subscriptions.read(id))!.lastFetchAt!.isAtSameMomentAs(now),
          isTrue,
          reason: 'an answer is a fetch, though the link reads down',
        );

        now = now.add(const Duration(hours: 1));
        await refresher.refresh(id);
        final cutOff = await projected();
        expect(cutOff.lastTryAt!.isAtSameMomentAs(now), isTrue);
        expect(
          (await subscriptions.read(
            id,
          ))!.lastFetchAt!.isAtSameMomentAs(answeredAt),
          isTrue,
        );

        now = now.add(const Duration(hours: 1));
        await refresher.refresh(id);
        expect((await projected()).lastTryAt!.isAtSameMomentAs(now), isTrue);
      },
    );

    test('only a replacement or a validated list advances Updated', () async {
      final id = await create();
      final refresher = refresherWith([
        fetchResponse(200, body: servers),
        fetchResponse(
          200,
          body: 'ssr://bad',
          headers: const {'subscription-userinfo': 'total=100'},
        ),
        fetchResponse(304),
        fetchResponse(200, headers: const {'profile-title': 'Empty'}),
      ]);
      final first = now;
      valueOf(await refresher.refresh(id));
      now = now.add(const Duration(hours: 1));
      valueOf(await refresher.refresh(id));
      final kept = await projected();
      expect(kept.trafficTotal, 100);
      expect(kept.lastTryAt!.isAtSameMomentAs(now), isTrue);
      expect(kept.lastSuccessAt!.isAtSameMomentAs(first), isTrue);
      for (final count in [1, 0]) {
        now = now.add(const Duration(hours: 1));
        valueOf(await refresher.refresh(id));
        expect(await serversOf(id), hasLength(count));
        expect(
          (await projected()).lastSuccessAt!.isAtSameMomentAs(now),
          isTrue,
        );
      }
    });

    test('a first unreadable list does not stop retries after a 410', () async {
      final id = await create();
      final refresher = refresherWith([
        fetchResponse(200, body: 'ssr://bad'),
        fetchResponse(410),
      ]);
      valueOf(await refresher.refresh(id));
      expect((await projected()).lastSuccessAt, isNull);
      final refused = valueOf(await refresher.refresh(id));
      expect(refused.noServers!.nextTryAt, now.add(const Duration(minutes: 1)));
    });

    for (final (code, body, headers, title) in [
      (200, '', const <String, String>{}, 'No servers'),
      (402, '', const <String, String>{}, 'Payment required'),
      (
        402,
        '',
        const {'subscription-userinfo': 'download=10; total=10'},
        'Traffic used up',
      ),
      (
        402,
        '',
        const {'subscription-userinfo': 'download=10; total=10; expire=1'},
        'Subscription expired',
      ),
      (200, 'ssr://bad', const <String, String>{}, 'Unsupported server format'),
      (
        200,
        '<html>Sign in</html>',
        const <String, String>{},
        'No subscription at this link',
      ),
      (
        200,
        'Sign in',
        const <String, String>{},
        'No subscription at this link',
      ),
      (
        403,
        '',
        const {'subscription-userinfo': 'upload=4; download=6; total=10'},
        'Traffic used up',
      ),
      (
        403,
        '',
        const {'subscription-userinfo': 'download=10; total=10; expire=1'},
        'Subscription expired',
      ),
      (
        304,
        '',
        const {'announce': 'Ignored', 'x-hwid-max-devices-reached': 'true'},
        'No servers',
      ),
    ]) {
      test('a $code with $body and $headers says $title', () async {
        final id = await create();
        valueOf(
          await refresherWith([
            fetchResponse(code, body: body, headers: headers),
          ]).refresh(id),
        );
        final row = await projected();
        final words = noServersWords(
          AppLocale.en.buildSync(),
          row.noServers!,
          subscription: row,
          now: now,
        );
        expect(words.title, title);
        expect(row.noServers!.providerText, isNull);
      });
    }

    for (final (code, body, headers, reason, words) in [
      (
        200,
        '{"detail":"Paused"}',
        const {'profile-title': 'Panel'},
        NoServersReason.empty,
        'Paused',
      ),
      (
        200,
        '{"detail":"Paused"}',
        const <String, String>{},
        NoServersReason.noSubscription,
        null,
      ),
      (
        200,
        '{"detail":"Paused"}',
        const {'support-url': 'https://example.com/help'},
        NoServersReason.empty,
        'Paused',
      ),
      (
        200,
        '# comment',
        const {'support-url': 'https://example.com/help'},
        NoServersReason.empty,
        '# comment',
      ),
      (
        200,
        '<html>\n<a href="https://portal.example.com">Welcome</a>\n</html>',
        const <String, String>{},
        NoServersReason.noSubscription,
        null,
      ),
      (
        402,
        'Account paused',
        const {'content-type': 'text/html'},
        NoServersReason.paymentRequired,
        'Account paused',
      ),
      (
        402,
        '{"message":"Paused"}',
        const {'content-type': 'text/html'},
        NoServersReason.paymentRequired,
        'Paused',
      ),
    ]) {
      test(
        'a $code with $body and $headers has no rejected server lines',
        () async {
          final id = await create();
          final result = valueOf(
            await refresherWith([
              fetchResponse(code, body: body, headers: headers),
            ]).refresh(id),
          );
          final row = await projected();
          expect(row.noServers!.reason, reason);
          expect(row.noServers!.providerText, words);
          expect(row.supportUrl, headers['support-url']);
          expect(result.refused, isEmpty);
        },
      );
    }

    for (final body in ['', 'Body only in the notice']) {
      test(
        'a refusal with announce and body "$body" over saved servers',
        () async {
          final id = await create();
          const words = 'Renew the plan';
          final update = refresherWith([
            fetchResponse(200, body: servers),
            fetchResponse(403, body: body, headers: const {'announce': words}),
            fetchResponse(403),
          ]);
          valueOf(await update.refresh(id));
          final refused = valueOf(await update.refresh(id));
          expect(refused.noServers!.providerText, words);
          expect((await projected()).refusalText, words);
          final notices = await NoticeRepository(db).watchVisible().first;
          expect(notices.single.text, body.isEmpty ? null : body);
          valueOf(await update.refresh(id));
          expect((await projected()).refusalText, isNull);
        },
      );
    }

    for (final code in [200, 403, 404, 410]) {
      test('a $code device limit over servers survives a restart', () async {
        final id = await create();
        final update = refresherWith([
          fetchResponse(200, body: servers),
          fetchResponse(
            code,
            headers: const {'x-hwid-max-devices-reached': 'true'},
          ),
          fetchResponse(304),
        ]);
        valueOf(await update.refresh(id));
        valueOf(await update.refresh(id));
        final labels = AppLocale.en.buildSync();
        final group = (await configs.loadProvider(id))!;
        expect(group.servers, hasLength(1));
        for (final reader in [subscriptions, SubscriptionRepository(db)]) {
          final row = (await reader.watchAll().first).single;
          expect(row.noServers?.keepsServers, isTrue);
          expect(row.line(labels.subscription, now), 'Device limit reached');
          final notices = await NoticeRepository(db).watchVisible().first;
          expect(notices.map((notice) => notice.refusalReason), [
            if (code != 200) RefusalReason.deviceLimit,
          ]);
          expect(
            providerFactText(
              labels,
              group: group,
              subscription: row,
              now: now,
            ).text,
            'Device limit reached',
          );
        }
        valueOf(await update.refresh(id));
        expect(
          (await SubscriptionRepository(db).watchAll().first).single.noServers,
          isNull,
        );
      });
    }

    test('a link that leads to plain http says so over servers and '
        'without', () async {
      final insecure = FetchResponse.failed(const InsecureRedirect());
      final labels = AppLocale.en.buildSync();
      const line = 'Link leads to insecure http';

      final id = await create();
      final update = refresherWith([
        insecure,
        fetchResponse(200, body: servers),
        insecure,
        fetchResponse(200, body: servers),
      ]);
      final first = valueOf(await update.refresh(id));
      expect(first.noServers?.reason, NoServersReason.insecureRedirect);

      valueOf(await update.refresh(id));
      valueOf(await update.refresh(id));
      expect(await serversOf(id), hasLength(1));
      for (final reader in [subscriptions, SubscriptionRepository(db)]) {
        final row = (await reader.watchAll().first).single;
        expect(row.line(labels.subscription, now), line);
      }

      valueOf(await update.refresh(id));
      final updated = (await subscriptions.watchAll().first).single;
      expect(updated.line(labels.subscription, now), isNull);
    });

    test('a 410 refuses the update of a plan that still runs', () async {
      final id = await create();
      final end = now.add(const Duration(days: 60));
      final update = refresherWith([
        fetchResponse(
          200,
          body: servers,
          headers: {
            'subscription-userinfo':
                'download=5; total=20; expire=${end.millisecondsSinceEpoch ~/ 1000}',
          },
        ),
        fetchResponse(410),
      ]);
      valueOf(await update.refresh(id));
      valueOf(await update.refresh(id));
      final labels = AppLocale.en.buildSync();
      final group = (await configs.loadProvider(id))!;
      for (final reader in [subscriptions, SubscriptionRepository(db)]) {
        final row = (await reader.watchAll().first).single;
        String fact(DateTime at) =>
            providerFactText(
              labels,
              group: group,
              subscription: row,
              now: at,
            ).text;
        for (final (at, words) in [
          (now, 'The provider rejected the update'),
          (end, 'Expired'),
        ]) {
          expect(row.line(labels.subscription, at), words);
          expect(fact(at), words);
        }
        expect(row.trafficDown, 5);
        expect(row.expiresAt, isNotNull);
      }
    });

    for (final code in [403, 410]) {
      test('a $code that names a past end is an expired plan', () async {
        final id = await create();
        final past = now.subtract(const Duration(days: 1));
        final update = refresherWith([
          fetchResponse(200, body: servers),
          fetchResponse(
            code,
            headers: {
              'subscription-userinfo':
                  'download=5; total=20; expire=${past.millisecondsSinceEpoch ~/ 1000}',
            },
          ),
        ]);
        valueOf(await update.refresh(id));
        valueOf(await update.refresh(id));
        final labels = AppLocale.en.buildSync();
        final group = (await configs.loadProvider(id))!;
        for (final reader in [subscriptions, SubscriptionRepository(db)]) {
          final row = (await reader.watchAll().first).single;
          expect(row.line(labels.subscription, now), 'Expired');
          expect(
            providerFactText(
              labels,
              group: group,
              subscription: row,
              now: now,
            ).text,
            'Expired',
          );
        }
      });
    }

    for (final code in [403, 410]) {
      test('a $code that names a later end stands over a saved past one', () async {
        final id = await create();
        Map<String, String> endingAt(DateTime end) => {
          'subscription-userinfo':
              'download=5; total=20; expire=${end.millisecondsSinceEpoch ~/ 1000}',
        };
        final update = refresherWith([
          fetchResponse(
            200,
            body: servers,
            headers: endingAt(now.subtract(const Duration(days: 1))),
          ),
          fetchResponse(
            code,
            headers: endingAt(now.add(const Duration(days: 60))),
          ),
          fetchResponse(code),
        ]);
        valueOf(await update.refresh(id));
        final labels = AppLocale.en.buildSync();
        final group = (await configs.loadProvider(id))!;
        // The second refusal names no end, which leaves the one named before it.
        for (var refusal = 0; refusal < 2; refusal++) {
          valueOf(await update.refresh(id));
          for (final reader in [subscriptions, SubscriptionRepository(db)]) {
            final row = (await reader.watchAll().first).single;
            expect(
              row.line(labels.subscription, now),
              'The provider rejected the update',
            );
            expect(
              providerFactText(
                labels,
                group: group,
                subscription: row,
                now: now,
              ).text,
              isNot('Expired'),
            );
          }
          final notices = await NoticeRepository(db).watchVisible().first;
          expect(notices.single.refusalReason, isNull);
        }
      });
    }

    test('a background refusal replaces an earlier reason on disk', () async {
      final folder = await Directory.systemTemp.createTemp('glitch_answers');
      final file = File('${folder.path}${Platform.pathSeparator}glitch.db');
      Future<void> restart() async {
        await db.close();
        open(AppDatabase(NativeDatabase(file)));
      }

      await restart();
      try {
        final id = await create();
        final foreground = subscriptions;
        final update = refresherWith([
          fetchResponse(200, body: servers),
          fetchResponse(403, headers: const {'x-hwid-limit': 'true'}),
        ]);
        valueOf(await update.refresh(id));
        valueOf(await update.refresh(id));
        subscriptions = SubscriptionRepository(db);
        final refill = now.add(const Duration(days: 2));
        final end = now.add(const Duration(days: 3));
        final background = refresherWith([
          fetchResponse(
            410,
            headers: {
              'subscription-userinfo':
                  'download=20; total=20; expire=${end.millisecondsSinceEpoch ~/ 1000}',
              'subscription-refill-date':
                  '${refill.millisecondsSinceEpoch ~/ 1000}',
            },
          ),
        ]);
        valueOf(await background.refresh(id, background: true));
        final labels = AppLocale.en.buildSync();
        Future<void> check(SubscriptionRepository reader) async {
          final row = (await reader.watchAll().first).single;
          final group = (await configs.loadProvider(id))!;
          expect(group.servers, hasLength(1));
          expect(row.state, SubscriptionState.ended);
          expect(
            providerFactText(
              labels,
              group: group,
              subscription: row,
              now: now,
            ).text,
            'Traffic used up',
          );
          expect(row.answerWords(labels.subscription, now)?.detail, isNotNull);
          final notice =
              (await NoticeRepository(db).watchVisible().first).single;
          expect(notice.refusalReason, RefusalReason.trafficUsed);
          expect(row.answerWords(labels.subscription, refill), isNull);
          expect(
            row.line(labels.subscription, refill),
            'The provider rejected the update',
          );
          expect(row.line(labels.subscription, end), 'Subscription expired');
        }

        await check(foreground);
        await restart();
        await check(subscriptions);
        valueOf(
          await refresherWith([fetchResponse(200, body: servers)]).refresh(id),
        );
        await restart();
        expect((await projected()).noServers, isNull);
      } finally {
        await db.close();
        open(AppDatabase.inMemory());
        await folder.delete(recursive: true);
      }
    });

    for (final headers in const [
      {
        'subscription-userinfo': 'download=20; total=20',
        'support-url': 'https://help.example.com',
      },
      {
        'subscription-userinfo': 'download=1; total=20; expire=1',
        'support-url': 'https://help.example.com',
      },
      {
        'x-hwid-max-devices-reached': 'true',
        'announce': 'Welcome',
        'support-url': 'https://help.example.com',
      },
    ]) {
      test('a web page with $headers says nothing of the plan', () async {
        final id = await create();
        final page = fetchResponse(
          200,
          body: '<html>Login</html>',
          headers: headers,
        );
        valueOf(await refresherWith([page]).refresh(id));
        final empty = (await projected()).noServers!;
        expect(empty.reason, NoServersReason.noSubscription);
        expect(empty.providerText, isNull);

        final update = refresherWith([fetchResponse(200, body: servers), page]);
        valueOf(await update.refresh(id));
        valueOf(await update.refresh(id));
        final labels = AppLocale.en.buildSync();
        final group = (await configs.loadProvider(id))!;
        for (final reader in [subscriptions, SubscriptionRepository(db)]) {
          final row = (await reader.watchAll().first).single;
          expect(
            row.line(labels.subscription, now),
            labels.subscription.updateFailed,
          );
          expect(
            providerFactText(
              labels,
              group: group,
              subscription: row,
              now: now,
            ).text,
            labels.serverSelection.serverCount(n: 1),
          );
          expect(row.supportUrl, 'https://help.example.com');
        }
      });
    }

    test('a passing page over servers keeps the count and retry', () async {
      final id = await create();
      final update = refresherWith([
        fetchResponse(200, body: servers),
        fetchResponse(200, body: '<html>Login</html>'),
      ]);
      valueOf(await update.refresh(id));
      valueOf(await update.refresh(id));
      final labels = AppLocale.en.buildSync();
      final group = (await configs.loadProvider(id))!;
      for (final reader in [subscriptions, SubscriptionRepository(db)]) {
        final row = (await reader.watchAll().first).single;
        expect(
          row.line(labels.subscription, now),
          labels.subscription.updateFailed,
        );
        expect(
          providerFactText(
            labels,
            group: group,
            subscription: row,
            now: now,
          ).text,
          labels.serverSelection.serverCount(n: 1),
        );
      }
    });

    test(
      'a refusal dates spent traffic without replacing the saved plan',
      () async {
        final id = await create();
        final refill = DateTime.utc(2026, 9, 12, 12);
        final refresher = refresherWith([
          fetchResponse(
            200,
            body: servers,
            headers: const {'subscription-userinfo': 'download=1; total=100'},
          ),
          fetchResponse(
            403,
            headers: {
              'subscription-userinfo': 'download=100; total=100',
              'subscription-refill-date':
                  '${refill.millisecondsSinceEpoch ~/ 1000}',
            },
          ),
        ]);
        valueOf(await refresher.refresh(id));
        valueOf(await refresher.refresh(id));
        final row = await projected();
        expect(row.trafficDown, 1);
        expect(row.refillAt, isNull);
        final restarted =
            (await SubscriptionRepository(db).watchAll().first).single;
        expect(restarted.noServers?.refillAt?.isAtSameMomentAs(refill), isTrue);
        expect(
          noServersWords(
            AppLocale.en.buildSync(),
            row.noServers!,
            subscription: row,
            now: now,
          ),
          (title: 'Traffic used up', detail: 'Resets 12.09'),
        );
      },
    );

    for (final onPage in [true, false]) {
      test('a 402 with servers stops reporting spent traffic on the '
          '${onPage ? "page" : "list"} at reset', () async {
        final id = await create();
        final refill = now.add(const Duration(days: 2));
        final response = fetchResponse(
          402,
          body: servers,
          headers: {
            'subscription-userinfo': 'download=10; total=10',
            'subscription-refill-date':
                '${refill.millisecondsSinceEpoch ~/ 1000}',
          },
        );
        await refresherWith([response]).refresh(id);
        final t = AppLocale.en.buildSync();
        final row = await projected();
        final group = (await configs.loadProvider(id))!;
        expect(group.servers, hasLength(1));
        String? status(DateTime at) =>
            onPage
                ? row.line(t.subscription, at)
                : providerFactText(
                  t,
                  group: group,
                  subscription: row,
                  now: at,
                ).text;
        expect(status(now), onPage ? 'Traffic used up' : 'traffic ended');
        expect(
          status(refill),
          onPage
              ? 'Payment required. Contact the provider'
              : 'Payment required',
        );
      });
    }

    test(
      'a 402 with servers ignores a reset already past on arrival',
      () async {
        final id = await create();
        await refresherWith([
          fetchResponse(
            402,
            body: servers,
            headers: {
              'subscription-userinfo': 'download=10; total=10',
              'subscription-refill-date':
                  '${now.millisecondsSinceEpoch ~/ 1000 - 1}',
            },
          ),
        ]).refresh(id);
        final row = await projected();
        expect(row.refillAt, isNull);
        expect(
          row.line(AppLocale.en.buildSync().subscription, now),
          'Traffic used up',
        );
      },
    );

    for (final (code, body, holdsServers, once) in [
      (200, '', false, '0 servers'),
      (200, 'ssr://bad', false, 'Unsupported server format'),
      (402, '', false, 'Payment required'),
      (402, 'Paused', true, 'Payment required. Contact the provider'),
      (403, '', false, 'Rejected by the provider (403)'),
      (403, '', true, 'The provider rejected the update'),
    ]) {
      test('a $code with "$body" ${holdsServers ? 'over servers ' : ''}'
          'calls traffic spent until its reset alone', () async {
        final id = await create();
        final refill = now.add(const Duration(days: 2));
        if (holdsServers) {
          valueOf(
            await refresherWith([
              fetchResponse(200, body: servers),
            ]).refresh(id),
          );
        }
        valueOf(
          await refresherWith([
            fetchResponse(
              code,
              body: body,
              headers: {
                'subscription-userinfo': 'download=10; total=10',
                'subscription-refill-date':
                    '${refill.millisecondsSinceEpoch ~/ 1000}',
              },
            ),
          ]).refresh(id),
        );
        final t = AppLocale.en.buildSync();
        final row = await projected();
        final group = (await configs.loadProvider(id))!;
        expect(group.servers, hasLength(holdsServers ? 1 : 0));
        String? page(DateTime at) =>
            holdsServers
                ? row.line(t.subscription, at)
                : noServersInCountPlace(
                  t,
                  row.noServers,
                  subscription: row,
                  now: at,
                );
        String list(DateTime at) =>
            providerFactText(t, group: group, subscription: row, now: at).text;
        expect(page(now), 'Traffic used up');
        expect(list(now), 'Traffic used up');
        expect(page(refill), once);
        expect(list(refill), isNot(contains('raffic')));
        expect(
          deadlineMoments(row).nonNulls.any(refill.isAtSameMomentAs),
          isTrue,
        );
      });
    }

    test('is kept with the subscription until servers come', () async {
      final id = await create();
      final refresher = refresherWith([
        fetchResponse(
          404,
          body: 'Device limit reached',
          headers: const {
            'x-hwid-max-devices-reached': 'true',
            'support-url': 'https://t.me/example_support',
          },
        ),
        fetchResponse(200, body: servers),
      ]);

      final outcome = valueOf(await refresher.refresh(id));

      final refused = await projected();
      expect(refused.noServers, same(outcome.noServers));
      expect(refused.noServers!.reason, NoServersReason.deviceLimit);
      expect(refused.noServers!.providerText, 'Device limit reached');
      expect(refused.supportUrl, 'https://t.me/example_support');
      expect(refused.lastTryAt!.isAtSameMomentAs(now), isTrue);
      expect(refused.noServers!.nextTryAt, now.add(const Duration(minutes: 1)));

      await refresher.refresh(id);
      expect((await projected()).noServers, isNull);
    });

    test('clears a list the provider emptied and leaves one the app cannot '
        'replace, saying why either way', () async {
      final emptied = await create('https://emptied.example.com/sub');
      final unread = await create('https://unread.example.com/sub');
      const signed = {'profile-title': 'Panel'};
      for (final id in [emptied, unread]) {
        await refresherWith([fetchResponse(200, body: servers)]).refresh(id);
      }

      await refresherWith([
        fetchResponse(200, headers: signed),
      ]).refresh(emptied);
      await refresherWith([
        fetchResponse(200, headers: signed, body: 'ssr://a'),
      ]).refresh(unread);

      expect(await serversOf(emptied), isEmpty);
      expect(subscriptions.noServersOf(emptied)!.reason, NoServersReason.empty);
      expect(await serversOf(unread), hasLength(1));
      final kept = subscriptions.noServersOf(unread)!;
      expect(kept.reason, NoServersReason.unreadable);
      expect(kept.nextTryAt, isNull);
    });

    test("does not store a panel's links to nowhere as servers", () async {
      final id = await create();

      await refresherWith([
        fetchResponse(
          200,
          body:
              'vless://00000000-0000-0000-0000-000000000000@0.0.0.0:1'
              '?security=none#Subscription%20expired',
        ),
      ]).refresh(id);

      expect(await serversOf(id), isEmpty);
      expect(
        subscriptions.noServersOf(id)!.providerText,
        'Subscription expired',
      );
    });

    group('of links to nowhere', () {
      const nowhere =
          'vless://00000000-0000-0000-0000-000000000000@0.0.0.0:1'
          '?security=none#Subscription%20expired';

      Future<int> withServers(String url) async {
        final id = await create(url);
        await refresherWith([fetchResponse(200, body: servers)]).refresh(id);
        expect(await serversOf(id), hasLength(1));
        return id;
      }

      test('clears a list when it is signed or came over https', () async {
        final secure = await withServers('https://panel.example.com/sub');
        await refresherWith([
          fetchResponse(200, body: nowhere),
        ]).refresh(secure);
        expect(await serversOf(secure), isEmpty);

        final signed = await withServers('http://panel.example.com/sub');
        await refresherWith([
          fetchResponse(
            200,
            body: nowhere,
            headers: const {'profile-title': 'Panel'},
          ),
        ]).refresh(signed);
        expect(await serversOf(signed), isEmpty);
      });

      test('leaves the list when anybody on the way could have written it, a '
          '402 too', () async {
        final id = await withServers('http://panel.example.com/sub');
        for (final status in [200, 402]) {
          await refresherWith([
            fetchResponse(status, body: nowhere),
          ]).refresh(id);
          expect(await serversOf(id), hasLength(1), reason: '$status');
        }
      });
    });

    test('is kept as a reason when a 304 comes to a subscription that holds no '
        'list', () async {
      final id = await create();

      final outcome = valueOf(
        await refresherWith([fetchResponse(304)]).refresh(id),
      );

      final kept = (await projected()).noServers!;
      expect(outcome.noServers, same(kept));
      expect(kept.reason, NoServersReason.empty);
      expect((await projected()).lastSuccessAt, isNull);
      expect((await projected()).lastTryAt!.isAtSameMomentAs(now), isTrue);
      expect(kept.failure, isNull);
      expect(kept.nextTryAt, now.add(const Duration(minutes: 1)));
    });

    test("has the provider's words of a 402, in text or in JSON", () async {
      for (final body in ['Renew your plan', '{"message":"Renew your plan"}']) {
        final id = await create('https://panel.example.com/${body.length}');
        final result = await refresherWith([
          fetchResponse(402, body: body),
        ]).refresh(id);
        expect(valueOf(result).refused, isEmpty);

        final noServers = subscriptions.noServersOf(id)!;
        expect(noServers.reason, NoServersReason.paymentRequired);
        expect(noServers.providerText, 'Renew your plan');
      }
    });

    test('a 402 with servers still reports unreadable entries', () async {
      final id = await create();
      final result = await refresherWith([
        fetchResponse(402, body: '$oneServerLink\nhy://a@b.example:1'),
      ]).refresh(id);
      expect(valueOf(result).refused, hasLength(1));
    });

    test('a list in a 402 is never shown as words', () async {
      final id = await create();
      await refresherWith([
        fetchResponse(402, body: 'ssr://c2VjcmV0\nsnell://secret'),
      ]).refresh(id);

      final noServers = subscriptions.noServersOf(id)!;
      expect(noServers.providerText, isNull);
      expect(noServers.unreadCount, 2);
    });

    test('is asked for whole the next time, so a 304 never answers a '
        'subscription with no servers', () async {
      final id = await create();
      await subscriptions.applySuccess(id, at: now, etag: '"stored"');

      final refresher = refresherWith([
        fetchResponse(200, etag: '"empty"', headers: const {'announce': 'Hi'}),
      ]);
      await refresher.refresh(id);
      await refresher.refresh(id);

      expect(transport.calls.map((call) => call.etag), [null, null]);
      expect((await subscriptions.read(id))!.etag, isNull);
    });
  });

  group("a panel's words in a server's place", () {
    String status(String protocol, {String remarks = 'Expired'}) => jsonEncode({
      'remarks': remarks,
      'outbounds': [
        {
          'tag': 'proxy',
          'protocol': protocol,
          'settings':
              protocol == 'socks'
                  ? {'address': '127.0.0.1', 'port': 1080}
                  : const <String, Object?>{},
        },
        if (protocol == 'socks') ...[
          {'tag': 'direct', 'protocol': 'freedom'},
          {'tag': 'block', 'protocol': 'blackhole'},
        ],
      ],
    });
    // 3x-ui's internal/sub/status_node.go.
    final notes = [
      'socks://127.0.0.1:1080#Expired',
      'proxies: [{name: Expired, type: socks5, server: 127.0.0.1, port: 1080}]',
      status('socks'),
    ];
    final over = {
      'subscription-userinfo':
          'upload=0; download=0; total=0; '
          'expire=${now.subtract(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000}',
    };
    const running = {
      'subscription-userinfo': 'upload=0; download=0; total=0; expire=0',
    };

    var asked = 0;
    Future<List<String>> after(String body, Map<String, String> headers) async {
      final id = await create('$_url/${asked++}');
      await configs.addConfigs(oneServerLink, providerId: id);
      await refresherWith([
        fetchResponse(200, body: body, headers: headers),
      ]).refresh(id);
      final servers = await serversOf(id);
      if (servers.isEmpty) {
        final words = subscriptions.noServersOf(id)!.providerText;
        expect(words, anyOf('Expired', 'Device blocked'));
      }
      return [for (final server in servers) server.host];
    }

    test('are known once the subscription is over', () async {
      final kept = parsedServer(oneServerLink).host;
      for (final note in notes) {
        expect(await after(note, over), isEmpty, reason: note);
        expect(await after(note, running), ['127.0.0.1'], reason: note);
      }
      expect(
        await after(
          '${notes[1]}\nproxy-providers: {p: {type: inline, payload: [{}]}}',
          over,
        ),
        [kept],
      );
    });

    test('are known in a blocking configuration by the announcement', () async {
      final kept = parsedServer(oneServerLink).host;
      final body = status('blackhole', remarks: 'Device blocked');
      final announced = {
        'announce': 'base64:${base64Encode(utf8.encode('Device blocked'))}',
      };
      expect(await after(body, announced), isEmpty);
      expect(await after('[$body]', announced), isEmpty);
      expect(await after(body, running), [kept]);
      expect(
        await after(status('freedom', remarks: 'Device blocked'), announced),
        [kept],
      );
    });
  });

  test('servers, stars, the choice and the rules stay through any order of '
      'answers, until one says there are none', () async {
    final random = Random(1107);
    List<Object?> lines(String name, String field) => [
      for (final line in File('test/fixtures/$name').readAsLinesSync())
        (jsonDecode(line) as Map)[field],
    ];
    final panels = lines('clash_panels.jsonl', 'proxy');
    final configurations = lines('xray_panels.jsonl', 'configuration')
      // The note is no server.
      ..removeLast();
    String clash(int from, String suffix) =>
        'proxies: ${jsonEncode([
          for (var index = from; index < from + 6; index++) {...panels[index % panels.length]! as Map, 'name': 's$index$suffix', 'server': 's$index.test'}..remove('dialer-proxy'),
        ])}';
    String xray(int from, String suffix) => jsonEncode([
      for (var index = from; index < from + 6; index++)
        {
          ...configurations[index % configurations.length]! as Map,
          'remarks': 's$index$suffix',
        },
    ]);
    const signed = {'profile-title': 'Panel'};

    for (var round = 0; round < 24; round++) {
      final write = round.isEven ? clash : xray;
      final id = await create('$_url/$round');
      Future<List<(int, bool)>> refresh(String body) async {
        await refresherWith([
          fetchResponse(200, body: body, headers: signed),
        ]).refresh(id);
        final rows = await serversOf(id);
        return [for (final row in rows) (row.id, row.favourite)]
          ..sort((one, other) => one.$1.compareTo(other.$1));
      }

      final first = await refresh(write(round, ''));
      final starred = first[random.nextInt(first.length)].$1;
      valueOf(await configs.toggleServerFavourite(starred));
      valueOf(await settings.setSelection(SelectedServer(starred)));
      final group = await rules.defaultGroupId();
      valueOf(
        await rules.addRule(
          groupId: group,
          kind: RuleKind.domain,
          value: 'r$round.example',
          outcome: RuleOutcome.route,
          target: RouteTarget.server(serverId: starred, name: 'any'),
        ),
      );
      final stored = [for (final (row, _) in first) (row, row == starred)];

      final noAnswers = [
        '# comment',
        '[]',
        'proxies: [{name: D, type: direct}]',
        '{"outbounds":[{"protocol":"freedom"}]}',
        'proxies: []\nProxies: [{type: ss}]',
        'proxies: []\nproxy-providers: {p: {payload: [{}]}}',
        '{"outbounds":[{"protocol":"socks","settings":{"address":"192.0.2.1","port":1}}],"Outbounds":[{"protocol":"vless"}]}',
        'proxies: [{name: n, type: vless, server: a.test}]',
      ];
      for (var step = 0; step < 6; step++) {
        final body =
            random.nextBool()
                ? noAnswers[random.nextInt(noAnswers.length)]
                : write(round, random.nextBool() ? '' : ' $step');
        expect(await refresh(body), stored, reason: body);
        expect(
          (await settings.watch().first).selection,
          SelectedServer(starred),
          reason: body,
        );
        final targets = (await rules.loadGroups())
            .expand((group) => group.targets.values)
            .map((target) => target.serverId);
        expect(targets, contains(starred), reason: body);
      }
      expect(await refresh('proxies: []'), isEmpty);
    }
  });

  group('a refresh that is let through', () {
    FetchLeave leave() => FetchLeave({fetchOriginOf(Uri.parse(_url))});

    /// Over [responses], with the files a group names counted.
    (SubscriptionRefresher, _CountedGeoFetcher) refresherOf(
      List<FetchResponse> responses,
    ) {
      final geoFetcher = _CountedGeoFetcher();
      transport = FakeSubscriptionTransport(responses);
      return (
        SubscriptionRefresher(
          transport: transport,
          subscriptions: subscriptions,
          configs: configs,
          settings: settings,
          active: active,
          rules: rules,
          nowUtc: () => now,
          geoFetcher: geoFetcher,
        ),
        geoFetcher,
      );
    }

    test('stores the servers, and leaves the rules and the files to the next '
        'one, which is due and full', () async {
      final id = await create();
      await subscriptions.applySuccess(
        id,
        at: now,
        etag: '"stored"',
        lastModified: 'yesterday',
        fallbackUrl: 'https://second.example.com/sub',
        autoroutingUrl: 'https://rules.example.com/profile.json',
      );
      await seed(id);
      final (refresher, geoFetcher) = refresherOf([
        fetchResponse(
          200,
          body: oneServerLink,
          etag: '"new"',
          lastModified: 'today',
          headers: _autorouting,
        ),
      ]);
      final given = leave();

      await refresher.refresh(id, letThrough: given);

      expect(await serversOf(id), hasLength(1));
      expect(dialed(), [_url]);
      expect(transport.calls.single.letThrough, same(given));
      expect(transport.calls.single.etag, isNull);
      expect(transport.calls.single.lastModified, isNull);
      expect(geoFetcher.scheduled, 0);
      expect((await rulesOf(id)).single.value, 'seed.example.com');
      final row = (await subscriptions.read(id))!;
      expect(row.etag, isNull);
      expect(row.lastModified, isNull);
      expect(row.lastFetchAt, isNull);
      expect(row.lastSuccessAt!.isAtSameMomentAs(now), isTrue);
      expect(row.autoroutingUrl, 'https://rules.example.com/profile.json');

      await refresher.refresh(id);

      expect(transport.calls.map((call) => '${call.url}'), [
        _url,
        _url,
        'https://p.example/r',
      ]);
      expect(transport.calls[1].letThrough, isNull);
      expect(transport.calls[1].etag, isNull);
      expect(geoFetcher.scheduled, 1);
      expect((await subscriptions.read(id))!.lastFetchAt, isNotNull);
    });

    test(
      'that is answered 304 asks for no rules, and leaves them due',
      () async {
        final id = await create();
        await subscriptions.applySuccess(
          id,
          at: now,
          autoroutingUrl: 'https://rules.example.com/profile.json',
        );
        final (refresher, geoFetcher) = refresherOf([fetchResponse(304)]);

        await refresher.refresh(id, letThrough: leave());

        expect(dialed(), [_url]);
        expect(geoFetcher.scheduled, 0);
        expect((await subscriptions.read(id))!.lastFetchAt, isNull);
      },
    );

    test('that fails tries no fallback', () async {
      final id = await create();
      await subscriptions.applySuccess(
        id,
        at: now,
        fallbackUrl: 'https://second.example.com/sub',
      );
      final (refresher, geoFetcher) = refresherOf([fetchResponse(503)]);

      final outcome = valueOf(await refresher.refresh(id, letThrough: leave()));

      expect(outcome.failure?.status, 503);
      expect(outcome.noServers?.reason, NoServersReason.providerDown);
      expect(outcome.noServers?.letThrough, isTrue);
      expect(outcome.noServers?.nextTryAt, isNull);
      expect(dialed(), [_url]);
      expect(geoFetcher.scheduled, 0);
    });

    test(
      'leaves its rules owed through the tries that fail after it',
      () async {
        final id = await create();
        await seed(id);
        final (refresher, _) = refresherOf([
          fetchResponse(200, body: oneServerLink, headers: _autorouting),
          FetchResponse.failed(const TransportFailed(TransportFailure.timeout)),
          fetchResponse(503),
          fetchResponse(200, body: oneServerLink),
          fetchResponse(503),
        ]);
        Future<DateTime?> fetchedAt() async =>
            (await subscriptions.read(id))!.lastFetchAt;
        await refresher.refresh(id, letThrough: leave());

        await refresher.refresh(id);
        expect(await fetchedAt(), isNull);
        await refresher.refresh(id);
        expect(await fetchedAt(), isNull);

        await refresher.refresh(id);
        expect(await fetchedAt(), isNotNull);
        await refresher.refresh(id);
        expect(await fetchedAt(), isNotNull);
      },
    );

    test('ends nothing at a 410 while a fallback is unheard', () async {
      final id = await create();
      await subscriptions.applySuccess(
        id,
        at: now,
        fallbackUrl: 'https://second.example.com/sub',
      );
      final (refresher, _) = refresherOf([fetchResponse(410)]);

      await refresher.refresh(id, letThrough: leave());

      expect(
        (await subscriptions.read(id))!.state,
        SubscriptionState.transient,
      );
    });

    test('that its leave ended writes nothing and says why', () async {
      final id = await create();
      await subscriptions.applySuccess(id, at: now);
      final before = await subscriptions.read(id);
      final (refresher, _) = refresherOf([
        endedBy(
          FetchResponse.failed(
            const TransportFailed(TransportFailure.unreachable),
          ),
          const NotLetThrough(),
        ),
      ]);

      final outcome = valueOf(await refresher.refresh(id, letThrough: leave()));

      expect(outcome.failure, isNotNull);
      expect(outcome.noServers, isNull);
      expect(await subscriptions.read(id), before);
      expect(subscriptions.noServersOf(id), isNull);
    });
  });
}

class _CountedGeoFetcher implements GeoGroupFetcher {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  int scheduled = 0;

  @override
  void scheduleProvider(
    int providerId, {
    bool background = false,
    bool Function(String url)? allowed,
  }) => scheduled++;
}
