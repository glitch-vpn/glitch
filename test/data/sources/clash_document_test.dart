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
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

String _payload(String link) => utf8.decode(
  base64Url.decode(
    base64Url.normalize(link.split('://').last.split('#').first),
  ),
);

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
    });
  }
  // Entries as each panel's own generator writes them, in the file `from`
  // names, with the link each server is saved under.
  for (final line
      in File('test/fixtures/clash_panels.jsonl').readAsLinesSync()) {
    final server = jsonDecode(line) as Map;
    test('${server['id']} stays a link', () {
      final result = parseConfigBlob(
        'proxies: ${jsonEncode([server['proxy']])}',
      );
      expect(result.failures, isEmpty);
      expect(result.servers.single.rawLink, server['link']);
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
            mihomoLink(chain, vector['sourceName'] ?? vector['name'] ?? '');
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
            expect(server.rawLink, vector['link']);
          }
          if (vector['identity'] case final Map identity) {
            expect(server.port, identity['port']);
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
    final link = mihomoLink([
      {'type': 'ss'},
    ], '');
    final space = maximumLinkLength - link.length - 1;
    expect(
      mihomoLink([
        {'type': 'ss'},
      ], 'x' * space),
      hasLength(maximumLinkLength),
    );
    expect(
      () => mihomoLink([
        {'type': 'ss'},
      ], 'x' * (space + 1)),
      throwsFormatException,
    );
    Object child = true;
    for (var depth = 0; depth < 30; depth++) {
      child = [child];
    }
    expect(
      mihomoLink([
        {'key': child},
      ], ''),
      startsWith('mihomo://'),
    );
    expect(
      () => mihomoLink([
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
  - <<: *base
    reality-opts: {public-key: example}
  - {<<: *base, Reality_Opts: {}}
''');
    expect(result.servers, hasLength(2));
    for (final server in result.servers) {
      expect(server.rawLink, startsWith('mihomo://'));
      expect(_payload(server.rawLink).toLowerCase(), contains('reality'));
      expect(server.toString(), isNot(contains('secret')));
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
      '"tfo": false',
      '"mptcp": null',
      '"interface-name": "eth0"',
      '"routing-mark": 7',
      '"ip-version": "dual"',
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
        '"tfo": true',
        '"mptcp": true',
        '"ip-version": "ipv4"',
        '"client-fingerprint": "chrome"',
        '"smux": {"enabled": true}',
      ],
      'wireguard': [
        '"tfo": true',
        '"workers": 2',
        '"ip-version": "ipv4"',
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
        'a Trojan HTTPUpgrade',
        'type: trojan, password: p, network: ws, '
            'ws-opts: {v2ray-http-upgrade: true}',
      ),
      (
        'a second WebSocket header',
        'type: vless, uuid: u, network: ws, ws-opts: {headers: {X: y}}',
      ),
      ('headers for an HTTP proxy', 'type: http, headers: {X: y}'),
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

  test('a document names its type as the engine reads it', () {
    final result = parseConfigBlob('''
proxies:
  - {type: hy2, server: a.test, port: 1, password: p, ports: 1-9}
  - {Type: VLESS, server: a.test, port: 1, uuid: u, tfo: true}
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
      expect(() => mihomoLink([hop], name), throwsFormatException);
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
