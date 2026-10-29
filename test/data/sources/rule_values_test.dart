// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/rule_values.dart';

void main() {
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
