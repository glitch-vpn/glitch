// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/clash_yaml.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/link_label.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/mihomo_document.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/payload_limit.dart';
import 'package:glitch/data/sources/subscription_body.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

String _payload(String link) => utf8.decode(
  base64Url.decode(
    base64Url.normalize(link.split('://').last.split('#').first),
  ),
);

String _mihomoLink(List<ClashMap> chain, String name) =>
    outboundLink(chain, name, mihomo: true);

void main() {
  // Synthetic Clash option probes from the mihomo audit, with the 27 controls.
  final probes = File('test/fixtures/clash_probes.jsonl').readAsLinesSync();
  test('449 option probes and 27 controls', () {
    final ids = probes.map((line) => jsonDecode(line)['id'] as String).toSet();
    expect(ids.where((id) => !id.endsWith('|')), hasLength(449));
    expect(ids.where((id) => id.endsWith('|')), hasLength(27));
  });
  for (final line in probes) {
    final probe = jsonDecode(line) as Map;
    test('${probe['id']} becomes ${probe['expect']}', () {
      final proxies = probe['proxies'] as List;
      final result = parseConfigBlob('proxies: ${jsonEncode(proxies)}');
      if (probe['expect'] == 'unsupported') {
        expect(result.failures.single.entry, 'n');
        expect(result.servers.length, proxies.length - 1);
        return;
      }
      expect(result.failures, isEmpty);
      expect(result.servers, hasLength(proxies.length));
      final link = result.servers.first.rawLink;
      if (probe['expect'] == 'document') {
        expect(link, startsWith('mihomo://'));
        expect(link, endsWith('#${proxies.first['name']}'));
        for (final proxy in proxies.cast<Map>()) {
          proxy.remove('name');
          proxy.remove('dialer-proxy');
        }
        expect(jsonDecode(_payload(link)), proxies);
      } else if (probe['contains'] case final String field) {
        expect(link, startsWith('awg://'));
        expect(_payload(link), contains('$field\n'));
      } else {
        expect(link, probe['link']);
      }
      expect(result.servers.first.formerLink, probe['was']);
    });
  }
  // Entries as each panel's own generator writes them, in the file `from`
  // names, with the link each server is saved under. `was`, here and in the
  // probes, is the link a store of schema 52 holds where it is another.
  for (final line
      in File('test/fixtures/clash_panels.jsonl').readAsLinesSync()) {
    final server = jsonDecode(line) as Map;
    test('${server['id']} is told whole', () {
      final result = parseConfigBlob(
        'proxies: ${jsonEncode([server['proxy']])}',
      );
      expect(result.failures, isEmpty);
      final link = result.servers.single.rawLink;
      if (server['expect'] == 'document') {
        expect(link, startsWith('mihomo://'));
      } else {
        expect(link, server['link']);
      }
      expect(result.servers.single.formerLink, server['was']);
    });
  }
  // Copied from libglitchcore/internal/documentlink/testdata/vectors.json.
  final vectors =
      jsonDecode(File('test/fixtures/document_vectors.json').readAsStringSync())
          as List;
  for (final vector in vectors.cast<Map>()) {
    if (vector['scheme'] == 'mihomo' && vector['input'] is String) {
      test('write ${vector['id']}', () {
        final chain = (readClashYaml(vector['input']) as List).cast<ClashMap>();
        String write() =>
            _mihomoLink(chain, vector['sourceName'] ?? vector['name'] ?? '');
        if (vector['link'] == '') {
          expect(write, throwsFormatException);
        } else {
          expect(write(), vector['link']);
        }
      });
    }
    if (vector['yaml'] case final String yaml) {
      test('import ${vector['id']}', () {
        final result = parseConfigBlob(yaml);
        if (vector['unsupported'] == true) {
          expect(result.failures, isNotEmpty);
          expect(
            result.servers.where((server) => server.host == 'a.test'),
            isEmpty,
          );
        } else {
          final server = result.servers.first;
          if (vector['id'] == 'clash-short-id') {
            expect(
              Uri.parse(server.rawLink).queryParameters['sid'],
              '12e45678',
            );
          } else {
            // The vector is of the form alone, which keeps the text that mihomo
            // reads as octal. The app writes the port it shows.
            final isQuoted = vector['id'] == 'clash-quoted-yaml-port';
            expect(
              _payload(server.rawLink),
              _payload(vector['link']).replaceAll('"0443"', '443'),
            );
            expect(
              server.port,
              isQuoted ? 443 : vector['identity']?['port'] ?? server.port,
            );
          }
        }
      });
    }
  }

  test('a renamed document keeps its payload', () {
    const link = 'mihomo://W3t9XQ';
    expect(linkWithoutName('$link#A'), link);
    expect(relabelLink('$link#A', 'B +'), '$link#B%20%2B');
  });

  test('stored documents respect the byte and depth boundaries', () {
    final link = _mihomoLink([
      {'type': 'ss'},
    ], '');
    final space = maximumLinkLength - link.length - 1;
    expect(
      _mihomoLink([
        {'type': 'ss'},
      ], 'x' * space),
      hasLength(maximumLinkLength),
    );
    expect(
      () => _mihomoLink([
        {'type': 'ss'},
      ], 'x' * (space + 1)),
      throwsFormatException,
    );
    Object child = true;
    for (var depth = 0; depth < 30; depth++) {
      child = [child];
    }
    expect(
      _mihomoLink([
        {'key': child},
      ], ''),
      startsWith('mihomo://'),
    );
    expect(
      () => _mihomoLink([
        {
          'key': [child],
        },
      ], ''),
      throwsFormatException,
    );
  });

  test(
    'a dialer behind a rare type and a duplicate name cannot dial directly',
    () {
      final result = parseConfigBlob('''
base: &base {type: socks5, server: a.test, port: 1080}
proxies:
  - {<<: *base, name: First, dialer-proxy: Second}
  - {<<: *base, name: Second, dialer-proxy: Third}
  - {<<: *base, name: Third, type: snell}
  - {<<: *base, name: Fourth, dialer-proxy: Twice}
  - {<<: *base, name: Twice}
  - {<<: *base, name: Twice}
''');
      expect(result.failures.map((failure) => failure.entry), [
        'First',
        'Second',
        'Third',
        'Fourth',
      ]);
      expect(result.servers, hasLength(2));
    },
  );

  test('a WireGuard peer needs a public key and its own routes', () {
    final result = parseConfigBlob('''
proxies:
  - type: wireguard
    name: Node
    peers:
      - {public-key: test, server: a.test, port: 1, allowed-ips: [0.0.0.0/0]}
      - {server: b.test, port: 2, allowed-ips: [10.0.0.0/8]}
''');
    expect(result.servers, isEmpty);
    expect(result.failures.single.entry, 'Node');
  });

  test('logs omit the document and Auto waits for a positive verdict', () {
    final server =
        parseConfigBlob(
          'proxies: [{type: ss, server: a.test, port: 1, password: example, plugin: obfs}]',
        ).servers.single;
    final redactor = RecordRedactor(
      serverHosts: {},
      subscriptionHosts: {},
      proxyNames: {},
      poolProxyNames: {},
    );
    final log = redactor.text('bad link ${server.rawLink} end').value;
    expect(log, anyOf('bad link mihomo:<redacted> end', 'bad link <link> end'));
    for (final engine in VpnEngine.values) {
      expect(engineCarries(engine, server, LinkVerdicts.empty), isFalse);
    }
  });

  test('Trojan with REALITY is kept whole', () {
    final result = parseConfigBlob('''
base: &base {type: trojan, server: a.test, port: 443, password: secret}
proxies:
  - {<<: *base, reality-opts: {public-key: example, short-id: ab}}
  - {<<: *base, network: grpc, reality-opts: {public-key: example}}
  - {<<: *base, network: ws, reality-opts: {public-key: example}}
''');
    final links = [for (final server in result.servers) server.rawLink];
    expect(
      links.first,
      'trojan://secret@a.test:443'
      '?security=reality&pbk=example&sid=ab&type=tcp',
    );
    expect(
      links[1],
      'trojan://secret@a.test:443?security=reality&pbk=example&type=grpc',
    );
    expect(links.last, startsWith('mihomo://'));
    expect(_payload(links.last), contains('reality'));
    expect(links, hasLength(3));
    expect(result.servers.toString(), isNot(contains('secret')));
  });

  test('what mihomo leaves unread changes nothing', () {
    const base = 'server: a.test, port: 443, uuid: u, tls: true';
    for (final (entry, link) in [
      // A REALITY without a key is none.
      (
        'type: vless, $base, reality-opts: {}',
        'vless://u@a.test:443?encryption=none&security=tls&type=tcp',
      ),
      (
        'type: vless, $base, reality-opts: {public-key: ""}',
        'vless://u@a.test:443?encryption=none&security=tls&type=tcp',
      ),
      // The options of another transport.
      (
        'type: vless, $base, servername: s.test, network: h2, '
            'h2-opts: {path: /h2, host: [h2.test]}, '
            'ws-opts: {path: /ws, headers: {Host: ws.test}, max-early-data: 9}',
        'vless://u@a.test:443?encryption=none&security=tls&type=h2'
            '&sni=s.test&path=%2Fh2&host=h2.test',
      ),
      (
        'type: vless, $base, ws-opts: {path: /ws, headers: {X: y}}',
        'vless://u@a.test:443?encryption=none&security=tls&type=tcp',
      ),
      // mihomo goes by a token wherever there is one.
      (
        '{type: tuic, server: a.test, port: 443, uuid: u, password: p, token: t}',
        'tuic://t@a.test:443',
      ),
    ]) {
      final result = parseConfigBlob(
        'proxies: [${entry.startsWith('{') ? entry : '{$entry}'}]',
      );
      expect(result.servers.single.rawLink, link);
    }
  });

  test('a name mihomo fills in is said where a link would mean another', () {
    const base = 'server: a.test, port: 443';
    for (final (entry, words) in [
      (
        'type: vless, uuid: u, tls: true, network: h2, h2-opts: {host: [h.test]}',
        {'host': 'h.test', 'sni': 'a.test'},
      ),
      (
        'type: vless, uuid: u, tls: true, servername: s.test, network: xhttp',
        {'host': 's.test', 'sni': 's.test'},
      ),
      (
        'type: trojan, password: p, sni: s.test, network: ws',
        {'host': 's.test', 'sni': 's.test'},
      ),
      (
        'type: vless, uuid: u, tls: true, network: ws, '
            'ws-opts: {headers: {Host: h.test}}',
        {'host': 'h.test'},
      ),
    ]) {
      final link =
          parseConfigBlob('proxies: [{$base, $entry}]').servers.single.rawLink;
      final query = Uri.parse(link).queryParameters;
      expect({
        for (final name in ['host', 'sni'])
          if (query[name] case final value?) name: value,
      }, words);
    }
  });

  group('a word of the share link carries the option', () {
    const vless = 'type: vless, server: a.test, port: 443, uuid: u';
    const vlessLink = 'vless://u@a.test:443?encryption=none&security=tls';
    const trojan = 'type: trojan, server: a.test, port: 443, password: p';
    const hysteria2 = 'type: hysteria2, server: a.test, port: 443, password: p';
    for (final (entry, link) in [
      (
        '$vless, tls: true, network: ws, ws-opts: {path: /p, max-early-data: 2048, early-data-header-name: Sec-WebSocket-Protocol}',
        '$vlessLink&type=ws&path=%2Fp%3Fed%3D2048',
      ),
      (
        '$trojan, network: ws, ws-opts: {path: "/p?a=1", max-early-data: 10, early-data-header-name: Sec-WebSocket-Protocol}',
        'trojan://p@a.test:443?type=ws&path=%2Fp%3Fa%3D1%26ed%3D10',
      ),
      (
        '$vless, tls: true, network: ws, ws-opts: {v2ray-http-upgrade: true, v2ray-http-upgrade-fast-open: true, headers: {Host: h.test}}',
        '$vlessLink&type=httpupgrade&path=%2F%3Fed%3D2560&host=h.test',
      ),
      (
        '$trojan, network: ws, ws-opts: {path: /p, v2ray-http-upgrade: true}',
        'trojan://p@a.test:443?type=httpupgrade&path=%2Fp',
      ),
      (
        '$vless, encryption: mlkem768x25519plus.native.0rtt.key',
        'vless://u@a.test:443?encryption=mlkem768x25519plus.native.0rtt.key&type=tcp',
      ),
      (
        '$vless, tls: true, fingerprint: AB12, name-cert-verify: c.test, ech-opts: {enable: true, config: QUJD}',
        '$vlessLink&type=tcp&pcs=AB12&vcn=c.test&ech=QUJD',
      ),
      (
        '$trojan, ech-opts: {enable: true}',
        'trojan://p@a.test:443?type=tcp&ech=1',
      ),
      (
        '$vless, network: http, http-opts: {method: GET, path: [/p], headers: {Host: [a, b]}}',
        'vless://u@a.test:443?encryption=none&type=tcp&headerType=http&path=%2Fp&host=a%2Cb',
      ),
      (
        '{type: anytls, server: a.test, port: 443, password: p, fingerprint: AB}',
        'anytls://p@a.test:443?pcs=AB',
      ),
      (
        '{type: tuic, server: a.test, port: 443, uuid: u, password: p, ech-opts: {enable: true, config: QUJD}}',
        'tuic://u:p@a.test:443?ech=QUJD',
      ),
      (
        '{type: ss, server: a.test, port: 443, cipher: c, password: p, udp-over-tcp: true}',
        'ss://Yzpw@a.test:443?uot=1',
      ),
      (
        '$hysteria2, up: 30 Mbps, down: 200, fingerprint: AB',
        'hysteria2://p@a.test:443?pinSHA256=AB&up=30%20Mbps&down=200',
      ),
      (
        '$hysteria2, ports: 20000-30000/40000, hop-interval: 15-30, obfs: gecko, obfs-password: o, obfs-min-packet-size: 100, obfs-max-packet-size: 1200, bbr-profile: standard',
        'hysteria2://p@a.test:443?obfs=gecko&obfs-password=o&mport=20000-30000%2C40000&hop-interval=15-30&obfs-min-packet-size=100&obfs-max-packet-size=1200&bbr-profile=standard',
      ),
      (
        '$hysteria2, up: 0 Mbps, down: fast, hop-interval: 0',
        'hysteria2://p@a.test:443',
      ),
      (
        '{type: hysteria2, server: a.test, ports: 20000-30000, password: p}',
        'hysteria2://p@a.test:20000?mport=20000-30000',
      ),
    ]) {
      test(entry, () {
        final result = parseConfigBlob(
          'proxies: [${entry.startsWith('{') ? entry : '{$entry}'}]',
        );
        expect(result.failures, isEmpty);
        expect(result.servers.single.rawLink, link);
      });
    }

    for (final (entry, field, value) in [
      (
        'type: vmess, server: a.test, port: 1, uuid: u, network: ws, ws-opts: {path: /p, max-early-data: 10, early-data-header-name: Sec-WebSocket-Protocol}',
        'path',
        '/p?ed=10',
      ),
      (
        'type: vmess, server: a.test, port: 1, uuid: u, tls: true, fingerprint: AB',
        'pcs',
        'AB',
      ),
      (
        'type: vmess, server: a.test, port: 1, uuid: u, tls: true, reality-opts: {public-key: k, short-id: ab}',
        'pbk',
        'k',
      ),
      // Beside neither a seed nor a header the core would take the sizes for
      // those of a server without the usual seal.
      (
        'type: vmess, server: a.test, port: 1, uuid: u, network: kcp, mkcp-opts: {mtu: 1200, header: noop}',
        'mtu',
        null,
      ),
      (
        'type: vmess, server: a.test, port: 1, uuid: u, network: mkcp, mkcp-opts: {mtu: 1200, header: SRTP}',
        'mtu',
        '1200',
      ),
      (
        'type: vmess, server: a.test, port: 1, uuid: u, network: mkcp, mkcp-opts: {header: Wechat-Video}',
        'type',
        'wechat-video',
      ),
    ]) {
      test('VMess $field is $value', () {
        final link = parseConfigBlob('proxies: [{$entry}]').servers.single;
        expect(link.rawLink, startsWith('vmess://'));
        final fields = jsonDecode(_payload(link.rawLink)) as Map;
        expect(fields[field], value);
        expect(
          fields['tls'],
          entry.contains('reality')
              ? 'reality'
              : entry.contains('tls')
              ? 'tls'
              : '',
        );
      });
    }
  });

  test('what no word of the link says stays a document', () {
    const base = 'server: a.test, port: 443';
    for (final entry in [
      'type: vless, uuid: u, network: ws, ws-opts: {max-early-data: 10}',
      'type: vless, uuid: u, network: ws, ws-opts: {max-early-data: 10, early-data-header-name: X-Other}',
      'type: vless, uuid: u, network: ws, ws-opts: {headers: {X: y}}',
      'type: vless, uuid: u, network: http, http-opts: {method: PUT, path: [/p]}',
      'type: vless, uuid: u, network: http, http-opts: {path: [/p, /q]}',
      'type: vless, uuid: u, ech-opts: {enable: true, query-server-name: d.test}',
      'type: vless, uuid: u, fingerprint: "a,b"',
      'type: vless, uuid: u, network: xhttp, xhttp-opts: {x-padding-bytes: many}',
      'type: vless, uuid: u, network: xhttp, xhttp-opts: {other: 1}',
      'type: vless, uuid: u, network: xhttp, xhttp-opts: {uplink-data-placement: header}',
      'type: vmess, uuid: u, network: http, http-opts: {path: [/p, /q]}',
      'type: vless, uuid: u, network: xhttp, xhttp-opts: {headers: {Host: h}}',
      'type: vless, uuid: u, tls: true, network: xhttp, xhttp-opts: {download-settings: {server: d, skip-cert-verify: true}}',
      'type: vless, uuid: u, network: xhttp, xhttp-opts: {download-settings: {server: d, jls-opts: {a: 1}}}',
      'type: ss, cipher: c, password: p, udp-over-tcp: true, udp-over-tcp-version: 2',
      'type: tuic, uuid: u, password: p, reduce-rtt: true',
      'type: hysteria2, password: p, ports: any',
      'type: hysteria2, password: p, ports: [443, 444]',
      'type: hysteria2, password: p, bbr-profile: other',
      'type: vmess, uuid: u, network: ws, reality-opts: {public-key: k}',
    ]) {
      final result = parseConfigBlob('proxies: [{$base, $entry}]');
      expect(result.failures, isEmpty, reason: entry);
      expect(
        result.servers.single.rawLink,
        startsWith('mihomo://'),
        reason: entry,
      );
    }
  });

  test('a refusal says the name as it was written, and a log none of it', () {
    for (final body in [
      'proxies: [{name: "trojan://pw@h", type: vless, server: a.test, port: 1}]',
      'proxies: [{name: "trojan://pw@h", type: other}]',
      '{"remarks":"trojan://pw@h","outbounds":[{"protocol":"trojan"}]}',
    ]) {
      final failure = parseSubscriptionBody(body).failures.single;
      expect(failure.entry, 'trojan://pw@h');
      expect('$failure', isNot(contains('pw')));
    }
  });

  test('built-ins disappear and rare types are counted by name', () {
    final result = parseConfigBlob('''
proxies:
  - {type: dns}
  - {type: direct}
  - {type: reject}
  - {type: snell, name: A}
  - {type: ssh, name: B}
''');
    expect(result.servers, isEmpty);
    expect(result.failures.map((failure) => failure.entry), ['A', 'B']);
  });

  test('merge precedence and a bad sibling do not change the chain', () {
    final result = parseConfigBlob('''
a: &a {type: socks5, server: a.test, port: 1}
b: &b {server: b.test, port: 2}
proxies:
  - {<<: [*a, *b], name: A, port: 3, dialer-proxy: B}
  - {<<: *a, name: C, dialer-proxy: absent}
  - {<<: *a, name: B, dialer-proxy: D}
  - {<<: *a, name: D}
''');
    expect(result.failures.single, isA<UnsupportedServer>());
    expect(result.failures.single.entry, 'C');
    final hops = jsonDecode(_payload(result.servers.first.rawLink)) as List;
    expect(hops.map((hop) => hop['port']), [3, 1, 1]);
    expect(hops.first['server'], 'a.test');
  });
  test('chain length includes the server', () {
    final proxies = [
      for (var index = 0; index < 17; index++)
        {
          'type': 'socks5',
          'name': 'n$index',
          'server': 's.test',
          'port': 1,
          if (index < 16) 'dialer-proxy': 'n${index + 1}',
        },
    ];
    final result = parseConfigBlob('proxies: ${jsonEncode(proxies)}');
    expect(result.failures.single.entry, 'n0');
    expect(result.servers, hasLength(16));
  });
  test('bad keys, tags and references refuse only their own entry', () {
    final result = parseConfigBlob('''
a: &a {type: socks5, server: s.test, port: 1}
proxies:
  - {<<: *a, name: A, nested: {a: 1, a: 2}}
  - {<<: *a, name: B, nested: {Host: x, host: y}}
  - {<<: *a, name: C, x: !!int 1}
  - {<<: *a, name: D, nested: {dialer_proxy: X}}
  - {<<: *a, name: E, dialer-proxy: X}
  - {<<: *a, name: X}
proxy-groups: [{name: X, type: select}]
''');
    expect(result.failures.map((failure) => failure.entry), [
      'A',
      'B',
      'C',
      'D',
      'E',
    ]);
    expect(result.servers.single.name, 'X');
  });
  test('a malformed second peer cannot disappear or inject INI', () {
    for (final peer in [
      '{}',
      r'{server: "x\n[Peer]", port: 2, public-key: x}',
    ]) {
      final result = parseConfigBlob('''
proxies:
  - name: A
    type: wireguard
    peers:
      - {server: a.test, port: 1, public-key: y, allowed-ips: [0.0.0.0/0]}
      - $peer
''');
      expect(result.servers, isEmpty);
      expect(result.failures.single.entry, 'A');
    }
  });
  test('alias expansion and encoded size are bounded per entry', () {
    final result = parseConfigBlob('''
a: &a [0, 1, 2]
${[for (var i = 1; i <= 30; i++) 'b$i: &b$i [*${i == 1 ? 'a' : 'b${i - 1}'}, *${i == 1 ? 'a' : 'b${i - 1}'}]'].join('\n')}
proxies:
  - {name: A, type: socks5, server: a.test, port: 1, x: *b30}
  - {name: B, type: socks5, server: a.test, port: 1, x: ${'x' * (maximumLinkLength * 3 ~/ 4)}}
  - {name: C, type: socks5, server: a.test, port: 1}
''');
    expect(result.failures.map((failure) => failure.entry), ['A', 'B']);
    expect(result.servers.single.name, 'C');
  });
  test('a hundred thousand entries stay within the subscription budget', () {
    final result = parseConfigBlob(
      'proxies:\n${'  - {type: socks5, server: a.test, port: 1}\n' * 100000}',
    );
    expect(result.servers, hasLength(100000));
  });

  group('a setting that changes nothing', () {
    const servers = {
      'vless': '"uuid": "u", "tls": true, "servername": "s.test"',
      'vmess': '"uuid": "u", "tls": true, "servername": "s.test"',
      'trojan': '"password": "p", "sni": "s.test"',
      'ss': '"cipher": "aes-128-gcm", "password": "p"',
      'tuic': '"uuid": "u", "password": "p"',
      'hysteria2': '"password": "p"',
      'anytls': '"password": "p"',
      'socks5': '"username": "u", "password": "p"',
      'http': '"username": "u", "password": "p"',
      'wireguard': '"private-key": "a", "public-key": "b", "ip": "10.0.0.2"',
    };
    const always = [
      '"udp": false',
      '"tfo": true',
      '"mptcp": true',
      '"interface-name": "eth0"',
      '"routing-mark": 7',
      '"ip-version": "ipv6-prefer"',
      '"smux": {"enabled": false, "protocol": "h2mux"}',
      '"ech-opts": {"enable": false}',
      '"ws-opts": null',
      '"plugin": ""',
      '"serverDescription": "Fast"',
    ];
    const some = {
      'vless': [
        '"encryption": ""',
        '"xudp": true',
        '"packet-encoding": ""',
        '"sni": "other.test"',
        '"Skip_Cert_Verify": false',
        '"ws-opts": {"headers": {}}',
      ],
      'trojan': ['"reality-opts": null', '"servername": "s.test"'],
      'socks5': ['"tls": false', '"skip-cert-verify": true'],
      'http': [
        '"tls": false, "skip-cert-verify": true, "sni": "s.test"',
        '"client-fingerprint": "chrome"',
        '"smux": {"enabled": true}',
      ],
      'wireguard': [
        '"workers": 2',
        '"refresh-server-ip-interval": 60',
        '"smux": {"enabled": true}',
        '"client-fingerprint": "chrome"',
        '"tls": false',
        '"dns": null',
        '"mtu": null',
        '"allowed-ips": null',
        '"allowed-ips": ["0.0.0.0/0, ::/0"]',
        '"persistent-keepalive": 0',
        '"amnezia-wg-option": {}',
      ],
    };
    for (final MapEntry(key: type, value: fields) in servers.entries) {
      String entry(String type, [String? extra]) =>
          'proxies: [{"name": "n", "type": "$type", "server": "a.test", '
          '"port": 443, $fields${extra == null ? '' : ', $extra'}}]';
      final link = parseConfigBlob(entry(type)).servers.single.rawLink;
      for (final extra in [...always, ...?some[type], null]) {
        test('$type keeps its link with ${extra ?? 'a capital type'}', () {
          final result = parseConfigBlob(
            extra == null ? entry(type.toUpperCase()) : entry(type, extra),
          );
          expect(result.failures, isEmpty);
          expect(result.servers.single.rawLink, link);
        });
      }
    }
  });

  group('a setting a link would drop', () {
    for (final (what, fields) in [
      (
        'SOCKS5 over TLS',
        'type: socks5, username: u, password: secret, tls: true',
      ),
      (
        'REALITY without TLS',
        'type: vless, uuid: u, tls: false, reality-opts: {public-key: k}',
      ),
      (
        'REALITY without a public key',
        'type: vless, uuid: u, tls: true, reality-opts: {short-id: ab}',
      ),
      (
        'REALITY without ML-KEM',
        'type: vless, uuid: u, tls: true, '
            'reality-opts: {public-key: k, support-x25519mlkem768: false}',
      ),
      ('a password ending in a space', 'type: trojan, password: "p "'),
      (
        'two names for a Trojan server',
        'type: trojan, password: p, sni: a.test, servername: b.test',
      ),
      (
        'a second WebSocket header',
        'type: vless, uuid: u, network: ws, ws-opts: {headers: {X: y}}',
      ),
    ]) {
      test('$what makes a document', () {
        final server =
            parseConfigBlob(
              'proxies: [{name: n, server: a.test, port: 443, $fields}]',
            ).servers.single;
        expect(server.rawLink, startsWith('mihomo://'));
      });
    }
  });

  // The core runs an HTTP proxy on Xray alone.
  test('headers of an HTTP proxy are said to Xray', () {
    final result = parseConfigBlob('''
proxies:
  - {type: http, name: n, server: a.test, port: 443, username: u, password: p, headers: {X: y}}
  - {type: http, name: n, server: a.test, port: 443, tls: true, sni: s.test, fingerprint: AB, name-cert-verify: c.test}
''');
    expect(
      [
        for (final server in result.servers)
          jsonDecode(_payload(server.rawLink)),
      ],
      [
        [
          {
            'protocol': 'http',
            'settings': {
              'address': 'a.test',
              'port': 443,
              'user': 'u',
              'pass': 'p',
              'headers': {'X': 'y'},
            },
          },
        ],
        [
          {
            'protocol': 'http',
            'settings': {'address': 'a.test', 'port': 443},
            'streamSettings': {
              'security': 'tls',
              'tlsSettings': {
                'serverName': 's.test',
                'pinnedPeerCertSha256': 'AB',
                'verifyPeerCertByName': 'c.test',
              },
            },
          },
        ],
      ],
    );
    for (final (server, link) in [
      (result.servers.first, 'http://u:p@a.test:443#n'),
      (result.servers.last, 'https://a.test:443?sni=s.test&pcs=AB#n'),
    ]) {
      expect(server.rawLink, startsWith('xray://'));
      expect(server.formerLink, link);
    }
  });

  test('an entry that says what it is twice never empties the list', () {
    for (final entry in [
      '{type: direct, type: vless, server: a.test, port: 1, uuid: u}',
      '{type: direct, Type: vless, server: a.test, port: 1, uuid: u}',
      '{type: direct, server: a.test, port: 1, uuid: u}',
      '{type: direct, type: vless}',
      '{type: direct, Type: vless}',
      '{type: [direct]}',
    ]) {
      final body = parseSubscriptionBody('proxies: [$entry]');
      expect(body.servers, isEmpty);
      expect(body.failures, hasLength(1), reason: entry);
    }
    expect(
      parseSubscriptionBody(
        'proxies: []\nproxies: [{type: ss, server: a.test}]',
      ).failures,
      hasLength(1),
    );
    expect(
      parseSubscriptionBody(
        'proxies: []\nProxies: [{type: ss, server: a.test}]',
      ).failures,
      hasLength(1),
    );
  });

  test('a text reaches the engine as the provider wrote it', () {
    String password(String yaml) {
      final server =
          parseConfigBlob(
            'proxies: [{name: "\\ud800 \\ud83d\\ude00", type: ss, server: a.test, '
            'port: 1, cipher: c, plugin: obfs, password: $yaml}]',
          ).servers.single;
      expect(server.name, '\uFFFD \u{1F600}');
      return (jsonDecode(_payload(server.rawLink)) as List).single['password'];
    }

    for (final (yaml, text) in [
      (r"'\ud800'", r'\ud800'),
      (r"'\ud83d\ude00'", r'\ud83d\ude00'),
      (r'a\ud800', r'a\ud800'),
      (r'"\\ud800"', r'\ud800'),
      (r'"\\\ud83d\ude00"', '\\\u{1F600}'),
      (r'"\ud800"', '\uFFFD'),
    ]) {
      expect(password(yaml), text, reason: yaml);
    }
  });

  test('a document names its type as the engine reads it', () {
    final result = parseConfigBlob('''
proxies:
  - {type: hy2, server: a.test, port: 1, password: p, smux: {enabled: true}}
  - {Type: VLESS, server: a.test, port: 1, uuid: u, smux: {enabled: true}}
''');
    final types = [
      for (final server in result.servers)
        (jsonDecode(_payload(server.rawLink)) as List).single['type'],
    ];
    expect(types, ['hysteria2', 'vless']);
  });

  test('an HTTPS proxy that skips verification is refused in any spelling', () {
    for (final flag in ['true', '1']) {
      final result = parseConfigBlob('''
proxies:
  - {name: A, type: http, server: a.test, port: 1, tls: $flag, skip-cert-verify: $flag}
  - {name: B, type: socks5, server: b.test, port: 1, dialer-proxy: A}
''');
      expect(result.servers, isEmpty);
      expect(result.failures.map((failure) => failure.entry), ['A', 'B']);
    }
  });

  test('a hop the core would refuse refuses the chain', () {
    for (final hop in [
      'server: b.test',
      'port: 1',
      'server: b.test, port: 1, nested: {Host: x, host: y}',
    ]) {
      final result = parseConfigBlob('''
proxies:
  - {name: A, type: socks5, server: a.test, port: 1, dialer-proxy: B}
  - {name: B, type: socks5, $hop}
''');
      expect(result.servers, isEmpty);
      expect(result.failures.map((failure) => failure.entry), ['A', 'B']);
    }
  });

  test('AmneziaWG options are read in any case, and written once set', () {
    String ini(String options) => _payload(
      parseConfigBlob(
        'proxies: [{type: wireguard, server: a.test, port: 1, private-key: a, '
        'public-key: b, amnezia-wg-option: {$options}}]',
      ).servers.single.rawLink,
    );
    expect(ini('Jc: 4, jmin: 40'), ini('jc: 4, jmin: 40'));
    expect(ini('jc: 4'), contains('Jc = 4\n'));
    expect(
      ini(
        'jc: 4, version: 2, random-trailers: false, disable-cookies: false, '
        'i1: "", itime: 0',
      ),
      ini('jc: 4'),
    );
  });

  test('a WireGuard server an INI cannot hold is refused by name', () {
    for (final fields in [
      'dialer-proxy: B',
      'amnezia-wg-option: {new-key: 1}',
      r'dns: "1.1.1.1\nI1 = x"',
      'peers: [{public-key: b, server: a.test, port: 1, allowed-ips: [10.0.0.0/8]}, '
          '{public-key: c, server: b.test, port: 1}]',
    ]) {
      final result = parseConfigBlob('''
proxies:
  - {name: A, type: wireguard, server: a.test, port: 1, private-key: a, public-key: b, $fields}
''');
      expect(result.servers, isEmpty);
      expect(result.failures.single.entry, 'A');
    }
  });

  test('a damaged key outside the servers costs none of them', () {
    const proxy =
        '- {name: n, type: trojan, server: a.test, port: 1, password: p}';
    for (final text in [
      '443: x\nproxies:\n$proxy',
      'mode: rule\nmode: rule\nproxies:\n$proxy',
      'proxies: !!seq\n$proxy',
    ]) {
      expect(parseConfigBlob(text).servers.single.name, 'n', reason: text);
    }
  });

  test('two merges in one entry refuse it by name', () {
    final result = parseConfigBlob('''
a: &a {sni: b.test}
b: &b {type: trojan, port: 443, password: p}
proxies:
  - <<: *a
    <<: *b
    name: n
    server: a.test
''');
    expect(result.servers, isEmpty);
    expect(result.failures.single.entry, 'n');
  });

  test('a document the core would refuse is never written', () {
    for (final (hop, name) in <(ClashMap, String)>[
      ({'password': '\uD800'}, ''),
      ({'\uD800': 1}, ''),
      ({'a\x01': 1}, ''),
      ({'dialerProxy': 'A'}, ''),
      ({'type': 'ss'}, '\uD800'),
    ]) {
      expect(() => _mihomoLink([hop], name), throwsFormatException);
    }
  });

  test('reading a subscription prints none of it', () {
    final printed = <String>[];
    runZoned(
      () =>
          parseConfigBlob('%SECRET value\n---\nproxies: [{type: ss, name: n}]'),
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => printed.add(line),
      ),
    );
    expect(printed, isEmpty);
  });

  test('merges cannot expand past the subscription budget', () {
    final keys = [for (var i = 0; i < 1000; i++) 'k$i: 1'].join(', ');
    final read =
        readClashYaml('''
a: &a {$keys}
b: [${List.filled(9000, '{<<: *a}').join(', ')}]
''')!
            as ClashMap;
    final merged = (read['b']! as List).cast<ClashMap>();
    expect(merged.where((map) => map.length == 1000).length, lessThan(8400));
    expect(merged.last, hasLength(1));
  });

  test('one merge past every size takes no other entry', () {
    final keys = [for (var i = 0; i < 1000; i++) 'k$i: 1'].join(', ');
    final result = parseConfigBlob('''
a: &a {$keys}
b: &b {type: trojan, server: a.test, port: 1, password: p}
proxies:
  - {name: A, <<: [${List.filled(9000, '*a').join(', ')}]}
  - {name: B, <<: *b}
''');
    expect(result.failures.single.entry, 'A');
    expect(result.servers.single.name, 'B');
  });

  test('aliases spend the budget of what they stand for, written out', () {
    final read =
        readClashYaml('''
a: &a [${List.filled(1000, 'abcdefg').join(', ')}]
proxies: [${List.filled(2000, '*a').join(', ')}]
''')!
            as ClashMap;
    final aliases = read['proxies']! as List;
    final taken = aliases.whereType<List<Object?>>().length;
    expect(taken, inInclusiveRange(900, 1100));
  });

  test('groups that all list every server take none from the servers', () {
    const count = 1000;
    final names = [
      for (var index = 0; index < count; index++)
        'server number $index of a list whose names are long enough',
    ];
    const anchors = '''
tls: &tls {tls: true, sni: a.test}
base: &base {<<: *tls, type: trojan, server: a.test, port: 1, password: p}
''';
    final groups = [
      'all: &all [${names.join(', ')}]',
      'group: &group {type: select, proxies: *all}',
      'proxy-groups:',
      for (var index = 0; index < 200; index++)
        '  - {name: G$index, <<: *group, use: *all}',
    ].join('\n');
    final proxies = [
      'proxies:',
      for (final name in names) '  - {<<: *base, name: $name}',
    ].join('\n');
    for (final parts in [
      [anchors, groups, proxies],
      [groups, anchors, proxies],
      [anchors, proxies, groups],
    ]) {
      final result = parseConfigBlob(parts.join('\n'));
      expect(result.servers, hasLength(count));
      expect(result.failures, isEmpty);
    }
  });

  test('servers that a merge brings are no longer than a document', () {
    final read =
        readClashYaml('''
a: &a [${List.filled(1000, 'abcdefg').join(', ')}]
<<: {proxies: [${List.filled(2000, '*a').join(', ')}]}
''')!
            as ClashMap;
    final aliases = read['proxies']! as List;
    expect(aliases.whereType<List<Object?>>().length, lessThan(1000));
  });

  test('an anchor longer than any document is not taken again', () {
    final wide = List.filled(1000, 'abcdefg').join(', ');
    final read =
        readClashYaml('''
a: &a [$wide]
b: &b [${List.filled(2000, '*a').join(', ')}]
c: [*b]
''')!
            as ClashMap;
    expect((read['c']! as List).single, isNot(isA<List<Object?>>()));
  });

  test('aliases of aliases cost their own entry, wherever they stand', () {
    for (final key in ['settings', 'peers', 'servers', 'vnext', 'x']) {
      final levels = [
        'l0: &l0 {a: 1}',
        for (var level = 1; level <= 9; level++)
          'l$level: &l$level {$key: [${List.filled(4, '*l${level - 1}').join(', ')}]}',
      ].join('\n');
      final result = parseConfigBlob('''
$levels
good: &good {type: trojan, server: a.test, port: 1, password: p}
proxies:
  - {<<: *good, name: A, $key: [*l9]}
  - {<<: *good, name: B}
''');
      expect(result.failures.single.entry, 'A', reason: key);
      expect(result.servers.single.name, 'B', reason: key);
    }
  });

  test('aliases nest no deeper than what is written out', () {
    final levels = [
      'l0: &l0 {a: 1}',
      for (var level = 1; level <= 20000; level++)
        'l$level: &l$level {settings: *l${level - 1}}',
    ].join('\n');
    final result = parseConfigBlob('''
$levels
good: &good {type: trojan, server: a.test, port: 1, password: p}
proxies:
  - {<<: *good, name: A, settings: *l20000}
  - {<<: *good, name: B}
''');
    expect(result.failures.single.entry, 'A');
    expect(result.servers.single.name, 'B');

    var depth = 0;
    Object? level = (readClashYaml(levels)! as ClashMap)['l20000'];
    while (level is ClashMap && depth < 1000) {
      level = level['settings'];
      depth++;
    }
    expect(depth, lessThan(clashMaxNesting));
  });

  test('an entry nested past every depth costs itself alone', () {
    for (final depth in [40, 100, 4100, 50000]) {
      final deep = '${'[' * depth}${']' * depth}';
      final result = parseConfigBlob('''
proxies:
  - {name: A, type: trojan, server: a.test, port: 1, password: p, x: $deep}
  - {name: B, type: trojan, server: a.test, port: 1, password: p}
''');
      expect(result.failures.single.entry, 'A');
      expect(result.servers.single.name, 'B');
    }
  });

  test('a list of proxies of another kind is no empty list', () {
    expect(parseConfigBlob('proxies: {a: 1}').failures, isNotEmpty);
    expect(parseConfigBlob('proxies: []').failures, isEmpty);
  });

  test('stored links together stay within the subscription budget', () {
    final result = parseConfigBlob('''
a: &a {type: ss, server: a.test, port: 1, x: ${'x' * 40000}}
proxies:
${'  - {<<: *a}\n' * 1000}''');
    expect(result.servers.length, inInclusiveRange(100, 200));
    expect(result.failures, hasLength(1000 - result.servers.length));
  });

  test('ten thousand servers can share one heavy chain', () async {
    final result = await parseOnWorker('''
heavy: &heavy {type: socks5, server: a.test, port: 1, x: [${List.filled(2500, 1).join(',')}]}
proxies:
${[for (var i = 0; i < 14; i++) '  - {<<: *heavy, name: h$i${i < 13 ? ', dialer-proxy: h${i + 1}' : ''}}'].join('\n')}
${[for (var i = 0; i < 10000; i++) '  - {type: socks5, server: a.test, port: 1, name: s$i, dialer-proxy: h0}'].join('\n')}
''', parseConfigBlob);
    expect(result!.servers.length + result.failures.length, 10014);
  });
}
