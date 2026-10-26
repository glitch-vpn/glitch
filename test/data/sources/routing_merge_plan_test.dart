// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/payload_limit.dart';
import 'package:glitch_vpn/data/sources/routing_merge_plan.dart';
import 'package:glitch_vpn/data/sources/routing_profile.dart';

RuleGroup _group({String? geoipUrl, String? geositeUrl}) =>
    RuleGroup(id: 1, enabled: true, geoipUrl: geoipUrl, geositeUrl: geositeUrl);

RoutingRule _rule(RuleKind kind, String value, RuleOutcome outcome) =>
    RoutingRule(
      id: value.hashCode,
      groupId: 1,
      kind: kind,
      value: value,
      outcome: outcome,
      sortIndex: 0,
    );

Result<RoutingMergePlan, RoutingLinkRefusal> _result(
  Map<String, Object?> profile, {
  RuleGroup? group,
  List<RoutingRule> rules = const [],
  String? dnsServers,
  String? dnsDirectServers,
  String? domainStrategy,
}) => planRoutingMerge(
  profileJson: jsonEncode(profile),
  userGroup: group ?? _group(),
  userRules: rules,
  userDnsServers: dnsServers,
  userDnsDirectServers: dnsDirectServers,
  userDomainStrategy: domainStrategy,
);

RoutingMergePlan _plan(
  Map<String, Object?> profile, {
  RuleGroup? group,
  List<RoutingRule> rules = const [],
  String? dnsServers,
  String? dnsDirectServers,
  String? domainStrategy,
}) =>
    (_result(
              profile,
              group: group,
              rules: rules,
              dnsServers: dnsServers,
              dnsDirectServers: dnsDirectServers,
              domainStrategy: domainStrategy,
            )
            as Ok<RoutingMergePlan, RoutingLinkRefusal>)
        .value;

RoutingLinkRefusal _refusal(Map<String, Object?> profile) =>
    (_result(profile) as Err<RoutingMergePlan, RoutingLinkRefusal>).failure;

