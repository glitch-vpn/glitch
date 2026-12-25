// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/link_label.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parsed_server.dart';

import '../../support/fixtures.dart';
import '../../support/vmess_json_link.dart';

const _uuid = '00000000-0000-4000-8000-000000000000';
const _awgIni =
    '[Interface]\nPrivateKey = AAAA\nAddress = 10.0.0.2/32\nJunkPacketCount = 3\n'
    '[Peer]\nPublicKey = BBBB\nEndpoint = awg.example.com:51820\n'
    'AllowedIPs = 0.0.0.0/0\n';

String _nameOf(String link) => switch (parseLink(link)) {
  LinkParsed(:final server) => server.name,
  LinkFailed(:final failure) => fail('did not parse: $failure'),
};

void main() {
  const trickyName = 'Мой #1 100% сервер';

  final uriLinks = {
    'vless': 'vless://$_uuid@h.example.com:443?type=ws&security=tls',
    'trojan': 'trojan://secret@h.example.com:443?sni=h.example.com',
    'hysteria2': 'hysteria2://secret@h.example.com:443?sni=h.example.com',
    'hy2': 'hy2://secret@h.example.com:443,8443-8453',
    'hysteria': 'hysteria://h.example.com:443?auth=secret&protocol=udp',
    'tuic': 'tuic://$_uuid:secret@h.example.com:443?alpn=h3',
    'anytls': 'anytls://secret@h.example.com:443',
    'ss': 'ss://${base64Of('aes-256-gcm:pw')}@h.example.com:8388',
    'ss plain': 'ss://aes-256-gcm:pw@h.example.com:8388?outline=1',
    'ss whole payload': 'ss://${base64Of('aes-256-gcm:pw@h.example.com:8388')}',
    'vmess URI': 'vmess://$_uuid@h.example.com:443?type=ws&encryption=auto',
    'awg': 'awg://${base64Of(_awgIni)}',
  };

  for (final MapEntry(key: label, value: base) in uriLinks.entries) {
    group(label, () {
      test('replaces only the fragment', () {
        final relabelled = relabelLink('$base#Old%20name', 'New name');

        expect(relabelled, '$base#New%20name');
        expect(_nameOf(relabelled), 'New name');
      });

      test('adds a fragment to a link without one', () {
        final relabelled = relabelLink(base, 'New name');

        expect(relabelled, '$base#New%20name');
        expect(_nameOf(relabelled), 'New name');
      });

      test('keeps a name with #, %, spaces and Cyrillic', () {
        final relabelled = relabelLink('$base#Old', trickyName);

        expect(_nameOf(relabelled), trickyName);
        expect(relabelled.split('#'), hasLength(2));
      });
    });
  }

  test('a VMess link of a Clash entry is the same server by any name', () {
    final [one, other, elsewhere] = [
      for (final (name, server) in [('A', 'a'), ('A 1', 'a'), ('A', 'b')])
        parseConfigBlob(
          'proxies: [{name: $name, type: vmess, server: $server.test, port: 443, uuid: u}]',
        ).servers.single.rawLink,
    ];
    expect(one, isNot(other));
    expect(linkWithoutName(one), linkWithoutName(other));
    expect(linkWithoutName(one), isNot(linkWithoutName(elsewhere)));
  });

  test('a plus in a name survives every scheme but VMess URI', () {
    for (final MapEntry(key: label, value: base) in uriLinks.entries) {
      if (label == 'vmess URI') continue;
      expect(_nameOf(relabelLink(base, 'A+B')), 'A+B', reason: label);
    }
  });

  const simple =
      'mierus://alice:pw@h.example.com?profile=peer&port=5000-5100&port=80&protocol=TCP&protocol=UDP';
  const standard =
      'mieru://CisKA09uZRILCgVhbGljZRICcHcaFxIPb25lLmV4YW1wbGUuY29tGgQINRACEgNPbmUgBQ==';

  test('mierus writes the profile in the query and keeps both bindings', () {
    final shared = relabelLink('$simple#old', 'New + #');
    expect(shared, simple.replaceFirst('peer', 'New+%2B+%23'));
    expect(_nameOf(shared), 'New + #');
    expect(linkWithoutName(simple), linkWithoutName(shared));
    expect(
      linkWithoutName(simple),
      isNot(linkWithoutName(simple.replaceFirst('pw', 'other'))),
    );
  });

  test('mieru writes both profile names inside the standard base64 payload', () {
    final shared = relabelLink('$standard#old', 'New + #');
    expect(
      shared,
      'mieru://Ci8KB05ldyArICMSCwoFYWxpY2USAnB3GhcSD29uZS5leGFtcGxlLmNvbRoECDUQAhIHTmV3ICsgIyAF',
    );
    expect(_nameOf(shared), 'New + #');
    expect(linkWithoutName(standard), linkWithoutName(shared));
  });

  test(
    'mieru keeps its endpoint when a UTF-8 name needs a multi-byte length',
    () {
      final name = List.filled(70, 'é').join();
      final shared = relabelLink(standard, name);
      expect(_nameOf(shared), name);
      expect(parsedServer(shared).host, 'one.example.com');
      expect(linkWithoutName(shared), linkWithoutName(standard));
    },
  );

  group('with a country code', () {
    ParsedServer parsed(String link) => switch (parseLink(link)) {
      LinkParsed(:final server) => server,
      LinkFailed(:final failure) => fail('did not parse: $failure'),
    };

    final links = {
      ...uriLinks,
      'mieru': standard,
      'mierus': simple,
      'vmess JSON': vmessJsonLink({
        'ps': 'Old',
        'add': 'h.example.com',
        'port': '443',
        'id': _uuid,
      }),
    };

    for (final MapEntry(key: label, value: link) in links.entries) {
      test('$label parses back to the same name and country', () {
        final server = parsed(
          relabelLink(link, 'Amsterdam 1', countryCode: 'nl'),
        );

        expect(server.name, 'Amsterdam 1');
        expect(server.countryCode, 'nl');
      });
    }

    test('writes the flag and a space before the name', () {
      expect(
        relabelLink(uriLinks['vless']!, 'Amsterdam 1', countryCode: 'nl'),
        '${uriLinks['vless']}#%F0%9F%87%B3%F0%9F%87%B1%20Amsterdam%201',
      );
    });

    test('writes no flag without a country', () {
      final link = relabelLink(uriLinks['vless']!, 'Amsterdam 1');

      expect(parsed(link).countryCode, isNull);
      expect(link, '${uriLinks['vless']}#Amsterdam%201');
    });

    test('writes no flag for a code that is not two letters', () {
      final link = relabelLink(uriLinks['vless']!, 'A', countryCode: 'xyz');

      expect(link, '${uriLinks['vless']}#A');
    });
  });

  test('an emoji name round-trips', () {
    expect(
      _nameOf(relabelLink(uriLinks['vless']!, 'Fast ⚡ node')),
      'Fast ⚡ node',
    );
  });

  group('vmess JSON', () {
    final fields = {
      'v': '2',
      'ps': 'Old',
      'add': 'h.example.com',
      'port': '443',
      'id': _uuid,
      'aid': '0',
      'net': 'ws',
      'path': '/a/b',
      'tls': 'tls',
    };

    Map<String, Object?> payloadOf(String link) =>
        jsonDecode(
              utf8.decode(
                base64.decode(
                  base64.normalize(link.substring(8).split('#').first),
                ),
              ),
            )
            as Map<String, Object?>;

    test('changes only ps', () {
      final relabelled = relabelLink(vmessJsonLink(fields), 'New name');

      expect(payloadOf(relabelled), {...fields, 'ps': 'New name'});
      expect(_nameOf(relabelled), 'New name');
    });

    test('keeps every other byte of the JSON', () {
      const json =
          '{ "v":"2",  "ps" : "Old", "add":"h.example.com", '
          '"port":443,"id":"$_uuid","net":"tcp" }';

      final relabelled = relabelLink('vmess://${base64Of(json)}', 'New');

      expect(
        utf8.decode(base64.decode(relabelled.substring(8))),
        '{ "v":"2",  "ps":"New", "add":"h.example.com", '
        '"port":443,"id":"$_uuid","net":"tcp" }',
      );
    });

    test('adds ps to a payload without one', () {
      final noName = Map.of(fields)..remove('ps');

      final relabelled = relabelLink(vmessJsonLink(noName), 'New');

      expect(payloadOf(relabelled), {...noName, 'ps': 'New'});
      expect(_nameOf(relabelled), 'New');
    });

    test('keeps a name with #, %, quotes, spaces, backslash and Cyrillic', () {
      const name = '$trickyName "q" \\ +';

      final relabelled = relabelLink(vmessJsonLink(fields), name);

      expect(_nameOf(relabelled), name);
      expect(relabelled.contains('#'), isFalse);
    });

    test('keeps the url-safe alphabet and the missing padding', () {
      final json = jsonEncode({...fields, 'ps': 'Old ??>>'});
      final urlSafe = base64Url.encode(utf8.encode(json)).replaceAll('=', '');
      expect(urlSafe, anyOf(contains('-'), contains('_')));

      final relabelled = relabelLink('vmess://$urlSafe', 'New ??>>>>');

      final payload = relabelled.substring(8);
      expect(payload.contains('='), isFalse);
      expect(payload.contains('+') || payload.contains('/'), isFalse);
      expect(_nameOf(relabelled), 'New ??>>>>');
    });

    test('keeps standard padding', () {
      final relabelled = relabelLink(vmessJsonLink(fields), 'Nn');

      expect(relabelled.substring(8).length % 4, 0);
      expect(_nameOf(relabelled), 'Nn');
    });

    test('a trailing fragment stays as stored', () {
      final link = '${vmessJsonLink(fields)}#keep';

      expect(relabelLink(link, 'New').endsWith('#keep'), isTrue);
    });

    test('an undecodable payload is returned unchanged', () {
      expect(relabelLink('vmess://!!!', 'New'), 'vmess://!!!');
    });
  });

  group('socks, http and WireGuard links', () {
    test('rewrite the name and drop it', () {
      expect(
        relabelLink('socks5://a:b@s.example.com:1080#Old', 'New'),
        'socks5://a:b@s.example.com:1080#New',
      );
      expect(
        linkWithoutName('https://a:b@h.example.com:8443#Old'),
        'https://a:b@h.example.com:8443',
      );
    });

    test('parse back to a name holding a plus and a space', () {
      for (final link in [
        'socks5://a:b@s.example.com:1080',
        'http://a:b@h.example.com:8080',
        wireguardLink(),
      ]) {
        final relabelled = relabelLink(link, 'Berlin+1 fast');

        expect(
          parsedServer(relabelled).name,
          'Berlin+1 fast',
          reason: relabelled,
        );
      }
    });
  });

  group('left as stored', () {
    test('returns a raw INI unchanged', () {
      expect(relabelLink(_awgIni, 'New'), _awgIni);
    });

    test('returns an unknown scheme unchanged', () {
      const link = 'ssr://h.example.com:1080#Old';

      expect(relabelLink(link, 'New'), link);
    });

    test('keeps the rest of an authority link byte for byte', () {
      const link = 'vless://$_uuid@h.example.com:443?a=%20b&c=d%2Be#Old';

      expect(relabelLink(link, 'New'), link.replaceFirst('#Old', '#New'));
    });
  });

  group('linkWithoutName', () {
    test('drops the fragment and nothing else', () {
      expect(
        linkWithoutName('vless://$_uuid@h.example.com:443?b=2&a=1#Old%20name'),
        'vless://$_uuid@h.example.com:443?b=2&a=1',
      );
    });

    test('gives one text for two names of a VMess JSON link', () {
      String link(String name) =>
          vmessJsonLink({'v': '2', 'ps': name, 'add': 'h', 'port': '443'});

      expect(linkWithoutName(link('One')), linkWithoutName(link('Two')));
      expect(linkWithoutName(link('One')), isNot(link('One')));
    });

    test('keeps a different credential different', () {
      expect(
        linkWithoutName('vless://a@h:443#S'),
        isNot(linkWithoutName('vless://b@h:443#S')),
      );
    });
  });
}
