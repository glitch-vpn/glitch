// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/check_addresses.dart';

void main() {
  test('an address is a default check when it sends the same request', () {
    for (final address in [
      ...defaultCheckAddresses,
      'https://api.ipify.org/',
      'https://API.ipify.org:443/#top',
      'https://www.google.com/generate_204#top',
    ]) {
      expect(isDefaultCheck(Uri.parse(address)), isTrue, reason: address);
    }
    for (final address in [
      'https://api.ipify.org/?format=json',
      'https://www.google.com/',
      'https://example.com/',
    ]) {
      expect(isDefaultCheck(Uri.parse(address)), isFalse, reason: address);
    }
  });

  group('the default check addresses', () {
    test('are six, each one an address a user could type', () {
      expect(defaultCheckAddresses, hasLength(6));
      for (final address in defaultCheckAddresses) {
        expect(isValidCheckAddress(address), isTrue, reason: address);
      }
      expect(defaultCheckAddresses.toSet(), hasLength(6));
    });
  });

  group('an address the user types', () {
    test('is an http or https address with a public host', () {
      expect(isValidCheckAddress('https://example.com/generate_204'), isTrue);
      expect(isValidCheckAddress('http://example.com:8080/'), isTrue);
      expect(isValidCheckAddress('  https://example.com  '), isTrue);
    });

    test('is refused when it is not fetchable', () {
      for (final address in const [
        '',
        'example.com',
        'ftp://example.com/',
        'file:///etc/passwd',
        'https://',
        'https://example.com/a b',
        'https://example.com/\nvless://key',
      ]) {
        expect(isValidCheckAddress(address), isFalse, reason: address);
      }
    });

    test('is refused when its host is on the user own network', () {
      for (final address in const [
        'http://localhost/',
        'http://127.0.0.1/',
        'http://192.168.1.1/',
        'http://10.0.0.2:8080/',
        'http://[::1]/',
        'http://nas/',
        'http://printer.local/',
      ]) {
        expect(isValidCheckAddress(address), isFalse, reason: address);
      }
    });

    test('is refused when it carries credentials', () {
      expect(isValidCheckAddress('https://user:secret@example.com/'), isFalse);
      expect(isValidCheckAddress('https://user@example.com/'), isFalse);
    });

    test('is refused when its host is not ASCII', () {
      expect(isValidCheckAddress('https://exаmple.com/'), isFalse);
    });
  });

  group('the stored probe address', () {
    test('is named once, as the first default', () {
      expect(defaultProbeAddress, defaultCheckAddresses.first);
    });

    test('null, blank and one that no longer validates read as none', () {
      for (final stored in const [
        null,
        '',
        '  ',
        'not a url',
        'http://10.0.0.1/',
      ]) {
        expect(decodeProbeAddress(stored), isNull);
      }
    });

    test('a valid one is kept trimmed', () {
      expect(
        decodeProbeAddress(' https://a.example.com/204 '),
        'https://a.example.com/204',
      );
    });
  });

  group('the stored list', () {
    test('null reads as the defaults', () {
      expect(decodeCheckAddresses(null), defaultCheckAddresses);
    });

    test('text that is not a list of strings reads as the defaults', () {
      for (final stored in const ['', 'not json', '{}', '[1, 2]', '"x"']) {
        expect(decodeCheckAddresses(stored), defaultCheckAddresses);
      }
    });

    test('an empty list stays empty', () {
      expect(decodeCheckAddresses('[]'), isEmpty);
    });

    test('keeps the order and drops what no longer validates', () {
      expect(
        decodeCheckAddresses(
          '["https://b.example.com/","http://127.0.0.1/","https://a.example.com/"]',
        ),
        ['https://b.example.com/', 'https://a.example.com/'],
      );
    });

    test('encoding trims, drops repeats and round-trips', () {
      final stored = encodeCheckAddresses([
        ' https://a.example.com/ ',
        'https://b.example.com/',
        'https://a.example.com/',
      ]);
      expect(decodeCheckAddresses(stored), [
        'https://a.example.com/',
        'https://b.example.com/',
      ]);
    });

    test('encoding keeps ten addresses and refuses an eleventh', () {
      List<String> addresses(int count) => [
        for (var i = 0; i < count; i++) 'https://$i.example.com/',
      ];

      expect(
        decodeCheckAddresses(
          encodeCheckAddresses(addresses(maxCheckAddresses)),
        ),
        hasLength(maxCheckAddresses),
      );
      expect(
        () => encodeCheckAddresses(addresses(maxCheckAddresses + 1)),
        throwsArgumentError,
      );
      expect(
        () => encodeCheckAddresses([
          ...addresses(maxCheckAddresses),
          ...addresses(1),
        ]),
        returnsNormally,
      );
    });

    test('encoding refuses an address that does not validate', () {
      expect(
        () => encodeCheckAddresses(['http://192.168.0.1/']),
        throwsArgumentError,
      );
    });
  });
}
