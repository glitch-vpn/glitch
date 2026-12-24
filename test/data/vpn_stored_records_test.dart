// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/notification_texts.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/sources/link_parser.dart' show awgLinkFor;
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/vpn_service.dart' show ConnectFailure;
import 'package:glitch/i18n/translations.g.dart';

import '../support/inspector_host.dart';
import '../support/provider_container.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  test('the service knows every stored server and subscription', () async {
    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            providerId: Value(providerId),
            url: 'https://sub.provider-example.org/feed/secret',
            fallbackUrl: const Value('https://backup.spare-example.org/feed'),
            autoroutingUrl: const Value('https://rules.other-example.org/ru'),
          ),
        );
    await db
        .into(db.servers)
        .insert(
          ServersCompanion.insert(
            providerId: providerId,
            rawLink: 'vless://uuid@node.example.net:443#Frankfurt%20Premium',
            protocol: ServerProtocol.vless,
            name: 'Frankfurt Premium',
            host: 'node.example.net',
            port: 443,
            addedAt: DateTime.utc(2026),
          ),
        );
    final container = makeContainer(db);
    final service = container.read(vpnServiceProvider);
    container.listen(vpnStoredRecordsProvider, (_, _) {});

    final redactor = await Stream.periodic(
      const Duration(milliseconds: 20),
      (_) => service.recordRedactor,
    ).firstWhere(
      (redactor) => redactor.text('Frankfurt Premium').value == '<proxy>',
    );

    final line = redactor.text(
      'GET sub.provider-example.org backup.spare-example.org '
      'rules.other-example.org then node.example.net via Frankfurt Premium',
    );
    expect(
      line.value,
      'GET <server> <server> <server> then <server> via <proxy>',
    );
  });

  group('what names a stored server besides its address', () {
    Future<RecordRedactor> redactorOf(List<String> links) async {
      final container = makeContainer(db);
      final configs = container.read(configRepositoryProvider);
      final service = container.read(vpnServiceProvider);
      final added = await configs.addConfigs(links.join('\n'));
      expect(added.added, hasLength(links.length));
      service.rememberStored(
        providers: await configs.loadProviders(),
        subscriptionHosts: const {},
      );
      return service.recordRedactor;
    }

    Future<String> maskedWith(List<String> links, String record) async =>
        (await redactorOf(links)).text(record).value;

    const id = '11111111-2222-4333-8444-555555555555';
    const key = 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
    const certificateError =
        'connect error: tls: failed to verify certificate: x509: certificate '
        'is not valid for any names, but wanted to match';
    final downloadSettings = Uri.encodeComponent(
      jsonEncode({
        'downloadSettings': {
          'address': 'down.acme.example',
          'port': 443,
          'network': 'xhttp',
          'security': 'tls',
          'tlsSettings': {'serverName': 'tls.acme.example'},
          'xhttpSettings': {'host': 'get.acme.example', 'path': '/acme-down'},
        },
      }),
    );
    final vmessPayload = base64.encode(
      utf8.encode(
        jsonEncode({
          'v': '2',
          'ps': 'Node A',
          'add': '198.51.100.7',
          'port': '443',
          'id': id,
          'aid': '0',
          'tls': 'tls',
          'net': 'h2',
          'host': 'front.acme.example,back.acme.example',
          'path': '/acme-h2',
          'sni': 'tls.acme.example',
        }),
      ),
    );

    for (final (name, link, line, masked) in [
      (
        'the XHTTP Host xray dials with',
        'vless://$id@198.51.100.7:443?type=xhttp&security=tls'
            '&host=front.acme.example%3A8443&path=%2F#A',
        'XHTTP is dialing to tcp:203.0.*.*:443, mode packet-up, HTTP version '
            '2, host front.acme.example:8443',
        'XHTTP is dialing to tcp:<ip>:443, mode packet-up, HTTP version '
            '2, host <server>:8443',
      ),
      (
        'the XHTTP Host under REALITY',
        'vless://$id@198.51.100.7:443?type=xhttp&security=reality&pbk=$key'
            '&sni=borrowed.example&host=front.acme.example&path=%2F#A',
        'mode stream-one, HTTP version 2, host front.acme.example',
        'mode stream-one, HTTP version 2, host <server>',
      ),
      (
        'the second server of an XHTTP download',
        'vless://$id@198.51.100.7:443?type=xhttp&security=tls&path=%2F'
            '&extra=$downloadSettings#A',
        'XHTTP is downloading from tcp:down.acme.example:443, mode '
            'stream-down, HTTP version 2, host get.acme.example; '
            'tls.acme.example /acme-down',
        'XHTTP is downloading from tcp:<server>:443, mode '
            'stream-down, HTTP version 2, host <server>; <server> /<server>',
      ),
      (
        'the WebSocket Host and path',
        'vless://$id@198.51.100.7:443?type=ws&security=tls'
            '&host=front.acme.example&path=%2Facme-ws%2Fin%3Fed%3D2048#A',
        'failed to dial to (wss://front.acme.example/[redacted] ): 404 Not '
            'Found; /acme-ws/in',
        'failed to dial to (wss://<server> ): 404 Not Found; /<server>/<server>',
      ),
      (
        'the HTTPUpgrade Host',
        'trojan://secret@198.51.100.7:443?type=httpupgrade'
            '&host=front.acme.example#A',
        'Get "https://front.acme.example/up": EOF',
        'Get "https://<server>": EOF',
      ),
      (
        'the gRPC service name and authority',
        'vless://$id@198.51.100.7:443?type=grpc&security=tls'
            '&serviceName=acmegrpc&authority=front.acme.example#A',
        'using gRPC tun mode service name: `acmegrpc` stream name: `Tun`, '
            'front.acme.example',
        'using gRPC tun mode service name: `<server>` stream name: `Tun`, '
            '<server>',
      ),
      (
        'a gRPC service name xray percent-encodes',
        'vless://$id@198.51.100.7:443?type=grpc&security=tls'
            '&serviceName=acme%20tunnel#A',
        'service name: `acme%20tunnel` stream name: `Tun`',
        'service name: `<server>` stream name: `Tun`',
      ),
      (
        'the hosts and the path of a vmess link',
        'vmess://$vmessPayload',
        'front.acme.example back.acme.example tls.acme.example /acme-h2',
        '<server> <server> <server> /<server>',
      ),
      (
        'the name xray asks an ECH record for',
        'vless://$id@198.51.100.7:443?type=tcp&security=tls'
            '&ech=ech.acme.example%2Bhttps%3A%2F%2F192.0.2.53%2Fdns-query#A',
        'Trying to query ECH config for domain: ech.acme.example with ECH '
            'server: https://192.0.2.53/dns-query',
        'Trying to query ECH config for domain: <server> with ECH '
            'server: https://<ip>',
      ),
      (
        'the certificate names to check',
        'vless://$id@198.51.100.7:443?type=tcp&security=tls'
            '&vcn=*.acme.example,front.other.example#A',
        'x509: node.acme.example, front.other.example',
        'x509: node.<server>, <server>',
      ),
      for (final (protocol, link) in [
        ('VLESS', 'vless://$id@198.51.100.7:443?security=tls'),
        ('Trojan', 'trojan://secret@198.51.100.7:443?security=tls'),
        ('Hysteria2', 'hysteria2://secret@198.51.100.7:443?obfs=salamander'),
        ('TUIC', 'tuic://$id:secret@198.51.100.7:443?alpn=h3'),
        ('AnyTLS', 'anytls://secret@198.51.100.7:443?fp=chrome'),
        ('an HTTPS proxy', 'https://user:secret@198.51.100.7:443?pcs='),
      ])
        (
          'the server name of $protocol',
          '$link&sni=front.acme.example#A',
          '198.51.100.7:443 $certificateError front.acme.example',
          '<server>:443 $certificateError <server>',
        ),
    ]) {
      test('$name is masked', () async {
        expect(await maskedWith([link], line), masked);
      });
    }

    test('a diagnostics report and a route name none of them', () async {
      final redactor = await redactorOf([
        'vless://$id@198.51.100.7:443?type=grpc&security=tls'
            '&serviceName=acmegrpc&sni=front.acme.example#A',
      ]);
      final reported = redactor.reportForm(
        'service name: `acmegrpc`, front.acme.example, check.example',
        keepHosts: const {'check.example', 'front.acme.example'},
      );
      expect(
        reported.value,
        'service name: `<server>`, <server>, check.example',
      );
      final route = redactor.connection(
        connectionEvent(millisecond: 1, host: 'front.acme.example'),
      );
      expect(route.host.value, '<server>');
    });

    test('a WireGuard endpoint is masked', () async {
      final link = awgLinkFor(
        '[Interface]\nPrivateKey = $key=\nAddress = 10.0.0.2/32\n'
        '[Peer]\nPublicKey = $key=\nAllowedIPs = 0.0.0.0/0\n'
        'Endpoint = wg.acme.example:51820\n',
        name: 'Node A',
      );
      expect(
        await maskedWith([link], 'peer endpoint wg.acme.example:51820'),
        'peer endpoint <server>:51820',
      );
    });

    test('a REALITY link hides no visit to the site it borrows', () async {
      const line = 'accepted tcp:www.borrowed.example:443';
      final masked = await maskedWith([
        'vless://$id@198.51.100.7:443?security=reality&pbk=$key'
            '&sni=borrowed.example&type=tcp#A',
      ], line);
      expect(masked, line);
    });

    for (final (name, line, masked) in [
      (
        'names',
        'x509: certificate is valid for *.realprovider.example, '
            'realprovider.example, not front.acme.example',
        'x509: certificate is valid for <server>, not front.acme.example',
      ),
      (
        'addresses',
        'x509: certificate is valid for 203.0.113.9, 2001:db8::9, not '
            '192.0.2.1',
        'x509: certificate is valid for <server>, not <ip>',
      ),
      (
        'names in a line cut short',
        'x509: certificate is valid for realprovider.example, other.exa',
        'x509: certificate is valid for <server>',
      ),
      (
        'authority',
        'x509: certificate signed by unknown authority (possibly because of '
            '"x509: invalid signature" while trying to verify candidate '
            'authority certificate "Real Provider CA")',
        'x509: certificate signed by unknown authority (possibly because of '
            '"x509: invalid signature" while trying to verify candidate '
            'authority certificate "<server>")',
      ),
    ]) {
      test('the $name of a certificate the server showed are masked', () async {
        expect(await maskedWith(const [], line), masked);
      });
    }

    test('a certificate with no names keeps Go\'s words', () async {
      const line =
          'x509: certificate is not valid for any names, but wanted to match '
          'other.example';
      expect(await maskedWith(const [], line), line);
    });

    test('a path masks no word and no end of a domain', () async {
      const line =
          'dial tcp: i/o timeout; online; http/1.1; accepted '
          'tcp:shop.online:443; match GeoSite/online; '
          'transport/internet/websocket: failed';
      final masked = await maskedWith([
        'vless://$id@198.51.100.7:443?type=ws&security=tls'
            '&path=%2Fonline%2Ftimeout%2Fwebsocket%2Fo%2F1.1#A',
      ], line);
      expect(masked, line);
    });

    test('a path is masked after its host, with its query', () async {
      final masked = await maskedWith([
        'vless://$id@198.51.100.7:443?type=ws&security=tls'
            '&path=%2Fonline%3Fuser%3Dacme#A',
        'vless://$id@198.51.100.7:443?type=ws&security=tls'
            '&path=%2F%3Fbrand%3Dacme#B',
      ], 'GET /online?user=acme, shop.example/online: 404 (/?brand=acme)');
      expect(
        masked,
        'GET /<server>?<server> shop.example/<server>: 404 (/?<server>)',
      );
    });

    test('a path is masked as Go escapes it', () async {
      final masked = await maskedWith(
        [
          'vless://$id@198.51.100.7:443?type=grpc&security=tls'
              '&serviceName=${Uri.encodeQueryComponent("acme!'()*tunnel?x=1")}#A',
        ],
        "service name: `acme%21%27%28%29%2Atunnel%3Fx=1`; "
        '/acme%21%27%28%29%2Atunnel%3Fx=1/Tun',
      );
      expect(masked, 'service name: `<server>`; /<server>/Tun');
    });

    test('a Host that is no host masks nothing', () async {
      const line = 'tcp error https://site.example http/1.1 other.co.uk 1.1';
      final masked = await maskedWith([
        for (final host in ['com', 'tcp', 'error', 'example', 'co.uk', '1.1'])
          'vless://$id@198.51.100.7:443?type=ws&security=tls&host=$host#A',
      ], line);
      expect(masked, line);
    });

    test('a Host written as a URL gives its host', () async {
      final masked = await maskedWith([
        'vless://$id@198.51.100.7:443?type=ws&security=tls'
            '&host=${Uri.encodeQueryComponent('https://front.acme.example/a')}#A',
      ], 'https://site.example front.acme.example');
      expect(masked, 'https://site.example <server>');
    });

    for (final (name, link) in [
      ('the address', 'node.acme.example:443?type=tcp'),
      ('the Host', '198.51.100.7:443?type=xhttp&host=cdn.acme.example'),
    ]) {
      test('a REALITY name of the same owner as $name is masked', () async {
        final masked = await maskedWith([
          'vless://$id@$link&security=reality&pbk=$key&sni=www.acme.example#A',
        ], 'accepted tcp:www.acme.example:443');
        expect(masked, 'accepted tcp:<server>:443');
      });
    }

    test('neighbours under a country zone are not one owner', () async {
      const line = 'accepted tcp:shop.co.uk:443';
      final masked = await maskedWith([
        'vless://$id@node.acme.co.uk:443?type=tcp&security=reality&pbk=$key'
            '&sni=shop.co.uk#A',
      ], line);
      expect(masked, line);
    });

    test('a REALITY name xray writes as the download host is masked', () async {
      String linkWith(Map<String, Object?> transport) {
        final extra = Uri.encodeQueryComponent(
          jsonEncode({
            'downloadSettings': {
              'address': '198.51.100.9',
              'port': 443,
              'network': 'xhttp',
              'security': 'reality',
              'realitySettings': {'serverName': 'borrowed.example'},
              'xhttpSettings': transport,
            },
          }),
        );
        return 'vless://$id@198.51.100.7:443?type=xhttp&security=tls'
            '&extra=$extra#A';
      }

      const line =
          'XHTTP is downloading from tcp:198.51.100.9:443, mode stream-down, '
          'HTTP version 2, host borrowed.example';
      expect(
        await maskedWith([
          linkWith({'host': 'get.acme.example'}),
        ], line),
        endsWith('host borrowed.example'),
      );
      expect(
        await maskedWith([linkWith(const {})], line),
        endsWith('host <server>'),
      );
    });

    for (final (name, link) in [
      ('address', 'vless://$id@фронт.пример.example:443?type=ws#A'),
      (
        'Host',
        'vless://$id@198.51.100.7:443?type=ws'
            '&host=${Uri.encodeQueryComponent('фронт.пример.example')}#A',
      ),
      (
        'Host in punycode',
        'vless://$id@198.51.100.7:443?type=ws'
            '&host=xn--m1abfkg.xn--e1afmkfd.example#A',
      ),
    ]) {
      test('an international $name is masked in every spelling', () async {
        final masked = await maskedWith(
          [link],
          '«Фронт.пример.example» xn--m1abfkg.xn--e1afmkfd.example wss://'
          '%D1%84%D1%80%D0%BE%D0%BD%D1%82.%D0%BF%D1%80%D0%B8%D0%BC%D0%B5%D1%80'
          '.example/in; a.фронт.пример.example, другой.пример.example 100%',
        );
        expect(
          masked,
          '«<server>» <server> wss://<server> a.<server>, '
          'другой.пример.example 100%',
        );
      });
    }

    test('a server that left the store stays masked', () async {
      final container = makeContainer(db);
      final configs = container.read(configRepositoryProvider);
      final service = container.read(vpnServiceProvider);
      await configs.addConfigs(
        'vless://$id@node.acme.example:443?type=ws&security=tls'
        '&host=front.acme.example&path=%2Facme-ws#Gone%20Node',
      );
      service
        ..rememberStored(
          providers: await configs.loadProviders(),
          subscriptionHosts: const {'sub.acme.example'},
        )
        ..rememberStored(providers: const [], subscriptionHosts: const {});

      final masked = service.recordRedactor.text(
        'Gone Node node.acme.example front.acme.example sub.acme.example '
        '/acme-ws',
      );
      expect(masked.value, '<proxy> <server> <server> <server> /<server>');
    });

    test('unreadable transport settings leave the address masked', () async {
      final masked = await maskedWith([
        'vless://$id@node.acme.example:443?type=xhttp&security=tls'
            '&extra=${'[' * 20000}${']' * 20000}&host=%2C%2C#A',
      ], 'dial node.acme.example:443');
      expect(masked, 'dial <server>:443');
    });
  });

  test('a remembered large store stays masked until covered', () async {
    final container = makeContainer(db);
    final configs = container.read(configRepositoryProvider);
    final service = container.read(vpnServiceProvider);
    final first = await configs.loadProviders();
    service.rememberStored(providers: first, subscriptionHosts: const {});

    final added = await configs.addConfigs(
      [
        for (var index = 0; index < 600; index++)
          'vless://uuid@node-$index.example.invalid:443?type=ws&security=tls'
              '&host=front-$index.example.test#Sensitive%20name',
      ].join('\n'),
    );
    expect(added.added, hasLength(600));
    final latest = await configs.loadProviders();
    service.rememberStored(providers: latest, subscriptionHosts: const {});

    const record =
        'via Sensitive name (2) at node-1.example.invalid '
        'host front-599.example.test';
    final pending = service.recordRedactor.detached();
    expect(pending.text(record).value, '<server>');
    await service.storedRecordsReady;
    expect(
      service.recordRedactor.text(record).value,
      'via <proxy> at <server> host <server>',
    );
    expect(pending.text(record).value, '<server>');
  });

  test('the service cuts the proxy login and password, old ones too', () async {
    final container = makeContainer(db);
    final service = container.read(vpnServiceProvider);
    final settings = container.read(settingsRepositoryProvider);
    container.listen(vpnStoredRecordsProvider, (_, _) {});
    await settings.setProxyCredentials(
      login: 'first1login',
      password: 'first-pass',
    );

    Future<String> cut(String record) async {
      final redactor = await Stream.periodic(
        const Duration(milliseconds: 20),
        (_) => service.recordRedactor,
      ).firstWhere(
        (redactor) => redactor.text('first1login').value == '<redacted>',
      );
      return redactor.text(record).value;
    }

    expect(
      await cut('user first1login pass first-pass'),
      'user <redacted> pass <redacted>',
    );

    await settings.setProxyCredentials(
      login: 'second2login',
      password: 'second-pass',
    );
    final redactor = await Stream.periodic(
      const Duration(milliseconds: 20),
      (_) => service.recordRedactor,
    ).firstWhere(
      (redactor) => redactor.text('second2login').value == '<redacted>',
    );

    expect(
      redactor.text('first1login first-pass second2login second-pass').value,
      '<redacted> <redacted> <redacted> <redacted>',
    );
  });

  test('a connect registers the proxy login and password itself', () async {
    final container = makeContainer(db);
    final service = container.read(vpnServiceProvider);
    final settings = container.read(settingsRepositoryProvider);
    await settings.setProxyCredentials(
      login: 'fresh1login',
      password: 'fresh-pass',
    );

    final result = await service.connect(
      servers: const [],
      notification: notificationTexts(AppLocale.en.buildSync()),
      preferences: await settings.read(),
    );

    expect(result, isA<Err<void, ConnectFailure>>());
    expect(
      service.recordRedactor.text('fresh1login fresh-pass').value,
      '<redacted> <redacted>',
    );
  });
}
