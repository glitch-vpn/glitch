// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// End-to-end conformance for a subscription refresh. Every group and test name
// quotes a row of the published contract, which is the source of truth:
//
//   docs/providers/responses.md    — status codes, fallback, redirects
//   docs/providers/subscription.md — the request shape and the metadata
//
// Unlike the unit suites, this drives the real HttpSubscriptionTransport against
// a real loopback HttpServer, through the real SubscriptionRefresher and the
// real repositories over an in-memory AppDatabase, and asserts the database rows
// a user would end up with. It is here to catch what a fake transport cannot:
// real header casing, real redirect following, real 304 / Retry-After / chunked
// / empty bodies. A test that fails is a place the client and the docs disagree
// — see the report, not a reason to soften the assertion.

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/refresh_scheduler.dart';
import 'package:glitch_vpn/data/net/response_policy.dart';
import 'package:glitch_vpn/data/net/subscription_client.dart';
import 'package:glitch_vpn/data/net/subscription_refresher.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';

import '../support/console.dart';
import '../support/fake_vpn_service.dart';
import '../support/results.dart';
import '../support/scripted_server.dart';

const _version = '9.9.9';
const _platform = 'testos';
const _userAgent = 'GlitchVPN/$_version ($_platform)';

const _one =
    'vless://11111111-1111-1111-1111-111111111111@one.example.com:443#One';
const _two =
    'vless://22222222-2222-2222-2222-222222222222@two.example.com:443#Two';
const _three =
    'vless://33333333-3333-3333-3333-333333333333@three.example.com:443#Three';

