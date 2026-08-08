// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/flexible_base64.dart';
import 'package:glitch_vpn/data/sources/parse_failure.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/sources/subscription_body.dart';

const _uuid = '00000000-0000-4000-8000-000000000000';

/// The in-body example of `docs/providers/subscription.md`.
const _documentedBody =
    '#profile-title: My VPN\n'
    '#subscription-userinfo: upload=0; download=2153701362; total=0; '
    'expire=1790951622\n'
    'vless://$_uuid@server1.example.com:443#🇩🇪 Germany\n';

const _clashBody = '''
proxies:
  - name: "🇩🇪 Frankfurt"
    type: vless
    server: de.example.com
    port: 443
    uuid: $_uuid
    tls: true
    servername: de.example.com
    client-fingerprint: chrome
    network: ws
    ws-opts:
      path: /ray
      headers:
        Host: de.example.com
  - name: "Tokyo"
    type: vmess
    server: jp.example.com
    port: 443
    uuid: $_uuid
proxy-groups:
  - name: Auto
    type: url-test
    proxies: ["🇩🇪 Frankfurt", "Tokyo"]
rules:
  - MATCH,DIRECT
''';

String _base64Body(String text) => base64.encode(utf8.encode(text));

String _wireguardIni(ParsedServer server) =>
    decodeBase64Flexible(server.rawLink.split('#').first.substring(6))!;

