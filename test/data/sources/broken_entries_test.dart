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
        1,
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
}