void main() {
  late AppDatabase db;
  late SubscriptionRepository subscriptions;
  late ConfigRepository configs;
  late SettingsRepository settings;
  late ActiveConnection active;
  late FakeVpnService vpn;
  late HttpSubscriptionTransport transport;
  late ScriptedServer server;
  final extraServers = <ScriptedServer>[];
  var now = DateTime.utc(2026, 8, 8, 12);

  setUp(() async {
    db = AppDatabase.inMemory();
    subscriptions = SubscriptionRepository(db);
    vpn = FakeVpnService();
    active = ActiveConnection(vpn);
    configs = ConfigRepository(db, active);
    settings = SettingsRepository(db);
    transport = HttpSubscriptionTransport(
      version: _version,
      platform: _platform,
      stallTimeout: const Duration(milliseconds: 500),
      totalTimeout: const Duration(seconds: 5),
    );
    now = DateTime.utc(2026, 8, 8, 12);
    server = await ScriptedServer.start();
  });

  tearDown(() async {
    transport.close();
    await server.close();
    for (final extra in extraServers) {
      await extra.close();
    }
    extraServers.clear();
    await db.close();
  });

  Future<ScriptedServer> extraServer() async {
    final extra = await ScriptedServer.start();
    extraServers.add(extra);
    return extra;
  }

  SubscriptionRefresher refresher() => SubscriptionRefresher(
    transport: transport,
    subscriptions: subscriptions,
    configs: configs,
    settings: settings,
    active: active,
    rules: RuleRepository(db),
    nowUtc: () => now,
  );

  Future<int> create([Uri? url]) async =>
      valueOf(
        await subscriptions.createSubscription(
          (url ?? server.url()).toString(),
        ),
      ).providerId;

  Future<void> setColumns(int id, SubscriptionsCompanion values) =>
      (db.update(db.subscriptions)
        ..where((s) => s.providerId.equals(id))).write(values);

  Future<List<SavedServer>> serversOf(int id) =>
      (db.select(db.servers)..where((s) => s.providerId.equals(id))).get();

  Future<Set<String>> hostsOf(int id) async =>
      (await serversOf(id)).map((s) => s.host).toSet();

  Future<Subscription> rowOf(int id) async => (await subscriptions.read(id))!;

  Future<String> nameOf(int id) async =>
      (await (db.select(db.providers)
            ..where((p) => p.id.equals(id))).getSingle())
          .name;

  group('Success', () {
    test(
      "'200 with a parseable body' replaces the list, removing what vanished "
      'and keeping ping history on a surviving rawLink',
      () async {
        final id = await create();
        server.script(ScriptedResponse.text(200, '$_one\n$_two'));
        await refresher().refresh(id);

        final one = (await serversOf(
          id,
        )).firstWhere((s) => s.host == 'one.example.com');
        await configs.savePings([
          ServerPing(serverId: one.id, alive: true, delayMs: 42),
        ]);

        server.script(ScriptedResponse.text(200, '$_one\n$_three'));
        await refresher().refresh(id);

        expect(await hostsOf(id), {'one.example.com', 'three.example.com'});
        final survived = (await serversOf(
          id,
        )).firstWhere((s) => s.host == 'one.example.com');
        expect(survived.id, one.id);
        expect(survived.lastPingMs, 42);
        expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
      },
    );

    test("'200 with entries the client cannot parse' keeps every valid server "
        'and skips the rest', () async {
      final id = await create();

      // One good link and one line that is not a link at all.
      server.script(ScriptedResponse.text(200, '$_one\nnot a link\n$_two'));
      await refresher().refresh(id);

      expect(await hostsOf(id), {'one.example.com', 'two.example.com'});
      expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
    });

    test(
      "'304 Not Modified' keeps the current list and refreshes the "
      'updated time, after the client sends If-None-Match from the stored etag',
      () async {
        final id = await create();
        now = DateTime.utc(2026, 8, 8, 12);
        server.script(
          ScriptedResponse.text(200, _one, headers: {'etag': '"v1"'}),
        );
        await refresher().refresh(id);
        expect(await rowOf(id).then((r) => r.etag), '"v1"');

        now = DateTime.utc(2026, 8, 8, 13);
        server.script(ScriptedResponse.empty(304));
        await refresher().refresh(id);

        expect(server.requests.last.header('if-none-match'), '"v1"');
        expect(await hostsOf(id), {'one.example.com'});
        final row = await rowOf(id);
        expect(row.state, SubscriptionState.ok);
        expect(row.lastSuccessAt!.isAtSameMomentAs(now), isTrue);
      },
    );
  });

  group('Serving no servers', () {
    Future<int> withOneServer() async {
      final id = await create();
      server.script(ScriptedResponse.text(200, _one));
      await refresher().refresh(id);
      expect(await serversOf(id), hasLength(1));
      return id;
    }

    test(
      "'200 with an empty body' clears the list, the subscription stays",
      () async {
        final id = await withOneServer();

        server.script(ScriptedResponse.empty(200));
        await refresher().refresh(id);

        expect(await serversOf(id), isEmpty);
        expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
      },
    );

    test(
      "'200 with only metadata lines and no links' clears the list",
      () async {
        final id = await withOneServer();

        server.script(ScriptedResponse.text(200, '#profile-title: Still Here'));
        await refresher().refresh(id);

        expect(await serversOf(id), isEmpty);
        expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
        // The body carries this metadata line, and body metadata is read.
        expect(await nameOf(id), 'Still Here');
      },
    );

    test("'204 No Content' clears the list", () async {
      final id = await withOneServer();

      server.script(ScriptedResponse.empty(204));
      await refresher().refresh(id);

      expect(await serversOf(id), isEmpty);
      expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
    });

    test(
      'a body whose links are all unsupported keeps the previous list',
      () async {
        final id = await withOneServer();

        server.script(
          ScriptedResponse.text(200, 'vmess://unsupported.example'),
        );
        await refresher().refresh(id);

        expect(await hostsOf(id), {'one.example.com'});
        expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
      },
    );
  });

  group('402 Payment Required', () {
    test(
      "'402 with the usual list' updates the servers and raises the notice",
      () async {
        final id = await create();

        server.script(ScriptedResponse.text(402, '$_one\n$_two'));
        await refresher().refresh(id);

        expect(await hostsOf(id), {'one.example.com', 'two.example.com'});
        expect(
          await rowOf(id).then((r) => r.state),
          SubscriptionState.paymentRequired,
        );
      },
    );

    test(
      "'402 with an empty body' clears the servers and raises the notice",
      () async {
        final id = await create();
        server.script(ScriptedResponse.text(200, _one));
        await refresher().refresh(id);

        server.script(ScriptedResponse.empty(402));
        await refresher().refresh(id);

        expect(await serversOf(id), isEmpty);
        expect(
          await rowOf(id).then((r) => r.state),
          SubscriptionState.paymentRequired,
        );
      },
    );

    test("'200 after payment' clears the notice back to ok", () async {
      final id = await create();
      server.script(ScriptedResponse.text(402, _one));
      await refresher().refresh(id);
      expect(
        await rowOf(id).then((r) => r.state),
        SubscriptionState.paymentRequired,
      );

      server.script(ScriptedResponse.text(200, _one));
      await refresher().refresh(id);

      expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
    });
  });

  group('The fallback is always tried', () {
    test(
      'a primary 5xx is retried on the fallback host, whose 200 is what lands',
      () async {
        final fallback = await extraServer();
        final id = await create();
        await setColumns(
          id,
          SubscriptionsCompanion(fallbackUrl: Value(fallback.url().toString())),
        );

        server.script(ScriptedResponse.empty(500));
        fallback.script(ScriptedResponse.text(200, _two));
        await refresher().refresh(id);

        expect(fallback.requests, hasLength(1));
        expect(await hostsOf(id), {'two.example.com'});
        expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
      },
    );

    for (final status in const [401, 403, 404, 410]) {
      test('the fallback is tried on $status', () async {
        final fallback = await extraServer();
        final id = await create();
        await setColumns(
          id,
          SubscriptionsCompanion(fallbackUrl: Value(fallback.url().toString())),
        );

        server.script(ScriptedResponse.empty(status));
        fallback.script(ScriptedResponse.text(200, _two));
        await refresher().refresh(id);

        expect(fallback.requests, hasLength(1));
        expect(await hostsOf(id), {'two.example.com'});
        expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
      });
    }

    test('the fallback is tried on a transport failure', () async {
      final dead = await ScriptedServer.start();
      final deadUrl = dead.url();
      await dead.close();

      final fallback = await extraServer();
      final id = await create(deadUrl);
      await setColumns(
        id,
        SubscriptionsCompanion(fallbackUrl: Value(fallback.url().toString())),
      );

      fallback.script(ScriptedResponse.text(200, _two));
      await refresher().refresh(id);

      expect(fallback.requests, hasLength(1));
      expect(await hostsOf(id), {'two.example.com'});
    });

    test('the fallback is not tried on 200', () async {
      final fallback = await extraServer();
      final id = await create();
      await setColumns(
        id,
        SubscriptionsCompanion(fallbackUrl: Value(fallback.url().toString())),
      );

      server.script(ScriptedResponse.text(200, _one));
      await refresher().refresh(id);

      expect(fallback.requests, isEmpty);
    });

    test('the fallback is not tried on 304', () async {
      final fallback = await extraServer();
      final id = await create();
      await setColumns(
        id,
        SubscriptionsCompanion(
          etag: const Value('"v1"'),
          fallbackUrl: Value(fallback.url().toString()),
        ),
      );

      server.script(ScriptedResponse.empty(304));
      await refresher().refresh(id);

      expect(fallback.requests, isEmpty);
    });

    test('the fallback is not tried on 402', () async {
      final fallback = await extraServer();
      final id = await create();
      await setColumns(
        id,
        SubscriptionsCompanion(fallbackUrl: Value(fallback.url().toString())),
      );

      server.script(ScriptedResponse.text(402, _one));
      await refresher().refresh(id);

      expect(fallback.requests, isEmpty);
    });

    test('the fallback is fetched fresh, with no If-None-Match', () async {
      final fallback = await extraServer();
      final id = await create();
      await setColumns(
        id,
        SubscriptionsCompanion(
          etag: const Value('"v1"'),
          fallbackUrl: Value(fallback.url().toString()),
        ),
      );

      server.script(ScriptedResponse.empty(500));
      fallback.script(ScriptedResponse.text(200, _two));
      await refresher().refresh(id);

      expect(server.requests.single.header('if-none-match'), '"v1"');
      expect(fallback.requests.single.header('if-none-match'), isNull);
      expect(fallback.requests.single.header('if-modified-since'), isNull);
    });
  });

  group('Rejected subscriptions', () {
    for (final status in const [401, 403, 404]) {
      test('$status sets rejected and opens the retry window', () async {
        final id = await create();
        now = DateTime.utc(2026, 8, 8, 12);

        server.script(ScriptedResponse.empty(status));
        await refresher().refresh(id);

        final row = await rowOf(id);
        expect(row.state, SubscriptionState.rejected);
        expect(row.rejectedSince!.isAtSameMomentAs(now), isTrue);
      });
    }

    test("'410 Gone' ends the subscription", () async {
      final id = await create();

      server.script(ScriptedResponse.empty(410));
      await refresher().refresh(id);

      expect(await rowOf(id).then((r) => r.state), SubscriptionState.ended);
    });

    test('a rejected subscription still refreshes inside three days and stops '
        'after, and an ended one never refreshes', () async {
      final start = DateTime.utc(2026, 8, 8, 12);

      final rejectedId = await create();
      now = start;
      server.script(ScriptedResponse.empty(403));
      await refresher().refresh(rejectedId);
      final rejected = await rowOf(rejectedId);

      expect(
        refreshDue(
          rejected,
          start.add(const Duration(days: 2)),
          fallbackInterval: defaultRefreshInterval,
        ),
        isTrue,
      );
      expect(
        refreshDue(
          rejected,
          start.add(const Duration(days: 3, hours: 1)),
          fallbackInterval: defaultRefreshInterval,
        ),
        isFalse,
      );

      final endedId = await create(server.url('/gone'));
      server.script(ScriptedResponse.empty(410));
      await refresher().refresh(endedId);
      final ended = await rowOf(endedId);

      expect(
        refreshDue(
          ended,
          start.add(const Duration(days: 1)),
          fallbackInterval: defaultRefreshInterval,
        ),
        isFalse,
      );
    });

    test('a refresh never tears down a live connection', () async {
      final id = await create();
      server.script(ScriptedResponse.text(200, _one));
      await refresher().refresh(id);
      final one = (await serversOf(id)).single;

      // The tunnel is carrying that exact server.
      active.started(SelectedServer(one.id));

      // The next refresh no longer lists it.
      server.script(ScriptedResponse.text(200, _two));
      await refresher().refresh(id);

      final live = (await serversOf(id)).firstWhere((s) => s.id == one.id);
      expect(live.pendingRemoval, isTrue);
      expect(await hostsOf(id), {'one.example.com', 'two.example.com'});
    });
  });

  group('Transient failures', () {
    for (final status in const [408, 429, 500, 502, 503, 418]) {
      test('$status sets transient and opens no window', () async {
        final id = await create();

        server.script(ScriptedResponse.empty(status));
        await refresher().refresh(id);

        final row = await rowOf(id);
        expect(row.state, SubscriptionState.transient);
        expect(row.rejectedSince, isNull);
      });
    }

    test('a refused connection sets transient and opens no window', () async {
      final dead = await ScriptedServer.start();
      final deadUrl = dead.url();
      await dead.close();
      final id = await create(deadUrl);

      await refresher().refresh(id);

      final row = await rowOf(id);
      expect(row.state, SubscriptionState.transient);
      expect(row.rejectedSince, isNull);
    });

    test('a stalled response times out as transient', () async {
      final id = await create();

      server.script(ScriptedResponse.stalled());
      await refresher().refresh(id);

      final row = await rowOf(id);
      expect(row.state, SubscriptionState.transient);
      expect(row.rejectedSince, isNull);
    });

    test("'429' Retry-After in seconds is read and capped at a day", () async {
      server.script(
        ScriptedResponse.empty(
          429,
          headers: {'retry-after': '${const Duration(days: 2).inSeconds}'},
        ),
      );

      final response = await transport.get(server.url());
      expect(response.retryAfter, const Duration(days: 2));

      final outcome = outcomeFor(
        status: response.status,
        body: ResponseBody.empty,
        retryAfter: response.retryAfter,
      );
      expect(outcome, isA<Transient>());
      expect((outcome as Transient).retryAfter, maximumRetryAfter);
    });

    test("'429' Retry-After as an HTTP-date is read", () async {
      server.script(
        ScriptedResponse.empty(
          503,
          headers: {
            'retry-after': HttpDate.format(
              DateTime.now().add(const Duration(hours: 2)),
            ),
          },
        ),
      );

      final response = await transport.get(server.url());
      expect(response.retryAfter, isNotNull);
      expect(response.retryAfter!.inMinutes, inInclusiveRange(118, 121));
    });
  });

  group('Redirects', () {
    for (final status in const [301, 302, 307, 308]) {
      test('$status is followed', () async {
        final id = await create();
        server.scriptAll([
          ScriptedResponse.redirect(status, '/moved'),
          ScriptedResponse.text(200, _one),
        ]);

        await refresher().refresh(id);

        expect(await hostsOf(id), {'one.example.com'});
        expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);
      });
    }

    test('five hops are followed', () async {
      final id = await create();
      server.scriptAll([
        for (var hop = 1; hop <= 5; hop++)
          ScriptedResponse.redirect(302, '/r$hop'),
        ScriptedResponse.text(200, _one),
      ]);

      await refresher().refresh(id);

      expect(await hostsOf(id), {'one.example.com'});
    });

    test('the sixth hop gives up as transient', () async {
      final id = await create();
      server.scriptAll([
        for (var hop = 1; hop <= 6; hop++)
          ScriptedResponse.redirect(302, '/r$hop'),
        ScriptedResponse.text(200, _one),
      ]);

      await refresher().refresh(id);

      expect(await rowOf(id).then((r) => r.state), SubscriptionState.transient);
    });

    test('a cross-host redirect is followed and the landed-on URL does not '
        'replace the stored subscription URL', () async {
      final elsewhere = await extraServer();
      final stored = server.url();
      final id = await create(stored);

      server.script(ScriptedResponse.redirect(301, elsewhere.url().toString()));
      elsewhere.script(ScriptedResponse.text(200, _one));
      await refresher().refresh(id);

      expect(elsewhere.requests, hasLength(1));
      expect(await hostsOf(id), {'one.example.com'});
      expect(await rowOf(id).then((r) => r.url), stored.toString());
    });
  });

  group('What the client never shows', () {
    silenceDebugPrint();

    test('an error body is never stored or surfaced', () async {
      final id = await create();
      final before = await nameOf(id);

      server.script(
        ScriptedResponse.text(
          403,
          '{"error": "Renew at http://evil.example/pay"}',
        ),
      );
      await refresher().refresh(id);

      final row = await rowOf(id);
      expect(row.state, SubscriptionState.rejected);
      expect(await nameOf(id), before);
      expect(row.supportUrl, isNull);
      expect(row.webPageUrl, isNull);
      // Nothing from the body reached a stored field.
      for (final field in [
        await nameOf(id),
        row.supportUrl ?? '',
        row.webPageUrl ?? '',
        row.url,
      ]) {
        expect(field, isNot(contains('evil')));
        expect(field, isNot(contains('Renew')));
      }
    });
  });

  group('The request the client makes', () {
    test('carries User-Agent, Accept and nothing else identifying', () async {
      final id = await create();
      server.script(ScriptedResponse.text(200, _one));
      await refresher().refresh(id);

      final request = server.requests.single;
      expect(request.header('user-agent'), _userAgent);
      expect(request.header('accept'), '*/*');
      expect(request.header('accept-language'), isNull);
      expect(request.header('cookie'), isNull);
      expect(request.header('authorization'), isNull);
    });

    test('carries x-hwid only when the user shares it', () async {
      final id = await create();

      server.script(ScriptedResponse.text(200, _one));
      await refresher().refresh(id);
      expect(server.requests.last.header('x-hwid'), await settings.hwid());

      await settings.setShareHwid(false);
      server.script(ScriptedResponse.text(200, _one));
      await refresher().refresh(id);
      expect(server.requests.last.header('x-hwid'), isNull);
    });

    test('sends the conditional validators from the stored row', () async {
      final id = await create();
      await setColumns(
        id,
        const SubscriptionsCompanion(
          etag: Value('W/"abc"'),
          lastModified: Value('Wed, 21 Oct 2026 07:28:00 GMT'),
        ),
      );

      server.script(ScriptedResponse.empty(304));
      await refresher().refresh(id);

      final request = server.requests.single;
      expect(request.header('if-none-match'), 'W/"abc"');
      expect(
        request.header('if-modified-since'),
        'Wed, 21 Oct 2026 07:28:00 GMT',
      );
    });
  });

  group('Metadata', () {
    test('metadata carried in response headers lands on the row', () async {
      final id = await create();

      server.script(
        ScriptedResponse.text(
          200,
          _one,
          headers: const {
            'profile-title': 'Panel Title',
            'subscription-userinfo':
                'upload=0; download=2153701362; total=107374182400; '
                'expire=1790951622',
            'support-url': 'https://t.me/panel_support',
            'profile-web-page-url': 'https://panel.example.com/account',
            'profile-update-interval': '12',
            'fallback-url': 'https://backup.example.com/sub',
          },
        ),
      );
      await refresher().refresh(id);

      final row = await rowOf(id);
      expect(await nameOf(id), 'Panel Title');
      expect(row.trafficUp, 0);
      expect(row.trafficDown, 2153701362);
      expect(row.trafficTotal, 107374182400);
      expect(
        row.expiresAt!.isAtSameMomentAs(
          DateTime.fromMillisecondsSinceEpoch(1790951622 * 1000, isUtc: true),
        ),
        isTrue,
      );
      expect(row.supportUrl, 'https://t.me/panel_support');
      expect(row.webPageUrl, 'https://panel.example.com/account');
      expect(row.updateIntervalHours, 12);
      expect(row.fallbackUrl, 'https://backup.example.com/sub');
    });

    test('a header overrides an in-body line of the same key', () async {
      final id = await create();

      server.script(
        ScriptedResponse.text(
          200,
          '#profile-title: Body Title\n$_one',
          headers: const {'profile-title': 'Header Title'},
        ),
      );
      await refresher().refresh(id);

      expect(await nameOf(id), 'Header Title');
    });
  });

  group('One realistic round-trip', () {
    test('a Marzban/Remnawave-shaped response loads its servers and its header '
        'metadata', () async {
      final id = await create();
      final body = base64.encode(utf8.encode('$_one\n$_two'));

      server.script(
        ScriptedResponse.text(
          200,
          body,
          chunked: true,
          headers: const {
            'content-type': 'text/plain',
            'profile-title': 'Remnawave',
            'subscription-userinfo':
                'upload=0; download=2153701362; total=107374182400; '
                'expire=1790951622',
          },
        ),
      );
      await refresher().refresh(id);

      // The base64 body decodes and both servers load.
      expect(await hostsOf(id), {'one.example.com', 'two.example.com'});
      expect(await rowOf(id).then((r) => r.state), SubscriptionState.ok);

      // The traffic bar and title a standard panel sends as headers.
      final row = await rowOf(id);
      expect(await nameOf(id), 'Remnawave');
      expect(row.trafficTotal, 107374182400);
      expect(row.trafficDown, 2153701362);
    });
  });
}
