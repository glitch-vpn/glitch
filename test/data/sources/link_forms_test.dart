// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// The forms a share link's own format allows. The core reads each of them the
// same way (its `internal/linkcheck/link_forms_test.go`), so a row changed
// here is changed there.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/server_share_link.dart';
import 'package:glitch/data/sources/subscription_body.dart';

void main() {
  final userInfo = base64Url
      .encode(utf8.encode('aes-256-gcm:hunter2'))
      .replaceAll('=', '');
  final padded = base64.encode(utf8.encode('aes-256-gcm:hunter2x'));
  final legacy = base64.encode(
    utf8.encode('aes-256-gcm:hunter2@192.0.2.1:8388'),
  );
  const key = 'YctPZ6U7xPPcU%2Bgp3u%2B0tx%2FtRizJN9K8y%2BuKlW2qjlI%3D';

  // "aes-256-gcm:aa?x" is YWVzLTI1Ni1nY206YWE/eA== in the standard alphabet.
  final slashed = base64.encode(utf8.encode('aes-256-gcm:aa?x'));
  final urlSafe = base64Url.encode(utf8.encode('aes-256-gcm:aa?x'));
  const slashKey = 'tx/tRizJN9K8y+uKlW2qjlIYctPZ6U7xPPcUgp3u0AA=';
  const otherKey = '/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';

  String? read(String link) => switch (parseLink(link)) {
    LinkParsed(:final server) => '${server.host} ${server.port}',
    LinkFailed() => null,
  };

  String? nameOf(String link) => switch (parseLink(link)) {
    LinkParsed(:final server) => server.name,
    LinkFailed() => null,
  };

  const server = '192.0.2.1 8388';
  final read8388 = <String, String>{
    'plain': 'ss://aes-256-gcm:hunter2@192.0.2.1:8388',
    'base64 user info': 'ss://$userInfo@192.0.2.1:8388#n',
    'percent-encoded padding':
        'ss://${padded.substring(0, padded.length - 1)}%3D@192.0.2.1:8388',
    'trailing slash': 'ss://$userInfo@192.0.2.1:8388/',
    'slash and name': 'ss://$userInfo@192.0.2.1:8388/#name',
    'outline': 'ss://$userInfo@192.0.2.1:8388/?outline=1',
    'empty plugin': 'ss://$userInfo@192.0.2.1:8388/?plugin=',
    'legacy': 'ss://$legacy#n',
    'lone percent in the name': 'ss://$userInfo@192.0.2.1:8388#50%',
    'base64 with a slash': 'ss://$slashed@192.0.2.1:8388',
    'base64 with a slash, unpadded':
        'ss://${slashed.replaceAll('=', '')}@192.0.2.1:8388/?outline=1',
    'URL-safe base64': 'ss://$urlSafe@192.0.2.1:8388',
    'URL-safe base64, unpadded':
        'ss://${urlSafe.replaceAll('=', '')}@192.0.2.1:8388',
    'slash in the password': 'ss://aes-256-gcm:a/b@192.0.2.1:8388',
    'slash, then at sign in the password':
        'ss://aes-256-gcm:a/b@c@192.0.2.1:8388',
    'no encryption': 'ss://none:@192.0.2.1:8388',
  };
  final others = <String, (String, String)>{
    '2022 percent-encoded': (
      'ss://2022-blake3-aes-256-gcm:$key@192.0.2.1:8888#Example3',
      '192.0.2.1 8888',
    ),
    '2022 key with a slash as written': (
      'ss://2022-blake3-aes-256-gcm:$slashKey@192.0.2.1:8888',
      '192.0.2.1 8888',
    ),
    '2022 keys with slashes as written': (
      'ss://2022-blake3-aes-256-gcm:$otherKey:$slashKey@[2001:db8::1]:8888/#n',
      '2001:db8::1 8888',
    ),
    'IPv6': ('ss://$userInfo@[2001:db8::1]:8388/', '2001:db8::1 8388'),
    'unbracketed IPv6': (
      'ss://$userInfo@2001:db8::1:8388/?outline=1',
      '2001:db8::1 8388',
    ),
    'unbracketed IPv6, plain user info': (
      'ss://aes-256-gcm:pw@2001:db8::1:8388#n',
      '2001:db8::1 8388',
    ),
    'legacy IPv6': (
      'ss://${base64.encode(utf8.encode('aes-256-gcm:pw@[2001:db8::1]:8388'))}',
      '2001:db8::1 8388',
    ),
  };
  final refused = <String, String>{
    'at sign, then slash in the password':
        'ss://aes-256-gcm:a@b/c@192.0.2.1:8388',
    'host in the password': 'ss://aes-256-gcm:a@192.0.2.9:81/b@192.0.2.1:80',
    'host with no port in the password':
        'ss://aes-256-gcm:pw@good.example.com/@192.0.2.9:81',
    'host after base64 user info':
        'ss://$userInfo@good.example.com/@192.0.2.9:81',
    'host after base64 with a slash':
        'ss://$slashed@192.0.2.1:80/@192.0.2.9:81',
    'at sign after the path': 'ss://aes-256-gcm:pw@192.0.2.1:80/@192.0.2.9:80',
    'host with no port before an at sign':
        'ss://good.example.com/@192.0.2.9:80',
    'legacy with escaped padding':
        'ss://${base64.encode(utf8.encode('aes-256-gcm:pw@192.0.2.1:8388x')).substring(0, 39)}%3D',
    'no password': 'ss://aes-256-gcm:@192.0.2.1:8388',
    'no method': 'ss://:pw@192.0.2.1:8388',
    'user info not base64': 'ss://nocolon@192.0.2.1:8388',
    'space in user info': 'ss://aes-256-gcm:a b@192.0.2.1:8388',
    'bad escape': 'ss://aes-256-gcm:a%zz@192.0.2.1:8388',
    'bad escape in the path': 'ss://$userInfo@192.0.2.1:8388/%zz',
    'no port': 'ss://$userInfo@192.0.2.1/',
    'unbracketed address that is none': 'ss://$userInfo@2001:db8:1:8388',
    'legacy unbracketed IPv6':
        'ss://${base64.encode(utf8.encode('aes-256-gcm:pw@2001:db8::1:8388'))}',
  };

  test('reads a Shadowsocks link in every form its format allows', () {
    for (final MapEntry(:key, :value) in read8388.entries) {
      expect(read(value), server, reason: key);
    }
    for (final MapEntry(:key, :value) in others.entries) {
      expect(read(value.$1), value.$2, reason: key);
    }
  });

  test('refuses what the core refuses of a Shadowsocks link', () {
    for (final MapEntry(:key, :value) in refused.entries) {
      expect(read(value), isNull, reason: key);
    }
  });

  test('keeps plugin options in the parsed Shadowsocks link', () {
    for (final link in [
      'ss://$userInfo@192.0.2.1:8388/?plugin=obfs-local%3Bobfs%3Dhttp#name',
      'ss://$userInfo@192.0.2.1:8388?plugin=v2ray-plugin;tls',
      'ss://$legacy?plugin=obfs-local',
      'ss://$userInfo@192.0.2.1:8388?plugin=&plugin=obfs-local',
      'ss://$userInfo@192.0.2.1:8388?plugin=unknown-plugin',
    ]) {
      final result = parseLink(link);
      expect(result, isA<LinkParsed>(), reason: link);
      expect((result as LinkParsed).server.rawLink, link);
    }
  });

  test('reads Hysteria endpoints without rewriting the engine input', () {
    for (final (link, endpoint, label) in [
      (
        'hysteria2://pw@192.0.2.1:443,20000-30000/#Hop',
        '192.0.2.1 443',
        'hysteria2',
      ),
      (
        'hy2://pw@[2001:db8::1]:20000-30000,443',
        '2001:db8::1 20000',
        'hysteria2',
      ),
      (
        'hysteria2://pw@192.0.2.1?mport=20000-30000',
        '192.0.2.1 443',
        'hysteria2',
      ),
      (
        'hysteria://192.0.2.1:36712?auth=pw&protocol=udp',
        '192.0.2.1 36712',
        'hysteria',
      ),
      ('hysteria://192.0.2.1?auth=pw', '192.0.2.1 443', 'hysteria'),
    ]) {
      expect(read(link), endpoint, reason: link);
      final server = (parseLink(link) as LinkParsed).server;
      expect(server.rawLink, link);
      expect(server.protocol.label, label);
    }
    expect(
      (parseLink('hysteria://192.0.2.1?auth=pw') as LinkParsed)
          .server
          .transport,
      'udp',
    );
    expect(read('hy2://pw@192.0.2.1:0,443'), isNull);
    expect(read('trojan://pw@192.0.2.1:443,8443'), isNull);
  });

  test('reads the standard and simple mieru sharing links', () {
    const simple =
        'mierus://alice:pw@192.0.2.1?profile=example'
        '&port=20000-20010&port=443&protocol=TCP&protocol=UDP#Example';
    const standard =
        'mieru://CigKBW90aGVyEgsKBWFsaWNlEgJwdxoSCgoxOTIuMC4yLjEw'
        'GgQIUBACCikKB2V4YW1wbGUSCwoFYWxpY2USAnB3GhEKCTE5Mi4wLjIuMRoECDUQAhIHZXhhbXBsZSAF';
    for (final (link, endpoint, name) in [
      (simple, '192.0.2.1 20000', 'Example'),
      (standard, '192.0.2.1 53', 'example'),
    ]) {
      expect(read(link), endpoint, reason: link);
      final server = (parseLink(link) as LinkParsed).server;
      expect(server.rawLink, link);
      expect(server.name, name, reason: link);
      expect(server.protocol.label, 'mieru');
      expect(server.transport, 'tcp');
    }
    expect(read('mieru://!broken'), isNull);
    expect(read('mierus://alice:pw@192.0.2.1?profile=example'), isNull);
  });

  test('mieru only takes a literal host from the protobuf', () {
    String link(String host) {
      final bytes = utf8.encode(host);
      final server = [18, bytes.length, ...bytes, 26, 4, 8, 53, 16, 2];
      final profile = [10, 1, 65, 26, server.length, ...server];
      final payload = base64.encode([
        10,
        profile.length,
        ...profile,
        18,
        1,
        65,
      ]);
      return 'mieru://$payload';
    }

    for (final host in [
      'a%0Ab%2Fc.example.com',
      'https://evil.example/ x',
      'one.example:443',
      'bad\nhost',
      'a@b',
      'a..b',
      'a b',
      'a/b',
      'a#b',
    ]) {
      expect(read(link(host)), isNull, reason: host);
    }
    for (final host in ['one.example.com', '192.0.2.1', '2001:db8::1']) {
      expect(read(link(host)), '$host 53');
    }
  });

  const twoServers =
      'mieru://CkQKA09uZRILCgVhbGljZRICcHcaFxIPb25lLmV4YW1wbGUuY29tGgQINRACGhcSD3R3by5leGFtcGxlLmNvbRoECDUQAhIDT25lIAU=';

  test(
    'each mieru server has its own importable link with the profile settings',
    () {
      final body = parseSubscriptionBody(twoServers);
      expect(body.failures, isEmpty);
      expect(body.servers.map((server) => server.host), [
        'one.example.com',
        'two.example.com',
      ]);
      expect(body.servers.map((server) => server.rawLink), [
        'mieru://CisKA09uZRILCgVhbGljZRICcHcaFxIPb25lLmV4YW1wbGUuY29tGgQINRACEgNPbmUgBQ==',
        'mieru://CisKA09uZRILCgVhbGljZRICcHcaFxIPdHdvLmV4YW1wbGUuY29tGgQINRACEgNPbmUgBQ==',
      ]);
      expect(
        (scannedImportFrom(twoServers) as IncomingConfigs).servers,
        body.servers,
      );
      expect(
        (receivedConfigFrom(twoServers) as IncomingConfigs).servers,
        body.servers,
      );
      for (final server in body.servers) {
        expect(read(server.rawLink), '${server.host} 53');
      }
    },
  );

  test('a bad second mieru host is counted beside the valid server', () {
    final bytes = base64.decode(twoServers.substring('mieru://'.length));
    final second = ascii
        .decode(bytes, allowInvalid: true)
        .indexOf('two.example.com');
    bytes[second] = 0x2f;
    final body = parseSubscriptionBody('mieru://${base64.encode(bytes)}');
    expect(body.servers.single.host, 'one.example.com');
    expect(body.failures.single, isA<MalformedLink>());
    expect(body.failures.single.entry, 'mieru://…');
  });

  test('names MASQUE as an unsupported proxy scheme', () {
    expect(unsupportedProxySchemes, contains('masque'));
    final failure = (parseLink('masque://example.com') as LinkFailed).failure;
    expect(
      failure,
      isA<UnsupportedScheme>().having(
        (failure) => failure.scheme,
        'scheme',
        'masque',
      ),
    );
  });

  test('subscription, QR and TV transfer read the same links', () {
    const links = [
      'hy2://pw@192.0.2.1:443,20000-30000#Hop',
      'hysteria://192.0.2.1:443?auth=pw&protocol=wechat-video#Video',
      'mierus://alice:pw@192.0.2.1?profile=example&port=443&protocol=TCP',
      'ss://aes-256-gcm:pw@192.0.2.1:8388?plugin=obfs-local%3Bobfs%3Dhttp',
    ];
    final body = parseSubscriptionBody(
      [...links, 'masque://192.0.2.1'].join('\n'),
    );
    expect(body.servers.map((server) => server.rawLink), links);
    expect((body.failures.single as UnsupportedScheme).scheme, 'masque');
    expect(body.servers[1].transport, 'wechat-video');
    for (final link in links) {
      final shared = incomingLinkFrom(serverShareLink(link));
      expect((shared as IncomingServer).server.rawLink, link);
      expect((scannedImportFrom(link) as IncomingServer).server.rawLink, link);
      expect((receivedConfigFrom(link) as IncomingServer).server.rawLink, link);
    }
  });

  test('a lone percent in a name costs no server, whatever the protocol', () {
    const uuid = 'b831381d-6324-4d53-ad4f-8cda48b30811';
    final key = '${'A' * 43}%3D';
    for (final link in [
      'vless://$uuid@192.0.2.1:443?security=tls',
      'trojan://pw@192.0.2.1',
      'vmess://$uuid@192.0.2.1:443',
      'ss://aes-256-gcm:pw@192.0.2.1:8388',
      'socks5://alice:pw@192.0.2.1:1080',
      'http://alice:pw@192.0.2.1:8080',
      'hysteria2://pw@192.0.2.1',
      'tuic://$uuid:pw@192.0.2.1',
      'anytls://pw@192.0.2.1',
      'wireguard://$key@192.0.2.1:51820?address=10.0.0.2&publickey=$key',
    ]) {
      expect(nameOf('$link#50%'), '50%', reason: link);
    }
  });

  test('reads a name as the core reports it', () {
    for (final base in [
      'ss://aes-256-gcm:pw@192.0.2.1:8388',
      'trojan://pw@192.0.2.1:443',
      'socks5://alice:pw@192.0.2.1:1080',
    ]) {
      for (final MapEntry(key: fragment, value: name)
          in {
            'A%20B+C': 'A B+C',
            'Paris+%2B+Lyon': 'Paris + Lyon',
            'Paris%25': 'Paris%',
            'Paris%25%20%': 'Paris% %',
            '%D0%9F%D0%B0%20\u0440': '\u041f\u0430 \u0440',
          }.entries) {
        expect(nameOf('$base#$fragment'), name, reason: '$base#$fragment');
      }
    }
  });

  test('takes a Trojan or Hysteria2 link without a port as 443', () {
    for (final link in [
      'trojan://pw@192.0.2.1?sni=example.com',
      'trojan://pw@192.0.2.1:',
      'hysteria2://pw@192.0.2.1?sni=example.com',
      'hy2://pw@192.0.2.1/',
      'anytls://pw@192.0.2.1',
    ]) {
      expect(read(link), '192.0.2.1 443', reason: link);
    }
    expect(read('trojan://pw@[2001:db8::1]/#n'), '2001:db8::1 443');
    expect(read('trojan://pw@192.0.2.1:0'), isNull);
    expect(
      read('vless://00000000-0000-4000-8000-000000000000@192.0.2.1'),
      isNull,
    );
  });

  test('refuses a Trojan or VLESS link with no credential', () {
    for (final link in [
      'trojan://192.0.2.1:443',
      'trojan://192.0.2.1',
      'trojan://@192.0.2.1:443',
      'trojan://:pw@192.0.2.1:443',
      'vless://192.0.2.1:443',
      'vless://@192.0.2.1:443',
    ]) {
      expect(read(link), isNull, reason: link);
    }
    // Hysteria2 may go without a password.
    expect(read('hy2://192.0.2.1'), '192.0.2.1 443');
  });
}
