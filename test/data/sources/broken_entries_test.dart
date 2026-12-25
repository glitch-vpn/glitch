// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/entry_reader.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/refresh_identity.dart';
import 'package:glitch/data/sources/server_share_link.dart';
import 'package:glitch/data/sources/share_link_server.dart';
import 'package:glitch/data/sources/subscription_body.dart';
import 'package:glitch/data/vpn/server_transport_names.dart';

/// Stands in the text for what `jsonEncode` cannot write.
const _raw = {
  '@nan@': 'NaN',
  '@huge@': '1e999',
  '@octal@': '017',
  '@deep@': null,
};

final _values = <Object?>[
  null, '', ' ', 'x', 'a,b', '%', 'a b', 'http://', '::', '[::1]', 'я', //
  '\u0000', '\n[Peer]', '\ud800', '\u2028', '0', '443', '65536', 'true',
  0, -1, 1, 1.5, 1e300, 65536, 9007199254740993, true, false,
  'direct',
  'freedom',
  <Object?>[],
  <String, Object?>{},
  [null],
  [443, 444],
  ['a', 'b'],
  [[]],
  [<String, Object?>{}], {'a': <Object?>[]}, {'': ''}, 'x' * 70000,
  ..._raw.keys,
];

/// [entry] with one field, at any depth, replaced, removed or said twice.
Object? _broken(Object? entry, Random random) {
  final copy = jsonDecode(jsonEncode(entry));
  final places = <(Object, Object)>[];
  void collect(Object? node) {
    if (node is Map) {
      for (final key in node.keys) {
        places.add((node, key as Object));
        collect(node[key]);
      }
    } else if (node is List) {
      for (final (index, child) in node.indexed) {
        places.add((node, index));
        collect(child);
      }
    }
  }

  collect(copy);
  final (container, key) = places[random.nextInt(places.length)];
  final value = _values[random.nextInt(_values.length)];
  if (container is Map) {
    switch (random.nextInt(8)) {
      case 0:
        container.remove(key);
      case 1:
        container['$key'.toUpperCase()] = value;
      default:
        container[key] = value;
    }
  } else {
    (container as List)[key as int] = value;
  }
  return copy;
}

String _text(Object? document) {
  var text = jsonEncode(document);
  for (final MapEntry(:key, :value) in _raw.entries) {
    final deep = '${'[' * 4100}${']' * 4100}';
    text = text.replaceAll('"$key"', value ?? deep);
  }
  return text;
}

/// Everything the app later asks of a stored server.
void _use(ParsedServer server, String reason) {
  final link = server.rawLink;
  expect(parseLink(link), isA<LinkParsed>(), reason: reason);
  expect((parseLink(link) as LinkParsed).server, server, reason: reason);
  skipsCertificateCheck(server.protocol, link);
  expect(server.security, anyOf(isNull, 'tls', 'reality'));
  serverTransportNames(link, address: server.host);
  expect(
    pairRefreshedServers(['$link '], [server]),
    isA<Map<String, String>>(),
  );
  final shared = sharedServerText(link);
  expect(shared, isNotNull, reason: reason);
  expect(parseConfigBlob(shared!).servers.single, server, reason: reason);
  // The protocols whose confirmation offers a fingerprint.
  if (const {
    ServerProtocol.vless,
    ServerProtocol.vmess,
    ServerProtocol.trojan,
  }.contains(server.protocol)) {
    expect(
      parseLink(linkWithFingerprint(link, 'chrome')),
      isA<LinkParsed>(),
      reason: reason,
    );
  }
}

