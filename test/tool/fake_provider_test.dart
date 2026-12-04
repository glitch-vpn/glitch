// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/format/notice_markup.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/utils/untrusted_input.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/address_policy.dart';
import 'package:glitch_vpn/data/net/response_policy.dart';
import 'package:glitch_vpn/data/net/subscription_client.dart';
import 'package:glitch_vpn/data/net/subscription_move.dart';
import 'package:glitch_vpn/data/net/update_routes.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/sources/provider_app_list.dart';
import 'package:glitch_vpn/data/sources/routing_delivery.dart';
import 'package:glitch_vpn/data/sources/routing_profile.dart';
import 'package:glitch_vpn/data/sources/rule_content.dart';
import 'package:glitch_vpn/data/sources/subscription_body.dart';
import 'package:glitch_vpn/data/sources/subscription_metadata.dart';

import '../../tool/fake_provider/server.dart';

final _fixedNow = DateTime.utc(2026, 12, 4, 12, 0, 0);
const _owner = ProviderOwner(1);

bool _isTestNetHost(String host) =>
    host.startsWith('192.0.2.') || host.startsWith('198.51.100.');

void main() {
  late FakeProviderServer server;
  late HttpSubscriptionTransport transport;
  late List<String> logs;

  setUp(() async {
    logs = [];
    server = await FakeProviderServer.start(
      port: 0,
      random: Random(42),
      nowUtc: () => _fixedNow,
      slowDelay: const Duration(milliseconds: 300),
      onLog: logs.add,
    );
    transport = HttpSubscriptionTransport(
      version: '0.4.1',
      platform: 'test',
      stallTimeout: const Duration(milliseconds: 150),
    );
  });

  tearDown(() async {
    transport.close();
    await server.close();
  });

  Future<FetchResponse> fetch(
    String path, {
    String? etag,
    String? lastModified,
    String? hwid,
  }) => transport.get(
    server.baseUri.resolve(path),
    owner: _owner,
    etag: etag,
    lastModified: lastModified,
    hwid: hwid,
  );

  Future<({int status, String body})> postControl(Object payload) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(server.baseUri.resolve('/control'));
      request.headers.contentType = ContentType.json;
      request.write(payload is String ? payload : jsonEncode(payload));
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      return (status: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }

  group('working subscription formats', () {
    test(
      'plain serves every supported protocol on test-net addresses',
      () async {
        final response = await fetch('/sub/plain');

        expect(response.status, isA<StatusCode>());
        expect((response.status as StatusCode).value, 200);

        final metadata = parseMetadataHeaders(response.headers);
        expect(metadata.title, 'Fake Provider');

        final parsed = parseSubscriptionBody(response.text);
        expect(parsed.failures, isEmpty);
        expect(parsed.servers, hasLength(11));
        expect(
          parsed.servers.map((server) => server.protocol).toSet(),
          ServerProtocol.values.toSet(),
        );
        expect(
          parsed.servers.every((server) => _isTestNetHost(server.host)),
          isTrue,
        );
      },
    );

    test('base64 encodes the whole body and parses identically', () async {
      final response = await fetch('/sub/base64');

      expect((response.status as StatusCode).value, 200);
      expect(response.text.contains('://'), isFalse);

      final parsed = parseSubscriptionBody(response.text);
      expect(parsed.failures, isEmpty);
      expect(parsed.servers, hasLength(11));
      expect(
        parseMetadataHeaders(response.headers).title,
        'Fake Provider (Base64)',
      );
    });

    test('clash serves a YAML document accepted by the body parser', () async {
      final response = await fetch('/sub/clash');

      expect((response.status as StatusCode).value, 200);
      expect(response.text, contains('proxies:'));

      final parsed = parseSubscriptionBody(response.text);
      expect(parsed.failures, isEmpty);
      expect(parsed.servers, hasLength(5));
      expect(
        parsed.servers.every((server) => _isTestNetHost(server.host)),
        isTrue,
      );
    });

    test('hash-meta delivers metadata through body hash lines', () async {
      final response = await fetch('/sub/hash-meta');

      expect((response.status as StatusCode).value, 200);
      expect(
        parseMetadataHeaders(response.headers),
        SubscriptionMetadata.empty,
      );

      final parsed = parseSubscriptionBody(response.text);
      final metadata = mergeMetadata(
        parseMetadataHeaders(response.headers),
        parsed.metadata,
      );
      expect(parsed.failures, isEmpty);
      expect(metadata.title, 'Fake Body Metadata');
      expect(metadata.updateIntervalHours, 4);
      expect(metadata.webPageUrl, 'https://portal.example.invalid/');
      expect(metadata.supportUrl, 'https://support.example.invalid/help');
      expect(metadata.announce, 'Delivered in *body* **metadata** lines.');
      expect(
        metadata.userinfo?.expiresAt,
        _fixedNow.add(const Duration(days: 30)),
      );
    });
  });

  group('traffic and expiry', () {
    test('traffic sets userinfo figures and refill date', () async {
      final response = await fetch('/sub/traffic');
      final metadata = parseMetadataHeaders(response.headers);

      expect((response.status as StatusCode).value, 200);
      expect(metadata.userinfo?.up, greaterThan(0));
      expect(metadata.userinfo?.down, greaterThan(0));
      expect(metadata.userinfo?.total, greaterThan(0));
      expect(
        metadata.userinfo?.expiresAt,
        _fixedNow.add(const Duration(days: 30)),
      );
      expect(metadata.refillAt, _fixedNow.add(const Duration(days: 14)));
    });

    test(
      'threshold scenarios land inside 3-day, 1-day and expired windows',
      () async {
        final threeDays = parseMetadataHeaders(
          (await fetch('/sub/expiring-3d')).headers,
        );
        final oneDay = parseMetadataHeaders(
          (await fetch('/sub/expiring-1d')).headers,
        );
        final expired = parseMetadataHeaders(
          (await fetch('/sub/expired')).headers,
        );

        expect(
          threeDays.userinfo?.expiresAt,
          _fixedNow.add(const Duration(hours: 71)),
        );
        expect(
          oneDay.userinfo?.expiresAt,
          _fixedNow.add(const Duration(hours: 23)),
        );
        expect(
          expired.userinfo?.expiresAt,
          _fixedNow.subtract(const Duration(hours: 2)),
        );
      },
    );

    test('query parameters compute expiry offsets and refill dates', () async {
      final byDays = parseMetadataHeaders(
        (await fetch('/sub/plain?expire_days=3&refill_days=7')).headers,
      );
      final byHours = parseMetadataHeaders(
        (await fetch('/sub/plain?expire_hours=-1&total=0')).headers,
      );
      final hidden = parseMetadataHeaders(
        (await fetch('/sub/traffic-hidden')).headers,
      );

      expect(
        byDays.userinfo?.expiresAt,
        _fixedNow.add(const Duration(days: 3)),
      );
      expect(byDays.refillAt, _fixedNow.add(const Duration(days: 7)));
      expect(
        byHours.userinfo?.expiresAt,
        _fixedNow.subtract(const Duration(hours: 1)),
      );
      expect(byHours.userinfo?.total, 0);
      expect(hidden.userinfo, const TrafficInfo.hidden());
    });
  });

  group('announcements', () {
    test('markdown includes italic, bold and a link span', () async {
      final response = await fetch('/sub/announce');
      final announce = parseMetadataHeaders(response.headers).announce!;
      final spans = parseNoticeMarkup(announce);

      expect(spans.any((span) => span.italic), isTrue);
      expect(spans.any((span) => span.bold), isTrue);
      expect(
        spans.any(
          (span) => span.link == 'https://status.example.invalid/maintenance',
        ),
        isTrue,
      );
    });

    test('lookalike carries the deceptive host link', () async {
      final response = await fetch('/sub/announce/lookalike');
      final announce = parseMetadataHeaders(response.headers).announce!;
      final spans = parseNoticeMarkup(announce);

      expect(
        spans.any(
          (span) =>
              span.link ==
              'https://glitch-vpn.github.io.example-login.net/renew',
        ),
        isTrue,
      );
    });

    test(
      'long exceeds the app limit on the wire and clamps on parse',
      () async {
        final response = await fetch('/sub/announce/long');
        final rawHeader = response.headers['announce']!;
        final parsed = parseMetadataHeaders(response.headers).announce!;

        expect(rawHeader.length, greaterThan(Subscriptions.announceLimit));
        expect(parsed.length, Subscriptions.announceLimit);
      },
    );

    test('one-word, base64 and none behave as configured', () async {
      final oneWord = parseMetadataHeaders(
        (await fetch('/sub/announce/one-word')).headers,
      );
      final base64Response = await fetch('/sub/announce/base64');
      final base64Metadata = parseMetadataHeaders(base64Response.headers);
      final none = parseMetadataHeaders(
        (await fetch('/sub/announce/none')).headers,
      );

      expect(oneWord.announce, 'Maintenance');
      expect(base64Response.headers['announce'], startsWith('base64:'));
      expect(base64Metadata.announce, contains('\u2014'));
      expect(none.announce, isNull);
    });
  });

  group('links, aliases, intervals, caching and redirects', () {
    test('links serves fetchable web page and support addresses', () async {
      final metadata = parseMetadataHeaders(
        (await fetch('/sub/links')).headers,
      );

      expect(metadata.webPageUrl, 'https://portal.example.invalid/');
      expect(metadata.supportUrl, 'https://support.example.invalid/help');
      expect(isFetchableUrl(metadata.webPageUrl!), isTrue);
      expect(isFetchableUrl(metadata.supportUrl!), isTrue);
    });

    test(
      'links-non-http serves non-http addresses that fail fetchable check',
      () async {
        final metadata = parseMetadataHeaders(
          (await fetch('/sub/links-non-http')).headers,
        );

        expect(metadata.webPageUrl, 'javascript:alert(1)');
        expect(metadata.supportUrl, 'tg://resolve?domain=fake_provider');
        expect(isFetchableUrl(metadata.webPageUrl!), isFalse);
        expect(isFetchableUrl(metadata.supportUrl!), isFalse);
      },
    );

    test('aliases and disposition populate title and webPageUrl', () async {
      final aliases = parseMetadataHeaders(
        (await fetch('/sub/aliases')).headers,
      );
      final disposition = parseMetadataHeaders(
        (await fetch('/sub/disposition')).headers,
      );

      expect(aliases.title, 'Fake Alias Provider');
      expect(aliases.webPageUrl, 'https://home.example.invalid/');
      expect(disposition.title, 'Disposition Fake');
    });

    test(
      'interval sets profile-update-interval and accepts query override',
      () async {
        final defaultInterval = parseMetadataHeaders(
          (await fetch('/sub/interval')).headers,
        );
        final customInterval = parseMetadataHeaders(
          (await fetch('/sub/plain?interval=18')).headers,
        );

        expect(defaultInterval.updateIntervalHours, 6);
        expect(customInterval.updateIntervalHours, 18);
      },
    );

    test('cached answers 304 for matching etag or last-modified', () async {
      final first = await fetch('/sub/cached');
      expect((first.status as StatusCode).value, 200);
      expect(first.etag, isNotNull);
      expect(first.lastModified, isNotNull);

      final byEtag = await fetch('/sub/cached', etag: first.etag);
      expect((byEtag.status as StatusCode).value, 304);

      final byDate = await fetch(
        '/sub/cached',
        lastModified: first.lastModified,
      );
      expect((byDate.status as StatusCode).value, 304);
    });

    test('redirect follows 302 to a working subscription', () async {
      final response = await fetch('/sub/redirect');

      expect((response.status as StatusCode).value, 200);
      expect(parseSubscriptionBody(response.text).servers, hasLength(11));
    });
  });

  group('routing, per-app, move and fallback', () {
    test(
      'routing delivers an autorouting link whose profile parses cleanly',
      () async {
        final response = await fetch('/sub/routing');
        final metadata = parseMetadataHeaders(response.headers);
        final delivery = routingDeliveryFrom(metadata.routing!);

        expect(delivery, isA<RoutingProfileAt>());
        final profileUrl = (delivery as RoutingProfileAt).url;
        expect(profileUrl, '${server.baseUri}/routing/profile');

        final profileResponse = await transport.get(
          Uri.parse(profileUrl),
          owner: _owner,
        );
        expect((profileResponse.status as StatusCode).value, 200);

        final read = readProviderProfile(profileResponse.text);
        expect(read, isA<Ok<RuleGroupContent, RoutingProfileFailure>>());
        final content =
            (read as Ok<RuleGroupContent, RoutingProfileFailure>).value;
        expect(content.name, 'Fake Provider Rules');
        expect(content.domainStrategy, 'ipifnonmatch');
        expect(content.droppedEntryCount, 0);
        expect(content.rules, hasLength(4));
      },
    );

    test('legacy routing endpoint parses cleanly', () async {
      final response = await fetch('/routing/legacy');
      expect((response.status as StatusCode).value, 200);

      final read = readProviderProfile(response.text);
      expect(read, isA<Ok<RuleGroupContent, RoutingProfileFailure>>());
      final content =
          (read as Ok<RuleGroupContent, RoutingProfileFailure>).value;
      expect(content.name, 'Fake Legacy Rules');
      expect(content.droppedEntryCount, 0);
    });

    test(
      'routing-inline, routing-off and routing-disable cover all carriers',
      () async {
        final inlineMetadata = parseMetadataHeaders(
          (await fetch('/sub/routing-inline')).headers,
        );
        final inlineDelivery = routingDeliveryFrom(inlineMetadata.routing!);
        expect(inlineDelivery, isA<RoutingProfileDelivered>());
        expect(inlineMetadata.routingEnabled, isTrue);
        expect(
          readProviderProfile((inlineDelivery as RoutingProfileDelivered).json),
          isA<Ok<RuleGroupContent, RoutingProfileFailure>>(),
        );

        final offMetadata = parseMetadataHeaders(
          (await fetch('/sub/routing-off')).headers,
        );
        expect(
          routingDeliveryFrom(offMetadata.routing!),
          isA<RoutingWithdrawn>(),
        );

        final disabledMetadata = parseMetadataHeaders(
          (await fetch('/sub/routing-disable')).headers,
        );
        expect(disabledMetadata.routingEnabled, isFalse);
      },
    );

    test('per-app delivers bypass and on package lists', () async {
      final bypassMetadata = parseMetadataHeaders(
        (await fetch('/sub/per-app')).headers,
      );
      final bypassList = providerAppListFrom(
        mode: bypassMetadata.perAppProxyMode,
        list: bypassMetadata.perAppProxyList,
      );
      expect(bypassList.outcome, RuleOutcome.direct);
      expect(bypassList.apps, ['org.example.banking', 'org.example.localapp']);
      expect(bypassList.refused, isEmpty);

      final onMetadata = parseMetadataHeaders(
        (await fetch('/sub/per-app?per_app_mode=on')).headers,
      );
      final onList = providerAppListFrom(
        mode: onMetadata.perAppProxyMode,
        list: onMetadata.perAppProxyList,
      );
      expect(onList.outcome, RuleOutcome.proxy);
    });

    test(
      'move, move-domain and fallback supply relocation and fallback headers',
      () async {
        final moveUri = server.baseUri.resolve('/sub/move');
        final moveMetadata = parseMetadataHeaders(
          (await fetch('/sub/move')).headers,
        );
        final proposal = judgeMove(
          storedUrl: moveUri.toString(),
          move: PendingMove(newUrl: moveMetadata.newUrl),
          source: NamingSource.direct(moveUri),
        );
        expect(proposal, isNotNull);
        expect(proposal!.refused, isFalse);
        expect(proposal.target, '${server.baseUri}/sub/provider-b');

        final domainUri = server.baseUri.resolve('/sub/move-domain');
        final domainMetadata = parseMetadataHeaders(
          (await fetch('/sub/move-domain')).headers,
        );
        final domainProposal = judgeMove(
          storedUrl: domainUri.toString(),
          move: PendingMove(newDomain: domainMetadata.newDomain),
          source: NamingSource.direct(domainUri),
        );
        expect(domainProposal, isNotNull);
        expect(domainProposal!.refused, isFalse);
        expect(Uri.parse(domainProposal.target).host, 'localhost');

        final fallbackMetadata = parseMetadataHeaders(
          (await fetch('/sub/fallback')).headers,
        );
        expect(
          fallbackMetadata.fallbackUrl,
          '${server.baseUri}/sub/provider-b',
        );
      },
    );
  });

  group('distinct providers', () {
    test(
      'provider-a, provider-b and provider-c have separate titles and servers',
      () async {
        final responses = [
          await fetch('/sub/provider-a'),
          await fetch('/sub/provider-b'),
          await fetch('/sub/provider-c'),
        ];

        final titles = [
          for (final response in responses)
            parseMetadataHeaders(response.headers).title,
        ];
        expect(titles, ['Northwind Fake', 'Southstar Fake', 'Westgate Fake']);

        final hostSets = [
          for (final response in responses)
            parseSubscriptionBody(
              response.text,
            ).servers.map((server) => server.host).toSet(),
        ];
        expect(hostSets[0], hasLength(3));
        expect(hostSets[1], hasLength(3));
        expect(hostSets[2], hasLength(3));
        expect(hostSets[0].intersection(hostSets[1]), isEmpty);
        expect(hostSets[0].intersection(hostSets[2]), isEmpty);
        expect(hostSets[1].intersection(hostSets[2]), isEmpty);
      },
    );
  });

  group('refusals and transport failures', () {
    test('402 sends a signed ended response with expired userinfo', () async {
      final response = await fetch('/sub/402');

      expect((response.status as StatusCode).value, 402);
      expect(response.text, isEmpty);
      final metadata = parseMetadataHeaders(response.headers);
      expect(metadata.title, 'Fake Ended');
      expect(metadata.userinfo?.expiresAt?.isBefore(_fixedNow), isTrue);
    });

    test(
      '403, 404, 408, 410 and 500 return their status and message',
      () async {
        for (final code in const [403, 404, 408, 410, 500]) {
          final response = await fetch('/sub/$code');
          expect((response.status as StatusCode).value, code);
          expect(response.text.trim(), isNotEmpty);
        }
      },
    );

    test('429 returns Retry-After and honours query override', () async {
      final defaultRateLimit = await fetch('/sub/429');
      expect((defaultRateLimit.status as StatusCode).value, 429);
      expect(defaultRateLimit.retryAfter, const Duration(seconds: 3));

      final customRateLimit = await fetch('/sub/429?retry_after=5');
      expect((customRateLimit.status as StatusCode).value, 429);
      expect(customRateLimit.retryAfter, const Duration(seconds: 5));
    });

    test('slow exceeds the client stall timeout', () async {
      final response = await fetch('/sub/slow');

      expect(response.status, isA<TransportFailed>());
      expect(
        (response.status as TransportFailed).failure,
        TransportFailure.timeout,
      );
    });

    test('truncated drops the connection mid-body', () async {
      final response = await fetch('/sub/truncated');

      expect(response.status, isA<TransportFailed>());
      expect(
        (response.status as TransportFailed).failure,
        TransportFailure.unreachable,
      );
    });

    test('empty and 204 return empty bodies with expected signing', () async {
      final unsigned = await fetch('/sub/empty');
      expect((unsigned.status as StatusCode).value, 200);
      expect(unsigned.text, isEmpty);
      expect(
        parseMetadataHeaders(unsigned.headers),
        SubscriptionMetadata.empty,
      );

      final signed = await fetch('/sub/empty?signed=1');
      expect((signed.status as StatusCode).value, 200);
      expect(signed.text, isEmpty);
      expect(parseMetadataHeaders(signed.headers).title, 'Fake Empty');

      final noContent = await fetch('/sub/204');
      expect((noContent.status as StatusCode).value, 204);
      expect(noContent.text, isEmpty);
      expect(parseMetadataHeaders(noContent.headers).title, 'Fake Empty 204');
    });
  });

  group('live control endpoint', () {
    test('sets and clears announcements without restarting', () async {
      expect(
        parseMetadataHeaders((await fetch('/sub/plain')).headers).announce,
        isNull,
      );

      final setResult = await postControl({
        'announce': 'Live *notice* with **bold**.',
      });
      expect(setResult.status, 200);
      expect(
        parseMetadataHeaders((await fetch('/sub/plain')).headers).announce,
        'Live *notice* with **bold**.',
      );

      final clearResult = await postControl({'announce': null});
      expect(clearResult.status, 200);
      expect(
        parseMetadataHeaders((await fetch('/sub/plain')).headers).announce,
        isNull,
      );
    });

    test('sets expiry and status code, then resets back to defaults', () async {
      await postControl({'expireHours': 23});
      final expiring = parseMetadataHeaders(
        (await fetch('/sub/plain')).headers,
      );
      expect(
        expiring.userinfo?.expiresAt,
        _fixedNow.add(const Duration(hours: 23)),
      );

      await postControl({'status': 403, 'responseText': 'Paused live'});
      final refused = await fetch('/sub/plain');
      expect((refused.status as StatusCode).value, 403);
      expect(refused.text, 'Paused live');

      await postControl({'reset': true});
      final restored = await fetch('/sub/plain');
      expect((restored.status as StatusCode).value, 200);
      expect(parseMetadataHeaders(restored.headers).userinfo, isNull);
    });

    test('scopes overrides to a single scenario when named', () async {
      await postControl({
        'scenario': 'provider-a',
        'announce': 'Northwind only',
      });

      final providerA = parseMetadataHeaders(
        (await fetch('/sub/provider-a')).headers,
      );
      final providerB = parseMetadataHeaders(
        (await fetch('/sub/provider-b')).headers,
      );
      expect(providerA.announce, 'Northwind only');
      expect(providerB.announce, isNull);
    });

    test('rejects malformed JSON with 400', () async {
      final result = await postControl('{not-json');
      expect(result.status, 400);
    });
  });

  group('request logging', () {
    test(
      'logs each request in one line without printing x-hwid values',
      () async {
        await fetch('/sub/plain', hwid: 'secret-test-hwid-12345');

        expect(logs, hasLength(1));
        expect(logs.single, isNot(contains('\n')));
        expect(logs.single, contains('GET /sub/plain'));
        expect(logs.single, contains('-> 200'));
        expect(logs.single, contains('hwid=yes'));
        expect(logs.single, isNot(contains('secret-test-hwid-12345')));
      },
    );
  });
}
