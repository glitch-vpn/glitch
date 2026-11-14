// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/config_editor/config_folds.dart';

const _xray =
    '{\n'
    '  "outbounds": [\n'
    '    {\n'
    '      "protocol": "vless",\n'
    '      "tag": "proxy",\n'
    '      "settings": { "port": 443, "udp": true, "flow": null }\n'
    '    }\n'
    '  ]\n'
    '}';

const _mihomo =
    'proxies:\n'
    '  - name: glitch-ams\n'
    '    type: vless\n'
    '    server: 203.0.113.7\n'
    '    port: 443\n'
    '\n'
    '  - name: glitch-fra\n'
    '    type: vless\n'
    '# a note\n'
    'rules:\n'
    '  - MATCH,Auto';

const _wireGuard =
    '[Interface]\nMTU = 1280\n[Peer]\nEndpoint = 203.0.113.7:51820';

void main() {
  group('fold ranges', () {
    test('JSON folds each object and array whose closing bracket is lower', () {
      // The one-line object on line 5 opens and closes in place: no fold.
      expect(configFoldRanges(_xray), {0: 8, 1: 7, 2: 6});
    });

    test('JSON leaves an empty or one-line block alone', () {
      expect(configFoldRanges('{\n  "a": [],\n  "b": {\n  }\n}'), {0: 4});
    });

    test('YAML folds a key over its block and a list item over its fields', () {
      expect(configFoldRanges(_mihomo), {0: 7, 1: 4, 6: 7, 9: 10});
    });

    test('YAML keeps a trailing blank or comment line out of the fold', () {
      final ranges = configFoldRanges(_mihomo);
      expect(ranges[0], 7, reason: 'the note after line 7 is not hidden');
    });

    test('YAML folds a list at the key\'s own indent', () {
      expect(configFoldRanges('servers:\n- a: 1\n  b: 2\n- c: 3\nport: 1'), {
        0: 3,
        1: 2,
      });
    });

    test('INI, a link and an empty value do not fold', () {
      expect(configFoldRanges(_wireGuard), isEmpty);
      expect(configFoldRanges('vless://a@b.example.com:443#A'), isEmpty);
      expect(configFoldRanges(''), isEmpty);
    });

    test('nothing folds past the highlighting limits', () {
      final tall = '{\n${'  "a": 1,\n' * 2000}}';
      expect(configFoldRanges(tall), isEmpty);
      final wide = '{\n  "a": "${'x' * (64 * 1024)}"\n}';
      expect(configFoldRanges(wide), isEmpty);
      final fits = '{\n${'  "a": 1,\n' * 1990}}';
      expect(configFoldRanges(fits), {0: 1991});
    });
  });

  group('visible lines', () {
    final ranges = configFoldRanges(_xray);

    test('every line shows with nothing folded', () {
      expect(
        visibleConfigLines(lineCount: 9, ranges: ranges, folded: {}),
        List.generate(9, (index) => index),
      );
    });

    test('a fold hides its lines and the next line keeps its own number', () {
      expect(visibleConfigLines(lineCount: 9, ranges: ranges, folded: {1}), [
        0,
        1,
        8,
      ]);
      expect(visibleConfigLines(lineCount: 9, ranges: ranges, folded: {2}), [
        0,
        1,
        2,
        7,
        8,
      ]);
    });

    test('a fold inside a folded block hides with it', () {
      expect(visibleConfigLines(lineCount: 9, ranges: ranges, folded: {0, 2}), [
        0,
      ]);
    });

    test('a fold the ranges do not hold is ignored', () {
      expect(
        visibleConfigLines(lineCount: 9, ranges: ranges, folded: {3, 40}),
        List.generate(9, (index) => index),
      );
    });
  });
}
