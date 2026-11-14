// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/rule_text.dart';

import '../../support/fixtures.dart';

Matcher _parsed(RuleOutcome outcome, RuleKind kind, String value) =>
    isA<RuleLineParsed>()
        .having((r) => r.outcome, 'outcome', outcome)
        .having((r) => r.kind, 'kind', kind)
        .having((r) => r.value, 'value', value);

Matcher _invalid(RuleLineFault fault) =>
    isA<RuleLineInvalid>().having((r) => r.fault, 'fault', fault);

void main() {
  group('formatting a rule line', () {
    test('leads with the outbound, then the kind name and the value', () {
      expect(
        formatRuleLine(RuleOutcome.direct, RuleKind.domain, '.ru'),
        'direct domain:.ru',
      );
      expect(
        formatRuleLine(RuleOutcome.proxy, RuleKind.app, 'ru.oneme.app'),
        'proxy app:ru.oneme.app',
      );
    });

    test('writes reject as block and an address or block bare', () {
      expect(
        formatRuleLine(RuleOutcome.reject, RuleKind.process, 'steam.exe'),
        'block process:steam.exe',
      );
      expect(
        formatRuleLine(RuleOutcome.direct, RuleKind.ip, '192.168.0.0/16'),
        'direct 192.168.0.0/16',
      );
    });

    test('has no line for a rule that routes to a target', () {
      expect(
        formatRuleLine(RuleOutcome.route, RuleKind.domain, 'a.example'),
        isNull,
      );
    });
  });

  group('serialising the rules', () {
    test('writes one line per rule in list order, whatever the outcome', () {
      final rules = [
        routingRule(1, RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
        routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.proxy),
        routingRule(3, RuleKind.app, 'ru.oneme.app', RuleOutcome.direct),
        routingRule(4, RuleKind.domain, 'ads.example', RuleOutcome.reject),
      ];

      expect(
        rulesToText(rules),
        'direct 10.0.0.0/8\n'
        'proxy geoip:ru\n'
        'direct app:ru.oneme.app\n'
        'block domain:ads.example',
      );
    });

    test('leaves out a rule that routes to a target', () {
      final rules = [
        routingRule(1, RuleKind.domain, 'a.example', RuleOutcome.direct),
        routingRule(2, RuleKind.domain, 'b.example', RuleOutcome.route),
        routingRule(3, RuleKind.domain, 'c.example', RuleOutcome.proxy),
      ];

      expect(
        rulesToText(rules),
        'direct domain:a.example\nproxy domain:c.example',
      );
    });
  });

  group('parsing one line', () {
    test('reads a well-formed line into its outcome, kind and value', () {
      expect(
        parseRuleLine('direct geosite:cn@ads'),
        _parsed(RuleOutcome.direct, RuleKind.geosite, 'cn@ads'),
      );
      expect(
        parseRuleLine('block geoip:!ru'),
        _parsed(RuleOutcome.reject, RuleKind.geoip, '!ru'),
      );
    });

    test('reads a bare address or block as an ip rule', () {
      expect(
        parseRuleLine('direct 192.168.0.0/16'),
        _parsed(RuleOutcome.direct, RuleKind.ip, '192.168.0.0/16'),
      );
      expect(
        parseRuleLine('proxy 2001:db8::1'),
        _parsed(RuleOutcome.proxy, RuleKind.ip, '2001:db8::1'),
      );
    });

    /// An IPv6 value carries colons of its own, so only the first one splits the
    /// kind off — otherwise the address is torn apart.
    test('splits on the first colon so IPv6 keeps its own', () {
      expect(
        parseRuleLine('proxy ip:2001:db8::1'),
        _parsed(RuleOutcome.proxy, RuleKind.ip, '2001:db8::1'),
      );
    });

    test('trims the whitespace around the words and the value', () {
      expect(
        parseRuleLine('  direct   domain : .ru  '),
        _parsed(RuleOutcome.direct, RuleKind.domain, '.ru'),
      );
    });

    test('rejects a first word that is not an outbound, naming it', () {
      final result = parseRuleLine('prxy domain:ok.ru');

      expect(result, _invalid(RuleLineFault.unknownOutbound));
      expect((result as RuleLineInvalid).line, 'prxy');
    });

    test('rejects a line that holds no outbound but a matcher', () {
      expect(
        parseRuleLine('domain:ok.ru'),
        _invalid(RuleLineFault.unknownOutbound),
      );
    });

    test('rejects a prefix that is not a rule kind', () {
      expect(
        parseRuleLine('direct nonsense:value'),
        _invalid(RuleLineFault.unknownKind),
      );
      expect(
        parseRuleLine('direct just-text'),
        _invalid(RuleLineFault.unknownKind),
      );
      expect(parseRuleLine('direct'), _invalid(RuleLineFault.unknownKind));
    });

    test('rejects a value the core would refuse, naming it malformed', () {
      expect(
        parseRuleLine('direct ip:10.0.0.0/33'),
        _invalid(RuleLineFault.malformedValue),
      );
      expect(
        parseRuleLine('direct geoip:cn@ads'),
        _invalid(RuleLineFault.malformedValue),
      );
    });

    /// A comma turns one reviewed rule into several when the core re-splits the
    /// bucket, so `_isSeparatorFree` refuses it.
    test('rejects a comma in a free-form value', () {
      expect(
        parseRuleLine('direct domain:a,b'),
        _invalid(RuleLineFault.malformedValue),
      );
    });

    test('an app line that blocks is a fault, one that routes is a rule', () {
      expect(
        parseRuleLine('block app:ru.oneme.app'),
        _invalid(RuleLineFault.appCannotReject),
      );
      expect(
        parseRuleLine('proxy app:ru.oneme.app'),
        _parsed(RuleOutcome.proxy, RuleKind.app, 'ru.oneme.app'),
      );
    });
  });

  group('parsing the whole text', () {
    test('reads every well-formed line, in the order written', () {
      final result = parseRulesText(
        'proxy geoip:ru\ndirect 10.0.0.0/8\nblock domain:ads.example',
      );

      expect(result.invalid, isEmpty);
      expect(result.rules.map((r) => (r.outcome, r.kind, r.value)), [
        (RuleOutcome.proxy, RuleKind.geoip, 'ru'),
        (RuleOutcome.direct, RuleKind.ip, '10.0.0.0/8'),
        (RuleOutcome.reject, RuleKind.domain, 'ads.example'),
      ]);
    });

    test('skips blank and whitespace-only lines without reporting them', () {
      final result = parseRulesText(
        '\nproxy geoip:ru\n   \n\ndirect geosite:cn\n',
      );

      expect(result.invalid, isEmpty);
      expect(result.rules.map((r) => r.value), ['ru', 'cn']);
    });

    test('keeps the good lines and reports the bad ones', () {
      final result = parseRulesText(
        'proxy geoip:ru\nprxy domain:ok.ru\ndirect ip:10.0.0.0/33',
      );

      expect(result.rules.map((r) => r.value), ['ru']);
      expect(result.invalid.map((r) => r.fault), [
        RuleLineFault.unknownOutbound,
        RuleLineFault.malformedValue,
      ]);
    });

    test('clamps the offending line it carries back', () {
      final bidi = String.fromCharCode(0x202e);
      final result = parseRulesText('direct ${bidi}evil${'a' * 200}:x');

      final invalid = result.invalid.single;
      expect(invalid.line, hasLength(RuleLineInvalid.lineLimit));
      expect(invalid.line, isNot(contains(bidi)));
    });
  });

  test('every rule survives a round trip through the text form', () {
    final rules = [
      for (final (outcome, kind, value) in const [
        (RuleOutcome.direct, RuleKind.domain, '.ru'),
        (RuleOutcome.proxy, RuleKind.ip, '2001:db8::/64'),
        (RuleOutcome.reject, RuleKind.geosite, 'geolocation-!cn'),
        (RuleOutcome.direct, RuleKind.geoip, '!ru'),
        (RuleOutcome.proxy, RuleKind.app, 'ru.oneme.app'),
        (RuleOutcome.reject, RuleKind.process, 'steam.exe'),
      ])
        routingRule(0, kind, value, outcome),
    ];

    final parsed = parseRulesText(rulesToText(rules));

    expect(parsed.invalid, isEmpty);
    expect(
      parsed.rules.map((r) => (r.outcome, r.kind, r.value)),
      rules.map((r) => (r.outcome, r.kind, r.value)),
    );
  });
}
