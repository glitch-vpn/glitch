// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/rule_text.dart';

import '../../support/fixtures.dart';

void main() {
  group('formatting a rule line', () {
    test('joins the kind name and value with a colon', () {
      expect(
        formatRuleLine(RuleKind.domain, '.ru'),
        'domain:.ru',
      );
      expect(
        formatRuleLine(RuleKind.app, 'ru.oneme.app'),
        'app:ru.oneme.app',
      );
    });

    test('uses the enum name, not the label — ip, never ip/cidr', () {
      expect(formatRuleLine(RuleKind.ip, '10.0.0.0/8'), 'ip:10.0.0.0/8');
    });
  });

  group('serialising a section', () {
    test('takes only the rules of the given outcome, in list order', () {
      final rules = [
        routingRule(1, RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
        routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.proxy),
        routingRule(3, RuleKind.app, 'ru.oneme.app', RuleOutcome.direct),
      ];

      expect(
        rulesToText(rules, RuleOutcome.direct),
        'ip:10.0.0.0/8\napp:ru.oneme.app',
      );
      expect(rulesToText(rules, RuleOutcome.proxy), 'geoip:ru');
      expect(rulesToText(rules, RuleOutcome.reject), '');
    });
  });

  group('parsing one line', () {
    test('reads a well-formed line into its kind and value', () {
      expect(
        parseRuleLine('geosite:cn@ads'),
        isA<RuleLineParsed>()
            .having((r) => r.kind, 'kind', RuleKind.geosite)
            .having((r) => r.value, 'value', 'cn@ads'),
      );
      expect(
        parseRuleLine('geoip:!ru'),
        isA<RuleLineParsed>()
            .having((r) => r.kind, 'kind', RuleKind.geoip)
            .having((r) => r.value, 'value', '!ru'),
      );
    });

    /// An IPv6 value carries colons of its own, so only the first one splits the
    /// kind off — otherwise the address is torn apart.
    test('splits on the first colon so IPv6 keeps its own', () {
      expect(
        parseRuleLine('ip:2001:db8::1'),
        isA<RuleLineParsed>()
            .having((r) => r.kind, 'kind', RuleKind.ip)
            .having((r) => r.value, 'value', '2001:db8::1'),
      );
    });

    test('trims the whitespace around the kind and the value', () {
      expect(
        parseRuleLine('  domain : .ru  '),
        isA<RuleLineParsed>()
            .having((r) => r.kind, 'kind', RuleKind.domain)
            .having((r) => r.value, 'value', '.ru'),
      );
    });

    test('rejects a prefix that is not a rule kind', () {
      expect(
        parseRuleLine('nonsense:value'),
        isA<RuleLineInvalid>().having(
          (r) => r.fault,
          'fault',
          RuleLineFault.unknownKind,
        ),
      );
    });

    test('rejects a line with no colon at all', () {
      expect(
        parseRuleLine('just some text'),
        isA<RuleLineInvalid>().having(
          (r) => r.fault,
          'fault',
          RuleLineFault.unknownKind,
        ),
      );
    });

    test('rejects a value the core would refuse, naming it malformed', () {
      expect(
        parseRuleLine('ip:10.0.0.0/33'),
        isA<RuleLineInvalid>().having(
          (r) => r.fault,
          'fault',
          RuleLineFault.malformedValue,
        ),
      );
      expect(
        parseRuleLine('geoip:cn@ads'),
        isA<RuleLineInvalid>().having(
          (r) => r.fault,
          'fault',
          RuleLineFault.malformedValue,
        ),
      );
    });

    /// A comma turns one reviewed rule into several when the core re-splits the
    /// bucket, so `_isSeparatorFree` refuses it.
    test('rejects a comma in a free-form value', () {
      expect(
        parseRuleLine('domain:a,b'),
        isA<RuleLineInvalid>().having(
          (r) => r.fault,
          'fault',
          RuleLineFault.malformedValue,
        ),
      );
    });
  });

  group('parsing a section', () {
    test('reads every well-formed line and reports none', () {
      final result = parseRulesText(
        'ip:10.0.0.0/8\napp:ru.oneme.app',
        RuleOutcome.direct,
      );

      expect(result.invalid, isEmpty);
      expect(
        result.rules.map((r) => (r.kind, r.value)),
        [(RuleKind.ip, '10.0.0.0/8'), (RuleKind.app, 'ru.oneme.app')],
      );
    });

    test('skips blank and whitespace-only lines without reporting them', () {
      final result = parseRulesText(
        '\ngeoip:ru\n   \n\ngeosite:cn\n',
        RuleOutcome.proxy,
      );

      expect(result.invalid, isEmpty);
      expect(result.rules.map((r) => r.value), ['ru', 'cn']);
    });

    test('keeps the good lines and reports the bad ones', () {
      final result = parseRulesText(
        'geoip:ru\nnonsense:x\nip:10.0.0.0/33',
        RuleOutcome.direct,
      );

      expect(result.rules.map((r) => r.value), ['ru']);
      expect(result.invalid.map((r) => r.fault), [
        RuleLineFault.unknownKind,
        RuleLineFault.malformedValue,
      ]);
    });

    test('an app line in the block section is a fault, not a rule', () {
      final blocked = parseRulesText('app:ru.oneme.app', RuleOutcome.reject);
      expect(blocked.rules, isEmpty);
      expect(blocked.invalid.single.fault, RuleLineFault.appCannotReject);

      final routed = parseRulesText('app:ru.oneme.app', RuleOutcome.proxy);
      expect(routed.invalid, isEmpty);
      expect(routed.rules.single.kind, RuleKind.app);
    });

    test('clamps the offending line it carries back', () {
      final bidi = String.fromCharCode(0x202e);
      final result = parseRulesText(
        '${bidi}evil${'a' * 200}:x',
        RuleOutcome.direct,
      );

      final invalid = result.invalid.single;
      expect(invalid.line, hasLength(RuleLineInvalid.lineLimit));
      expect(invalid.line, isNot(contains(bidi)));
    });
  });

  test('a rule survives a round trip through the text form', () {
    for (final (kind, value) in const [
      (RuleKind.domain, '.ru'),
      (RuleKind.ip, '2001:db8::/64'),
      (RuleKind.geosite, 'geolocation-!cn'),
      (RuleKind.geoip, '!ru'),
      (RuleKind.app, 'ru.oneme.app'),
    ]) {
      expect(
        parseRuleLine(formatRuleLine(kind, value)),
        isA<RuleLineParsed>()
            .having((r) => r.kind, 'kind', kind)
            .having((r) => r.value, 'value', value),
        reason: '$kind $value',
      );
    }
  });
}
