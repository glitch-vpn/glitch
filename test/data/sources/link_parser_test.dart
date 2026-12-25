// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';

import '../../support/fixtures.dart';
import '../../support/vmess_json_link.dart';

const _uuid = '00000000-0000-4000-8000-000000000000';

const _clashDocument = '''
proxies:
  - name: "Frankfurt"
    type: vless
    server: de.example.com
    port: 443
    uuid: $_uuid
    network: ws
  - name: "Tokyo"
    type: trojan
    server: jp.example.com
    port: 443
    password: secret
''';

const _vlessReality =
    'vless://$_uuid@mirror-static.example.net:443'
    '?type=tcp&security=reality&encryption=none&sni=mirror.example.net&fp=chrome'
    '&pbk=0123456789abcdefghijklmnopqrstuvwxyzABCDEFG&sid=0123456789abcdef'
    '&flow=xtls-rprx-vision#%F0%9F%87%B3%F0%9F%87%B1%20sample';

const _vlessXhttp =
    'vless://$_uuid@mirror-xhttp.example.net:443'
    '?type=xhttp&security=reality&encryption=none&fp=chrome#Amsterdam%201';

void main() {
  group('a clash document pasted as a blob', () {
    test('reads its proxies rather than its lines', () {
      final result = parseConfigBlob(_clashDocument);

      expect(result.servers.map((server) => server.name), [
        'Frankfurt',
        'Tokyo',
      ]);
      expect(result.failures, isEmpty);
    });

    test('leaves a blob that only looks like yaml to the line reader', () {
      final result = parseConfigBlob('proxies: not a document\n$_vlessXhttp');

      expect(result.servers, hasLength(1));
      expect(result.failures, hasLength(1));
    });

    test('leaves an AmneziaWG INI to the INI reader', () {
      final ini = File('test/fixtures/amnezia.conf').readAsStringSync();
      final result = parseConfigBlob(ini);

      expect(result.servers.single.badgeLabel, 'awg');
      expect(result.servers.single.host, 'awg.example.com');
      expect(result.failures, isEmpty);
    });
  });

  group('a name the sender mangled', () {
    test('costs its own decoding, not the entry', () {
      final result = parseLink('vless://uuid@h.example.com:443#%C3');

      expect(result, isA<LinkParsed>());
      expect((result as LinkParsed).server.host, 'h.example.com');
    });

    test('never takes the batch it arrived with', () {
      final parsed = parseConfigBlob(
        [
          'vless://uuid@good.example.com:443#Good',
          'vless://uuid@bad.example.com:443#%C3',
        ].join(String.fromCharCode(10)),
      );

      expect(parsed.servers.map((s) => s.host), [
        'good.example.com',
        'bad.example.com',
      ]);
      expect(parsed.failures, isEmpty);
    });
  });

  group('vless', () {
    test('reads endpoint, transport and flag country', () {
      final server = parsedServer(_vlessReality);

      expect(server.protocol, ServerProtocol.vless);
      expect(server.host, 'mirror-static.example.net');
      expect(server.port, 443);
      expect(server.transport, 'tcp');
      expect(server.name, 'sample');
      expect(server.countryCode, 'nl');
      expect(server.badgeLabel, 'vless • tcp');
      expect(server.rawLink, _vlessReality);
    });

    test('carries the transport into the badge', () {
      expect(parsedServer(_vlessXhttp).badgeLabel, 'vless • xhttp');
    });

    test('defaults to tcp when the link omits type', () {
      final server = parsedServer('vless://uuid@example.com:443#Node');
      expect(server.transport, 'tcp');
      expect(server.countryCode, isNull);
    });

    test('falls back to host:port when there is no fragment', () {
      expect(
        parsedServer('vless://uuid@example.com:443').name,
        'example.com:443',
      );
    });

    test('fails without a port', () {
      expect(
        parseFailureOf('vless://uuid@example.com'),
        isA<MissingEndpoint>(),
      );
    });
  });

  group('shadowsocks', () {
    test('parses base64 userinfo form', () {
      final server = parsedServer(
        'ss://YWVzLTI1Ni1nY206aHVudGVyMg==@ss.example.com:8388#Tokyo',
      );
      expect(server.protocol, ServerProtocol.shadowsocks);
      expect(server.host, 'ss.example.com');
      expect(server.port, 8388);
      expect(server.name, 'Tokyo');
      expect(server.badgeLabel, 'ss');
    });

    test('parses the fully base64-wrapped form', () {
      final server = parsedServer(
        'ss://YWVzLTI1Ni1nY206aHVudGVyMkBzcy5leGFtcGxlLmNvbTo4Mzg4#Tokyo',
      );
      expect(server.host, 'ss.example.com');
      expect(server.port, 8388);
    });

    test('parses the plain form', () {
      final server = parsedServer(
        'ss://aes-256-gcm:hunter2@ss.example.com:8388',
      );
      expect(server.host, 'ss.example.com');
      expect(server.port, 8388);
    });

    test('fails on an undecodable payload', () {
      expect(
        parseFailureOf('ss://not-base64-and-no-at-sign'),
        isA<MalformedLink>(),
      );
    });
  });

  group('trojan and hysteria2', () {
    test('trojan shows no transport when the link omits it', () {
      final server = parsedServer('trojan://pass@t.example.com:443#T');
      expect(server.protocol, ServerProtocol.trojan);
      expect(server.transport, isNull);
      expect(server.badgeLabel, 'trojan');
    });

    test('trojan uses the first declared transport', () {
      final server = parsedServer(
        'trojan://pass@t.example.com:443?type=%20WS%20&type=grpc#T',
      );
      expect(server.transport, 'ws');
    });

    test('hysteria2 parses', () {
      final server = parsedServer('hysteria2://pass@h.example.com:443#H');
      expect(server.protocol, ServerProtocol.hysteria2);
      expect(server.badgeLabel, 'hysteria2');
      expect(server.port, 443);
    });

    test('hy2 is an alias for hysteria2', () {
      expect(
        parsedServer('hy2://pass@h.example.com:443').protocol,
        ServerProtocol.hysteria2,
      );
    });
  });

  group('wireguard', () {
    test('awgLinkFor carries the config as unpadded base64url and a name', () {
      expect(awgLinkFor('x'), 'awg://eA');
      expect(awgLinkFor('x', name: 'A b'), 'awg://eA#A%20b');
    });

    test('a clash wireguard proxy keeps its name in the awg link', () {
      final result = parseConfigBlob('''
proxies:
  - name: Amsterdam
    type: wireguard
    server: awg.example.com
    port: 51820
    ip: 10.8.0.2/32
    private-key: aGVsbG8td29ybGQ=
    public-key: cHVibGljLWtleQ==
''');

      final link = result.servers.single.rawLink;
      expect(link, startsWith('awg://'));
      expect(link, endsWith('#Amsterdam'));
    });

    test('raw AmneziaWG INI gets the awg badge', () {
      final ini = File('test/fixtures/amnezia.conf').readAsStringSync();
      final server = parsedServer(ini);

      expect(server.protocol, ServerProtocol.amneziaWg);
      expect(server.badgeLabel, 'awg');
      expect(server.host, 'awg.example.com');
      expect(server.port, 51820);
      expect(server.rawLink, ini.trim());
    });

    test('plain WireGuard INI gets the wg badge and reads IPv6 endpoints', () {
      final ini = File('test/fixtures/wireguard.conf').readAsStringSync();
      final server = parsedServer(ini);

      expect(server.protocol, ServerProtocol.wireguard);
      expect(server.badgeLabel, 'wg');
      expect(server.host, '2001:db8::1');
      expect(server.port, 51820);
    });

    test('awg:// link decodes unpadded base64url and keeps the raw link', () {
      final ini = File('test/fixtures/amnezia.conf').readAsStringSync();
      final payload = base64Url.encode(utf8.encode(ini)).replaceAll('=', '');
      final link = 'awg://$payload#%F0%9F%87%B3%F0%9F%87%B1%20Amsterdam';

      final server = parsedServer(link);
      expect(server.protocol, ServerProtocol.amneziaWg);
      expect(server.host, 'awg.example.com');
      expect(server.port, 51820);
      expect(server.name, 'Amsterdam');
      expect(server.countryCode, 'nl');
      expect(server.rawLink, link);
    });

    group('names the endpoint the core connects to', () {
      const interface = '[Interface]\nPrivateKey = abc\n';
      String peer(String endpoint, String allowedIps) =>
          '[Peer]\nEndpoint = $endpoint\nAllowedIPs = $allowedIps\n';

      final configs = {
        'the last of a repeated key':
            '$interface[Peer]\nEndpoint = a.example:1\n'
            'Endpoint = b.example:2\n',
        'the peer that holds the IPv4 default route':
            '$interface${peer('a.example:1', '10.9.9.9/32')}'
            '${peer('b.example:2', '0.0.0.0/0, ::/0')}',
        'the IPv4 default route ahead of the IPv6 one':
            '$interface${peer('a.example:1', '::/0')}'
            '${peer('b.example:2', '0.0.0.0/0')}${peer('a.example:1', '::/0')}',
        'the IPv6 default route ahead of a narrower IPv4 one':
            '$interface${peer('a.example:1', '10.0.0.0/8')}'
            '${peer('b.example:2', '::/0')}${peer('a.example:1', '10.0.0.0/8')}',
        'the widest route where none is the default':
            '$interface${peer('a.example:1', '10.1.0.0/16')}'
            '${peer('b.example:2', '10.0.0.0/8')}'
            '${peer('a.example:1', '10.1.0.0/16')}',
        'the last of peers with equal routes':
            '$interface${peer('a.example:1', '0.0.0.0/0')}'
            '${peer('b.example:2', '0.0.0.0/0')}',
        'a peer whose wider range is excluded only':
            '$interface${peer('a.example:1', '-0.0.0.0/0, 10.1.0.0/16')}'
            '${peer('b.example:2', '10.0.0.0/8')}',
        'a peer whose wider range is malformed':
            '$interface${peer('a.example:1', '10.1.0.0/16')}'
            '${peer('b.example:2', '10.0.0.0/8')}'
            '${peer('a.example:1', 'name/0')}',
        'only a section named exactly Peer':
            '$interface[Peer-note]\nEndpoint = a.example:1\n'
            '${peer('b.example:2', '0.0.0.0/0')}',
        'no key behind a byte order mark':
            '$interface[Peer]\n\ufeffEndpoint = a.example:1\n'
            'Endpoint = b.example:2\n\ufeffEndpoint = a.example:1\n',
        'a key with the dotted capital I':
            '$interface${peer('a.example:1', '0.0.0.0/0')}'
            'Endpo\u0130nt = b.example:2\n',
      };
      for (final MapEntry(key: rule, value: ini) in configs.entries) {
        test(rule, () {
          final raw = parsedServer(ini);
          final link = parsedServer(awgLinkFor(ini));

          expect((raw.host, raw.port), ('b.example', 2));
          expect((link.host, link.port), ('b.example', 2));
        });
      }
    });

    test('refuses an endpoint the core does not split', () {
      for (final endpoint in const [
        '2001:db8::1:51820',
        'a.example]:51820',
        'a.example:0x100',
        ':51820',
      ]) {
        expect(
          parseFailureOf(
            '[Interface]\nPrivateKey = abc\n[Peer]\nEndpoint = $endpoint\n',
          ),
          isA<MissingEndpoint>(),
          reason: endpoint,
        );
      }
    });

    test('stores a file without its byte order mark, and no link to one', () {
      const ini =
          '\ufeff[Interface]\nPrivateKey = abc\n'
          '[Peer]\nEndpoint = a.example:1\n';

      final named = parseLink(ini, wireguardConfigName: 'Home router');
      expect((named as LinkParsed).server.rawLink, ini.substring(1));
      expect(parseFailureOf(awgLinkFor(ini)), isA<MalformedLink>());
    });

    test('names the same peer for a file as for its stored text', () {
      const ini =
          '\ufeff \ufeff[Peer]\nEndpoint = a.example:1\nAllowedIPs = 0.0.0.0/0\n'
          '[Interface]\nPrivateKey = abc\n'
          '[Peer]\nEndpoint = b.example:2\n';

      final file = parseLink(ini, wireguardConfigName: 'Home router');
      final server = (file as LinkParsed).server;
      final stored = parseLink(server.rawLink) as LinkParsed;
      expect(server.host, stored.server.host);
    });

    test('fails when the peer the core connects to has no endpoint', () {
      expect(
        parseFailureOf(
          '[Interface]\nPrivateKey = abc\n'
          '[Peer]\nEndpoint = a.example:1\nAllowedIPs = 10.0.0.0/8\n'
          '[Peer]\nAllowedIPs = 0.0.0.0/0\n',
        ),
        isA<MissingEndpoint>(),
      );
    });

    test('fails when the INI has no peer endpoint', () {
      expect(
        parseFailureOf(
          '[Interface]\nPrivateKey = abc\n[Peer]\nAllowedIPs = 0.0.0.0/0',
        ),
        isA<MissingEndpoint>(),
      );
    });
  });

  group('a host in the core spelling', () {
    const idn = 'пример.рф';
    const escapedIdn = '%D0%BF%D1%80%D0%B8%D0%BC%D0%B5%D1%80.%D1%80%D1%84';
    test('decodes an IDN host for every scheme read as a URI', () {
      for (final link in [
        'vless://$_uuid@$idn:443',
        'vless://$_uuid@$escapedIdn:443',
        'trojan://pw@$idn:443',
        'hysteria2://pw@$idn:443',
        'hy2://pw@$escapedIdn:443',
        'tuic://$_uuid:pw@$idn:443',
        'anytls://pw@$idn:443',
        'ss://aes-256-gcm:hunter2@$idn:8388',
        'ss://YWVzLTI1Ni1nY206aHVudGVyMg==@$escapedIdn:8388',
        'vmess://$_uuid@$idn:443',
      ]) {
        expect(parsedServer(link).host, idn, reason: link);
      }
    });

    test('names a server after the decoded host when it has no name', () {
      expect(parsedServer('vless://$_uuid@$idn:443').name, '$idn:443');
    });

    test('keeps a punycode host as the link wrote it', () {
      expect(
        parsedServer('vless://$_uuid@xn--e1afmkfd.xn--p1ai:443').host,
        'xn--e1afmkfd.xn--p1ai',
      );
    });

    test('drops the brackets of an IPv6 host for every scheme', () {
      for (final link in [
        'vless://$_uuid@[2001:db8::1]:443',
        'trojan://pw@[2001:db8::1]:443',
        'hysteria2://pw@[2001:db8::1]:443',
        'tuic://$_uuid:pw@[2001:db8::1]:443',
        'anytls://pw@[2001:db8::1]:443',
        'ss://aes-256-gcm:hunter2@[2001:db8::1]:8388',
        'ss://YWVzLTI1Ni1nY206aHVudGVyMg==@[2001:db8::1]:8388',
        'vmess://$_uuid@[2001:db8::1]:443',
      ]) {
        expect(parsedServer(link).host, '2001:db8::1', reason: link);
      }
    });

    test(
      'names a server with no name by its address, an IPv6 one bracketed',
      () {
        expect(
          parsedServer('trojan://pw@[2001:db8::1]:443').name,
          '[2001:db8::1]:443',
        );
        expect(
          parsedServer('trojan://pw@t.example.com:443').name,
          't.example.com:443',
        );
      },
    );

    test('refuses an escaped ASCII byte in the host as the core does', () {
      for (final link in [
        'vless://$_uuid@%3A%3A1:443?security=none',
        'vless://$_uuid@10.0.0.1%3A80:443',
        'trojan://pw@evil.com%40bank.com:443',
        'vless://$_uuid@a%0Ab.example:443',
        'vless://$_uuid@a%20b.example:443',
        'vmess://$_uuid@%31%30.0.0.1:443',
        'ss://aes-256-gcm:hunter2@%31%30.0.0.1:8388',
        'ss://YWVzLTI1Ni1nY206aHVudGVyMg==@%31%30.0.0.1:8388',
      ]) {
        expect(parseFailureOf(link), isA<MalformedLink>(), reason: link);
      }
    });

    test('accepts an escaped non-ASCII byte in the host', () {
      expect(
        parsedServer('vless://$_uuid@%D0%BF.example:443').host,
        'п.example',
      );
    });

    test('reads an IPv6 zone id as the core does', () {
      expect(
        parsedServer('vless://$_uuid@[fe80::1%25eth0]:443').host,
        'fe80::1%eth0',
      );
    });

    test('accepts an escape in the userinfo', () {
      expect(parsedServer('vless://u%40x@a.example:443').host, 'a.example');
    });

    test('keeps the host of a decoded ss payload as the payload wrote it', () {
      final payload = base64Encode(
        utf8.encode('aes-256-gcm:pw@%D0%BF.example:443'),
      );

      expect(parsedServer('ss://$payload').host, '%D0%BF.example');
      expect(
        parsedServer(
          'ss://YWVzLTI1Ni1nY206aHVudGVyMkBbMjAwMTpkYjg6OjFdOjgzODg=',
        ).host,
        '2001:db8::1',
      );
    });

    test('keeps a v4 literal and an ASCII name unchanged', () {
      expect(
        parsedServer('vless://$_uuid@203.0.113.7:443').host,
        '203.0.113.7',
      );
      expect(
        parsedServer('ss://aes-256-gcm:hunter2@ss.example.com:8388').host,
        'ss.example.com',
      );
    });
  });

  group('fragment names', () {
    test('reads a form-encoded name', () {
      final server = parsedServer(
        'vless://$_uuid@pl.example.com:443'
        '#%F0%9F%87%B5%F0%9F%87%B1+%7C+%D0%9F%D0%BE%D0%BB%D1%8C%D1%88%D0%B0'
        '+%7C+gobzugog',
      );

      expect(server.name, 'Польша | gobzugog');
      expect(server.countryCode, 'pl');
    });

    test('keeps a plus the producer escaped', () {
      expect(
        parsedServer('vless://uuid@example.com:443#Node%2B1').name,
        'Node+1',
      );
    });

    test('keeps a bare plus when the fragment spells its spaces out', () {
      expect(
        parsedServer('vless://uuid@example.com:443#Fast+%20node').name,
        'Fast+ node',
      );
    });

    test('reaches the shadowsocks fragment', () {
      expect(
        parsedServer(
          'ss://aes-256-gcm:hunter2@ss.example.com:8388#Tokyo+2',
        ).name,
        'Tokyo 2',
      );
    });

    test('reaches the awg fragment', () {
      final ini = File('test/fixtures/amnezia.conf').readAsStringSync();
      final payload = base64Url.encode(utf8.encode(ini)).replaceAll('=', '');

      expect(parsedServer('awg://$payload#Frankfurt+1').name, 'Frankfurt 1');
    });
  });

  group('country flags', () {
    test('closes the gap the flag leaves mid-name', () {
      final server = parsedServer('vless://uuid@example.com:443#US 🇺🇸 Node');

      expect(server.name, 'US Node');
      expect(server.countryCode, 'us');
    });

    test('takes the delimiter after a leading flag off with it', () {
      const names = {
        '🇫🇷 | Paris | Node1': 'Paris | Node1',
        '🇫🇷|Paris | Node1': 'Paris | Node1',
        '🇫🇷 - Paris': 'Paris',
        '🇫🇷 – Paris': 'Paris',
        '🇫🇷 — Paris': 'Paris',
        '🇫🇷 · Paris': 'Paris',
        '🇫🇷: Paris': 'Paris',
        '🇫🇷 / Paris': 'Paris',
        '🇫🇷 - | Paris': 'Paris',
      };
      for (final MapEntry(key: raw, value: expected) in names.entries) {
        final split = splitCountryFlag(raw);

        expect(split.name, expected, reason: raw);
        expect(split.countryCode, 'fr', reason: raw);
      }
    });

    test('keeps a delimiter that does not follow a leading flag', () {
      expect(splitCountryFlag('Paris 🇫🇷 | Node').name, 'Paris | Node');
      expect(splitCountryFlag('- Paris').name, '- Paris');
    });

    test('falls back to host:port when the name was only a flag', () {
      final server = parsedServer('vless://uuid@example.com:443#🇳🇱');

      expect(server.name, 'example.com:443');
      expect(server.countryCode, 'nl');
    });

    test('keeps a second flag as text', () {
      final server = parsedServer(
        'vless://uuid@example.com:443#🇳🇱 Mirror 🇩🇪',
      );

      expect(server.name, 'Mirror 🇩🇪');
      expect(server.countryCode, 'nl');
    });

    test('leaves a name without a flag alone', () {
      final server = parsedServer('vless://uuid@example.com:443#RUSSIA  node');

      expect(server.name, 'RUSSIA  node');
      expect(server.countryCode, isNull);
    });

    test('reads a percent-encoded flag exactly like a literal one', () {
      final encoded = parsedServer(
        'vless://uuid@example.com:443#%F0%9F%87%B3%F0%9F%87%B1%20Amsterdam',
      );
      final literal = parsedServer(
        'vless://uuid@example.com:443#🇳🇱 Amsterdam',
      );

      expect(encoded.name, 'Amsterdam');
      expect(encoded.countryCode, 'nl');
      expect(literal.name, encoded.name);
      expect(literal.countryCode, encoded.countryCode);
    });

    test('strips the flag from a shadowsocks name', () {
      final server = parsedServer(
        'ss://aes-256-gcm:hunter2@ss.example.com:8388#🇯🇵 Tokyo',
      );

      expect(server.name, 'Tokyo');
      expect(server.countryCode, 'jp');
    });

    test('falls back to the wireguard endpoint for a flag-only name', () {
      final ini = File('test/fixtures/amnezia.conf').readAsStringSync();
      final payload = base64Url.encode(utf8.encode(ini)).replaceAll('=', '');

      final server = parsedServer('awg://$payload#🇩🇪');

      expect(server.name, 'awg.example.com:51820');
      expect(server.countryCode, 'de');
    });
  });

  group('tuic', () {
    test('reads a v5 link with its uuid, password and name', () {
      final server = parsedServer(
        'tuic://$_uuid:s3cret@tuic.example.com:8443'
        '?sni=sni.example.com&congestion_control=bbr#%F0%9F%87%AF%F0%9F%87%B5%20Tokyo',
      );

      expect(server.protocol, ServerProtocol.tuic);
      expect(server.host, 'tuic.example.com');
      expect(server.port, 8443);
      expect(server.name, 'Tokyo');
      expect(server.countryCode, 'jp');
      expect(server.badgeLabel, 'tuic');
    });

    test('reads a v4 token link and takes 443 for a missing port', () {
      final server = parsedServer('tuic://tok3n@203.0.113.7');

      expect(server.host, '203.0.113.7');
      expect(server.port, 443);
      expect(server.name, '203.0.113.7:443');
    });

    test('reads an IPv6 host', () {
      expect(
        parsedServer('tuic://$_uuid:pw@[2001:db8::7]:4443').host,
        '2001:db8::7',
      );
    });

    test('refuses a link with no host, no credential or a bad port', () {
      expect(parseFailureOf('tuic://$_uuid:pw@:443'), isA<MissingEndpoint>());
      expect(parseFailureOf('tuic://h.example.com:443'), isA<MalformedLink>());
      expect(
        parseFailureOf('tuic://pw@h.example.com:0'),
        isA<MissingEndpoint>(),
      );
      expect(
        parseFailureOf('tuic://pw@h.example.com:x1'),
        isA<MalformedLink>(),
      );
      expect(
        parseFailureOf('tuic://:pw@h.example.com:443'),
        isA<MalformedLink>(),
      );
    });
  });

  group('anytls', () {
    test('reads a link with its password, port and name', () {
      final server = parsedServer(
        'anytls://p%40ss@203.0.113.9:8964?sni=sni.example.com#%F0%9F%87%A9%F0%9F%87%AA%20Berlin',
      );

      expect(server.protocol, ServerProtocol.anytls);
      expect(server.host, '203.0.113.9');
      expect(server.port, 8964);
      expect(server.name, 'Berlin');
      expect(server.countryCode, 'de');
      expect(server.badgeLabel, 'anytls');
    });

    test('takes 443 for a missing port and a user:password as the secret', () {
      final server = parsedServer('anytls://user:pass@h.example.com/?peer=x');

      expect(server.port, 443);
      expect(server.host, 'h.example.com');
    });

    test('refuses a link with no password, no host or a bad port', () {
      expect(
        parseFailureOf('anytls://h.example.com:443'),
        isA<MalformedLink>(),
      );
      expect(parseFailureOf('anytls://pw@:443'), isA<MissingEndpoint>());
      expect(
        parseFailureOf('anytls://pw@h.example.com:0'),
        isA<MissingEndpoint>(),
      );
      expect(
        parseFailureOf('anytls://pw@h.example.com:70000'),
        isA<MissingEndpoint>(),
      );
    });
  });

  group('vmess', () {
    test('reads the v2rayN base64 JSON form', () {
      final server = parsedServer(
        '${vmessJsonLink({'v': '2', 'ps': '🇩🇪 Berlin', 'add': 'vm.example.com', 'port': '8443', 'id': _uuid, 'aid': '0', 'net': 'ws', 'tls': 'tls'})}#ignored',
      );

      expect(server.protocol, ServerProtocol.vmess);
      expect(server.host, 'vm.example.com');
      expect(server.port, 8443);
      expect(server.name, 'Berlin');
      expect(server.countryCode, 'de');
      expect(server.badgeLabel, 'vmess • ws');
    });

    test('takes a numeric port and alterId, and tcp for a missing net', () {
      final server = parsedServer(
        vmessJsonLink({
          'ps': 'N',
          'add': 'vm.example.com',
          'port': 443,
          'id': _uuid,
          'aid': 0,
        }),
      );

      expect(server.port, 443);
      expect(server.transport, 'tcp');
    });

    test('reads the URI form, with its name from the fragment', () {
      final server = parsedServer(
        'vmess://$_uuid@vm.example.com:443'
        '?type=grpc&security=tls&encryption=auto#Grpc+Node',
      );

      expect(server.protocol, ServerProtocol.vmess);
      expect(server.host, 'vm.example.com');
      expect(server.name, 'Grpc Node');
      expect(server.transport, 'grpc');
    });

    test('names a server host:port when the link has no name', () {
      expect(
        parsedServer('vmess://$_uuid@vm.example.com:443').name,
        'vm.example.com:443',
      );
    });

    test('folds the network aliases', () {
      for (final (alias, canonical) in const [
        ('websocket', 'ws'),
        ('http', 'h2'),
        ('raw', 'tcp'),
        ('mkcp', 'kcp'),
        ('splithttp', 'xhttp'),
      ]) {
        expect(
          parsedServer(
            'vmess://$_uuid@vm.example.com:443?type=$alias',
          ).transport,
          canonical,
          reason: alias,
        );
      }
    });

    test('refuses a JSON field that is neither a string nor a number', () {
      for (final field in const <Map<String, Object?>>[
        {'tls': true},
        {
          'aid': [1],
        },
        {
          'net': ['ws'],
        },
        {
          'ps': {'a': 1},
        },
      ]) {
        final link = vmessJsonLink({
          'add': 'vm.example.com',
          'port': '443',
          'id': _uuid,
          ...field,
        });
        expect(parseFailureOf(link), isA<MalformedLink>(), reason: '$field');
      }
    });

    test('reads integers as plain decimals only', () {
      for (final (port, aid) in const [('0x1BB', '0'), ('443', '0x1')]) {
        final link = vmessJsonLink({
          'add': 'vm.example.com',
          'port': port,
          'id': _uuid,
          'aid': aid,
        });
        expect(
          parseFailureOf(link),
          isA<MalformedLink>(),
          reason: '$port $aid',
        );
      }
    });

    test('trims as Go does, leaving a byte order mark', () {
      final withBom = vmessJsonLink({
        'add': '﻿vm.example.com',
        'port': '443',
        'id': _uuid,
      });
      final spaced = vmessJsonLink({
        'add': ' vm.example.com ',
        'port': ' 443 ',
        'id': _uuid,
      });

      expect(parsedServer(withBom).host, '﻿vm.example.com');
      expect(parsedServer(spaced).host, 'vm.example.com');
    });

    test('reads a plus in a URI remark as a space, even an encoded one', () {
      expect(
        parsedServer('vmess://$_uuid@vm.example.com:443#a%2Bb+c').name,
        'a b c',
      );
    });

    test('refuses a space or a bad escape in the authority', () {
      expect(
        parseFailureOf('vmess://$_uuid@vm.example .com:443'),
        isA<MalformedLink>(),
      );
      expect(
        parseFailureOf('vmess://$_uuid@vm.example.com%zz:443'),
        isA<MalformedLink>(),
      );
      expect(
        parseFailureOf('tuic://$_uuid:p w@h.example.com:443'),
        isA<MalformedLink>(),
      );
      expect(
        parseFailureOf('anytls://p%2@h.example.com:443'),
        isA<MalformedLink>(),
      );
    });

    test('refuses what the core refuses to read', () {
      final noHost = vmessJsonLink({'add': '', 'port': '443', 'id': _uuid});
      final badPort = vmessJsonLink({
        'add': 'vm.example.com',
        'port': '70000',
        'id': _uuid,
      });
      final badAlterId = vmessJsonLink({
        'add': 'vm.example.com',
        'port': '1',
        'id': _uuid,
        'aid': 'x',
      });
      final notJson = 'vmess://${base64.encode(utf8.encode('plain text'))}';

      expect(parseFailureOf(noHost), isA<MissingEndpoint>());
      expect(
        parseFailureOf('vmess://@vm.example.com:443'),
        isA<MissingEndpoint>(),
      );
      expect(parseFailureOf(badPort), isA<MalformedLink>());
      expect(parseFailureOf(badAlterId), isA<MalformedLink>());
      expect(parseFailureOf(notJson), isA<MalformedLink>());
      expect(
        parseFailureOf('vmess://vm.example.com:443'),
        isA<MalformedLink>(),
      );
      expect(
        parseFailureOf('vmess://$_uuid@vm.example.com'),
        isA<MalformedLink>(),
      );
    });
  });

  group('unsupported input', () {
    test('names the scheme it does not know', () {
      final failure = parseFailureOf('ssr://whatever');
      expect(failure, isA<UnsupportedScheme>());
      expect((failure as UnsupportedScheme).scheme, 'ssr');
    });

    test('shows no scheme when the text before :// is part of the entry', () {
      final failure = parseFailureOf(
        'b831381d-6324-4d53-ad4f-8cda48b30811@srv.example.com:443'
        '?type=ws&host=https://cdn.example#x',
      );
      expect(failure, isA<MalformedLink>());
      expect(failure.entry, '<unrecognised input>');
    });

    test('rejects text that is not a link at all', () {
      expect(parseFailureOf('just some words'), isA<UnsupportedScheme>());
    });
  });

  group('failure redaction', () {
    test('keeps the scheme and nothing after it', () {
      final failure = parseFailureOf(
        'ssr://secret-uuid@host.example.com:443?key=leak#Name',
      );

      expect(failure.entry, 'ssr://…');
      expect(failure.toString(), isNot(contains('secret-uuid')));
      expect(failure.toString(), isNot(contains('host.example.com')));
      expect(failure.toString(), isNot(contains('443')));
      expect(failure.toString(), isNot(contains('leak')));
    });

    test('hides a vmess payload, a bare uuid and a host with a port', () {
      const uuid = 'b831381d-6324-4d53-ad4f-8cda48b30811';
      final payload = base64.encode(
        utf8.encode(jsonEncode({'v': '2', 'ps': 'x', 'id': uuid, 'port': 443})),
      );
      for (final (link, scheme) in [
        ('vmess://$payload', 'vmess'),
        ('vless://$uuid', 'vless'),
        ('vless://$uuid@:8443', 'vless'),
        ('ss://srv.example.com:8443', 'ss'),
      ]) {
        final entry = parseFailureOf(link).entry;

        expect(entry, '$scheme://…', reason: link);
        for (final secret in [payload, uuid, 'srv.example.com', '8443']) {
          expect(entry, isNot(contains(secret)), reason: link);
        }
      }
    });

    test('collapses an INI to its header', () {
      final failure = parseFailureOf(
        '[Interface]\nPrivateKey = super-secret-key',
      );
      expect(failure.entry, '[Interface] …');
      expect(failure.toString(), isNot(contains('super-secret-key')));
    });
  });

  group('blob parsing', () {
    test('keeps good entries when one is malformed', () {
      final result = parseConfigBlob('''
$_vlessXhttp
ssr://unsupported
trojan://pass@t.example.com:443#T
''');

      expect(result.servers, hasLength(2));
      expect(result.failures, hasLength(1));
      expect(result.failures.single, isA<UnsupportedScheme>());
      expect(result.servers.map((s) => s.protocol), [
        ServerProtocol.vless,
        ServerProtocol.trojan,
      ]);
    });

    test('treats a multi-line INI as a single entry', () {
      final ini = File('test/fixtures/amnezia.conf').readAsStringSync();
      final result = parseConfigBlob(ini);

      expect(result.servers, hasLength(1));
      expect(result.failures, isEmpty);
    });

    test('an empty blob yields nothing rather than a failure', () {
      final result = parseConfigBlob('   \n  \n');
      expect(result.isEmpty, isTrue);
      expect(result.failures, isEmpty);
    });
  });

  group('a link over the length cap', () {
    test('is refused rather than read', () {
      final link =
          'vless://00000000-0000-0000-0000-000000000000@one.example.com:443'
          '?type=a${'%20' * (maximumLinkLength ~/ 3)}b#One';
      expect(link.length, greaterThan(maximumLinkLength));

      final failure = parseFailureOf(link);

      expect(failure, isA<MalformedLink>());
      expect(failure.entry, 'vless://…');
    });

    test('is read when it is the longest allowed', () {
      const prefix =
          'vless://00000000-0000-0000-0000-000000000000@one.example.com:443'
          '?type=';
      final link = '$prefix${'a' * (maximumLinkLength - prefix.length)}';
      expect(link.length, maximumLinkLength);

      expect(parseLink(link), isA<LinkParsed>());
    });
  });
}
