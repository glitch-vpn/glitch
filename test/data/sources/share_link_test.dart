// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:collection';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/share_link_server.dart';
import 'package:glitch/data/sources/subscription_body.dart';
import 'package:glitch/data/vpn/server_transport_names.dart';

import '../../support/base64_text.dart';
import '../../support/fixtures.dart';

String _xhttpLink(String extra) =>
    'vless://id@h.test:1?security=reality&type=xhttp&sni=site.example'
    '&extra=${Uri.encodeComponent(extra)}';

void main() {
  group('the certificate check', () {
    bool skips(ServerProtocol protocol, String link) =>
        skipsCertificateCheck(protocol, link);

    test('is off by every spelling a TLS converter reads', () {
      for (final spelling in ['insecure', 'allowInsecure', 'allow_insecure']) {
        for (final value in ['1', 'true', 'TRUE', '%201%20']) {
          for (final (protocol, link) in [
            (ServerProtocol.hysteria, 'hysteria://h:443?$spelling=$value'),
            (ServerProtocol.hysteria2, 'hy2://p@h:443?$spelling=$value'),
            (ServerProtocol.tuic, 'tuic://id:p@h:443?$spelling=$value'),
            (ServerProtocol.anytls, 'anytls://p@h:443?$spelling=$value'),
            (
              ServerProtocol.vless,
              'vless://id@h:443?security=tls&$spelling=$value',
            ),
            (ServerProtocol.trojan, 'trojan://p@h:443?$spelling=$value'),
            (
              ServerProtocol.vmess,
              'vmess://id@h:443?security=TLS&$spelling=$value',
            ),
          ]) {
            expect(skips(protocol, link), isTrue, reason: link);
          }
        }
      }
    });

    test('Hysteria stays verified without a bypass or with a pin or name', () {
      for (final query in [
        'insecure=0',
        'Insecure=1',
        'insecure=1&pinSHA256=ab',
        'insecure=1&pcs=ab',
        'insecure=1&hpkp=ab',
        'insecure=1&vcn=example.com',
      ]) {
        expect(
          skips(ServerProtocol.hysteria, 'hysteria://h:443?$query'),
          isFalse,
        );
        expect(
          skips(ServerProtocol.hysteria2, 'hy2://p@h:443?$query'),
          isFalse,
        );
      }
    });

    test('is read from the base64 JSON form of VMess', () {
      String link(Map<String, Object?> fields) =>
          'vmess://${base64.encode(utf8.encode(jsonEncode({'add': 'h', 'port': '443', 'id': 'id', ...fields})))}';

      for (final insecure in ['1', 1, 'true']) {
        expect(
          skips(
            ServerProtocol.vmess,
            link({'tls': 'tls', 'insecure': insecure}),
          ),
          isTrue,
          reason: '$insecure',
        );
      }
      expect(
        skips(ServerProtocol.vmess, link({'insecure': '1'})),
        isFalse,
        reason: 'no TLS',
      );
      expect(
        skips(ServerProtocol.vmess, link({'tls': 'tls', 'allowInsecure': '1'})),
        isFalse,
        reason: 'a field no reader takes',
      );
    });

    test('stands where the link pins or names the certificate', () {
      for (final (protocol, link) in [
        (ServerProtocol.hysteria2, 'hy2://p@h:443?insecure=1&pinSHA256=ab'),
        (ServerProtocol.tuic, 'tuic://id:p@h:443?insecure=1&pcs=ab'),
        (ServerProtocol.anytls, 'anytls://p@h:443?insecure=1&hpkp=ab'),
        (ServerProtocol.trojan, 'trojan://p@h:443?insecure=1&vcn=a.example'),
      ]) {
        expect(skips(protocol, link), isFalse, reason: link);
      }
    });

    test('is off for TUIC without SNI, unless the link pins or names one', () {
      for (final value in ['1', 'TRUE', '%201%20']) {
        final link = 'tuic://id:p@h:443?disable_sni=$value';
        expect(skips(ServerProtocol.tuic, link), isTrue, reason: link);
      }
      for (final query in [
        'disable_sni=0',
        'disable_sni=1&pcs=ab',
        'disable_sni=1&vcn=a.example',
      ]) {
        final link = 'tuic://id:p@h:443?$query';
        expect(skips(ServerProtocol.tuic, link), isFalse, reason: link);
      }
      expect(
        skips(ServerProtocol.anytls, 'anytls://p@h:443?disable_sni=1'),
        isFalse,
      );
    });

    test('is read from a Clash subscription', () {
      final body = parseSubscriptionBody('''
proxies:
  - {name: skip, type: hysteria2, server: h, port: 443, password: p,
     skip-cert-verify: true}
  - {name: no-sni, type: tuic, server: h, port: 443, uuid: id, password: p,
     disable-sni: true}
  - {name: no-sni-pinned, type: tuic, server: h, port: 443, uuid: id,
     password: p, disable-sni: true, fingerprint: ab}
  - {name: checked, type: tuic, server: h, port: 443, uuid: id, password: p}
''');

      expect(
        {
          for (final server in body.servers)
            server.name: skips(server.protocol, server.rawLink),
        },
        {
          'skip': true,
          'no-sni': true,
          'no-sni-pinned': false,
          'checked': false,
        },
      );
    });

    test('has nothing to skip without TLS, and REALITY has its own', () {
      for (final (protocol, link) in [
        (ServerProtocol.vless, 'vless://id@h:443?insecure=1'),
        (ServerProtocol.vless, 'vless://id@h:443?security=reality&insecure=1'),
        (ServerProtocol.trojan, 'trojan://p@h:443?security=reality&insecure=1'),
        (ServerProtocol.shadowsocks, 'ss://x@h:1?insecure=1'),
        (ServerProtocol.wireguard, 'wg://k@h:1?insecure=1'),
      ]) {
        expect(skips(protocol, link), isFalse, reason: link);
      }
    });
  });

  group('wireguard links', () {
    test('read the v2rayNG spelling, key in the userinfo', () {
      final server = parsedServer(
        wireguardLink(query: '&mtu=1280&reserved=0,0,0', fragment: '#Berlin+1'),
      );

      expect(server.protocol, ServerProtocol.wireguard);
      expect(server.host, 'wg.example.com');
      expect(server.port, 51820);
      expect(server.name, 'Berlin 1');
    });

    test('read the wg:// scheme and the v2rayN spelling', () {
      final server = parsedServer(
        wireguardLink(scheme: 'WG', query: '&dns=1.1.1.1'),
      );

      expect(server.protocol, ServerProtocol.wireguard);
      expect(server.name, 'wg.example.com:51820');
    });

    test('read the Hiddify spelling, key in the query', () {
      final server = parsedServer(
        'wg://wg.example.com:51820?pk=${Uri.encodeComponent(wireguardPrivateKey)}'
        '&pub=${Uri.encodeComponent(wireguardPublicKey)}&localaddress=10.0.0.2/32'
        '&allowedips=0.0.0.0/0&keepalive=25',
      );

      expect(server.protocol, ServerProtocol.wireguard);
    });

    test('read an address with an IPv6 zone and a prefixed one', () {
      expect(
        parseLink(
          wireguardLink(query: '').replaceFirst(
            'address=10.0.0.2',
            'address=fe80::1%25eth0,fd00::2/64,10.0.0.2/32',
          ),
        ),
        isA<LinkParsed>(),
      );
      expect(
        parseLink(
          wireguardLink().replaceFirst(
            'address=10.0.0.2',
            'address=fd00::2%25eth0/64',
          ),
        ),
        isA<LinkFailed>(),
      );
    });

    test('any AmneziaWG key makes the link AmneziaWG', () {
      expect(
        parsedServer(wireguardLink(query: '&jc=4&jmin=10')).protocol,
        ServerProtocol.amneziaWg,
      );
      expect(
        parsedServer(wireguardLink(query: '&i1=%3Cb+0x01%3E')).protocol,
        ServerProtocol.amneziaWg,
      );
    });

    test('read a key with a slash written unescaped', () {
      final key = base64.encode(List.filled(32, 0xfb));
      expect(key, contains('/'));

      final server = parsedServer(wireguardLink(userInfo: key));

      expect(server.host, 'wg.example.com');
    });

    test('refuse a link the core cannot build', () {
      for (final link in [
        wireguardLink(userInfo: 'not-a-key'),
        'wireguard://${Uri.encodeComponent(wireguardPrivateKey)}@wg.example.com:51820',
        wireguardLink(query: '&mtu=0'),
        wireguardLink(query: '&reserved=1,2'),
        wireguardLink(query: '&keepalive=9-3'),
        wireguardLink().replaceFirst('address=10.0.0.2', 'address=ten'),
        wireguardLink(userInfo: 'good/@evil.example.com:51820'),
        '${wireguardLink()}%0A',
      ]) {
        expect(parseLink(link), isA<LinkFailed>(), reason: link);
      }
      expect(
        parseFailureOf(
          'wireguard://${Uri.encodeComponent(wireguardPrivateKey)}@wg.example.com'
          '?publickey=${Uri.encodeComponent(wireguardPublicKey)}',
        ),
        isA<MissingEndpoint>(),
      );
    });

    test('name only the scheme in a failure', () {
      final failure = parseFailureOf(wireguardLink(userInfo: 'secret'));

      expect(failure.entry, 'wireguard://…');
    });
  });

  group('socks links', () {
    test('read each scheme with a plain login', () {
      for (final scheme in ['socks', 'socks5', 'SOCKS5H']) {
        final server = parsedServer('$scheme://user:pass@s.example.com:1080#S');

        expect(server.protocol, ServerProtocol.socks, reason: scheme);
        expect(server.host, 's.example.com');
        expect(server.port, 1080);
        expect(server.name, 'S');
      }
    });

    test('read a base64 login, and one that holds a slash', () {
      expect(
        parsedServer(
          'socks5://${base64Url.encode(utf8.encode('user:pass'))}@s.example.com:1080',
        ).protocol,
        ServerProtocol.socks,
      );
      final withSlash = base64.encode(utf8.encode('a:b???'));
      expect(withSlash, contains('/'));
      final server = parsedServer('socks://$withSlash@s.example.com:1080');
      expect(server.host, 's.example.com');
    });

    test('read a link with no login', () {
      expect(parsedServer('socks5://s.example.com:1080').port, 1080);
    });

    test('refuse SOCKS4 as an unsupported scheme', () {
      for (final scheme in ['socks4', 'socks4a']) {
        final failure = parseFailureOf('$scheme://s.example.com:1080');

        expect(failure, isA<UnsupportedScheme>());
        expect(unsupportedProxySchemes, contains(scheme));
      }
      expect(unsupportedProxySchemes, isNot(contains('socks5')));
      expect(unsupportedProxySchemes, isNot(contains('wg')));
    });

    test('refuse a link with no port or an unreadable login', () {
      expect(parseFailureOf('socks5://s.example.com'), isA<MissingEndpoint>());
      expect(
        parseFailureOf('socks5://nocolon@s.example.com:1080'),
        isA<MalformedLink>(),
      );
    });
  });

  group('http proxy links', () {
    test('read http and https with a login and a name', () {
      final plain = parsedServer('http://alice:x@h.example.com:8080#Proxy');
      final tls = parsedServer(
        'https://alice:x@h.example.com:8443?sni=h.example.com&pcs=ab12#Secure',
      );

      expect(plain.protocol, ServerProtocol.http);
      expect(plain.name, 'Proxy');
      expect(tls.protocol, ServerProtocol.http);
      expect(tls.port, 8443);
    });

    test('refuse an https proxy that skips verification', () {
      for (final key in ['insecure', 'allowInsecure', 'allow_insecure']) {
        final failure = parseFailureOf('https://a:b@h.example.com:8443?$key=1');

        expect(failure, isA<MalformedLink>(), reason: key);
        expect(failure.entry, 'https://…');
      }
    });

    test('refuse an authority that reads two ways', () {
      expect(
        parseLink('http://alice:x@good.example:8080/@evil.example:8080'),
        isA<LinkFailed>(),
      );
      expect(parseLink('http://goodexample/@evil:8080'), isA<LinkFailed>());
      expect(
        parseLink('socks5://alice:x@good.example:1080/@evil.example:1080'),
        isA<LinkFailed>(),
      );
    });

    test('read a base64 login that holds a slash', () {
      final login = base64.encode(utf8.encode('a:b???'));
      expect(login, contains('/'));

      final server = parsedServer('http://$login@h.example.com:8080');

      expect(server.host, 'h.example.com');
      expect(server.port, 8080);
    });

    test('leave a page and any other shape of http(s) text unread', () {
      for (final link in [
        'http://portal.example.com/login',
        'http://h.example.com',
        'http://h.example.com:8080/sub/token',
        'https://h.example.com:443/?token=1',
        'http://h.example.com:8080?x=1',
      ]) {
        final failure = parseFailureOf(link);

        expect(failure, isA<UnsupportedScheme>(), reason: link);
        expect(
          (failure as UnsupportedScheme).scheme,
          isNot(isIn(unsupportedProxySchemes)),
        );
      }
    });
  });

  group('an http(s) line in a subscription body', () {
    const proxy = 'http://alice:x@h.example.com:8080#Proxy';

    test('is held for a signed body', () {
      final body = parseSubscriptionBody(
        '#profile-title: Signed\n$oneServerLink\n$proxy',
      );

      expect(body.servers, hasLength(2));
      expect(body.signedOnly.single.protocol, ServerProtocol.http);
    });

    test('is an unreadable line once the body is not vouched for', () {
      final body = withoutSignedOnlyServers(
        parseSubscriptionBody('$oneServerLink\n$proxy'),
      );

      expect(body.servers.map((server) => server.protocol), [
        ServerProtocol.vless,
      ]);
      expect(body.failures.single, isA<UnsupportedScheme>());
      expect(body.failures.single.entry, 'http://…');
    });

    test('is dropped at a cost that grows with the body, not its square', () {
      const lines = 1000;
      final read = parseSubscriptionBody(
        [for (var index = 0; index < lines; index++) 'http://h$index.example:1']
            .join('\n'),
      );
      final signedOnly = _CountedReads(read.signedOnly);

      final body = withoutSignedOnlyServers((
        servers: read.servers,
        failures: read.failures,
        metadata: read.metadata,
        signedOnly: signedOnly,
        placeholders: const [],
      ));

      expect(body.servers, isEmpty);
      expect(body.failures, hasLength(lines));
      expect(signedOnly.reads, lessThanOrEqualTo(4 * lines));
    });

    test('a captive portal page is no server', () {
      final body = withoutSignedOnlyServers(
        parseSubscriptionBody('http://192.0.2.1:8080'),
      );

      expect(body.servers, isEmpty);
      expect(body.failures.single, isA<UnsupportedScheme>());
    });
  });

  group('a pasted http(s) line', () {
    test('is a subscription address when it names no login and no name', () {
      for (final link in [
        'https://panel.example.com/sub/token',
        'http://h.example.com:8080',
        'https://h.example.com:443/',
      ]) {
        expect(
          importedLinkFrom(link),
          isA<ImportedSubscription>(),
          reason: link,
        );
        expect(parseConfigBlob(link).servers, isEmpty, reason: link);
      }
    });

    test('is a server with a login or a name', () {
      for (final link in [
        'http://user:pass@h.example.com:8080#n',
        'http://user:pass@h.example.com:8080',
        'https://h.example.com:443#Name',
      ]) {
        expect(importedLinkFrom(link), isA<ImportedConfigs>(), reason: link);
        expect(parseConfigBlob(link).servers, hasLength(1), reason: link);
      }
    });
  });

  group('a clash document', () {
    test('reads socks5 and http proxies', () {
      final result = parseConfigBlob('''
proxies:
  - name: Socks
    type: socks5
    server: s.example.com
    port: 1080
    username: u
    password: p
  - name: Plain
    type: http
    server: h.example.com
    port: 8080
  - name: Secure
    type: http
    server: t.example.com
    port: 8443
    tls: true
    sni: t.example.com
''');

      expect(result.servers.map((server) => server.protocol), [
        ServerProtocol.socks,
        ServerProtocol.http,
        ServerProtocol.http,
      ]);
      expect(result.servers.map((server) => server.name), [
        'Socks',
        'Plain',
        'Secure',
      ]);
      expect(result.servers.map((server) => server.isUnencrypted), [
        true,
        true,
        false,
      ]);
    });

    test('refuses an https proxy that skips verification', () {
      final result = parseConfigBlob('''
proxies:
  - name: Loose
    type: http
    server: t.example.com
    port: 8443
    tls: true
    skip-cert-verify: true
''');

      expect(result.servers, isEmpty);
      expect(result.failures.single, isA<MalformedLink>());
    });

    test('keeps the reserved bytes of a wireguard proxy', () {
      final result = parseConfigBlob('''
proxies:
  - name: Warp
    type: wireguard
    server: w.example.com
    port: 2408
    private-key: $wireguardPrivateKey
    public-key: $wireguardPublicKey
    ip: 172.16.0.2
    reserved: [1, 2, 3]
''');

      final link = result.servers.single.rawLink;
      final ini = utf8.decode(
        base64Url.decode(
          base64Url.normalize(link.substring('awg://'.length).split('#').first),
        ),
      );
      expect(ini, contains('Reserved = 1,2,3'));
    });
  });

  group('a host Go cannot split', () {
    test('is refused when an unbracketed host holds a bracket', () {
      for (final link in [
        'socks://x]:1080',
        'socks://]:1080',
        'http://u:p@x]:8080#n',
        'wg://${Uri.encodeComponent(wireguardPrivateKey)}@good]:51820'
            '?publickey=${Uri.encodeComponent(wireguardPublicKey)}'
            '&address=10.0.0.2',
      ]) {
        expect(parseLink(link), isA<LinkFailed>(), reason: link);
      }
    });

    test('is a page, not a broken proxy, when it is an http(s) address', () {
      for (final link in [
        'https://t.me/@support_bot',
        'https://mastodon.example/@provider',
        'https://pay.example.com:abc/',
        'http://alice:x@good.example:8080/@evil.example:8080',
      ]) {
        expect(parseFailureOf(link), isA<UnsupportedScheme>(), reason: link);
      }
    });
  });

  group('a login written as base64', () {
    test('is refused when it decodes to a control character', () {
      for (final link in [
        'socks://YToK@good.example.com:80',
        'http://YToB@good.example.com:80',
      ]) {
        expect(parseLink(link), isA<LinkFailed>(), reason: link);
      }
    });
  });

  group('reserved bytes', () {
    String clash(String reserved) => '''
proxies:
  - name: Warp
    type: wireguard
    server: w.example.com
    port: 2408
    private-key: $wireguardPrivateKey
    public-key: $wireguardPublicKey
    ip: 172.16.0.2
    reserved: $reserved
''';

    test('of a clash wireguard proxy are refused when unreadable', () {
      for (final reserved in ['[1, 2, 300]', '[1, 2]', '"zz"']) {
        final result = parseConfigBlob(clash(reserved));

        expect(result.servers, isEmpty, reason: reserved);
        expect(result.failures.single, isA<MalformedLink>());
      }
      expect(parseConfigBlob(clash('[1, 2, 3]')).servers, hasLength(1));
    });
  });

  group('a clash http proxy', () {
    const document = '''
proxies:
  - name: Plain
    type: http
    server: h.example.com
    port: 8080
  - name: Socks
    type: socks5
    server: s.example.com
    port: 1080
''';

    test('counts only in a body a provider vouched for', () {
      final body = parseSubscriptionBody(document);

      expect(body.servers, hasLength(2));
      final unsigned = withoutSignedOnlyServers(body);
      expect(unsigned.servers.map((server) => server.protocol), [
        ServerProtocol.socks,
      ]);
      expect(unsigned.failures.single, isA<UnsupportedScheme>());
    });
  });

  group('an unencrypted proxy', () {
    test('is a socks or plain http link', () {
      expect(parsedServer('socks5://s.example.com:1080').isUnencrypted, isTrue);
      expect(
        parsedServer('http://a:b@h.example.com:8080').isUnencrypted,
        isTrue,
      );
    });

    test('is not an https proxy or WireGuard', () {
      expect(
        parsedServer('https://a:b@h.example.com:8443').isUnencrypted,
        isFalse,
      );
      expect(parsedServer(wireguardLink()).isUnencrypted, isFalse);
    });
  });

  group('past the kill switch', () {
    void expectCarried(String link, bool isCarried) {
      final server = parsedServer(link);
      expect(
        carriesPastKillSwitch(server.protocol, server.rawLink),
        isCarried,
        reason: link,
      );
    }

    String document(String engine, String json) =>
        '$engine://${base64Url.encode(utf8.encode(json)).replaceAll('=', '')}';

    test('no server carries that shows on the way whom a connection is '
        'for', () {
      for (final (link, isCarried) in [
        ('socks5://u:p@h.test:1080', false),
        ('http://u:p@h.test:8080', false),
        ('https://u:p@h.test:8443', true),
        ('vless://id@h.test:443?type=ws', false),
        ('vless://id@h.test:443?security=tls&sni=a.test', true),
        ('ss://YWVzLTI1Ni1nY206cHc=@h.test:443#a', true),
        ('ss://bm9uZTpwdw==@h.test:443#a', false),
        ('ss://none:pw@h.test:443', false),
        ('ss://${base64.encode(utf8.encode('none:pw@h.test:443'))}', false),
        ('ss://${base64.encode(utf8.encode('none@h.test:443'))}', false),
        ('trojan://pw@h.test:443?sni=a.test', true),
        ('hysteria2://pw@h.test:443?sni=a.test', true),
      ]) {
        expectCarried(link, isCarried);
      }
      for (final cipher in ['none', 'aes-256-cfb']) {
        final server =
            parseSubscriptionBody('''
proxies:
  - {name: a, type: ssr, server: h.test, port: 443, cipher: $cipher, password: pw, obfs: plain, protocol: origin}
''').servers.single;
        expect(
          carriesPastKillSwitch(server.protocol, server.rawLink),
          cipher != 'none',
          reason: cipher,
        );
      }
    });

    for (final (ech, isCarried) in [
      ('', true),
      ('false', true),
      ('AEX+DQBBAAAgACA=', true),
      ('any-name.test+udp://192.168.1.1:53', false),
      ('udp://192.0.2.1:53', false),
      ('any-name.test+https://dns.test/dns-query', false),
      ('1', false),
      ('True', false),
    ]) {
      test(
        'ECH «$ech» ${isCarried ? 'needs no lookup' : 'needs a lookup and '
                'does not carry'}, wherever a link says it',
        () {
          final written = Uri.encodeQueryComponent(ech);
          expectCarried(
            'vless://id@h.test:443?security=tls&ech=$written',
            isCarried,
          );
          expectCarried('trojan://pw@h.test:443?ech=$written', isCarried);
          expectCarried('hysteria2://pw@h.test:443?ech=$written', isCarried);
          expectCarried(
            'vmess://${base64.encode(utf8.encode(jsonEncode({'v': '2', 'ps': 'a', 'add': 'h.test', 'port': 443, 'id': 'id', 'net': 'tcp', 'tls': 'tls', 'ech': ech})))}',
            isCarried,
          );
          final extra = Uri.encodeQueryComponent(
            jsonEncode({
              'downloadSettings': {
                'address': 'h.test',
                'port': 443,
                'network': 'xhttp',
                'security': 'tls',
                'tlsSettings': {'EchConfigList': ech},
              },
            }),
          );
          expectCarried(
            'vless://id@h.test:443?security=tls&type=xhttp&extra=$extra',
            isCarried,
          );
          expectCarried(
            document(
              'xray',
              '[{"protocol":"trojan","settings":{"servers":[{"address":"h.test","password":"pw","port":443}]},'
                  '"streamSettings":{"network":"tcp","security":"tls","tlsSettings":{"echConfigList":${jsonEncode(ech)}}}}]',
            ),
            isCarried,
          );
        },
      );
    }

    String vmessJson(Map<String, Object?> fields) =>
        'vmess://${base64.encode(utf8.encode(jsonEncode({'v': '2', 'ps': 'a', 'add': 'h.test', 'port': 443, 'id': 'id', 'aid': 0, 'scy': 'auto', 'net': 'xhttp', 'type': 'auto', 'tls': 'tls', 'sni': 'a.test', ...fields})))}';

    for (final (form, fieldsWith) in [
      (
        'an object in extra',
        (Object download) => {
          'extra': {'downloadSettings': download},
        },
      ),
      (
        'text in extra',
        (Object download) => {
          'extra': jsonEncode({'downloadSettings': download}),
        },
      ),
      (
        'a field of its own',
        (Object download) => {'downloadSettings': download},
      ),
    ]) {
      test('a VMess download written as $form carries unless it has its ECH '
          'key looked up', () {
        for (final (ech, isCarried) in [
          (null, true),
          ('AEX+DQBBAAAgACA=', true),
          ('any-name.test+udp://192.168.1.1:53', false),
        ]) {
          expectCarried(
            vmessJson(
              fieldsWith({
                'address': 'd.test',
                'port': 443,
                'network': 'xhttp',
                'security': 'tls',
                'tlsSettings': {'serverName': 'd.test', 'echConfigList': ech},
              }),
            ),
            isCarried,
          );
        }
      });
    }

    test('a link of any form with a setting that is not known does not '
        'carry', () {
      const key = 'AQIDBAUGBwgJCgsMDQ4PEBESExQVFhcYGRobHB0eHyA=';
      String config(String line) =>
          '[Interface]\nPrivateKey = $key\nAddress = 10.0.0.2/32\nDNS = 10.0.0.1\n$line\n'
          '[Peer]\nPublicKey = $key\nAllowedIPs = 0.0.0.0/0\nEndpoint = h.test:51820';
      String awg(String line) =>
          'awg://${base64Url.encode(utf8.encode(config(line))).replaceAll('=', '')}';
      String extra(String field) => Uri.encodeQueryComponent(
        '{"xPaddingBytes":"100-1000","headers":{"X-Any":"a"},"xmux":{$field}}',
      );

      for (final (known, unknown) in [
        for (final link in [
          'vless://id@h.test:443?security=reality&type=tcp&flow=xtls-rprx-vision&pbk=k&sid=1&spx=%2F&fp=chrome&sni=a.test',
          'vmess://id@h.test:443?security=tls&type=ws&host=a.test&path=%2F',
          'trojan://pw@h.test:443?security=tls&type=grpc&serviceName=s',
          'ss://YWVzLTI1Ni1nY206cHc=@h.test:443?plugin=obfs-local%3Bobfs%3Dhttp%3Bobfs-host%3Da.test',
          'hysteria2://pw@h.test:443?obfs=salamander&obfs-password=p&mport=1-9',
          'tuic://id:pw@h.test:443?congestion_control=bbr&alpn=h3',
          'anytls://pw@h.test:443?sni=a.test&insecure=0',
          wireguardLink(query: '&dns=10.0.0.1&mtu=1280&jc=4'),
        ])
          (link, '$link&new-setting=1'),
        (
          'ss://YWVzLTI1Ni1nY206cHc=@h.test:443?plugin=v2ray-plugin%3Btls',
          'ss://YWVzLTI1Ni1nY206cHc=@h.test:443?plugin=v2ray-plugin%3Btls%3Bnew%3D1',
        ),
        (vmessJson({}), vmessJson({'new-setting': 1})),
        (
          'vless://id@h.test:443?security=tls&type=xhttp&extra=${extra('"maxConnections":1')}',
          'vless://id@h.test:443?security=tls&type=xhttp&extra=${extra('"new":1')}',
        ),
        (
          'vless://id@h.test:443?security=tls&fm=${Uri.encodeQueryComponent('{"tcp":[{"type":"fragment","settings":{"packets":"tlshello"}}]}')}',
          'vless://id@h.test:443?security=tls&fm=${Uri.encodeQueryComponent('{"udp":[{"type":"xdns","settings":{"resolvers":["192.0.2.1"]}}]}')}',
        ),
        (awg('Jc = 4'), awg('New = 1')),
        (config('MTU = 1280'), config('New = 1')),
        for (final (engine, server) in [
          (
            'mihomo',
            '"password":"pw","port":443,"server":"h.test","type":"trojan"',
          ),
          (
            'xray',
            '"protocol":"trojan","settings":{"address":"h.test","password":"pw","port":443},'
                '"streamSettings":{"network":"tcp","security":"tls"}',
          ),
        ])
          (
            document(engine, '[{$server}]'),
            document(engine, '[{"new":1,$server}]'),
          ),
      ]) {
        expectCarried(known, true);
        expectCarried(unknown, false);
      }
    });

    test('a mihomo document the core refuses does not carry', () {
      for (final (options, isCarried) in [
        ('', true),
        ('"dns":["192.0.2.1"],', false),
        (
          '"realm-opts":{"enable":true,"server-url":"https://realm.test"},',
          false,
        ),
      ]) {
        expectCarried(
          document(
            'mihomo',
            '[{$options"password":"pw","port":443,"server":"h.test","type":"hysteria2"}]',
          ),
          isCarried,
        );
      }
    });

    test('a field said twice hides no lookup', () {
      final extra = Uri.encodeQueryComponent(
        '{"downloadSettings":{"address":"h.test","port":443,"network":"xhttp",'
        '"security":"tls","tlsSettings":{"echConfigList":"udp://192.0.2.1"},'
        '"tlsSettings":{}}}',
      );
      expectCarried(
        'vless://id@h.test:443?security=tls&type=xhttp&extra=$extra',
        false,
      );
    });

    group('of an extra that reads otherwise once decoded', () {
      const download =
          '"downloadSettings":{"address":"d.test","port":443,"network":"xhttp",'
          '"security":"tls",'
          '"tlsSettings":{"echConfigList":"any-name.test%2Budp://192.0.2.1:53"}}';

      void expectAsked(String extra) => expectCarried(
        'vless://id@h.test:443?security=tls&type=xhttp'
        '&extra=${Uri.encodeQueryComponent(extra)}',
        false,
      );

      test('the text as it stands counts, which the core takes first', () {
        expectAsked(
          '{"headers":{"a":"%22,%22z%22:{%22y%22:%22"},$download,'
          '"x":"%22},%22path%22:%22"}',
        );
      });

      test('the decoded one counts where Go does not read the text', () {
        final hidden = download.replaceAll('"', '%22');
        expectAsked(
          r'{"headers":{"n":"\%75002D",'
          '"s":"%22},$hidden,%22x%22:{%22y%22:%22"}}',
        );
      });
    });

    test('what the core ignores, and the size of a packet, carry', () {
      for (final link in [
        'hysteria2://pw@h.test:443?hiddify=1&sni=a.test&fastopen=0',
        'hysteria2://pw@h.test:443?obfs=gecko&obfs-password=p&minPacketSize=512&maxPacketSize=1200',
        'tuic://id:pw@h.test:443?sni=a.test&reduce_rtt=1',
        'ss://YWVzLTI1Ni1nY206cHc=@h.test:443?outline=1&prefix=%16%03',
        'vless://id@h.test:443?security=tls&type=xhttp&extra=${Uri.encodeQueryComponent('{"scMaxConcurrentPosts":100}')}',
        vmessJson({'verify_cert': true, 'class': 1}),
        document(
          'xray',
          '[{"protocol":"trojan","settings":{"address":"h.test","password":"pw","port":443},'
              '"streamSettings":{"network":"xhttp","security":"tls","sockopt":{"tcpNoDelay":true},'
              '"xhttpSettings":{"path":"/","scMaxConcurrentPosts":100}}}]',
        ),
      ]) {
        expectCarried(link, true);
      }
    });

    test('a mihomo document that has its ECH key looked up does not '
        'carry', () {
      for (final (options, isCarried) in [
        for (final written in ['true', '"1"', '"t"', '1.0', '[true]'])
          ('{"enable":$written}', false),
        ('{"enable":true,"config":""}', false),
        ('{"enable":true,"config":"AEX+DQBBAAAgACA="}', true),
        ('{"enable":false}', true),
        ('{}', true),
      ]) {
        expectCarried(
          document(
            'mihomo',
            '[{"ech-opts":$options,"password":"pw","port":443,"server":"h.test","type":"trojan"}]',
          ),
          isCarried,
        );
      }
    });

    test('an Xray document with WireGuard does not carry, a WireGuard link '
        'does', () {
      const key = 'AQIDBAUGBwgJCgsMDQ4PEBESExQVFhcYGRobHB0eHyA=';
      expectCarried(
        document(
          'xray',
          '[{"protocol":"wireguard","settings":{"address":["10.0.0.2/32"],'
              '"peers":[{"endpoint":"192.0.2.1:51820","publicKey":"$key"}],"secretKey":"$key"}}]',
        ),
        false,
      );
      expectCarried(wireguardLink(), true);
    });
  });

  group('link security', () {
    test('REALITY is said on a transport that has it', () {
      for (final (link, security, plain, skipped) in [
        ('vless://id@h.test:1?security=reality&type=ws', null, true, false),
        (
          'vless://id@h.test:1?security=reality&type=httpupgrade',
          null,
          true,
          false,
        ),
        (
          'vless://id@h.test:1?security=reality&type=h2',
          'reality',
          false,
          false,
        ),
        ('vmess://id@h.test:1?security=reality&type=ws', null, false, false),
        (
          'trojan://p@h.test:1?security=reality&type=ws&insecure=1',
          'tls',
          false,
          true,
        ),
      ]) {
        final server = parsedServer('$link&sni=site.example');
        expect(
          (
            server.security,
            server.isUnencrypted,
            skipsCertificateCheck(server.protocol, server.rawLink),
          ),
          (security, plain, skipped),
          reason: link,
        );
        expect(
          serverTransportNames(
            server.rawLink,
            address: server.host,
          ).hosts.contains('site.example'),
          security != 'reality',
          reason: link,
        );
      }
    });

    group('an XHTTP download over its own connection', () {
      const main =
          '"security":"reality","realitySettings":{"publicKey":"k","serverName":"site.example"}';
      for (final (download, security, plain, skipped, isHidden) in [
        ('"address":"d.test"', null, true, false, true),
        ('"security":"none"', null, true, false, true),
        ('"security":"none","Security":"tls"', null, true, false, true),
        ('"security":"tls"', 'reality', false, false, true),
        (
          '"security":"tls","tlsSettings":{"allowInsecure":true}',
          'reality',
          false,
          true,
          true,
        ),
        ('"security":"reality"', 'reality', false, false, false),
      ]) {
        final settings =
            '{"downloadSettings":{"network":"xhttp",$download,'
            '"xhttpSettings":{"host":"d.test"},'
            '"realitySettings":{"serverName":"down.example"}}}';
        String document(String xhttp) =>
            'xray://${base64Url.encode(utf8.encode('[{"protocol":"vless",'
            '"settings":{"address":"h.test","port":1,"encryption":"none"},'
            '"streamSettings":{"network":"xhttp",$main,"xhttpSettings":${xhttp.replaceFirst('{', '{"host":"h.test",')}}}]')).replaceAll('=', '')}';
        final links = {
          'a link': _xhttpLink(settings),
          'a link encoded twice': _xhttpLink(Uri.encodeComponent(settings)),
          'a link with an extra inside': _xhttpLink(
            settings.replaceFirst('{', '{"extra":{},'),
          ),
          if (!download.contains('Security')) ...{
            'a document': document(settings),
            'a document with extra': document('{"extra":$settings}'),
            'a document whose extra counts': document(
              '{"extra":$settings,'
              '"downloadSettings":{"network":"xhttp","security":"tls"}}',
            ),
          },
        };
        for (final MapEntry(key: form, value: link) in links.entries) {
          test('$form: $download', () {
            final server = parsedServer(link);
            expect(
              (
                server.security,
                server.isUnencrypted,
                skipsCertificateCheck(server.protocol, link),
              ),
              (security, plain, skipped),
            );
            final hosts =
                serverTransportNames(link, address: server.host).hosts;
            expect(hosts, isNot(contains('site.example')));
            expect(hosts.contains('down.example'), isHidden);
          });
        }
      }

      test('is none on another transport', () {
        final link = _xhttpLink(
          '{"downloadSettings":{}}',
        ).replaceFirst('type=xhttp', 'type=tcp');
        expect(parsedServer(link).security, 'reality');
      });
    });

    test('VLESS warns only when both layers are absent', () {
      for (final (query, security, unencrypted) in [
        ('', null, true),
        ('security=none&encryption=none', null, true),
        ('security=&encryption=', null, true),
        ('security=plain', null, true),
        ('security=plain&encryption=%20NONE%20', null, true),
        ('encryption=mlkem768x25519plus.native.0rtt.key', null, false),
        ('encryption=auto', null, false),
        ('encryption=0', null, false),
        ('security=reality', 'reality', false),
        ('security=%54LS&security=none', 'tls', false),
      ]) {
        final server = parsedServer('vless://uuid@h.example.com:443?$query');
        expect(server.security, security, reason: query);
        expect(server.isUnencrypted, unencrypted, reason: query);
      }
    });

    test('VMess reads its TLS layer in either link form', () {
      for (final (declared, expected) in [
        ('tls', 'tls'),
        ('none', null),
        ('reality', 'reality'),
      ]) {
        final payload = base64Text(
          jsonEncode({
            'id': 'uuid',
            'add': 'h.example.com',
            'port': 443,
            'tls': declared,
          }),
        );
        for (final link in [
          'vmess://$payload',
          'vmess://uuid@h.example.com:443?security=$declared',
        ]) {
          final server = parsedServer(link);
          expect(server.security, expected);
          expect(server.isUnencrypted, isFalse);
        }
      }
    });

    test('corrupt VMess links have no security word', () {
      for (final payload in ['%%%', base64Text('{')]) {
        final link = 'vmess://$payload';
        expect(parseLink(link), isA<LinkFailed>());
        expect(proxyLinkProtection(ServerProtocol.vmess, link), (
          security: null,
          isUnencrypted: false,
        ));
      }
    });

    test('Trojan uses TLS unless the link chooses REALITY', () {
      for (final (query, expected) in [
        ('', 'tls'),
        ('?security=none', 'tls'),
        ('?security=plain', 'tls'),
        ('?security=reality', 'reality'),
      ]) {
        final server = parsedServer(
          'trojan://password@h.example.com:443$query',
        );
        expect(server.security, expected, reason: query);
        expect(server.isUnencrypted, isFalse, reason: query);
      }
    });

    for (final (protocol, link) in [
      (ServerProtocol.http, 'https://a:b@h.example.com:8443'),
      (ServerProtocol.hysteria2, 'hysteria2://password@h.example.com:443'),
      (ServerProtocol.tuic, 'tuic://uuid:password@h.example.com:443'),
      (ServerProtocol.anytls, 'anytls://password@h.example.com:443'),
      (ServerProtocol.wireguard, wireguardLink(scheme: 'wg')),
      (ServerProtocol.amneziaWg, wireguardLink(scheme: 'wg', query: '&jc=4')),
      (
        ServerProtocol.shadowsocks,
        'ss://aes-128-gcm:password@h.example.com:443',
      ),
    ]) {
      test('${protocol.label} needs no word for its fixed protection', () {
        final server = parsedServer(link);
        expect(server.protocol, protocol);
        expect(server.security, isNull);
        expect(server.isUnencrypted, isFalse);
      });
    }
  });
}

class _CountedReads<E> extends UnmodifiableListView<E> {
  _CountedReads(super.source);

  int reads = 0;

  @override
  E operator [](int index) {
    reads++;
    return super[index];
  }
}
