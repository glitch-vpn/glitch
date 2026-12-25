// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/utils/untrusted_input.dart'
    show maximumDisplayedText;
import 'package:glitch/data/sources/clash_document.dart';
import 'package:glitch/data/sources/flexible_base64.dart';
import 'package:glitch/data/sources/link_parser.dart' show maximumLinkLength;
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/subscription_body.dart';
import 'package:glitch/data/sources/vmess_link.dart';

import '../../support/fixtures.dart';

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
    type: snell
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
  test('a configuration in base64 reads as it does plain', () {
    final bodies = [
      for (final line
          in File('test/fixtures/clash_panels.jsonl').readAsLinesSync())
        'proxies: [${jsonEncode(jsonDecode(line)['proxy'])}]',
      for (final line
          in File('test/fixtures/xray_panels.jsonl').readAsLinesSync())
        jsonEncode(jsonDecode(line)['configuration']),
    ];
    for (final body in bodies) {
      final plain = parseSubscriptionBody(body);
      final packed = parseSubscriptionBody(base64Encode(utf8.encode(body)));
      expect(packed.servers, plain.servers);
      expect(packed.placeholders, plain.placeholders);
      expect(packed.failures, isEmpty);
    }
  });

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
ssr://$_uuid@two.example.com:443#Two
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
      expect((failure as UnsupportedScheme).scheme, 'snell');
      expect(failure.entry, 'Tokyo');
    });

    test('shows no type that is not shaped like a scheme', () {
      final odd = parseSubscriptionBody(
        'proxies:\n'
        '  - name: Odd\n'
        '    type: "$_uuid@srv.example.com:443"\n',
      );

      expect(odd.failures.single, isA<UnsupportedServer>());
      expect(odd.failures.single.entry, 'Odd');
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

    test('keeps a Shadowsocks plugin for the core', () {
      final body = parseSubscriptionBody('''
proxies:
  - name: Tokyo
    type: ss
    server: ss.example.com
    port: 8388
    cipher: aes-256-gcm
    password: hunter2
    plugin: obfs
''');

      expect(body.failures, isEmpty);
      expect(body.servers.single.rawLink, startsWith('mihomo://'));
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

  group('clash vmess', () {
    const document = '''
proxies:
  - name: "🇳🇱 Amsterdam"
    type: vmess
    server: nl.example.com
    port: 8443
    uuid: $_uuid
    alterId: 4
    cipher: auto
    tls: true
    servername: nl.example.com
    skip-cert-verify: true
    network: ws
    ws-opts:
      path: /ray
      headers:
        Host: cdn.example.com
  - name: Plain
    type: vmess
    server: plain.example.com
    port: 443
    uuid: $_uuid
    network: grpc
    grpc-opts:
      grpc-service-name: svc
  - name: NoId
    type: vmess
    server: noid.example.com
    port: 443
''';
    final body = parseSubscriptionBody(document);

    test('reads a proxy as a vmess server with its name and transport', () {
      final server = body.servers.first;

      expect(server.protocol, ServerProtocol.vmess);
      expect(server.host, 'nl.example.com');
      expect(server.port, 8443);
      expect(server.name, 'Amsterdam');
      expect(server.countryCode, 'nl');
      expect(server.transport, 'ws');
    });

    test('keeps the alterId, the cipher and the transport options', () {
      final link = readVmessLink(body.servers.first.rawLink)!;

      expect(link.alterId, 4);
      expect(link.cipher, 'auto');
      expect(link.params['security'], 'tls');
      expect(link.params['sni'], 'nl.example.com');
      expect(link.params['allowInsecure'], '1');
      expect(link.params['path'], '/ray');
      expect(link.params['host'], 'cdn.example.com');
    });

    test('maps gRPC to its service name', () {
      final link = readVmessLink(body.servers[1].rawLink)!;

      expect(link.params['type'], 'grpc');
      expect(link.params['serviceName'], 'svc');
      expect(link.alterId, 0);
    });

    test('reports a proxy without a uuid under its name', () {
      expect(body.failures.single, isA<MalformedLink>());
      expect(body.failures.single.entry, 'NoId');
    });

    test('keeps VMess with REALITY in the link', () {
      final reality = parseSubscriptionBody('''
proxies:
  - name: Reality
    type: vmess
    server: r.example.com
    port: 443
    uuid: $_uuid
    tls: true
    reality-opts:
      public-key: made-up
''');

      expect(reality.failures, isEmpty);
      final server = reality.servers.single;
      expect(server.rawLink, startsWith('vmess://'));
      expect(server.security, 'reality');
      expect(server.isUnencrypted, isFalse);
    });
  });

  group('clash tuic', () {
    const document = '''
proxies:
  - name: "🇯🇵 Tokyo"
    type: tuic
    server: tuic.example.com
    port: 8443
    uuid: $_uuid
    password: "p@ss:word"
    sni: sni.example.com
    alpn: [h3]
    congestion-controller: bbr
    udp-relay-mode: native
    skip-cert-verify: true
  - name: V4
    type: tuic
    server: v4.example.com
    port: 443
    token: tok3n
  - name: NoCredential
    type: tuic
    server: none.example.com
    port: 443
    uuid: $_uuid
''';
    final body = parseSubscriptionBody(document);

    test('reads a v5 proxy as a tuic server with its name', () {
      final server = body.servers.first;

      expect(server.protocol, ServerProtocol.tuic);
      expect(server.host, 'tuic.example.com');
      expect(server.port, 8443);
      expect(server.name, 'Tokyo');
      expect(server.countryCode, 'jp');
    });

    test('writes the options under the keys the core reads', () {
      final uri = Uri.parse(body.servers.first.rawLink);

      expect(uri.userInfo, '$_uuid:p%40ss%3Aword');
      expect(uri.queryParameters, {
        'sni': 'sni.example.com',
        'alpn': 'h3',
        'congestion_control': 'bbr',
        'udp_relay_mode': 'native',
        'allow_insecure': '1',
      });
    });

    test('reads a v4 proxy by its token', () {
      expect(Uri.parse(body.servers[1].rawLink).userInfo, 'tok3n');
    });

    test('reports a proxy with a uuid and no password under its name', () {
      expect(body.failures.single, isA<MalformedLink>());
      expect(body.failures.single.entry, 'NoCredential');
    });
  });

  group('clash anytls', () {
    const document = '''
proxies:
  - name: "🇩🇪 Berlin"
    type: anytls
    server: any.example.com
    port: 8964
    password: "p@ss:word"
    sni: sni.example.com
    client-fingerprint: chrome
    alpn: [h2, http/1.1]
    skip-cert-verify: true
  - name: NoPassword
    type: anytls
    server: none.example.com
    port: 443
''';
    final body = parseSubscriptionBody(document);

    test('reads a proxy as an anytls server with its name', () {
      final server = body.servers.single;

      expect(server.protocol, ServerProtocol.anytls);
      expect(server.host, 'any.example.com');
      expect(server.port, 8964);
      expect(server.name, 'Berlin');
      expect(server.countryCode, 'de');
    });

    test('writes the password whole and the options under the core keys', () {
      final uri = Uri.parse(body.servers.single.rawLink);

      expect(uri.userInfo, 'p%40ss%3Aword');
      expect(uri.queryParameters, {
        'sni': 'sni.example.com',
        'fp': 'chrome',
        'alpn': 'h2,http/1.1',
        'insecure': '1',
      });
    });

    test('reports a proxy without a password under its name', () {
      expect(body.failures.single, isA<MalformedLink>());
      expect(body.failures.single.entry, 'NoPassword');
    });
  });

  group('a clash field that takes text', () {
    String proxyNamed(String name) => '''
proxies:
  - name: $name
    type: trojan
    server: de.example.com
    port: 443
    password: 12345
''';

    test('matches numeric names as the core does', () {
      for (final (name, expected) in [('2024', '2024'), ('1.5', '1.5E+00')]) {
        expect(
          parseSubscriptionBody(proxyNamed(name)).servers.single.name,
          expected,
        );
      }
      for (final name in ['true', '[a, b]', '{a: b}']) {
        expect(
          parseSubscriptionBody(proxyNamed(name)).failures.single,
          isA<UnsupportedServer>(),
        );
      }
    });

    test('keeps the whole list when a link cannot express it', () {
      final body = parseSubscriptionBody(
        '${proxyNamed('Berlin')}    alpn: [h2, [a, b], http/1.1]\n',
      );

      expect(body.servers.single.rawLink, startsWith('mihomo://'));
    });

    test('is refused under its own name once its aliases outgrow a link', () {
      final aliases = List.filled(
        maximumLinkLength ~/ 1000 + 1,
        '*text',
      ).join(', ');
      final body = parseSubscriptionBody(
        '${proxyNamed('Berlin')}    sni: &text ${'a' * 1000}\n'
        '    alpn: [$aliases]\n',
      );

      expect(body.servers, isEmpty);
      final failure = body.failures.single as MalformedLink;
      expect(failure.entry, 'Berlin');
      expect(failure.reason, 'too long');
    });

    test('is refused under a cut name when the name outgrows a link', () {
      final body = parseSubscriptionBody(
        proxyNamed('a' * (maximumLinkLength + 1)),
      );

      expect(body.failures.single.entry, hasLength(maximumDisplayedText));
    });
  });

  group('a line of another kind among links', () {
    const links = ['vless://u@a.test:443#A', 'vless://u@b.test:443#B'];
    final config =
        '[Interface]\nPrivateKey = $wireguardPrivateKey\nAddress = 10.0.0.2/32\n'
        '[Peer]\nPublicKey = $wireguardPublicKey\nAllowedIPs = 0.0.0.0/0\nEndpoint = c.test:1';

    for (final stray in ['[Interface]', 'proxies:', '{"outbounds"', '[']) {
      test('$stray costs itself alone', () {
        for (final lines in [
          [links.first, stray, links.last],
          [stray, ...links],
          [...links, stray],
        ]) {
          for (final text in [
            lines.join('\n'),
            base64.encode(utf8.encode(lines.join('\n'))),
          ]) {
            final read = parseSubscriptionBody(text);
            expect(read.servers.map((server) => server.name), [
              'A',
              'B',
            ], reason: text);
            expect(read.failures, hasLength(1), reason: text);
          }
        }
      });
    }

    test('a whole WireGuard config is one more server', () {
      final body = parseSubscriptionBody(
        '${links.first}\n$config\n#profile-title: P\n${links.last}',
      );
      expect(body.servers.map((server) => server.host), [
        'a.test', 'c.test', 'b.test', //
      ]);
      expect(body.failures, isEmpty);
      expect(body.metadata.title, 'P');
    });
  });

  group('clash nesting', () {
    Map<String, String> nestedValues(
      int depth, {
      required int indentedMappingDepth,
    }) => {
      'flow sequences': ' ${'[' * depth}${']' * depth}',
      'flow mappings': ' ${'{a: ' * depth}1${'}' * depth}',
      'compact sequences': '\n      - ${'- ' * depth}x',
      'indented mappings':
          [
            for (var level = 1; level <= indentedMappingDepth; level++)
              '\n${' ' * (5 + level)}k:',
            ' x',
          ].join(),
    };

    String proxyCarrying(String extra) => '''
proxies:
  - name: Frankfurt
    type: trojan
    server: de.example.com
    port: 443
    password: hunter2
    extra:$extra
''';

    // The proxy sits at column 4 and `extra` at 6, so a mapping of `levels`
    // reaches column `5 + levels`.
    int indentedLevelsReaching(int column) => column - 5;

    final overflowingDepth = clashMaxNesting + 1;
    final bound = clashMaxIndentation;

    for (final nested
        in nestedValues(
          overflowingDepth,
          indentedMappingDepth: indentedLevelsReaching(bound + 1),
        ).entries) {
      test('refuses ${nested.key} nested past what is read as malformed', () {
        final body = parseSubscriptionBody(proxyCarrying(nested.value));

        expect(body.servers, isEmpty);
        expect(body.failures, isNotEmpty);
      });
    }

    test(
      'refuses mappings beyond the document depth at the indentation bound',
      () {
        final body = parseSubscriptionBody(
          proxyCarrying(
            nestedValues(
              1,
              indentedMappingDepth: indentedLevelsReaching(bound),
            )['indented mappings']!,
          ),
        );

        expect(body.servers, isEmpty);
        expect(body.failures, isNotEmpty);
      },
    );

    test('refuses the other shapes nested 4000 levels deep', () {
      for (final nested
          in nestedValues(4000, indentedMappingDepth: 400).entries) {
        final body = parseSubscriptionBody(proxyCarrying(nested.value));

        expect(body.servers, isEmpty, reason: nested.key);
        expect(body.failures, isNotEmpty);
      }
    });

    test('reads a proxy whose options nest as deep as a real one', () {
      final body = parseSubscriptionBody(
        proxyCarrying(' ${'[' * 16}${']' * 16}'),
      );

      expect(body.servers.single.name, 'Frankfurt');
    });

    test('reads a large document shaped like a real subscription', () {
      final body = parseSubscriptionBody(_realShapedDocument(proxies: 20000));

      expect(body.failures, isEmpty, reason: '${body.failures.take(3)}');
      expect(body.servers, hasLength(20000));
      expect(body.servers.first.name, '[DE] Frankfurt 0');
    });
  });
}

/// The sections mihomo panels emit, nested as deep as they go: transport
/// options with headers, groups listing proxies, rule providers with inline
/// payloads, DNS policy with resolver lists, and a script block.
String _realShapedDocument({required int proxies}) {
  final document = StringBuffer('''
# Generated by a panel [build 1.2
mixed-port: 7890
dns:
  enable: true
  nameserver-policy:
    "+.example.com": [https://1.1.1.1/dns-query, "tls://8.8.8.8"]
    "geosite:cn":
      - 223.5.5.5
  fallback-filter: {geoip: true, ipcidr: [240.0.0.0/4, "0.0.0.0/32"]}
sniffer:
  sniff:
    HTTP:
      ports: [80, 8080-8880]
      override-destination: true
script:
  code: |
    def main(ctx, metadata):
        if metadata["host"] in ["a", 'b'] and (x[0] == "{"):
            return "DIRECT"  # [ { "
proxies:
''');
  for (var index = 0; index < proxies; index++) {
    document.write('''
  - name: "[DE] Frankfurt $index"
    type: vless
    server: de$index.example.com
    port: 443
    uuid: $_uuid
    network: ws
    tls: true
    alpn: [h2, "http/1.1"]
    ws-opts:
      path: "/ray?ed=2048"
      headers:
        Host: de$index.example.com
''');
  }
  document.write('''
proxy-groups:
  - name: Auto
    type: url-test
    proxies: ["[DE] Frankfurt 0", "[DE] Frankfurt 1"]
    health-check: {enable: true, url: "https://www.gstatic.com/generate_204"}
  - {name: Select, type: select, proxies: [Auto, DIRECT]}
rule-providers:
  ads:
    type: inline
    behavior: domain
    payload:
      - '+.ads.example.com'
      - "it's [not] structure"
rules:
  - DOMAIN-REGEX,^[a-z]+\\.example\\.com\$,Select
  - RULE-SET,ads,REJECT
  - MATCH,Select
''');
  return document.toString();
}

ParsedServer _single(String body) {
  final parsed = parseSubscriptionBody(body);
  expect(parsed.failures, isEmpty, reason: '${parsed.failures}');
  return parsed.servers.single;
}
