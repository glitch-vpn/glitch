// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/address_policy.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/sources/routing_profile.dart';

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

    test('writes a list stored with a line break as its resolvers', () async {
      const broken = r'["1.1.1.1\n8.8.8.8"]';
      const mended = '["1.1.1.1","8.8.8.8"]';
      valueOf(await repository.setGroupDnsServers(userGroup, broken));
      valueOf(await repository.setGroupDnsDirectServers(userGroup, broken));

      final document = valueOf(await repository.exportGroup(userGroup));
      final read = valueOf(parseRoutingProfile(document));

      expect(read.dnsServers, mended);
      expect(read.dnsDirectServers, mended);
      final imported = valueOf(readRoutingLink(document));
      expect(imported.dnsServers, ['1.1.1.1', '8.8.8.8']);
      expect(imported.dnsDirectServers, ['1.1.1.1', '8.8.8.8']);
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
