// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/dns_editor_text.dart';

void main() {
  group('dnsResolverLines', () {
    test('decodes a JSON array of strings into lines', () {
      expect(
        dnsResolverLines('["1.1.1.1", "https://dns.google/dns-query"]'),
        ['1.1.1.1', 'https://dns.google/dns-query'],
      );
    });

    test('null, blank, malformed and non-array all yield no lines', () {
      expect(dnsResolverLines(null), isEmpty);
      expect(dnsResolverLines('   '), isEmpty);
      expect(dnsResolverLines('not json'), isEmpty);
      expect(dnsResolverLines('{"a": 1}'), isEmpty);
    });
  });

  group('encodeDnsResolvers', () {
    test('trims lines, drops blanks and encodes a JSON array', () {
      expect(
        encodeDnsResolvers('  1.1.1.1 \n\n tls://8.8.8.8\n'),
        '["1.1.1.1","tls://8.8.8.8"]',
      );
    });

    test('an empty or whitespace-only field clears to null', () {
      expect(encodeDnsResolvers(''), isNull);
      expect(encodeDnsResolvers('\n   \n'), isNull);
    });

    test('round-trips a stored list back to the same lines', () {
      const stored = '["1.1.1.1","tls://8.8.8.8"]';
      expect(
        encodeDnsResolvers(dnsResolverLines(stored).join('\n')),
        stored,
      );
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