void main() {
  List<Map<String, Object?>> lines(String name) => [
    for (final line in File('test/fixtures/$name').readAsLinesSync())
      jsonDecode(line) as Map<String, Object?>,
  ];
  final proxies = <Object?>[
    for (final panel in lines('clash_panels.jsonl')) panel['proxy'],
    for (final probe in lines('clash_probes.jsonl'))
      (probe['proxies']! as List).first,
  ];
  final configurations = [
    for (final panel in lines('xray_panels.jsonl'))
      {'outbounds': (panel['configuration']! as Map)['outbounds']},
  ];

  const trojan = {
    'type': 'trojan',
    'server': 'good.test',
    'port': 443,
    'password': 'p',
  };
  const outbound = {
    'protocol': 'trojan',
    'settings': {'address': 'good.test', 'port': 443, 'password': 'p'},
    'streamSettings': {'security': 'tls'},
  };

  /// The healthy entries stand on both sides of the broken one.
  void check(String text, Random random, int broken) {
    final isPacked = random.nextInt(8) == 0;
    final body = parseSubscriptionBody(
      isPacked ? base64Encode(utf8.encode(text)) : text,
    );
    final reason = text.length > 3000 ? text.substring(0, 3000) : text;
    expect(
      [
        body.servers.firstOrNull?.name,
        if (body.servers.isNotEmpty) body.servers.last.name,
      ],
      ['First', 'Last'],
      reason: reason,
    );
    final own = body.servers.sublist(1, body.servers.length - 1);
    expect(
      own.length + body.failures.length,
      greaterThanOrEqualTo(broken),
      reason: reason,
    );
    for (final server in own) {
      _use(server, reason);
    }
  }

  test('an entry whose reader throws is refused and the rest are read', () {
    final reader = EntryReader();
    final server = parseLink('trojan://p@good.test:443#Good');
    reader
      ..read(() => throw StateError('any'), const UnsupportedServer('one'))
      ..read(() => [server], const UnsupportedServer('two'))
      ..read(() => const [], const UnsupportedServer('three'));
    expect(reader.servers.single.name, 'Good');
    expect(reader.failures.map((failure) => failure.entry), ['one', 'three']);
  });

  test('a broken Clash proxy costs itself alone', () {
    final random = Random(1107);
    for (var round = 0; round < 6000; round++) {
      final entry = _broken(proxies[random.nextInt(proxies.length)], random);
      check(
        'proxies: ${_text([
          {...trojan, 'name': 'First'},
          entry,
          {...trojan, 'name': 'Last', 'port': 444},
        ])}',
        random,
        // One that calls itself a built-in goes unsaid beside servers.
        entry is Map && entry['type'] == 'direct' ? 0 : 1,
      );
    }
  });

  test('a broken Xray outbound costs itself alone', () {
    final random = Random(1107);
    for (var round = 0; round < 6000; round++) {
      final entry = _broken(
        configurations[random.nextInt(configurations.length)],
        random,
      );
      check(
        _text([
          {
            'remarks': 'First',
            'outbounds': [outbound],
          },
          entry,
          {
            'remarks': 'Last',
            'outbounds': [outbound],
          },
        ]),
        random,
        // An empty list of outbounds has none to refuse.
        entry is Map && '${entry['outbounds']}' == '[]' ? 0 : 1,
      );
    }
  });

  test('a broken link costs itself alone', () {
    final random = Random(1107);
    final links = [
      for (final proxy in proxies)
        for (final server
            in parseConfigBlob('proxies: ${_text([proxy])}').servers)
          server.rawLink,
    ];
    for (var round = 0; round < 6000; round++) {
      final link = links[random.nextInt(links.length)];
      final start = random.nextInt(link.length);
      final end = min(link.length, start + random.nextInt(4));
      final marks = [
        '',
        '%',
        '%zz',
        '\u0000',
        '@',
        ':',
        '#',
        '[',
        '?',
        'é',
        '//',
      ];
      final broken = link.replaceRange(
        start,
        end,
        marks[random.nextInt(marks.length)],
      );
      if (broken.startsWith('#')) continue;
      check(
        'trojan://p@good.test:443#First\n$broken\ntrojan://p@good.test:444#Last',
        random,
        1,
      );
    }
  });

  bool clears(SubscriptionBody body) =>
      body.servers.isEmpty && body.failures.isEmpty;
  final servers = [
    for (final proxy in proxies)
      if ('${(proxy! as Map)['server']}' != '192.0.2.1') proxy,
  ];

  // What the panels write in a server's place, and what stands beside it.
  const zeros = '00000000-0000-0000-0000-000000000000';
  const clashNotes = [
    {'name': 'Over', 'type': 'socks5', 'server': '192.0.2.1', 'port': 1},
    {
      ...{'name': 'Over', 'type': 'vless', 'server': '0.0.0.0', 'port': 1},
      'uuid': zeros,
    },
  ];
  const xrayNotes = [
    {
      'protocol': 'socks',
      'settings': {'address': '192.0.2.1', 'port': 1},
    },
    {
      'protocol': 'vless',
      'settings': {
        'vnext': [
          {
            'address': '0.0.0.0',
            'port': 1,
            'users': [
              {'id': zeros, 'encryption': 'none'},
            ],
          },
        ],
      },
    },
  ];
  const clashHelpers = [
    {'name': 'D', 'type': 'direct'},
    {'name': 'R', 'type': 'reject'},
  ];
  const xrayHelpers = [
    {'tag': 'direct', 'protocol': 'freedom'},
    {'tag': 'block', 'protocol': 'blackhole'},
  ];

  test('a broken entry by itself never says that there are no servers', () {
    final random = Random(1107);
    for (var round = 0; round < 3000; round++) {
      final proxy = _broken(servers[random.nextInt(servers.length)], random);
      final outbounds = _broken(
        (configurations[random.nextInt(configurations.length)]['outbounds']!
                as List)
            .first,
        random,
      );
      final helps = random.nextBool();
      for (final text in [
        'proxies: ${_text([proxy, if (helps) ...clashHelpers])}',
        _text({
          'remarks': 'n',
          'outbounds': [outbounds, if (helps) ...xrayHelpers],
        }),
      ]) {
        final reason = text.length > 3000 ? text.substring(0, 3000) : text;
        final body = parseSubscriptionBody(text);
        // The broken field may be one the note does not need.
        if (body.placeholders.isNotEmpty) continue;
        expect(clears(body), isFalse, reason: reason);
      }
    }
  });

  test('only a list that stands once and holds notes alone clears one', () {
    const server = {
      ...{'type': 'ss', 'server': 'a.test', 'port': 1},
      ...{'cipher': 'c', 'password': 'p'},
    };
    void checkLists(
      String Function(List<(String, Object)> lists) write,
      List<String> names,
      Map<Object, bool> lists,
    ) {
      for (final MapEntry(key: list, value: saysNone) in lists.entries) {
        final text = write([(names.first, list)]);
        expect(clears(parseSubscriptionBody(text)), saysNone, reason: text);
        for (final other in lists.keys) {
          for (final name in names) {
            for (final twice in [
              write([(names.first, list), (name, other)]),
              write([(name, list), (names.first, other)]),
            ]) {
              expect(
                clears(parseSubscriptionBody(twice)),
                isFalse,
                reason: twice,
              );
            }
          }
        }
      }
    }

    checkLists(
      (lists) =>
          [
            for (final (name, list) in lists) '$name: ${jsonEncode(list)}\n',
          ].join(),
      ['proxies', 'Proxies', 'PROXIES'],
      {
        <Object>[]: true,
        for (final note in clashNotes) ...{
          [note]: true,
          [note, ...clashHelpers]: true,
          [note, server]: false,
        },
        clashNotes: true,
        clashHelpers: false,
        <String, Object>{}: false,
        '': false,
        [server]: false,
        [null]: false,
      },
    );
    checkLists(
      (lists) =>
          '{"remarks":"n",${[for (final (name, list) in lists) '"$name":${jsonEncode(list)}'].join(',')}}',
      ['outbounds', 'Outbounds', 'OUTBOUNDS'],
      {
        <Object>[]: false,
        for (final note in xrayNotes) ...{
          [note]: true,
          [note, ...xrayHelpers]: true,
          [note, outbound]: false,
        },
        xrayHelpers: false,
        [xrayHelpers.last]: false,
        [outbound]: false,
        [null]: false,
      },
    );
    for (final text in [
      '[]',
      '{}',
      '# comment',
      '#profile-title: Panel\n# comment',
      for (final list in [
        <Object>[],
        ...clashNotes.map((note) => [note]),
      ])
        'proxies: ${jsonEncode(list)}\n'
            'proxy-providers: {p: {type: inline, payload: ${jsonEncode([server])}}}',
      jsonEncode([
        {
          'remarks': 'n',
          'outbounds': [xrayNotes.first],
        },
        {'remarks': 'm', 'outbounds': xrayHelpers},
      ]),
    ]) {
      expect(clears(parseSubscriptionBody(text)), isFalse, reason: text);
    }
    expect(clears(parseSubscriptionBody('#profile-title: Panel')), isTrue);
  });

  test('an unread entry says its name and nothing else of it', () {
    const secret = 'hunter2secret';
    final random = Random(1107);
    final forms = [
      secret,
      Uri.encodeComponent('trojan://$secret@h'),
      Uri.encodeComponent(Uri.encodeComponent('trojan://$secret@h')),
      base64Encode(utf8.encode(secret)),
    ];
    bool shows(String text) =>
        text.contains(secret) || text.contains(forms.last);
    void checkText(String text, {required bool inName}) {
      for (final failure in parseSubscriptionBody(text).failures) {
        final reason = '$text\n$failure';
        expect(shows('$failure'), isFalse, reason: reason);
        final scheme = failure is UnsupportedScheme ? failure.scheme : '';
        expect(shows(scheme), isFalse, reason: reason);
        if (!inName) expect(shows(failure.entry), isFalse, reason: reason);
      }
    }

    for (final form in forms) {
      for (final link in [
        '$form://a.test:443',
        'trojan://$form@',
        'vmess://$form',
        'vless://u@a.test#$form',
        form,
      ]) {
        checkText(link, inName: false);
      }
      for (final entry in [...proxies, outbound]) {
        final map = entry! as Map;
        final fields = map.keys.toList();
        for (var round = 0; round < 4; round++) {
          final field = fields[random.nextInt(fields.length)];
          final planted = {...map, field: form};
          // Refused whatever the field did to it.
          if (field != 'port') planted['port'] = {'x': form};
          final isXray = map == outbound;
          if (isXray && field != 'settings') planted['settings'] = {'x': form};
          checkText(
            isXray
                ? jsonEncode({
                  'outbounds': [planted],
                })
                : 'proxies: ${jsonEncode([planted])}',
            inName: field == 'name' || field == 'tag',
          );
        }
      }
    }
  });

  test('a hop is never a server of its own', () {
    final random = Random(1107);
    for (var round = 0; round < 3000; round++) {
      final count = 1 + random.nextInt(5);
      final targets = <String>{};
      Map<String, Object?> dialing(String target) {
        targets.add(target);
        return {
          'sockopt': {'dialerProxy': target},
        };
      }

      String tag() => 't${random.nextInt(count + 1)}';
      final outbounds = [
        for (var index = 0; index < count; index++)
          {
            'tag': 't$index',
            'protocol': random.nextInt(9) == 0 ? 'other' : 'vless',
            'settings': {
              'address': 'h$index.test',
              'port': random.nextInt(6) == 0 ? '0' : 443,
              if (random.nextInt(4) > 0) 'id': 'u',
            },
            'streamSettings': switch (random.nextInt(4)) {
              0 => dialing(tag()),
              1 => {
                'network': 'xhttp',
                'xhttpSettings': {
                  'extra': {'downloadSettings': dialing(tag())},
                },
              },
              _ => <String, Object?>{},
            },
          },
        ...xrayHelpers,
      ];
      final text = jsonEncode([
        {'remarks': 'n', 'outbounds': outbounds},
        {
          'remarks': 'Itself',
          'outbounds': [
            {
              ...outbound,
              'settings': {
                ...outbound['settings']! as Map,
                'address': 'h0.test',
              },
            },
          ],
        },
      ]);
      final body = parseSubscriptionBody(text);
      expect(body.servers.last.name, 'Itself', reason: text);
      expect(body.servers.last.host, 'h0.test', reason: text);
      final own = body.servers.sublist(0, body.servers.length - 1);
      expect(own.length + body.failures.length, isPositive, reason: text);
      for (final server in own) {
        final name = 't${server.host.substring(1, 2)}';
        expect(targets, isNot(contains(name)), reason: text);
      }
    }
  });

  test('a quoted port is the port it reads as, alone and as a hop', () {
    List<ParsedServer> read(Object? proxy, Object port) =>
        parseConfigBlob(
          'proxies: ${jsonEncode([
            {...proxy! as Map, 'port': port}..remove('dialer-proxy'),
            {
              ...{'name': 'front', 'type': 'ss', 'server': 'f.test'},
              ...{'port': port, 'cipher': 'c', 'password': 'p'},
              'dialer-proxy': (proxy as Map)['name'],
            },
          ])}',
        ).servers;
    for (final proxy in proxies) {
      expect(read(proxy, '0443'), read(proxy, 443), reason: '$proxy');
    }
    for (final configuration in configurations) {
      final text = jsonEncode(configuration);
      expect(
        parseConfigBlob(text.replaceAll('"port":443', '"port":"0443"')).servers,
        parseConfigBlob(text).servers,
        reason: text,
      );
    }
  });

  test('an option the reader does not know is never dropped', () {
    // Names that say something of this device alone, where it reads them.
    const names = ['x', 'ping-interval', 'max-streams', 'tfo', 'mptcp'];
    void changes(Map<Object?, Object?> proxy, Map<Object?, Object?> changed) {
      List<Object?> read(Map<Object?, Object?> entry) {
        final body = parseConfigBlob('proxies: ${jsonEncode([entry])}');
        return [for (final server in body.servers) server.rawLink];
      }

      expect(read(changed), isNot(read(proxy)), reason: '$changed');
    }

    for (final proxy in proxies.cast<Map<Object?, Object?>>()) {
      if (proxy['type'] == 'vless' && proxy['network'] == 'ws') {
        changes(proxy, {
          ...proxy,
          'ws-headers': {'X': 'y'},
        });
      }
      for (final options in ['ws-opts', 'http-opts']) {
        final held = proxy[options];
        if (held is! Map ||
            options != '${proxy['network']}-opts' ||
            proxy.containsKey('dialer-proxy')) {
          continue;
        }
        for (final name in names) {
          for (final value in ['', 'y']) {
            changes(proxy, {
              ...proxy,
              options: {
                ...held,
                'headers': {
                  ...?(held['headers'] as Map?),
                  name: options == 'ws-opts' ? value : [value],
                },
              },
            });
          }
          changes(proxy, {
            ...proxy,
            options: {...held, name: 'y'},
          });
        }
      }
    }
  });
}
