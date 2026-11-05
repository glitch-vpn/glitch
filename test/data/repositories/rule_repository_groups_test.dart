// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/address_policy.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/sources/routing_profile.dart';
import 'package:glitch_vpn/data/sources/rule_content.dart';

import '../../support/results.dart';

const _defaultTitle = 'My rules';

void main() {
  late AppDatabase db;
  late RuleRepository repository;
  late int userGroup;

  setUp(() async {
    db = AppDatabase.inMemory();
    repository = RuleRepository(db);
    userGroup = await repository.defaultGroupId();
  });

  tearDown(() => db.close());

  Future<int> providerGroup() async {
    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );
    valueOf(
      await repository.replaceProviderGroup(
        providerId,
        const RuleGroupContent(
          name: 'Remote rules',
          rules: [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'example.com',
              outcome: RuleOutcome.proxy,
            ),
            RuleSpec(
              kind: RuleKind.domain,
              value: 'direct.example',
              outcome: RuleOutcome.direct,
            ),
          ],
        ),
      ),
    );
    return (await (db.select(db.ruleGroups)
          ..where((g) => g.providerId.equals(providerId))).getSingle())
        .id;
  }

  Future<List<RoutingRule>> rulesOf(int groupId) =>
      (db.select(db.rules)..where((r) => r.groupId.equals(groupId))).get();

  group('replacing a group\'s rules by outcome', () {
    test('rewrites one outcome of a provider\'s group and no other', () async {
      final group = await providerGroup();

      valueOf(
        await repository.replaceGroupRulesForOutcome(
          group,
          RuleOutcome.proxy,
          const [
            (RuleKind.domain, 'a.example'),
            (RuleKind.domain, 'b.example'),
          ],
        ),
      );

      final rules = await rulesOf(group);
      expect(
        [for (final rule in rules) (rule.outcome, rule.value)],
        unorderedEquals([
          (RuleOutcome.direct, 'direct.example'),
          (RuleOutcome.proxy, 'a.example'),
          (RuleOutcome.proxy, 'b.example'),
        ]),
      );
    });

    test('refuses the whole batch for one matcher the core refuses', () async {
      final result = await repository.replaceGroupRulesForOutcome(
        userGroup,
        RuleOutcome.proxy,
        const [(RuleKind.domain, 'fine.example'), (RuleKind.domain, 'a,b')],
      );

      expect(result, isA<Err<void, RepositoryFailure>>());
      expect(await rulesOf(userGroup), isEmpty);
    });

    test('says so for a group that is not there', () async {
      final result = await repository.replaceGroupRulesForOutcome(
        999,
        RuleOutcome.proxy,
        const [],
      );

      expect(failureOf(result), isA<RuleGroupMissing>());
    });
  });

  group('an empty group', () {
    test('is the user\'s own, last in the order, with no rules', () async {
      final id = valueOf(
        await repository.createEmptyGroup(
          'Work',
          defaultGroupTitle: _defaultTitle,
        ),
      );

      final groups = await repository.loadGroups();
      expect(groups.last.group.id, id);
      expect(groups.last.label, 'Work');
      expect(groups.last.group.providerId, isNull);
      expect(groups.last.rules, isEmpty);
    });

    test('refuses a name another group answers to', () async {
      valueOf(
        await repository.createEmptyGroup(
          'Work',
          defaultGroupTitle: _defaultTitle,
        ),
      );

      final again = await repository.createEmptyGroup(
        'work',
        defaultGroupTitle: _defaultTitle,
      );

      expect(failureOf(again), isA<RuleGroupNameTaken>());
    });
  });

  group('exporting a group', () {
    test('writes the profile a provider serves, and it reads back', () async {
      final id = valueOf(
        await repository.createEmptyGroup(
          'Work',
          defaultGroupTitle: _defaultTitle,
        ),
      );
      for (final (kind, value, outcome) in [
        (RuleKind.domain, 'example.com', RuleOutcome.proxy),
        (RuleKind.geosite, 'category-ads-all', RuleOutcome.reject),
        (RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
        (RuleKind.geoip, 'ru', RuleOutcome.direct),
      ]) {
        valueOf(
          await repository.addRule(
            groupId: id,
            kind: kind,
            value: value,
            outcome: outcome,
          ),
        );
      }
      valueOf(await repository.setGroupDnsServers(id, '["tls://1.1.1.1"]'));
      valueOf(await repository.setGroupDomainStrategy(id, 'ipifnonmatch'));

      final document = valueOf(await repository.exportGroup(id));
      final read = valueOf(parseRoutingProfile(document));

      expect(read.name, 'Work');
      expect(read.domainStrategy, 'ipifnonmatch');
      expect(read.dnsServers, '["tls://1.1.1.1"]');
      expect(
        [for (final rule in read.rules) (rule.kind, rule.value, rule.outcome)],
        unorderedEquals([
          (RuleKind.domain, 'example.com', RuleOutcome.proxy),
          (RuleKind.geosite, 'category-ads-all', RuleOutcome.reject),
          (RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
          (RuleKind.geoip, 'ru', RuleOutcome.direct),
        ]),
      );
    });

    test('leaves the default group unnamed and carries its records', () async {
      valueOf(
        await repository.setGroupDnsHosts(
          userGroup,
          '{"a.example":["1.2.3.4"]}',
        ),
      );

      final document = valueOf(await repository.exportGroup(userGroup));

      expect(document, isNot(contains('"name"')));
      expect(document, contains('a.example'));
    });

    test('says so for a group that is not there', () async {
      expect(
        failureOf(await repository.exportGroup(999)),
        isA<RuleGroupMissing>(),
      );
    });
  });

  group('the geo address a profile applied by a tap may name', () {
    test('follows its subscription\'s own transport', () {
      expect(
        storedGeoAddressAllowed(
          Uri.parse('http://sub.example/p'),
          'http://geo.example/geoip.dat',
        ),
        isTrue,
      );
      expect(
        storedGeoAddressAllowed(
          Uri.parse('https://sub.example/p'),
          'http://geo.example/geoip.dat',
        ),
        isFalse,
      );
      expect(
        storedGeoAddressAllowed(null, 'http://geo.example/geoip.dat'),
        isFalse,
      );
    });
  });
}
