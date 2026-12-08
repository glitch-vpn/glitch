// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/deep_link_schemes.dart';

void main() {
  group('ownSchemeLinkFrom', () {
    test('keeps a glitch link, trimmed and in any case', () {
      expect(
        ownSchemeLinkFrom('  glitch://import/abc\n'),
        'glitch://import/abc',
      );
      expect(ownSchemeLinkFrom('Glitch://add/abc'), 'Glitch://add/abc');
    });

    test('refuses every other scheme and a bare separator', () {
      for (final value in [
        'happ://add/abc',
        'incy://import/abc',
        'glitchvpn://import/abc',
        '://import/abc',
        'https://sub.example.invalid/x',
        'glitch:import/abc',
        '',
        null,
      ]) {
        expect(ownSchemeLinkFrom(value), isNull, reason: '$value');
      }
    });
  });
}
