// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/dns_editor_text.dart';

void main() {
  group('dnsResolvers', () {
    test('decodes a JSON array of strings', () {
      expect(dnsResolvers('["1.1.1.1", "https://dns.google/dns-query"]'), [
        '1.1.1.1',
        'https://dns.google/dns-query',
      ]);
    });

    test('null, blank, malformed and non-array all yield nothing', () {
      expect(dnsResolvers(null), isEmpty);
      expect(dnsResolvers('   '), isEmpty);
      expect(dnsResolvers('not json'), isEmpty);
      expect(dnsResolvers('{"a": 1}'), isEmpty);
    });
  });

  test('a stored entry holding two lines reads as two resolvers', () {
    expect(dnsResolvers(r'["1.1.1.1\n8.8.8.8"]'), ['1.1.1.1', '8.8.8.8']);
  });

  test('a stored address keeps its commas, and only strings are read', () {
    expect(dnsResolvers('["https://dns.example/q?tags=a,b", null, 42]'), [
      'https://dns.example/q?tags=a,b',
    ]);
  });

  group('encodeDnsResolvers', () {
    test('splits on commas, trims, drops blanks and encodes a JSON array', () {
      expect(
        encodeDnsResolvers('  1.1.1.1 , , tls://8.8.8.8 ,'),
        '["1.1.1.1","tls://8.8.8.8"]',
      );
    });

    test('takes a line break as the end of a resolver', () {
      expect(
        encodeDnsResolvers('1.1.1.1\n8.8.8.8\r\n\n9.9.9.9, 94.140.14.14'),
        '["1.1.1.1","8.8.8.8","9.9.9.9","94.140.14.14"]',
      );
    });

    test('an empty or blanks-only field clears to null', () {
      expect(encodeDnsResolvers(''), isNull);
      expect(encodeDnsResolvers('  ,  , '), isNull);
    });

    test('round-trips a stored list back to the same value', () {
      const stored = '["1.1.1.1","tls://8.8.8.8"]';
      expect(encodeDnsResolvers(dnsResolvers(stored).join(', ')), stored);
    });
  });

  group('isValidDnsHosts', () {
    test('empty text is accepted as a clear', () {
      expect(isValidDnsHosts(''), isTrue);
      expect(isValidDnsHosts('   '), isTrue);
    });

    test('a JSON object of string and non-empty-list values is accepted', () {
      expect(
        isValidDnsHosts('{"example.com": ["168.0.1.23"], "a": "168.0.1.11"}'),
        isTrue,
      );
    });

    test('an array, a bare string and malformed text are refused', () {
      expect(isValidDnsHosts('["1.1.1.1"]'), isFalse);
      expect(isValidDnsHosts('"example.com"'), isFalse);
      expect(isValidDnsHosts('{ not json'), isFalse);
    });

    test('a value the assembler would drop is refused', () {
      expect(isValidDnsHosts('{"bank.com": []}'), isFalse);
      expect(isValidDnsHosts('{"bank.com": ["", ""]}'), isFalse);
      expect(isValidDnsHosts('{"bank.com": 123}'), isFalse);
      expect(isValidDnsHosts('{"bank.com": {}}'), isFalse);
      expect(isValidDnsHosts('{"bank.com": null}'), isFalse);
      expect(isValidDnsHosts('{"": ["1.1.1.1"]}'), isFalse);
    });
  });
}