void main() {
  group('rules', () {
    test('are new, the same, or a conflict against the user group', () {
      final plan = _plan(
        {
          'proxy': ['new.example', 'same.example', 'differs.example'],
        },
        rules: [
          _rule(RuleKind.domain, 'same.example', RuleOutcome.proxy),
          _rule(RuleKind.domain, 'DIFFERS.example', RuleOutcome.direct),
        ],
      );

      expect(
        plan.rows.cast<RuleMergeRow>().map((r) => (r.rule.value, r.status)),
        [
          ('new.example', MergeStatus.added),
          ('same.example', MergeStatus.same),
          ('differs.example', MergeStatus.conflict),
        ],
      );
      expect((plan.rows.last as RuleMergeRow).userOutcome, RuleOutcome.direct);
    });

    test('count as the same when any rule the user holds agrees', () {
      final plan = _plan(
        {
          'proxy': ['a.example'],
        },
        rules: [
          _rule(RuleKind.domain, 'a.example', RuleOutcome.direct),
          _rule(RuleKind.domain, 'a.example', RuleOutcome.proxy),
        ],
      );
      expect(plan.rows.single.status, MergeStatus.same);
    });

    // The parser reads reject, then direct, then proxy, the order the engine
    // lets them win, so the first of a repeat is the one that would apply.
    test('keep the first of a matcher the profile repeats', () {
      final plan = _plan({
        'reject': ['a.example'],
        'proxy': ['a.example'],
      });
      expect(
        (plan.rows.single as RuleMergeRow).rule.outcome,
        RuleOutcome.reject,
      );
    });

    test('refuse the profile whole on a matcher the core refuses', () {
      final refusal = _refusal({
        'proxy': ['ok.example', 'regexp:a, b'],
      });
      expect(
        refusal,
        isA<RoutingLinkRuleRefused>().having((r) => r.entry, 'entry', 'a, b'),
      );
    });

    test('refuse an app sent to reject', () {
      expect(
        _refusal({
          'reject': ['app:com.example.app'],
        }),
        isA<RoutingLinkRuleRefused>(),
      );
    });

    test('refuse a profile with no rule, and one that is not JSON', () {
      expect(
        _refusal({'name': 'x'}),
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileEmpty>(),
        ),
      );
      final result = planRoutingMerge(
        profileJson: 'nope',
        userGroup: _group(),
        userRules: const [],
        userDnsServers: null,
        userDnsDirectServers: null,
        userDomainStrategy: null,
      );
      expect(
        (result as Err<RoutingMergePlan, RoutingLinkRefusal>).failure,
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileMalformed>(),
        ),
      );
    });
  });

  group('geo addresses', () {
    const profile = {
      'direct': ['geoip:ru'],
      'geoip': 'https://geo.example.com/geoip.dat',
      'geosite': 'https://geo.example.com/geosite.dat',
    };

    test('are new where the user has none, a conflict where one differs', () {
      final plan = _plan(
        profile,
        group: _group(geositeUrl: 'https://mine.example.com/geosite.dat'),
      );
      final geo = plan.rows.whereType<GeoAddressMergeRow>().toList();

      expect(geo.map((r) => (r.kind, r.status)), [
        (GeoAddressKind.geoip, MergeStatus.added),
        (GeoAddressKind.geosite, MergeStatus.conflict),
      ]);
      expect(geo.last.userUrl, 'https://mine.example.com/geosite.dat');
    });

    test('are the same when the user has the address', () {
      final plan = _plan(
        profile,
        group: _group(
          geoipUrl: 'https://geo.example.com/geoip.dat',
          geositeUrl: 'https://geo.example.com/geosite.dat',
        ),
      );
      expect(
        plan.rows.whereType<GeoAddressMergeRow>().map((r) => r.status),
        everyElement(MergeStatus.same),
      );
    });

    test('refuse the profile on a cleartext, local or non-http address', () {
      for (final address in const [
        'http://geo.example.com/geoip.dat',
        'https://192.168.1.1/geoip.dat',
        'https://localhost/geoip.dat',
        'file:///etc/passwd',
        'https://geo.example.com/a b',
      ]) {
        expect(
          _refusal({
            'direct': ['a.example'],
            'geoip': address,
          }),
          isA<RoutingLinkGeoAddressRefused>().having(
            (r) => r.kind,
            'kind',
            GeoAddressKind.geoip,
          ),
          reason: address,
        );
      }
    });
  });

  group('resolvers', () {
    test('lose their fragment, and a local one is dropped by name', () {
      final plan = _plan({
        'direct': ['a.example'],
        'dns': {
          'servers': ['8.8.8.8#DIRECT', '192.168.1.1', '1.1.1.1'],
        },
      });
      final row = plan.rows.whereType<ResolversMergeRow>().single;

      expect(row.role, ResolverRole.servers);
      expect(row.resolvers, ['8.8.8.8', '1.1.1.1']);
      expect(row.status, MergeStatus.added);
      expect(plan.resolverAdjustments.map((a) => (a.role, a.entry, a.kind)), [
        (ResolverRole.servers, '192.168.1.1', ResolverAdjustmentKind.dropped),
        (
          ResolverRole.servers,
          '8.8.8.8#DIRECT',
          ResolverAdjustmentKind.fragmentRemoved,
        ),
      ]);
    });

    test('are dropped when cleartext and dialled outside the tunnel', () {
      final plan = _plan({
        'direct': ['a.example'],
        'dns': {
          'servers': ['http://8.8.8.8/q', 'tcp+local://8.8.4.4', '1.1.1.1'],
        },
      });
      final row = plan.rows.whereType<ResolversMergeRow>().single;

      expect(row.resolvers, ['1.1.1.1']);
      expect(plan.resolverAdjustments.map((a) => (a.entry, a.kind)), [
        ('http://8.8.8.8/q', ResolverAdjustmentKind.dropped),
        ('tcp+local://8.8.4.4', ResolverAdjustmentKind.dropped),
      ]);
    });

    test('are the same, or a conflict, against the user list', () {
      final profile = {
        'direct': ['a.example'],
        'dns': {
          'servers': ['8.8.8.8'],
          'directServers': ['9.9.9.9'],
        },
      };
      final plan = _plan(
        profile,
        dnsServers: jsonEncode(['8.8.8.8']),
        dnsDirectServers: jsonEncode(['77.88.8.8#DIRECT']),
      );

      expect(
        plan.rows.whereType<ResolversMergeRow>().map((r) => (r.role, r.status)),
        [
          (ResolverRole.servers, MergeStatus.same),
          (ResolverRole.directServers, MergeStatus.conflict),
        ],
      );
    });

    test('make no row when none is left', () {
      final plan = _plan({
        'direct': ['a.example'],
        'dns': {
          'servers': ['#DIRECT'],
        },
      });
      expect(plan.rows.whereType<ResolversMergeRow>(), isEmpty);
      expect(plan.resolverAdjustments.single.entry, '#DIRECT');
      expect(
        plan.resolverAdjustments.single.kind,
        ResolverAdjustmentKind.dropped,
      );
    });
  });

  group('domain strategy', () {
    test('is compared to the user, and an unknown one is dropped by name', () {
      final conflict = _plan({
        'direct': ['a.example'],
        'domainStrategy': 'IPOnDemand',
      }, domainStrategy: 'asis');
      final row = conflict.rows.whereType<DomainStrategyMergeRow>().single;
      expect(row.strategy, 'ipondemand');
      expect(row.status, MergeStatus.conflict);

      final dropped = _plan({
        'direct': ['a.example'],
        'domainStrategy': 'bogus',
      });
      expect(dropped.rows.whereType<DomainStrategyMergeRow>(), isEmpty);
      expect(dropped.droppedDomainStrategy, 'bogus');
    });
  });

  group('what makes two rules one', () {
    for (final (kind, profileValue, userValue) in [
      (RuleKind.domain, 'domain:.ru', 'ru'),
      (RuleKind.domain, 'domain:Example.com.', 'example.com'),
      (RuleKind.full, 'full:.host.example.', 'host.example'),
      (RuleKind.keyword, 'keyword:Track', 'track'),
      (RuleKind.ip, '1.1.1.1', '1.1.1.1/32'),
      (RuleKind.ip, '1.1.1.1/32', '1.1.1.1'),
      (RuleKind.ip, '2001:DB8::1', '2001:db8:0:0:0:0:0:1/128'),
      (RuleKind.ip, '::ffff:1.2.3.4', '0:0:0:0:0:ffff:102:304'),
      (RuleKind.geosite, 'geosite:CN', 'cn'),
    ]) {
      test('$profileValue is $userValue', () {
        final plan = _plan(
          {
            'proxy': [profileValue],
          },
          rules: [_rule(kind, userValue, RuleOutcome.proxy)],
        );
        expect(plan.rows.single.status, MergeStatus.same);
      });
    }

    test('a process name keeps its case', () {
      final plan = _plan(
        {
          'proxy': ['process:discord.exe'],
        },
        rules: [_rule(RuleKind.process, 'Discord.exe', RuleOutcome.proxy)],
      );
      expect(plan.rows.single.status, MergeStatus.added);
    });

    test('1.1.1.0/24 is not 1.1.1.1', () {
      final plan = _plan(
        {
          'proxy': ['1.1.1.0/24'],
        },
        rules: [_rule(RuleKind.ip, '1.1.1.1', RuleOutcome.proxy)],
      );
      expect(plan.rows.single.status, MergeStatus.added);
    });
  });

  test('a geo address is the same where only the host differs in case', () {
    const profile = {
      'direct': ['geoip:ru'],
      'geoip': 'https://GEO.example.com/Geo.dat',
    };
    expect(
      _plan(
        profile,
        group: _group(geoipUrl: 'https://geo.example.com/Geo.dat'),
      ).rows.whereType<GeoAddressMergeRow>().single.status,
      MergeStatus.same,
    );
    expect(
      _plan(
        profile,
        group: _group(geoipUrl: 'https://geo.example.com/geo.dat'),
      ).rows.whereType<GeoAddressMergeRow>().single.status,
      MergeStatus.conflict,
    );
  });

  test(
    'the worker plans what the plan plans, and refuses an oversize one',
    () async {
      final result = await planRoutingMergeOnWorker(
        profileJson: jsonEncode({
          'proxy': ['a.example'],
        }),
        userGroup: _group(),
        userRules: const [],
        userDnsServers: null,
        userDnsDirectServers: null,
        userDomainStrategy: null,
      );
      expect(
        (result as Ok<RoutingMergePlan, RoutingLinkRefusal>).value.rows,
        hasLength(1),
      );

      expect(
        await planRoutingMergeOnWorker(
          profileJson: ' ' * (maximumPayloadBytes + 1),
          userGroup: _group(),
          userRules: const [],
          userDnsServers: null,
          userDnsDirectServers: null,
          userDomainStrategy: null,
        ),
        isNull,
      );
    },
  );

  test('takes the legacy shape and ignores what a provider may not set', () {
    final plan = _plan({
      'Name': 'x',
      'DirectSites': ['a.example'],
      'GlobalProxy': false,
      'DnsHosts': {'bank.com': '10.0.0.1'},
    });
    expect(plan.rows.single, isA<RuleMergeRow>());
  });
}
