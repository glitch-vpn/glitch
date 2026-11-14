// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/config_editor/config_syntax.dart';

/// `kind: text` for each run, so an assertion reads as the colouring does.
List<String> _runs(String text) => [
  for (final span in highlightConfig(text))
    '${span.kind.name}:${text.substring(span.start, span.end)}',
];

void main() {
  group('detectConfigFormat', () {
    test('reads the three formats and leaves a link plain', () {
      expect(detectConfigFormat('[Interface]\nKey = 1'), ConfigFormat.ini);
      expect(detectConfigFormat('# note\n[Peer]\n'), ConfigFormat.ini);
      expect(detectConfigFormat('proxies:\n  - name: a'), ConfigFormat.yaml);
      expect(detectConfigFormat('- name: a\n  type: ss'), ConfigFormat.yaml);
      expect(detectConfigFormat('{"outbounds": []}'), ConfigFormat.json);
      expect(detectConfigFormat('[{"a": 1}]'), ConfigFormat.json);
      expect(
        detectConfigFormat('vless://uuid@a.example.com:443#A'),
        ConfigFormat.plain,
      );
      expect(
        detectConfigFormat('https://spellbox.io/sub/1'),
        ConfigFormat.plain,
      );
      expect(detectConfigFormat('just some words'), ConfigFormat.plain);
      expect(detectConfigFormat(''), ConfigFormat.plain);
    });
  });

  group('INI', () {
    test('colours sections, keys, punctuation, strings, numbers, comments', () {
      const text =
          '[Interface]\n'
          'PrivateKey = abc=\n'
          'ListenPort = 51820\n'
          '# note\n'
          '[Peer]\n'
          'AllowedIPs = 10.0.0.2/32, ::/0\n';
      expect(_runs(text), [
        'section:[Interface]',
        'key:PrivateKey',
        'punctuation:=',
        'string:abc=',
        'key:ListenPort',
        'punctuation:=',
        'number:51820',
        'comment:# note',
        'section:[Peer]',
        'key:AllowedIPs',
        'punctuation:=',
        'string:10.0.0.2/32',
        'punctuation:,',
        'string:::/0',
      ]);
    });
  });

  group('YAML', () {
    test('a top-level key with no value is a section, the rest are keys', () {
      const text =
          'proxies:\n'
          '  - name: "spellbox-ams"\n'
          '    port: 443\n'
          '    udp: true\n'
          '    tags: [a, 2]\n'
          '# end\n';
      expect(_runs(text), [
        'section:proxies',
        'punctuation::',
        'punctuation:-',
        'key:name',
        'punctuation::',
        'string:"spellbox-ams"',
        'key:port',
        'punctuation::',
        'number:443',
        'key:udp',
        'punctuation::',
        'number:true',
        'key:tags',
        'punctuation::',
        'punctuation:[',
        'string:a',
        'punctuation:,',
        'number:2',
        'punctuation:]',
        'comment:# end',
      ]);
    });

    test('a top-level key with a value is a key', () {
      expect(_runs('mode: rule\nport: 7890\n'), [
        'key:mode',
        'punctuation::',
        'string:rule',
        'key:port',
        'punctuation::',
        'number:7890',
      ]);
    });
  });

  group('JSON', () {
    test('tells a key from a string and colours numbers and literals', () {
      const text = '{"tag": "proxy", "port": 443, "on": true, "x": null}';
      expect(_runs(text), [
        'punctuation:{',
        'key:"tag"',
        'punctuation::',
        'string:"proxy"',
        'punctuation:,',
        'key:"port"',
        'punctuation::',
        'number:443',
        'punctuation:,',
        'key:"on"',
        'punctuation::',
        'number:true',
        'punctuation:,',
        'key:"x"',
        'punctuation::',
        'number:null',
        'punctuation:}',
      ]);
    });

    test('an escaped quote does not end a string', () {
      const text = r'{"a": "x\"y"}';
      expect(_runs(text), contains(r'string:"x\"y"'));
    });
  });

  group('plain text', () {
    test('a link and unknown text have no spans', () {
      expect(highlightConfig('vless://u@h:443?type=tcp#n'), isEmpty);
      expect(highlightConfig('hello world'), isEmpty);
    });
  });

  group('the limits', () {
    test('2000 lines are highlighted, 2001 are plain', () {
      final within = '[Interface]\n${'A = 1\n' * 1998}A = 1';
      final over = '[Interface]\n${'A = 1\n' * 1999}A = 1';
      expect(countLines(within), 2000);
      expect(countLines(over), 2001);
      expect(highlightConfig(within), isNotEmpty);
      expect(highlightConfig(over), isEmpty);
    });

    test('64 KB are highlighted, one more unit is plain', () {
      const head = '{"a": "';
      const tail = '"}';
      final fill = 'x' * (maximumHighlightedLength - head.length - tail.length);
      final within = '$head$fill$tail';
      expect(within.length, maximumHighlightedLength);
      expect(highlightConfig(within), isNotEmpty);
      expect(highlightConfig('$within '), isEmpty);
    });
  });

  test('a 64 KB paste is coloured within a frame budget', () {
    final line = 'AllowedIPs = 10.0.0.2/32, 10.0.0.3/32, 10.0.0.4/32, ::/0\n';
    final body = StringBuffer('[Interface]\n');
    while (body.length < maximumHighlightedLength - line.length) {
      body.write(line);
    }
    final text = body.toString();
    expect(isHighlightable(text), isTrue);
    final timer = Stopwatch()..start();
    final spans = highlightConfig(text);
    timer.stop();
    // The measured figure is in the card's report; this guards the order of
    // magnitude, since a frame is 16 ms and the editor runs it on the UI thread.
    expect(spans.length, greaterThan(5000));
    expect(timer.elapsedMilliseconds, lessThan(50));
  });
}
