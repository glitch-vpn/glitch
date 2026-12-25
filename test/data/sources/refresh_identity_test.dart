// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/refresh_identity.dart';

/// [proxy] with one thing changed, null where it has no such thing.
Map<String, Object?>? _changed(Map<String, Object?> proxy, String change) {
  final after = {...proxy};
  Map<String, Object?>? within(String options, String key, Object value) {
    final held = after[options];
    if (held is! Map || held[key] == null) return null;
    return after..[options] = {...held, key: value};
  }

  Map<String, Object?>? instead(List<String> keys, Object value) {
    final key = keys.where(after.containsKey).firstOrNull;
    return key == null ? null : (after..[key] = value);
  }

  return switch (change) {
    'name' => after..['name'] = 'other',
    'port' => after..['port'] = 444,
    'path' =>
      within('ws-opts', 'path', '/other') ??
          within('h2-opts', 'path', '/other') ??
          within('xhttp-opts', 'path', '/other') ??
          within('http-opts', 'path', ['/other']) ??
          within('grpc-opts', 'grpc-service-name', 'other'),
    'sni' => instead(['servername', 'sni'], 'other.example'),
    'id' => instead(['uuid', 'password', 'private-key', 'token'], 'other'),
    'type' when after['network'] != null =>
      after..['network'] = after['network'] == 'ws' ? 'tcp' : 'ws',
    'type' => null,
    _ => throw ArgumentError(change),
  };
}

List<ParsedServer> _answer(List<Map<String, Object?>> proxies) {
  final read = parseConfigBlob('proxies: ${jsonEncode(proxies)}');
  expect(read.failures, isEmpty);
  return read.servers;
}

/// Which of [saved] stay, each with the link it goes on under.
Map<String, String> _kept(List<String> saved, List<ParsedServer> answer) => {
  for (final server in answer)
    if (saved.contains(server.rawLink)) server.rawLink: server.rawLink,
  ...pairRefreshedServers(saved, answer),
};

void main() {
  List<Map<String, Object?>> lines(String name) => [
    for (final line in File('test/fixtures/$name').readAsLinesSync())
      jsonDecode(line) as Map<String, Object?>,
  ];

  // `first` and `later` are the answers of the rule at 066fba885, whose links
  // kept fewer options, run over its own links and over the ones stored now.
  final table = lines('refresh_pairs.jsonl');
  for (final (index, panel) in lines('clash_panels.jsonl').indexed) {
    test('${panel['id']} is told from one that differs in a field', () {
      final answers = table[index];
      expect(answers['id'], panel['id']);
      final proxy = panel['proxy']! as Map<String, Object?>;
      final before = _answer([proxy]).single;
      for (final (stage, saved) in [
        ('first', before.formerLink ?? before.rawLink),
        // A link that those versions stored too may still be theirs.
        if (before.formerLink != null) ('later', before.rawLink),
      ]) {
        final kept = {
          for (final change in (answers[stage]! as Map).keys)
            change:
                _kept([
                  saved,
                ], _answer([_changed(proxy, '$change')!])).isNotEmpty,
        };
        expect(kept, answers[stage], reason: stage);
      }
    });
  }

  // What the reader at 7128d812c, the last to know no document, stored of every
  // entry of the two files and of their kinds with options they leave inactive.
  // Regenerate it with that reader alone: another one proves nothing.
  test('no server stored before documents is lost on the update', () {
    final entries = [
      for (final panel in lines('clash_panels.jsonl')) panel['proxy']! as Map,
      for (final probe in lines('clash_probes.jsonl'))
        (probe['proxies']! as List).first as Map,
    ];
    final upgrades = lines('clash_upgrade.jsonl');
    // The first one is what an entry with a dialer dials through.
    final proxies = [
      for (final (index, upgrade) in upgrades.indexed)
        {
          for (final MapEntry(:key, :value)
              in ((upgrade['proxy'] ?? entries[index]) as Map).entries)
            '$key': key == 'dialer-proxy' ? 'n0' : value,
          'name': 'n$index',
        },
    ];
    final refused = <Object?>[];
    final saved = <String>[];
    for (final (index, proxy) in proxies.indexed) {
      final link = upgrades[index]['link'] as String?;
      if (link == null) continue;
      for (final name in [proxy['name'], 'other']) {
        final read = parseConfigBlob(
          'proxies: ${jsonEncode([
            {...proxy, 'name': name},
            {...proxies.first, 'server': 'dialer.example'},
          ])}',
        );
        if (read.failures.isNotEmpty) {
          refused.add(upgrades[index]['id']);
          break;
        }
        expect(_kept([link], read.servers), {
          link: read.servers.first.rawLink,
        }, reason: '${upgrades[index]['id']} as $name');
      }
      if (refused.lastOrNull != upgrades[index]['id']) saved.add(link);
    }
    expect(refused, ['wireguard||dialer-proxy', 'http|tls| with numbers']);

    final together = parseConfigBlob('proxies: ${jsonEncode(proxies)}').servers;
    final kept = _kept(saved, together);
    expect(saved.where((link) => !kept.containsKey(link)), isEmpty);
    expect(kept.values.toSet(), hasLength(saved.length));
  });

  const node = {'type': 'vless', 'server': 'a.test', 'port': 443, 'uuid': 'u'};
  String former(String name) =>
      'vless://u@a.test:443?encryption=none&type=tcp#$name';

  test('entries once saved as one link go by the first of them', () {
    final answer = _answer([
      {...node, 'name': 'n', 'global-padding': true},
      {...node, 'name': 'n', 'packet-addr': true},
    ]);
    expect(pairRefreshedServers([former('n')], answer), {
      former('n'): answer.first.rawLink,
    });
  });

  test('a renamed server that two entries may be pairs with neither', () {
    for (final other in [
      {...node, 'name': 'b', 'packet-addr': true},
      {...node, 'name': 'b'},
    ]) {
      final answer = _answer([
        {...node, 'name': 'a', 'global-padding': true},
        other,
      ]);
      expect(pairRefreshedServers([former('n')], answer), isEmpty);
    }
  });

  test('a renamed server is found beside one whose name stayed', () {
    final answer = _answer([
      {...node, 'name': 'new', 'global-padding': true},
      {...node, 'name': 'b', 'packet-addr': true},
    ]);
    expect(pairRefreshedServers([former('b'), former('old')], answer), {
      former('b'): answer.last.rawLink,
      former('old'): answer.first.rawLink,
    });
  });

  test('once a group holds a document, its links are the ones stored now', () {
    final saved = [
      former('old'),
      _answer([
        {...node, 'server': 'b.test', 'name': 'b', 'global-padding': true},
      ]).single.rawLink,
    ];
    final answer = _answer([
      {...node, 'name': 'new'},
      {...node, 'name': 'other', 'global-padding': true},
    ]);
    expect(pairRefreshedServers(saved, answer), {former('old'): former('new')});
  });

  test('ten thousand renamed servers pair within three seconds', () {
    final panels = [
      for (final panel in lines('clash_panels.jsonl'))
        panel['proxy']! as Map<String, Object?>,
    ];
    List<ParsedServer> servers(String name) => _answer([
      for (var index = 0; index < 10000; index++)
        {
          ...panels[index % panels.length],
          'server': 's$index.example',
          'name': '$name$index',
        },
    ]);
    final answer = servers('b');
    // These are the links older versions stored: the test of the update holds
    // them to it.
    final saved = [
      for (final server in servers('a')) server.formerLink ?? server.rawLink,
    ];

    final watch = Stopwatch()..start();
    final paired = pairRefreshedServers(saved, answer);
    expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
    expect(paired.length, 10000);
  });
}
