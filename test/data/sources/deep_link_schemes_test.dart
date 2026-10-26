// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/deep_link_schemes.dart';

void main() {
  group('ownSchemeLinkFrom', () {
    test('keeps a glitchvpn link, trimmed and in any case', () {
      expect(
        ownSchemeLinkFrom('  glitchvpn://import/abc\n'),
        'glitchvpn://import/abc',
      );
      expect(ownSchemeLinkFrom('GlitchVPN://add/abc'), 'GlitchVPN://add/abc');
    });

    test('refuses every other scheme and a bare separator', () {
      for (final value in [
        'happ://add/abc',
        'incy://import/abc',
        'glitch://import/abc',
        '://import/abc',
        'https://sub.example.invalid/x',
        'glitchvpn:import/abc',
        '',
        null,
      ]) {
        expect(ownSchemeLinkFrom(value), isNull, reason: '$value');
      }
    });
  });
}
