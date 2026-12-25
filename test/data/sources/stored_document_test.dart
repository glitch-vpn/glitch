// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/server_share_link.dart';
import 'package:glitch/data/sources/share_link_server.dart';
import 'package:glitch/data/sources/stored_document.dart';
import 'package:glitch/data/sources/subscription_body.dart';
import 'package:glitch/data/vpn/server_transport_names.dart';

String _link(String scheme, String json, [String name = '']) =>
    '$scheme://${base64Url.encode(utf8.encode(json)).replaceAll('=', '')}'
    '${name.isEmpty ? '' : '#${Uri.encodeComponent(name)}'}';

ParsedServer _read(String link) => (parseLink(link) as LinkParsed).server;

void main() {
  final vectors =
      jsonDecode(File('test/fixtures/document_vectors.json').readAsStringSync())
          as List;
  for (final vector in vectors.cast<Map<String, dynamic>>()) {
    final id = vector['id'];
    if (vector['input'] case final String source) {
      test('canonical envelope $id', () {
        final expected = vector['link'] as String;
        final received = _link(vector['scheme'], source, vector['name'] ?? '');
        final parsed = StoredDocument.read(received);
        expect(parsed?.link ?? '', expected);
      });
    }
    if (vector['identity'] case final Map identity) {
      test('stored server $id', () {
        final link = vector['link'] as String;
        final server = _read(link);
        expect(server.host, identity['host']);
        expect(server.port, identity['port']);
        expect(
          server.protocol.label,
          identity['protocol'] == 'wireguard' ? 'wg' : identity['protocol'],
        );
        expect(server.rawLink, link);
        expect(
          _read(_link(vector['scheme'], vector['input'], vector['name'] ?? '')),
          server,
        );
      });
    }
    if (vector['invalidLink'] case final String invalid) {
      test('reject $id', () => expect(StoredDocument.read(invalid), isNull));
    }
  }

  const first =
      '{"type":"vless","uuid":"fake","tfo":true,"server":"one.test","port":443,"network":"ws","tls":true,"skip-cert-verify":true,"ws-opts":{"path":"/hidden","headers":{"Host":"ws.test"}}}';
  const hop = '{"type":"socks5","server":"next.test","port":1080}';
  final chain = _link('MIHOMO', '[$first,$hop]', '🇩🇪 Berlin');
  test('only the first hop supplies the row and the whole chain travels', () {
    final server = _read(chain);
    expect(
      (
        server.name,
        server.countryCode,
        server.host,
        server.port,
        server.transport,
      ),
      ('Berlin', 'de', 'one.test', 443, 'ws'),
    );
    expect(
      parseSubscriptionBody('$chain\ntrojan://key@other.test:443').servers,
      hasLength(2),
    );
    final received =
        incomingLinkFrom(serverShareLink(server.rawLink)) as IncomingServer;
    expect(received.server, server);
  });
  test('mask transport names and other hops of both dialects', () {
    for (final link in [
      chain,
      _link(
        'xray',
        '[{"protocol":"socks","settings":{"address":"one.test","port":443},"streamSettings":{"wsSettings":{"headers":{"host":"ws.test"},"path":"/hidden"}}},{"protocol":"socks","settings":{"address":"next.test","port":1080}}]',
      ),
    ]) {
      final names = serverTransportNames(link, address: 'one.test');
      expect(names.hosts, containsAll(['ws.test', 'next.test']));
      expect(names.paths, contains('hidden'));
    }
  });
  test('a bad envelope or ambiguous option never becomes a usable server', () {
    final good = _link('mihomo', '[$hop]');
    for (final link in [
      '$good=',
      '$good/',
      '$good?x',
      '$good#a+b',
      '$good#%00',
      '$good#%FF',
      '$good#%EF%BF',
      '$good#%E2%80%A8',
      '$good#%1',
      '$good#${'a' * maximumLinkLength}',
      for (final extra in [
        '"p":0,"P":1',
        '"port":12',
        '"name":"\\ud800"',
        '"key":1e-325',
        '"key":1e400',
        '"a":01',
        '"a":{"dialerProxy":"x"}',
        '"dialer_proxy":"x"',
        '"x":${'[' * 31}0${']' * 31}',
      ])
        _link('mihomo', '[{${hop.substring(1, hop.length - 1)},$extra}]'),
      _link('mihomo', '[${List.filled(17, hop).join(',')}]'),
      _link('mihomo', '[$hop,null]'),
      _link('mihomo', '[$hop,{"Type":"socks5"}]'),
      _link('mihomo', hop),
    ]) {
      expect(parseLink(link), isA<LinkFailed>());
    }
  });
  test('the TLS and cleartext marks come from the actual first outbound', () {
    for (final (link, security, plain, skipped) in [
      (chain, 'tls', false, true),
      (_link('mihomo', '[$hop]'), null, true, false),
      (
        _link('mihomo', '[$first]'.replaceFirst('"tls":true', '"tls":false')),
        null,
        true,
        false,
      ),
      (
        _link(
          'mihomo',
          '[$first]'.replaceFirst(
            '"network":"ws","tls":true',
            '"network":"grpc","tls":true,"reality-opts":{"public-key":"key"}',
          ),
        ),
        'reality',
        false,
        false,
      ),
      (
        _link(
          'mihomo',
          '[$first]'.replaceFirst(
            '"tls":true',
            '"tls":true,"fingerprint":"pin"',
          ),
        ),
        'tls',
        false,
        false,
      ),
      (
        _link(
          'xray',
          '[{"protocol":"vless","settings":{"address":"a.test","port":443,"encryption":"none"}}]',
        ),
        null,
        true,
        false,
      ),
      (
        _link(
          'xray',
          '[{"protocol":"vless","settings":{"address":"a.test","port":443,"encryption":"other"}}]',
        ),
        null,
        false,
        false,
      ),
      (
        _link(
          'xray',
          '[{"protocol":"vmess","settings":{"address":"a.test","port":443},"streamSettings":{"security":"tls","tlsSettings":{"allowInsecure":true}}}]',
        ),
        'tls',
        false,
        true,
      ),
    ]) {
      final server = _read(link);
      expect(
        (
          server.security,
          server.isUnencrypted,
          skipsCertificateCheck(server.protocol, link),
        ),
        (security, plain, skipped),
      );
    }
  });
  test('a REALITY without a key hides neither warning', () {
    for (final reality in ['{}', '{"public-key":""}', '{"short-id":"ab"}']) {
      final options = '"reality-opts":$reality';
      final skipped = _read(
        _link('mihomo', '[$first]'.replaceFirst('"tfo":true', options)),
      );
      expect(skipped.security, 'tls');
      expect(skipsCertificateCheck(skipped.protocol, skipped.rawLink), isTrue);
      final plain = _read(
        _link(
          'mihomo',
          '[$first]'
              .replaceFirst('"tfo":true', options)
              .replaceFirst('"tls":true', '"tls":false'),
        ),
      );
      expect(plain.security, isNull);
      expect(plain.isUnencrypted, isTrue);
    }
  });

  group('REALITY is said where the core has it', () {
    const reality = '"reality-opts":{"public-key":"k"}';
    for (final (options, security, plain, skipped) in [
      ('"type":"socks5"', null, true, false),
      ('"type":"hysteria2"', 'tls', false, true),
      ('"type":"tuic"', 'tls', false, true),
      ('"type":"anytls"', 'tls', false, true),
      ('"type":"vless","tls":false', null, true, false),
      ('"type":"vless","tls":true,"network":"ws"', 'tls', false, true),
      (
        '"type":"vless","tls":true,"network":"xhttp","alpn":["h3"]',
        'tls',
        false,
        true,
      ),
      ('"type":"vmess","tls":true,"network":"ws"', 'tls', false, true),
      ('"type":"trojan","network":"ws"', 'tls', false, true),
      // The core turns TLS on for a REALITY that says nothing of it.
      ('"type":"vless"', 'reality', false, false),
      ('"type":"vless","tls":true,"network":"xhttp"', 'reality', false, false),
      ('"type":"vmess"', 'reality', false, false),
      ('"type":"vmess","tls":true,"network":"h2"', 'reality', false, false),
      ('"type":"trojan","tls":false', 'reality', false, false),
    ]) {
      test(options, () {
        final link = _link(
          'mihomo',
          '[{"server":"a.test","port":443,"servername":"site.example",'
              '"skip-cert-verify":true,$reality,$options}]',
        );
        final server = _read(link);
        expect(
          (
            server.security,
            server.isUnencrypted,
            skipsCertificateCheck(server.protocol, link),
          ),
          (security, plain, skipped),
        );
        expect(
          serverTransportNames(link, address: 'a.test').hosts,
          security == 'reality'
              ? isNot(contains('site.example'))
              : contains('site.example'),
        );
      });
    }
  });

  group('an XHTTP download over its own connection', () {
    const none = '"reality-opts":{"public-key":""}';
    for (final (download, security, plain, skipped, isBorrowed) in [
      ('{}', 'reality', false, false, true),
      ('{"tls":false,$none}', null, true, false, false),
      ('{$none,"skip-cert-verify":true}', 'reality', false, true, false),
      (
        '{"reality-opts":{"public-key":"other"}}',
        'reality',
        false,
        false,
        true,
      ),
    ]) {
      test(download, () {
        final settings = download.replaceFirst(
          '{',
          '{"servername":"down.example"${download == '{}' ? '' : ','}',
        );
        final link = _link(
          'mihomo',
          '[{"type":"vless","server":"a.test","port":443,"tls":true,'
              '"reality-opts":{"public-key":"k"},"network":"xhttp",'
              '"xhttp-opts":{"download-settings":$settings}}]',
        );
        final server = _read(link);
        expect(
          (
            server.security,
            server.isUnencrypted,
            skipsCertificateCheck(server.protocol, link),
          ),
          (security, plain, skipped),
        );
        expect(
          serverTransportNames(link, address: 'a.test').hosts,
          isBorrowed
              ? isNot(contains('down.example'))
              : contains('down.example'),
        );
      });
    }
  });

  test('a download without REALITY gives away the name it takes', () {
    for (final (download, isBorrowed) in [
      ('{"reality-opts":{"public-key":""}}', false),
      ('{"tls":false,"reality-opts":{"public-key":""}}', false),
      ('{"path":"/down"}', true),
    ]) {
      final names = serverTransportNames(
        _link(
          'mihomo',
          '[{"type":"vless","server":"a.test","port":443,"tls":true,'
              '"servername":"site.example","reality-opts":{"public-key":"k"},'
              '"network":"xhttp","xhttp-opts":{"download-settings":$download}}]',
        ),
        address: 'a.test',
      );
      expect(
        names.hosts.contains('site.example'),
        !isBorrowed,
        reason: download,
      );
    }
  });

  test('a certificate checked by a name is not said to be unchecked', () {
    const none = '"reality-opts":{"public-key":""}';
    for (final (options, skipped) in [
      ('"type":"trojan","name-cert-verify":"c.test"', false),
      ('"type":"trojan","name-cert-verify":""', true),
      ('"type":"tuic","disable-sni":true,"name-cert-verify":"c.test"', false),
      (
        '"type":"vless","tls":true,"network":"xhttp","name-cert-verify":"c.test",'
            '"xhttp-opts":{"download-settings":{$none}}',
        false,
      ),
      (
        '"type":"vless","tls":true,"network":"xhttp","name-cert-verify":"c.test",'
            '"xhttp-opts":{"download-settings":{"name-cert-verify":""}}',
        true,
      ),
      (
        '"type":"vless","tls":true,"network":"xhttp",'
            '"xhttp-opts":{"download-settings":{"name-cert-verify":"c.test"}}',
        true,
      ),
    ]) {
      final link = _link(
        'mihomo',
        '[{"server":"a.test","port":443,"skip-cert-verify":true,$options}]',
      );
      expect(
        skipsCertificateCheck(_read(link).protocol, link),
        skipped,
        reason: options,
      );
    }
  });

  test('a REALITY named in an option nothing reads hides no name', () {
    final names = serverTransportNames(
      _link(
        'mihomo',
        '[{"type":"vless","server":"one.test","port":1,"tls":true,'
            '"x":{"tls":true,"servername":"own.example","reality-opts":{"public-key":"k"}}}]',
      ),
      address: 'one.test',
    );
    expect(names.hosts, contains('own.example'));
  });

  test('a document keeps the fingerprint its provider gave it', () {
    final link = _link(
      'mihomo',
      '[${first.replaceFirst('{', '{"client-fingerprint":"chrome",')}]',
      'n',
    );
    final details = (receivedConfigFrom(link) as IncomingServer).details;
    expect(details.fingerprint, 'chrome');
    expect(details.setsFingerprint, isFalse);
    expect(linkWithFingerprint(link, 'firefox'), link);
  });

  test('a chain too long for the system to open is shared as it is stored', () {
    final chain = _link(
      'mihomo',
      '[$first,${hop.replaceFirst('}', ',"x":"${'x' * 40000}"}')}]',
    );
    final server = _read(chain);
    final shared = sharedServerText(server.rawLink)!;
    expect(shared, startsWith('mihomo://'));
    expect(parseConfigBlob(shared).servers.single, server);
  });

  test('every name and path of a document is masked, however it is spelled', () {
    final names = serverTransportNames(
      _link(
        'mihomo',
        '[{"type":"vless","server":"one.test","port":1,"name_cert_verify":"cert.test","servername":"tls.test",'
            '"ech-opts":{"query-server-name":"ech.test"},"grpc_opts":{"grpc_service_name":"service"},'
            '"http-opts":{"path":["/one","/two"]}}]',
      ),
      address: 'one.test',
    );
    expect(names.hosts, containsAll(['cert.test', 'tls.test', 'ech.test']));
    expect(names.paths, containsAll(['service', 'one', 'two']));
    final borrowed = serverTransportNames(
      _link(
        'mihomo',
        '[{"type":"vless","server":"one.test","port":1,"servername":"site.example","reality-opts":{"public-key":"k"}}]',
      ),
      address: 'one.test',
    );
    expect(borrowed.hosts, isNot(contains('site.example')));
  });

  test('Clash import and re-reading the stored link agree', () {
    final server = parseConfigBlob('proxies: [$first]').servers.single;
    expect(server.security, 'tls');
    expect(_read(server.rawLink), server);
  });
}
