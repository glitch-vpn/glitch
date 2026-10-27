// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/geo/geo_file_tags.dart';

void main() {
  group('geoNamespaceOf', () {
    test('takes 128 bits of the digest', () {
      final sha = 'abcdef0123456789' * 4;

      expect(geoNamespaceOf(sha), 'gabcdef0123456789abcdef0123456789_');
    });
  });

  group('isGeoCodeTag', () {
    test('takes ASCII letters, digits, underscore, bang and hyphen', () {
      expect(isGeoCodeTag('geolocation-!cn'), isTrue);
      expect(isGeoCodeTag('Category_RU9'), isTrue);
    });

    test('refuses anything else, an empty tag and a long one', () {
      expect(isGeoCodeTag(''), isFalse);
      expect(isGeoCodeTag('bad.tag'), isFalse);
      expect(isGeoCodeTag('Kx'), isFalse);
      expect(isGeoCodeTag('a' * 94), isFalse);
    });

    test('keeps a code under 128 bytes with its namespace in front', () {
      final code = '${geoNamespaceOf('0' * 64)}${'a' * 93}';

      expect(isGeoCodeTag('a' * 93), isTrue);
      expect(code.length, lessThan(128));
    });
  });

  group('indexOfNamespaceClash', () {
    test('finds the file whose namespace another content already holds', () {
      expect(
        indexOfNamespaceClash([
          (namespace: 'g1_', sha256: 'aa'),
          (namespace: 'g2_', sha256: 'bb'),
          (namespace: 'g1_', sha256: 'cc'),
        ]),
        2,
      );
    });

    test('lets two files of one content share a namespace', () {
      expect(
        indexOfNamespaceClash([
          (namespace: 'g1_', sha256: 'aa'),
          (namespace: 'g1_', sha256: 'aa'),
        ]),
        isNull,
      );
    });
  });
}
