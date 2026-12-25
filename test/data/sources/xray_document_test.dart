// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/server_share_link.dart';
import 'package:glitch/data/sources/subscription_body.dart';

String _payload(String link) => utf8.decode(
  base64Url.decode(
    base64Url.normalize(link.split('://').last.split('#').first),
  ),
);

SubscriptionBody _import(List<Object> outbounds, {String remarks = 'n'}) =>
    parseSubscriptionBody(
      jsonEncode({'remarks': remarks, 'outbounds': outbounds}),
    );

Map<String, Object?> _vless({
  String tag = 'proxy',
  String address = 's.test',
  String id = 'u',
  Map<String, Object?> stream = const {},
}) => {
  'tag': tag,
  'protocol': 'vless',
  'settings': {'address': address, 'port': 443, 'id': id, 'encryption': 'none'},
  'streamSettings': stream,
};

void main() {
  // Configurations as each panel's own generator writes them, in the file
  // `from` names. A server is kept as its outbound, or as what `servers` says.
  final panels = [
    for (final line
        in File('test/fixtures/xray_panels.jsonl').readAsLinesSync())
      jsonDecode(line) as Map,
  ];
  for (final panel in panels) {
    test('${panel['id']}', () {
      final result = parseConfigBlob(jsonEncode(panel['configuration']));
      expect(result.failures, isEmpty);
      final expected = panel['servers'] as List;
      final outbounds = [
        for (final outbound in panel['configuration']['outbounds'] as List)
          if (!const {'freedom', 'blackhole'}.contains(outbound['protocol']))
            {...outbound as Map}..remove('tag'),
      ];
      expect(result.servers, hasLength(expected.length));
      for (final (index, server) in result.servers.indexed) {
        final want = expected[index] as Map;
        expect(server.name, want['name'] ?? 'Berlin');
        final link = server.rawLink;
        if (want['link'] case final hysteria2?) {
          expect(link, hysteria2);
        } else {
          expect(link, startsWith('xray://'));
          expect(
            jsonDecode(_payload(link)),
            want['document'] ?? [outbounds[index]],
          );
        }
      }
    });
  }

  test('a subscription of several configurations is read whole', () {
    final body = parseSubscriptionBody(
      jsonEncode([for (final panel in panels) panel['configuration']]),
    );
    expect(body.failures, isEmpty);
    expect(body.servers, hasLength(panels.length + 1));
    expect(body.placeholders, isEmpty);
    final note = panels.last['configuration'];
    expect(parseSubscriptionBody(jsonEncode([note])).placeholders, ['Berlin']);
  });

  // Copied from libglitchcore/internal/documentlink/testdata/vectors.json.
  final vectors =
      jsonDecode(File('test/fixtures/document_vectors.json').readAsStringSync())
          as List;
  for (final vector in vectors.cast<Map>()) {
    if (vector['xray'] case final String source) {
      test('import ${vector['id']}', () {
        // The core's vectors are of the form alone, and name no user.
        const address = '"address":"2001:db8::1"';
        final result = parseConfigBlob(
          source.replaceAll(address, '$address,"id":"u"'),
        );
        if (vector['unsupported'] == true) {
          expect(result.failures.first, isA<UnsupportedServer>());
          // A hop that no server carries is a server of its own.
          expect(
            result.servers.where((server) => server.host == 'a.test'),
            isEmpty,
          );
          return;
        }
        expect(result.failures, isEmpty);
        expect(
          _payload(result.servers.first.rawLink),
          _payload(vector['link']).replaceAll(address, '$address,"id":"u"'),
        );
      });
    }
  }

  test('a server behind another carries it and is the only one listed', () {
    final result = _import([
      _vless(
        stream: {
          'sockopt': {'dialerProxy': 'hop'},
        },
      ),
      _vless(tag: 'hop', address: 'hop.test'),
    ]);
    expect(result.failures, isEmpty);
    expect(result.servers.single.host, 's.test');
    final hops = jsonDecode(_payload(result.servers.single.rawLink)) as List;
    expect(hops.map((hop) => (hop as Map)['settings']['address']), [
      's.test',
      'hop.test',
    ]);
  });

  test('a hop goes off the list whether or not its server reads', () {
    const toHop = {
      'sockopt': {'dialerProxy': 'hop'},
    };
    for (final (front, servers, refused) in [
      ({..._vless(address: ''), 'streamSettings': toHop}, <String>[], 1),
      ({..._vless(id: ''), 'streamSettings': toHop}, ['s.test'], 0),
      // Of a length the link has room for only while a letter is a byte.
      ({..._vless(), 'streamSettings': toHop, 'x': 'я' * 30000}, <String>[], 1),
      ({..._vless(), 'streamSettings': toHop, 'x': 'x' * 50000}, <String>[], 1),
      (
        {
          ..._vless(),
          'proxySettings': {'tag': 'hop'},
        },
        <String>[],
        1,
      ),
      // Xray reads the word in the socket options alone.
      (
        {
          ..._vless(),
          'settings': {..._vless()['settings']! as Map, 'dialerProxy': 'hop'},
        },
        ['hop.test'],
        1,
      ),
      // And an empty one as none.
      (
        _vless(
          stream: {
            'sockopt': {'dialerProxy': ''},
          },
        ),
        ['s.test', 'hop.test'],
        0,
      ),
    ]) {
      final result = _import([front, _vless(tag: 'hop', address: 'hop.test')]);
      expect(result.failures, hasLength(refused));
      expect(result.servers.map((server) => server.host), servers);
    }
    final nameless = _vless(
      tag: '',
      stream: {
        'sockopt': {'dialerProxy': ''},
      },
    );
    expect(_import([nameless]).servers, hasLength(1));
  });

  test('an outbound that says what it is twice never empties the list', () {
    const settings =
        '"settings":{"address":"a.test","port":1,"id":"u","encryption":"none"}';
    for (final outbound in [
      '{"protocol":"freedom","protocol":"vless",$settings}',
      '{"protocol":"freedom","Protocol":"vless",$settings}',
      '{"protocol":"freedom",$settings}',
      '{"protocol":"freedom","protocol":"vless"}',
    ]) {
      final body = parseSubscriptionBody('{"outbounds":[$outbound]}');
      expect(body.servers, isEmpty);
      expect(body.failures, hasLength(1), reason: outbound);
    }
    const own = '[{"protocol":"freedom"},{"protocol":"blackhole"}]';
    expect(
      parseSubscriptionBody('{"outbounds":$own,"outbounds":[]}').failures,
      hasLength(1),
    );
    final twice = parseSubscriptionBody(
      jsonEncode({
        'outbounds': [
          {'protocol': 'freedom'},
        ],
        'Outbounds': [_vless()],
      }),
    );
    expect(twice.failures, hasLength(1));
  });

  test('a server that would dial another way is refused by its name', () {
    final cut = {
      'tag': 'cut',
      'protocol': 'freedom',
      'settings': {
        'fragment': {'packets': '1-3', 'length': '1', 'interval': '1'},
      },
    };
    Map<String, Object?> behind(String target) => _vless(
      stream: {
        'sockopt': {'dialerProxy': target},
      },
    );
    for (final outbounds in [
      [behind('absent')],
      [
        behind('block'),
        {'tag': 'block', 'protocol': 'blackhole'},
      ],
      [behind('two'), _vless(tag: 'two'), _vless(tag: 'two')],
      [behind('proxy')],
      [
        behind('cut'),
        {
          ...cut,
          'proxySettings': {'tag': 'other'},
        },
      ],
      [
        behind('cut'),
        {
          ...cut,
          'streamSettings': {
            'sockopt': {'dialerProxy': 'other'},
          },
        },
      ],
      [
        behind('cut'),
        {
          ...cut,
          'settings': {
            'noises': [
              {'type': 'rand', 'packet': '1', 'applyTo': 'ipv4'},
            ],
          },
        },
      ],
      [
        {
          ..._vless(),
          'proxySettings': {'tag': 'other'},
        },
      ],
      [
        {'protocol': 'vless', 'settings': <String, Object?>{}},
      ],
      [
        {'protocol': 'other', 'settings': <String, Object?>{}},
      ],
    ]) {
      final result = _import(outbounds);
      expect(result.failures.first, isA<UnsupportedServer>());
      expect(result.failures.first.entry, startsWith('n'));
      expect(
        result.servers.where((server) => server.name == 'n proxy'),
        isEmpty,
      );
    }
  });

  test('a bad outbound costs no other server', () {
    const good =
        '{"protocol":"trojan","settings":{"address":"a.test","port":443,"password":"p"},"streamSettings":{"security":"tls"}}';
    for (final bad in [
      '{"protocol":"trojan","settings":{"address":"a.test","address":"b.test","port":443,"password":"p"}}',
      '{"protocol":"trojan","settings":{"address":"a.test","Address":"b.test","port":443,"password":"p"}}',
      '{"protocol":"trojan","settings":{"address":"a.test","port":443,"password":"p","x":1e999}}',
      '{"protocol":"trojan","settings":{"address":"a.test","port":443,"password":"p","x":${'[' * 40}${']' * 40}}}',
      '{"protocol":"trojan","settings":{"address":"a.test","port":443,"password":"${'p' * maximumLinkLength}"}}',
    ]) {
      final result = parseConfigBlob(
        '[{"remarks":"Bad","outbounds":[$bad]},{"remarks":"Good","outbounds":[$good]}]',
      );
      expect(result.failures.single.entry, 'Bad');
      expect(result.servers.single.name, 'Good');
    }
  });

  test('an outbound without its protocol is a server that did not read', () {
    final broken = {..._vless()}..remove('protocol');
    final rest = [
      {'tag': 'direct', 'protocol': 'freedom'},
      {'tag': 'block', 'protocol': 'blackhole'},
    ];
    for (final proxy in [
      broken,
      {...broken, 'protocol': 5},
      null,
      'x',
    ]) {
      final body = parseSubscriptionBody(
        jsonEncode({
          'remarks': 'n',
          'outbounds': [proxy, ...rest],
        }),
      );
      expect(body.servers, isEmpty);
      expect(body.failures.single, isA<UnsupportedServer>());
    }
  });

  test('servers that dial through each other in a ring are not offered', () {
    Map<String, Object?> behind(String tag, String target) => _vless(
      tag: tag,
      stream: {
        'sockopt': {'dialerProxy': target},
      },
    );
    final result = _import([behind('a', 'b'), behind('b', 'a'), _vless()]);
    expect(result.servers.single.host, 's.test');
  });

  test('a Trojan without TLS never becomes a link, which would force it', () {
    for (final stream in [
      {'security': 'none'},
      {'security': ''},
      <String, Object?>{},
    ]) {
      final server =
          _import([
            {
              'protocol': 'trojan',
              'settings': {'address': 'a.test', 'port': 443, 'password': 'p'},
              'streamSettings': stream,
            },
          ]).servers.single;
      expect(server.rawLink, startsWith('xray://'));
      expect(server.security, isNull);
      expect(server.isUnencrypted, isTrue);
    }
  });

  test('a transport named twice is shown as Xray reads it', () {
    final stream = {'network': 'tcp', 'method': 'ws'};
    expect(_import([_vless(stream: stream)]).servers.single.transport, 'ws');
  });

  test('a Hysteria2 server is a link only where the link says it whole', () {
    String linkOf(Map<String, Object?> stream) =>
        _import([
          {
            'protocol': 'hysteria',
            'settings': {'version': 2, 'address': 'a.test', 'port': 443},
            'streamSettings': {
              'network': 'hysteria',
              'security': 'tls',
              'hysteriaSettings': {'version': 2, 'auth': 'p'},
              ...stream,
            },
          },
        ]).servers.single.rawLink;
    expect(linkOf({}), 'hysteria2://p@a.test:443#n');
    expect(
      linkOf({
        'tlsSettings': {'serverName': 's.test', 'allowInsecure': true},
        'finalmask': {
          'udp': [
            {
              'type': 'salamander',
              'settings': {'password': 'made up'},
            },
          ],
        },
      }),
      'hysteria2://p@a.test:443?sni=s.test&insecure=1&obfs=salamander'
      '&obfs-password=made%20up#n',
    );
    for (final stream in [
      {
        'tlsSettings': {'echConfigList': 'QUJD'},
      },
      {'security': 'none'},
    ]) {
      expect(linkOf(stream), startsWith('xray://'));
    }
    // A mask with more than a password is said in Xray's words.
    expect(
      linkOf({
        'finalmask': {
          'udp': [
            {
              'type': 'salamander',
              'settings': {'password': 'made-up', 'packetSize': '100-200'},
            },
          ],
        },
      }),
      startsWith('hysteria2://p@a.test:443?fm='),
    );
  });

  test('an address never turns into another server in the link', () {
    for (final address in [
      'a.test/x',
      'a.test?x',
      'a.test#x',
      'u@a.test',
      '2001:DB8::1',
    ]) {
      final outbound = {
        'protocol': 'hysteria',
        'settings': {'version': 2, 'address': address, 'port': 443},
        'streamSettings': {
          'security': 'tls',
          'hysteriaSettings': {'version': 2, 'auth': 'p'},
        },
      };
      final result = _import([outbound]);
      expect(result.servers.length + result.failures.length, 1);
      for (final server in result.servers) {
        expect(server.host.toLowerCase(), address.toLowerCase());
        expect(server.port, 443);
      }
    }
  });

  test('sing-box and broken JSON stay refused', () {
    for (final body in [
      '{"outbounds":[{"type":"vless","tag":"a","server":"a.test"}]}',
      '{"outbounds":[{"type":"direct"}],"inbounds":[{"protocol":"socks"}]}',
      '{"outbounds":[{"protocol":"vless"',
    ]) {
      final result = parseSubscriptionBody(body);
      expect(result.servers, isEmpty);
      expect(result.failures.single, isA<UnsupportedScheme>());
    }
  });

  test('hostile sizes end within the budget', () {
    final many = [
      for (var index = 0; index < 10000; index++)
        _vless(
          tag: 't$index',
          stream: {
            'sockopt': {'dialerProxy': 'hop'},
          },
        ),
      {
        'tag': 'hop',
        'protocol': 'socks',
        'settings': {'address': 'h.test', 'port': 1, 'x': 'x' * 20000},
      },
    ];
    final watch = Stopwatch()..start();
    final result = _import(many);
    expect(result.servers.length, lessThan(400));
    expect(
      result.servers.length + result.failures.length,
      greaterThanOrEqualTo(10000),
    );
    expect(watch.elapsed, lessThan(const Duration(seconds: 15)));
    expect(
      parseSubscriptionBody(
        '{"outbounds":[{"protocol":"vless","x":${'[' * 100000}',
      ).servers,
      isEmpty,
    );
  });

  test('neither a name nor a refusal shows a secret', () {
    final result = _import([
      _vless(id: 'secret-id', stream: {'network': 'other', 'x': 1}),
      {
        'protocol': 'trojan',
        'settings': {'password': 'secret-id'},
      },
    ]);
    expect(result.servers.toString(), isNot(contains('secret-id')));
    expect(result.failures.toString(), isNot(contains('secret-id')));
  });

  test('a copied configuration is read back as the same server', () {
    final server =
        _import([
          _vless(
            stream: {
              'sockopt': {'tcpFastOpen': true},
            },
          ),
        ]).servers.single;
    expect(server.rawLink, startsWith('xray://'));
    final copied = sharedServerText(server.rawLink)!;
    expect(parseConfigBlob(copied).servers.single, server);
  });
}
