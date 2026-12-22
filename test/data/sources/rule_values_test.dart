// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/sources/rule_values.dart';

void main() {
  group('an ip matcher that names a whole address family', () {
    test('is any well-formed one with prefix length zero', () {
      for (final matcher in const [
        '0.0.0.0/0',
        '1.2.3.4/0',
        '255.255.255.255/0',
        '::/0',
        '::1/0',
        'ffff::/0',
        '::ffff:0.0.0.0/0',
        ' 10.0.0.0/0 ',
      ]) {
        expect(coversWholeAddressSpace(matcher), isTrue, reason: matcher);
      }
    });

    test('is not a narrower block, a bare address or a malformed one', () {
      for (final matcher in const [
        '0.0.0.0/1',
        '10.0.0.0/8',
        '0.0.0.0',
        '::',
        '::/1',
        'x/0',
        '1.2.3.4/00x',
      ]) {
        expect(coversWholeAddressSpace(matcher), isFalse, reason: matcher);
      }
    });

    test('is covered by blocks that split the family', () {
      expect(familiesSpanningPublicSpace(['0.0.0.0/1', '128.0.0.0/1']), {
        AddressFamily.ipv4,
      });
      expect(familiesSpanningPublicSpace(['::/1', '8000::/1']), {
        AddressFamily.ipv6,
      });
      expect(
        familiesSpanningPublicSpace([
          '0.0.0.0/2',
          '64.0.0.0/2',
          '128.0.0.0/2',
          '192.0.0.0/3',
          '224.0.0.0/3',
        ]),
        {AddressFamily.ipv4},
      );
      expect(familiesSpanningPublicSpace(['0.0.0.0/0', '::/0']), {
        AddressFamily.ipv4,
        AddressFamily.ipv6,
      });
    });

    test('is covered but for a hole in space nobody routes to', () {
      // Every IPv4 address but 10.0.0.0/8, 255.255.255.255 and IPv6 ::/16.
      expect(
        familiesSpanningPublicSpace([
          '128.0.0.0/1',
          '64.0.0.0/2',
          '32.0.0.0/3',
          '16.0.0.0/4',
          '0.0.0.0/5',
          '12.0.0.0/6',
          '8.0.0.0/7',
          '11.0.0.0/8',
        ]),
        {AddressFamily.ipv4},
      );
      expect(
        familiesSpanningPublicSpace([
          for (var prefix = 1; prefix <= 32; prefix++)
            '${_dotted(((1 << (prefix - 1)) - 1) << (33 - prefix))}/$prefix',
        ]),
        {AddressFamily.ipv4},
      );
      expect(
        familiesSpanningPublicSpace([
          for (var bit = 1; bit <= 16; bit++)
            '${(0x10000 >> bit).toRadixString(16)}::/$bit',
        ]),
        {AddressFamily.ipv6},
      );
    });

    test('is not covered by a large but honest direct', () {
      expect(
        familiesSpanningPublicSpace([
          '5.0.0.0/8',
          '31.128.0.0/10',
          '77.0.0.0/8',
        ]),
        isEmpty,
      );
      expect(
        familiesSpanningPublicSpace(['2a00::/12', '2001:4800::/32']),
        isEmpty,
      );
    });

    test('is not covered while a public gap is left', () {
      expect(
        familiesSpanningPublicSpace(['0.0.0.0/1', '128.0.0.0/2']),
        isEmpty,
      );
      expect(familiesSpanningPublicSpace(['0.0.0.0/1', '::/4']), isEmpty);
      expect(familiesSpanningPublicSpace(['10.0.0.0/8', 'nonsense']), isEmpty);
    });
  });

  group('an ip matcher that is an IPv4 address written as IPv6', () {
    test('is recognised with or without a prefix', () {
      for (final matcher in const [
        '::ffff:1.2.3.4',
        '::ffff:1.2.3.4/128',
        '::ffff:102:304',
        '0:0:0:0:0:ffff:1.2.3.4/96',
      ]) {
        expect(isIpv4MappedAddress(matcher), isTrue, reason: matcher);
      }
    });

    test('is not another address', () {
      for (final matcher in const [
        '1.2.3.4',
        '2001:db8::1',
        '::1',
        '::fffe:1.2.3.4',
        'nonsense',
      ]) {
        expect(isIpv4MappedAddress(matcher), isFalse, reason: matcher);
      }
    });
  });

  group('a geo tag longer than a code the engines read', () {
    final longest = 'a' * 93;

    test('is refused, at 94 characters and not at 93', () {
      expect(isWellFormedMatcher(RuleKind.geoip, longest), isTrue);
      expect(isWellFormedMatcher(RuleKind.geoip, '${longest}a'), isFalse);
      expect(isWellFormedMatcher(RuleKind.geoip, '!$longest'), isTrue);
      expect(isWellFormedMatcher(RuleKind.geoip, '!${longest}a'), isFalse);
      expect(isWellFormedMatcher(RuleKind.geosite, longest), isTrue);
      expect(isWellFormedMatcher(RuleKind.geosite, '${longest}a'), isFalse);
    });

    test('is judged by its name, not its attributes', () {
      expect(
        isWellFormedMatcher(RuleKind.geosite, '$longest@${'b' * 40}'),
        isTrue,
      );
    });
  });

  group('a geosite tag', () {
    test('takes a bare tag and an attribute after it', () {
      for (final tag in const [
        'cn',
        'category-ads-all',
        'private_hosts',
        'google@ads',
        'geolocation-cn@attr@other',
      ]) {
        expect(isWellFormedMatcher(RuleKind.geosite, tag), isTrue, reason: tag);
      }
    });

    /// `geolocation-!cn` is a real tag: the `!` belongs to the name rather than
    /// negating it, which only holds away from the front.
    test('takes an exclamation inside the name', () {
      expect(isWellFormedMatcher(RuleKind.geosite, 'geolocation-!cn'), isTrue);
      expect(isWellFormedMatcher(RuleKind.geosite, 'google@!ads'), isFalse);
    });

    test('refuses a leading exclamation, which geosite cannot negate', () {
      expect(isWellFormedMatcher(RuleKind.geosite, '!cn'), isFalse);
    });

    test('refuses an empty attribute segment', () {
      expect(isWellFormedMatcher(RuleKind.geosite, 'google@'), isFalse);
      expect(isWellFormedMatcher(RuleKind.geosite, '@ads'), isFalse);
      expect(isWellFormedMatcher(RuleKind.geosite, 'google@@ads'), isFalse);
    });

    test('refuses anything outside the tag alphabet', () {
      for (final tag in const ['cn.example', 'cn ru', 'cn/ru', 'категория']) {
        expect(
          isWellFormedMatcher(RuleKind.geosite, tag),
          isFalse,
          reason: tag,
        );
      }
    });
  });

  group('a geoip tag', () {
    test('takes one leading exclamation as negation', () {
      expect(isWellFormedMatcher(RuleKind.geoip, '!ru'), isTrue);
      expect(isWellFormedMatcher(RuleKind.geoip, 'private'), isTrue);
      expect(isWellFormedMatcher(RuleKind.geoip, '!!ru'), isFalse);
      expect(isWellFormedMatcher(RuleKind.geoip, '!'), isFalse);
    });

    test('refuses attributes, which only geosite carries', () {
      expect(isWellFormedMatcher(RuleKind.geoip, 'cn@ads'), isFalse);
    });

    test('refuses an exclamation inside the name', () {
      expect(isWellFormedMatcher(RuleKind.geoip, 'geolocation-!cn'), isFalse);
    });
  });

  group('an ip matcher', () {
    test('takes an address in either family', () {
      for (final address in const [
        '10.0.0.1',
        '255.255.255.255',
        '2001:db8::1',
        '::1',
        '::',
        'fe80::1234:5678:9abc:def0',
        '::ffff:192.0.2.1',
      ]) {
        expect(
          isWellFormedMatcher(RuleKind.ip, address),
          isTrue,
          reason: address,
        );
      }
    });

    test('takes a block whose prefix fits its family', () {
      expect(isWellFormedMatcher(RuleKind.ip, '10.0.0.0/8'), isTrue);
      expect(isWellFormedMatcher(RuleKind.ip, '10.0.0.0/32'), isTrue);
      expect(isWellFormedMatcher(RuleKind.ip, '2001:db8::/64'), isTrue);
      expect(isWellFormedMatcher(RuleKind.ip, '2001:db8::/128'), isTrue);
    });

    test('refuses a prefix the family cannot reach', () {
      expect(isWellFormedMatcher(RuleKind.ip, '10.0.0.0/33'), isFalse);
      expect(isWellFormedMatcher(RuleKind.ip, '2001:db8::/129'), isFalse);
      expect(isWellFormedMatcher(RuleKind.ip, '10.0.0.0/-1'), isFalse);
      expect(isWellFormedMatcher(RuleKind.ip, '10.0.0.0/'), isFalse);
    });

    test('refuses what only looks like an address', () {
      for (final value in const [
        '10.0.0.256',
        '10.0.0',
        '10.0.0.1.2',
        '2001:db8:::1',
        '2001:db8:0:0:0:0:0:0:1',
        'example.com',
        '10.0.0.1/8/8',
        '010.0.0.0/8',
        '10.0.0.01',
        '::ffff:192.0.2.01',
        '192.0.2.1::',
        '10.0.0.0/+8',
        '10.0.0.0/0x8',
        '10.0.0.0/ 8',
        '2001:db8::/+32',
      ]) {
        expect(isWellFormedMatcher(RuleKind.ip, value), isFalse, reason: value);
      }
    });
  });

  group('a regexp matcher', () {
    test('takes a pattern the engine compiles', () {
      expect(
        isWellFormedMatcher(RuleKind.regexp, r'^ads\.example\.com$'),
        isTrue,
      );
    });

    test('refuses one it does not', () {
      expect(isWellFormedMatcher(RuleKind.regexp, r'(unclosed'), isFalse);
      expect(isWellFormedMatcher(RuleKind.regexp, r'a{2,1}'), isFalse);
    });

    test('takes what both engines compile and refuses the rest', () {
      for (final pattern in const [
        r'^(?:www\.)?ads[0-9]{1,3}\.example\.(com|net)$',
        r'(?<name>ads)',
        r'\bads\b.*\d+\w*\s?\x41\p{L}',
        r'[\w-]+[\w.-]*[^a-z\d_-][.\]]',
        r'a{1000}',
        r'(a{10}){100}',
        r'(a{500}|b{500})c{500}',
        r'(a{300}b{300}){2}',
        r'a{,5}',
      ]) {
        expect(
          isWellFormedMatcher(RuleKind.regexp, pattern),
          isTrue,
          reason: pattern,
        );
      }

      for (final pattern in const [
        r'^(?!ads).*',
        r'a(?=b)',
        r'(?<=x)y',
        r'(?<!x)y',
        r'(a)\1',
        r'(?<n>a)\k<n>',
        r'a{1001}',
        r'a{2,1001}',
        r'a{99999999999999999999}',
        r'(a{100}){11}',
        r'([a-z]{1,63}\.){1,126}',
        r'\p{Foo}',
        r'\u0041',
        r'\e',
        r'a[]',
        r'a[^]',
        r'[]a]',
        r'[.-[]',
        r'[a-\d]',
        r'[A-\a]',
        r'a\_b',
        r'[[:foo:]]',
      ]) {
        expect(
          isWellFormedMatcher(RuleKind.regexp, pattern),
          isFalse,
          reason: pattern,
        );
        expect(
          matcherFault(RuleKind.regexp, pattern),
          MatcherFault.other,
          reason: pattern,
        );
      }
    });
  });

  group('the kinds with no alphabet of their own', () {
    const freeForm = [
      RuleKind.domain,
      RuleKind.full,
      RuleKind.keyword,
      RuleKind.app,
      RuleKind.process,
    ];

    test('take any non-empty value', () {
      for (final kind in freeForm) {
        expect(isWellFormedMatcher(kind, 'org.example.browser'), isTrue);
        expect(isWellFormedMatcher(kind, '   '), isFalse);
      }
    });

    test('refuse the separators a comma-joined bucket re-splits on', () {
      for (final kind in freeForm) {
        expect(
          isWellFormedMatcher(kind, 'a,b'),
          isFalse,
          reason: '$kind comma',
        );
        expect(isWellFormedMatcher(kind, 'a\nb'), isFalse, reason: '$kind lf');
        expect(isWellFormedMatcher(kind, 'a\rb'), isFalse, reason: '$kind cr');
      }
    });

    test(
      'refuse a keyword that starts like another matcher, and only that',
      () {
        for (final prefix in const [
          'regexp:',
          'domain:',
          'full:',
          'keyword:',
          'dotless:',
          'geosite:',
          'ext:',
          'ext-domain:',
          'ext-site:',
        ]) {
          expect(
            isWellFormedMatcher(RuleKind.keyword, '${prefix}x'),
            isFalse,
            reason: prefix,
          );
          expect(isWellFormedMatcher(RuleKind.domain, '${prefix}x'), isTrue);
        }
        expect(isWellFormedMatcher(RuleKind.keyword, 'my-domain:x'), isTrue);
        expect(isWellFormedMatcher(RuleKind.keyword, 'domain'), isTrue);
      },
    );

    test('a regexp may hold a comma, as a {2,5} quantifier', () {
      expect(
        isWellFormedMatcher(RuleKind.regexp, r'^ads{2,5}\.example$'),
        isTrue,
      );
      expect(isWellFormedMatcher(RuleKind.regexp, r'a{1,2}'), isTrue);
    });

    test('refuse parentheses that do not pair, escaped ones included', () {
      expect(isWellFormedMatcher(RuleKind.regexp, r'^a\(b$'), isFalse);
      expect(isWellFormedMatcher(RuleKind.keyword, 'a(b'), isFalse);
      expect(isWellFormedMatcher(RuleKind.domain, 'a)b('), isFalse);
      expect(isWellFormedMatcher(RuleKind.full, 'a)b'), isFalse);
    });

    test('take parentheses that pair', () {
      expect(isWellFormedMatcher(RuleKind.regexp, r'^(a|b)x{1,2}$'), isTrue);
      expect(isWellFormedMatcher(RuleKind.keyword, 'a(b)'), isTrue);
    });

    test('leave a process name with a parenthesis alone', () {
      expect(isWellFormedMatcher(RuleKind.process, 'app (1).exe'), isTrue);
      expect(isWellFormedMatcher(RuleKind.process, 'a(b'), isTrue);
    });

    test('a regexp is refused over a space beside a comma or a line break', () {
      for (final value in const [r'a{1, 2}', r'a{1 ,2}', 'a\nb', 'a\rb']) {
        expect(isWellFormedMatcher(RuleKind.regexp, value), isFalse);
      }
    });
  });

  group('why a matcher is refused', () {
    test('is null when the value is blank or well-formed', () {
      expect(matcherFault(RuleKind.domain, '   '), isNull);
      expect(matcherFault(RuleKind.domain, 'example.com'), isNull);
    });

    test('names a comma in a value', () {
      expect(matcherFault(RuleKind.domain, 'a,b'), MatcherFault.comma);
    });

    test(
      'names the space beside a regexp comma, since the comma alone is a quantifier',
      () {
        expect(matcherFault(RuleKind.regexp, r'a{1,2}'), isNull);
        expect(
          matcherFault(RuleKind.regexp, r'a{1, 2}'),
          MatcherFault.regexpSpace,
        );
        expect(
          matcherFault(RuleKind.regexp, r'a ,b'),
          MatcherFault.regexpSpace,
        );
      },
    );

    test('reports every other refusal as other', () {
      expect(matcherFault(RuleKind.ip, '10.0.0.0/33'), MatcherFault.other);
      expect(matcherFault(RuleKind.geosite, '!cn'), MatcherFault.other);
      expect(matcherFault(RuleKind.geosite, 'привет'), MatcherFault.other);
      expect(matcherFault(RuleKind.geoip, 'рф'), MatcherFault.other);
      expect(
        matcherFault(RuleKind.keyword, 'domain:example.com'),
        MatcherFault.other,
      );
      expect(matcherFault(RuleKind.regexp, r'(unclosed, '), MatcherFault.other);
    });
  });
}

/// A 32-bit address as a dotted quad.
String _dotted(int address) => [
  for (var shift = 24; shift >= 0; shift -= 8) (address >> shift) & 0xff,
].join('.');
