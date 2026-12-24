// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/notice_markup.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/utils/untrusted_input.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/address_policy.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/subscription_move.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/provider_app_list.dart';
import 'package:glitch/data/sources/routing_delivery.dart';
import 'package:glitch/data/sources/routing_profile.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/sources/subscription_body.dart';
import 'package:glitch/data/sources/subscription_metadata.dart';

import '../../tool/fake_provider/scenarios.dart';
import '../../tool/fake_provider/server.dart';
import '../support/fake_transport.dart' show FetchResponseTestText;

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

  Future<({int status, String body})> postControlBytes(List<int> bytes) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(server.baseUri.resolve('/control'));
      request.headers.contentType = ContentType.json;
      request.contentLength = bytes.length;
      request.add(bytes);
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      return (status: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }

  Future<({int status, String body})> postControl(Object payload) =>
      postControlBytes(
        utf8.encode(payload is String ? payload : jsonEncode(payload)),
      );

  group('server binding and index', () {
    test(
      'binds to loopback and lists scenarios including autorouting',
      () async {
        expect(server.host, InternetAddress.loopbackIPv4.address);

        final response = await fetch('/');
        expect((response.status as StatusCode).value, 200);
        expect(response.text, contains('autorouting'));
        expect(response.text, contains('wireguard'));
        expect(response.text, contains('traffic-ms'));
        expect(response.text, contains('429-date'));
        expect(response.text, contains('204-unsigned'));
      },
    );
  });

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
        expect(parsed.servers, hasLength(12));
        expect(
          parsed.servers.map((server) => server.protocol).toSet(),
          // No engine runs Hysteria 1, and ShadowsocksR has no link.
          ServerProtocol.values.toSet().difference({
            ServerProtocol.hysteria,
            ServerProtocol.shadowsocksR,
          }),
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
      expect(parsed.servers, hasLength(12));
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

    test(
      'wireguard serves a raw INI body accepted by the body parser',
      () async {
        final response = await fetch('/sub/wireguard');

        expect((response.status as StatusCode).value, 200);
        expect(response.text, contains('[Interface]'));
        expect(response.text, contains('[Peer]'));

        final parsed = parseSubscriptionBody(response.text);
        expect(parsed.failures, isEmpty);
        expect(parsed.servers, hasLength(1));
        expect(parsed.servers.single.protocol, ServerProtocol.amneziaWg);
        expect(_isTestNetHost(parsed.servers.single.host), isTrue);
      },
    );

    test(
      'hash-meta delivers metadata through plain and base64 body lines',
      () async {
        for (final path in const [
          '/sub/hash-meta',
          '/sub/hash-meta?encoding=base64',
        ]) {
          final response = await fetch(path);

          expect((response.status as StatusCode).value, 200);
          expect(
            parseMetadataHeaders(response.headers),
            SubscriptionMetadata.empty,
          );
          if (path.contains('base64')) {
            expect(response.text.contains('://'), isFalse);
          }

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
        }
      },
    );
  });

  group('traffic and expiry', () {
    test('traffic sets userinfo figures and refill date', () async {
      final response = await fetch('/sub/traffic');
      final metadata = parseMetadataHeaders(response.headers);

      expect((response.status as StatusCode).value, 200);
      expect(metadata.userinfo?.up, defaultTrafficUpload);
      expect(metadata.userinfo?.down, defaultTrafficDownload);
      expect(metadata.userinfo?.total, defaultTrafficTotal);
      expect(
        metadata.userinfo?.expiresAt,
        _fixedNow.add(const Duration(days: 30)),
      );
      expect(metadata.refillAt, _fixedNow.add(const Duration(days: 14)));
    });

    test(
      'traffic-ms and epoch_unit=ms encode expiry and refill in milliseconds',
      () async {
        final response = await fetch('/sub/traffic-ms');
        final expectedExpire = _fixedNow.add(const Duration(days: 30));
        final expectedRefill = _fixedNow.add(const Duration(days: 14));

        expect(
          response.headers['subscription-userinfo'],
          contains('expire=${expectedExpire.millisecondsSinceEpoch}'),
        );
        expect(
          response.headers['subscription-refill-date'],
          '${expectedRefill.millisecondsSinceEpoch}',
        );

        final metadata = parseMetadataHeaders(response.headers);
        expect(metadata.userinfo?.expiresAt, expectedExpire);
        expect(metadata.refillAt, expectedRefill);

        final viaQuery = await fetch(
          '/sub/plain?expire_days=5&refill_days=2&epoch_unit=ms',
        );
        final queryMetadata = parseMetadataHeaders(viaQuery.headers);
        expect(
          viaQuery.headers['subscription-refill-date'],
          '${_fixedNow.add(const Duration(days: 2)).millisecondsSinceEpoch}',
        );
        expect(
          queryMetadata.userinfo?.expiresAt,
          _fixedNow.add(const Duration(days: 5)),
        );
        expect(queryMetadata.refillAt, _fixedNow.add(const Duration(days: 2)));
      },
    );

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

    test(
      'live hands out the links it was started with, in their order',
      () async {
        final links = [
          'vless://b@127.0.0.1:2?type=tcp#Harbor%2001',
          'vless://a@127.0.0.1:1?type=tcp#Kestrel%2002',
        ];
        final live = await FakeProviderServer.start(port: 0, liveLinks: links);
        addTearDown(live.close);

        final answer = await transport.get(
          live.baseUri.resolve('/sub/live'),
          owner: _owner,
        );

        expect(answer.text.trim().split('\n'), links);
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

    test('lookalike carries a reserved-domain lookalike host link', () async {
      final response = await fetch('/sub/announce/lookalike');
      final announce = parseMetadataHeaders(response.headers).announce!;
      final spans = parseNoticeMarkup(announce);

      expect(
        spans.any(
          (span) =>
              span.link ==
              'https://glitch-vpn.github.io.example-login.example/renew',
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
      'links-non-http serves reserved non-http addresses that fail fetchable check',
      () async {
        final metadata = parseMetadataHeaders(
          (await fetch('/sub/links-non-http')).headers,
        );

        expect(metadata.webPageUrl, 'ftp://portal.example.invalid/account');
        expect(metadata.supportUrl, 'custom://support.example.invalid/help');
        expect(isFetchableUrl(metadata.webPageUrl!), isFalse);
        expect(isFetchableUrl(metadata.supportUrl!), isFalse);
      },
    );

    test('aliases and disposition prefer filename* over filename', () async {
      final aliases = parseMetadataHeaders(
        (await fetch('/sub/aliases')).headers,
      );
      final dispositionResponse = await fetch('/sub/disposition');
      final disposition = parseMetadataHeaders(dispositionResponse.headers);

      expect(aliases.title, 'Fake Alias Provider');
      expect(aliases.webPageUrl, 'https://home.example.invalid/');
      expect(
        dispositionResponse.headers['content-disposition'],
        contains('filename="Fallback Disposition.txt"'),
      );
      expect(disposition.title, 'Disposition Fake UTF8');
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

    test(
      'cached answers 304 on unchanged validators and rotates both after control updates',
      () async {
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

        final updated = await postControl({'announce': 'Cache invalidated'});
        expect(updated.status, 200);

        final afterUpdateByEtag = await fetch('/sub/cached', etag: first.etag);
        expect((afterUpdateByEtag.status as StatusCode).value, 200);
        expect(
          parseMetadataHeaders(afterUpdateByEtag.headers).announce,
          'Cache invalidated',
        );
        expect(afterUpdateByEtag.etag, isNot(first.etag));
        expect(afterUpdateByEtag.lastModified, isNot(first.lastModified));

        final afterUpdateByDate = await fetch(
          '/sub/cached',
          lastModified: first.lastModified,
        );
        expect((afterUpdateByDate.status as StatusCode).value, 200);

        final revalidated = await fetch(
          '/sub/cached',
          etag: afterUpdateByEtag.etag,
        );
        expect((revalidated.status as StatusCode).value, 304);
      },
    );

    test('redirect follows 302 to a working subscription', () async {
      final response = await fetch('/sub/redirect');

      expect((response.status as StatusCode).value, 200);
      expect(parseSubscriptionBody(response.text).servers, hasLength(12));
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
      'provider-a, provider-b and provider-c keep separate titles, metadata and servers across encodings',
      () async {
        final responses = [
          await fetch('/sub/provider-a'),
          await fetch('/sub/provider-b'),
          await fetch('/sub/provider-c'),
        ];
        final metadataList = [
          for (final response in responses)
            parseMetadataHeaders(response.headers),
        ];

        expect(metadataList.map((metadata) => metadata.title).toList(), [
          'Northwind Fake',
          'Southstar Fake',
          'Westgate Fake',
        ]);
        expect(
          metadataList.map((metadata) => metadata.updateIntervalHours).toList(),
          [12, 24, 6],
        );
        expect(metadataList.map((metadata) => metadata.webPageUrl).toList(), [
          'https://northwind.example.invalid/',
          'https://southstar.example.invalid/',
          'https://westgate.example.invalid/',
        ]);
        expect(metadataList.map((metadata) => metadata.supportUrl).toList(), [
          'https://northwind.example.invalid/support',
          'https://southstar.example.invalid/support',
          'https://westgate.example.invalid/support',
        ]);
        expect(
          metadataList[0].userinfo,
          TrafficInfo(
            up: 4 * 1024 * 1024 * 1024,
            down: 18 * 1024 * 1024 * 1024,
            total: 100 * 1024 * 1024 * 1024,
            expiresAt: _fixedNow.add(const Duration(days: 20)),
          ),
        );
        expect(
          metadataList[1].userinfo,
          TrafficInfo(
            up: 20 * 1024 * 1024 * 1024,
            down: 45 * 1024 * 1024 * 1024,
            total: 100 * 1024 * 1024 * 1024,
            expiresAt: _fixedNow.add(const Duration(days: 5)),
          ),
        );
        expect(
          metadataList[2].userinfo,
          TrafficInfo(
            up: 2 * 1024 * 1024 * 1024,
            down: 7 * 1024 * 1024 * 1024,
            total: 0,
            expiresAt: _fixedNow.add(const Duration(days: 60)),
          ),
        );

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

        final clashHostsA =
            parseSubscriptionBody(
              (await fetch('/sub/provider-a?encoding=clash')).text,
            ).servers.map((server) => server.host).toSet();
        final clashHostsB =
            parseSubscriptionBody(
              (await fetch('/sub/provider-b?encoding=clash')).text,
            ).servers.map((server) => server.host).toSet();
        expect(clashHostsA, hostSets[0]);
        expect(clashHostsB, hostSets[1]);

        final wireguardA =
            parseSubscriptionBody(
              (await fetch('/sub/provider-a?encoding=wireguard')).text,
            ).servers;
        final wireguardB =
            parseSubscriptionBody(
              (await fetch('/sub/provider-b?encoding=wireguard')).text,
            ).servers;
        expect(wireguardA.single.host, isNot(wireguardB.single.host));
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

    test('429 returns Retry-After in seconds and HTTP-date form', () async {
      final defaultRateLimit = await fetch('/sub/429');
      expect((defaultRateLimit.status as StatusCode).value, 429);
      expect(defaultRateLimit.retryAfter, const Duration(seconds: 3));

      final customRateLimit = await fetch('/sub/429?retry_after=5');
      expect((customRateLimit.status as StatusCode).value, 429);
      expect(customRateLimit.retryAfter, const Duration(seconds: 5));

      final liveClockServer = await FakeProviderServer.start(
        port: 0,
        random: Random(7),
      );
      try {
        final dateResponse = await transport.get(
          liveClockServer.baseUri.resolve('/sub/429-date?retry_after=15'),
          owner: _owner,
        );
        expect((dateResponse.status as StatusCode).value, 429);
        expect(
          () => HttpDate.parse(dateResponse.headers['retry-after']!),
          returnsNormally,
        );
        expect(dateResponse.retryAfter, isNotNull);
        expect(dateResponse.retryAfter!.inSeconds, inInclusiveRange(5, 20));
      } finally {
        await liveClockServer.close();
      }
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

    test(
      'empty, signed 204 and unsigned 204 map to expected policies',
      () async {
        final unsignedEmpty = await fetch('/sub/empty');
        expect((unsignedEmpty.status as StatusCode).value, 200);
        expect(unsignedEmpty.text, isEmpty);
        expect(
          parseMetadataHeaders(unsignedEmpty.headers),
          SubscriptionMetadata.empty,
        );

        final signedEmpty = await fetch('/sub/empty?signed=1');
        expect((signedEmpty.status as StatusCode).value, 200);
        expect(signedEmpty.text, isEmpty);
        expect(parseMetadataHeaders(signedEmpty.headers).title, 'Fake Empty');

        final signedNoContent = await fetch('/sub/204');
        expect((signedNoContent.status as StatusCode).value, 204);
        expect(signedNoContent.text, isEmpty);
        expect(
          parseMetadataHeaders(signedNoContent.headers).title,
          'Fake Empty 204',
        );
        expect(
          outcomeFor(status: signedNoContent.status, body: ResponseBody.empty),
          isA<ClearServers>(),
        );

        for (final path in const ['/sub/204-unsigned', '/sub/204?signed=0']) {
          final unsignedNoContent = await fetch(path);
          expect((unsignedNoContent.status as StatusCode).value, 204);
          expect(unsignedNoContent.text, isEmpty);
          expect(
            parseMetadataHeaders(unsignedNoContent.headers),
            SubscriptionMetadata.empty,
          );
          expect(
            outcomeFor(
              status: unsignedNoContent.status,
              body: ResponseBody.unsignedEmpty,
            ),
            isA<Transient>(),
          );
        }
      },
    );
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

    test(
      'leaves live state untouched when an update fails validation',
      () async {
        await postControl({'announce': 'Standing notice'});

        final badReset = await postControl({'reset': true, 'status': 999});
        expect(badReset.status, 400);
        expect(
          parseMetadataHeaders((await fetch('/sub/plain')).headers).announce,
          'Standing notice',
        );

        final partialBad = await postControl({
          'announce': 'Should not apply',
          'status': 'not-an-int',
        });
        expect(partialBad.status, 400);
        expect(
          parseMetadataHeaders((await fetch('/sub/plain')).headers).announce,
          'Standing notice',
        );
      },
    );

    test(
      'rejects malformed JSON, invalid UTF-8 and oversized bodies without crashing',
      () async {
        final badJson = await postControl('{not-json');
        expect(badJson.status, 400);

        final badUtf8 = await postControlBytes([0xff, 0xfe, 0xfd]);
        expect(badUtf8.status, 400);

        final oversized = await postControlBytes(
          List<int>.filled(maximumControlBodyBytes + 64, 0x61),
        );
        expect(oversized.status, 413);

        final stillAlive = await fetch('/sub/plain');
        expect((stillAlive.status as StatusCode).value, 200);
      },
    );
  });

  group('rules of the live subscription', () {
    test('go out with it, and their file once it is there', () async {
      server.giveRules({
        'reject': ['geosite:ads'],
        'geosite': '${server.ruleFileUri}',
      });
      final subscription = await fetch('/sub/live');
      final header = subscription.headers['routing']!;
      expect(jsonDecode(utf8.decode(base64.decode(header))), {
        'reject': ['geosite:ads'],
        'geosite': '${server.ruleFileUri}',
      });

      final client = HttpClient();
      addTearDown(client.close);
      Future<HttpClientResponse> download() async =>
          (await client.getUrl(server.ruleFileUri)).close();
      expect((await download()).statusCode, HttpStatus.notFound);

      final file = Completer<List<int>>();
      server.ruleFile = file.future;
      final waiting = download();
      file.complete([1, 2, 3]);
      expect(await (await waiting).expand((bytes) => bytes).toList(), [
        ...[1, 2, 3],
      ]);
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