void main() {
  group('plain body', () {
    final body = parseSubscriptionBody(_documentedBody);

    test('reads the server and keeps the metadata lines out of the list', () {
      expect(body.servers, hasLength(1));
      expect(body.servers.single.host, 'server1.example.com');
      expect(body.servers.single.name, 'Germany');
      expect(body.servers.single.countryCode, 'de');
      expect(body.failures, isEmpty);
    });

    test('reads the metadata the hash lines carry', () {
      expect(body.metadata.title, 'My VPN');
      expect(body.metadata.userinfo?.down, 2153701362);
      expect(body.metadata.userinfo?.total, 0);
    });

    test('keeps the good entries when one line is unsupported', () {
      final mixed = parseSubscriptionBody('''
vless://$_uuid@one.example.com:443#One
vmess://$_uuid@two.example.com:443#Two
trojan://pass@three.example.com:443#Three
''');

      expect(mixed.servers.map((s) => s.host), [
        'one.example.com',
        'three.example.com',
      ]);
      expect(mixed.failures.single, isA<UnsupportedScheme>());
    });

    test('returns the metadata of a body that lists no server at all', () {
      final empty = parseSubscriptionBody('#profile-title: My VPN\n');

      expect(empty.servers, isEmpty);
      expect(empty.failures, isEmpty);
      expect(empty.metadata.title, 'My VPN');
    });

    test('reads nothing out of an empty body', () {
      final blank = parseSubscriptionBody('  \n\n');

      expect(blank.servers, isEmpty);
      expect(blank.failures, isEmpty);
      expect(blank.metadata.title, isNull);
    });
  });

  group('base64 body', () {
    test('decodes the whole body before reading it', () {
      final body = parseSubscriptionBody(_base64Body(_documentedBody));

      expect(body.servers.single.host, 'server1.example.com');
      expect(body.metadata.title, 'My VPN');
    });

    test('takes the url-safe alphabet, no padding and wrapped lines', () {
      final packed = base64Url
          .encode(utf8.encode(_documentedBody))
          .replaceAll('=', '');
      final wrapped = [
        for (var i = 0; i < packed.length; i += 64)
          packed.substring(i, i + 64 > packed.length ? packed.length : i + 64),
      ].join('\n');

      expect(
        parseSubscriptionBody(wrapped).servers.single.host,
        'server1.example.com',
      );
    });

    test('leaves a plain body alone rather than losing it to a decode', () {
      final body = parseSubscriptionBody(
        'vless://$_uuid@server1.example.com:443#One',
      );

      expect(body.servers.single.host, 'server1.example.com');
    });
  });

  group('raw config body', () {
    final ini = File('test/fixtures/amnezia.conf').readAsStringSync();

    test('reads the whole body as one server', () {
      final body = parseSubscriptionBody(ini);

      expect(body.servers.single.protocol, ServerProtocol.amneziaWg);
      expect(body.servers.single.host, 'awg.example.com');
      expect(body.failures, isEmpty);
    });

    test('reads no metadata lines out of a config', () {
      final body = parseSubscriptionBody('#profile-title: My VPN\n$ini');

      expect(body.servers, hasLength(1));
      expect(body.metadata.title, isNull);
    });
  });

  group('clash body', () {
    final body = parseSubscriptionBody(_clashBody);

    test('reads a supported proxy with its transport and name', () {
      final server = body.servers.single;

      expect(server.protocol, ServerProtocol.vless);
      expect(server.host, 'de.example.com');
      expect(server.port, 443);
      expect(server.transport, 'ws');
      expect(server.name, 'Frankfurt');
      expect(server.countryCode, 'de');
    });

    test('carries the transport options into the link', () {
      final query = Uri.parse(body.servers.single.rawLink).queryParameters;

      expect(query['security'], 'tls');
      expect(query['sni'], 'de.example.com');
      expect(query['fp'], 'chrome');
      expect(query['path'], '/ray');
      expect(query['host'], 'de.example.com');
    });

    test('reports an unsupported proxy under its own name and type', () {
      final failure = body.failures.single;

      expect(failure, isA<UnsupportedScheme>());
      expect((failure as UnsupportedScheme).scheme, 'vmess');
      expect(failure.entry, 'Tokyo');
    });

    test('ignores proxy-groups and rules', () {
      expect(body.servers, hasLength(1));
      expect(body.failures, hasLength(1));
    });

    test('reads a document whose proxies list is empty', () {
      final empty = parseSubscriptionBody('proxies:\nrules:\n  - MATCH,DIRECT');

      expect(empty.servers, isEmpty);
      expect(empty.failures, isEmpty);
    });

    test('reads shadowsocks as the base64 userinfo form', () {
      final server = _single('''
proxies:
  - name: Tokyo
    type: ss
    server: ss.example.com
    port: 8388
    cipher: aes-256-gcm
    password: hunter2
''');

      expect(server.protocol, ServerProtocol.shadowsocks);
      expect(server.host, 'ss.example.com');
      expect(server.port, 8388);
      expect(server.name, 'Tokyo');
      expect(server.rawLink, isNot(contains('hunter2')));
    });

    test('reads trojan and hysteria2', () {
      final trojan = _single('''
proxies:
  - name: Warsaw
    type: trojan
    server: t.example.com
    port: 443
    password: hunter2
    sni: t.example.com
''');
      final hysteria = _single('''
proxies:
  - name: Oslo
    type: hysteria2
    server: h.example.com
    port: 8443
    password: hunter2
    obfs: salamander
    obfs-password: pepper
''');

      expect(trojan.protocol, ServerProtocol.trojan);
      expect(trojan.host, 't.example.com');
      expect(hysteria.protocol, ServerProtocol.hysteria2);
      expect(hysteria.port, 8443);
      expect(Uri.parse(hysteria.rawLink).queryParameters['obfs'], 'salamander');
    });

    test('reads a wireguard proxy as an awg link carrying the config', () {
      final server = _single('''
proxies:
  - name: Amsterdam
    type: wireguard
    server: awg.example.com
    port: 51820
    ip: 10.8.0.2/32
    private-key: aGVsbG8td29ybGQ=
    public-key: cHVibGljLWtleQ==
    dns: [1.1.1.1]
    mtu: 1420
''');

      expect(server.protocol, ServerProtocol.wireguard);
      expect(server.host, 'awg.example.com');
      expect(server.port, 51820);
      expect(server.name, 'Amsterdam');

      final ini = _wireguardIni(server);
      expect(ini, contains('PrivateKey = aGVsbG8td29ybGQ='));
      expect(ini, contains('Address = 10.8.0.2/32'));
      expect(ini, contains('DNS = 1.1.1.1'));
      expect(ini, contains('Endpoint = awg.example.com:51820'));
      expect(ini, contains('AllowedIPs = 0.0.0.0/0, ::/0'));
    });

    test('reads the obfuscation options as an AmneziaWG config', () {
      final server = _single('''
proxies:
  - name: Amsterdam
    type: wireguard
    server: awg.example.com
    port: 51820
    private-key: aGVsbG8td29ybGQ=
    public-key: cHVibGljLWtleQ==
    amnezia-wg-option:
      jc: 4
      jmin: 40
      jmax: 70
      s1: 68
      s2: 149
      h1: 1106457487
      h2: 1234567890
      h3: 987654321
      h4: 1357924680
''');

      expect(server.protocol, ServerProtocol.amneziaWg);
      expect(_wireguardIni(server), contains('Jc = 4'));
      expect(_wireguardIni(server), contains('H4 = 1357924680'));
    });

    test(
      'takes the endpoint off the first peer when there is a peers list',
      () {
        final server = _single('''
proxies:
  - name: Amsterdam
    type: wireguard
    private-key: aGVsbG8td29ybGQ=
    peers:
      - server: peer.example.com
        port: 51820
        public-key: cHVibGljLWtleQ==
        allowed-ips: ['0.0.0.0/0']
''');

        expect(server.host, 'peer.example.com');
        expect(_wireguardIni(server), contains('AllowedIPs = 0.0.0.0/0'));
      },
    );

    test('reports a supported proxy that carries no endpoint', () {
      final body = parseSubscriptionBody('''
proxies:
  - name: Nowhere
    type: vless
    uuid: $_uuid
''');

      expect(body.servers, isEmpty);
      expect(body.failures.single, isA<MissingEndpoint>());
      expect(body.failures.single.entry, 'Nowhere');
    });

    test('brackets an IPv6 server before it becomes a link', () {
      final server = _single('''
proxies:
  - name: Six
    type: trojan
    server: 2001:db8::1
    port: 443
    password: hunter2
''');

      expect(server.host, '2001:db8::1');
      expect(server.port, 443);
    });

    test('keeps a plus in a proxy name out of the round trip', () {
      expect(
        _single('''
proxies:
  - name: Node+1
    type: trojan
    server: t.example.com
    port: 443
    password: hunter2
''').name,
        'Node+1',
      );
    });

    test('falls back to the endpoint when a proxy has no name', () {
      expect(
        _single('''
proxies:
  - type: trojan
    server: t.example.com
    port: 443
    password: hunter2
''').name,
        't.example.com:443',
      );
    });

    test('reads a body whose yaml does not parse as a list of links', () {
      final body = parseSubscriptionBody('proxies:\n  - [unclosed\n');

      expect(body.servers, isEmpty);
      expect(body.failures, isNotEmpty);
    });
  });
}

ParsedServer _single(String body) {
  final parsed = parseSubscriptionBody(body);
  expect(parsed.failures, isEmpty, reason: '${parsed.failures}');
  return parsed.servers.single;
}
