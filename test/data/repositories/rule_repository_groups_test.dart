// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/address_policy.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/route_target.dart';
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

      final document = valueOf(await repository.exportGroup(id)).document!;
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

      final document =
          valueOf(await repository.exportGroup(userGroup)).document!;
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

      final document =
          valueOf(await repository.exportGroup(userGroup)).document!;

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

  group('a group deleted after its export', () {
    Future<int> work() async => valueOf(
      await repository.createEmptyGroup(
        'Work',
        defaultGroupTitle: _defaultTitle,
      ),
    );

    Future<void> rule(
      int groupId,
      RuleKind kind,
      String value,
      RuleOutcome outcome, {
      RouteTarget? target,
    }) async => valueOf(
      await repository.addRule(
        groupId: groupId,
        kind: kind,
        value: value,
        outcome: outcome,
        target: target,
      ),
    );

    Future<RoutingLinkImport> exportAndDelete(int id) async {
      final document = valueOf(await repository.exportGroup(id)).document!;
      valueOf(await repository.deleteGroup(id));
      return valueOf(readRoutingFile(document));
    }

    Future<RuleGroupWithRules> import(
      RoutingLinkImport file, {
      Set<int>? serverGroupIds,
    }) async {
      final id = valueOf(
        await repository.createGroupFromRoutingLink(
          file,
          'Work',
          defaultGroupTitle: _defaultTitle,
          serverGroupIds: serverGroupIds,
        ),
      );
      return (await repository.loadGroups()).singleWhere(
        (entry) => entry.group.id == id,
      );
    }

    Future<int> provider(String name) => db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: name,
            kind: ProviderKind.subscription,
          ),
        );

    test('keeps its DNS on the home network, a fragment and its records, with '
        'no rule beside them', () async {
      final id = await work();
      const servers = '["192.168.1.1","https://dns.example/q#DIRECT"]';
      const direct = '["10.0.0.2:53"]';
      const records = '{"nas.example":["192.168.1.9","fd00::9"]}';
      valueOf(await repository.setGroupDnsServers(id, servers));
      valueOf(await repository.setGroupDnsDirectServers(id, direct));
      valueOf(await repository.setGroupDnsHosts(id, records));

      final group = (await import(await exportAndDelete(id))).group;

      expect(group.dnsServers, servers);
      expect(group.dnsDirectServers, direct);
      expect(group.dnsHosts, records);
    });

    test('keeps geo addresses over http and on the home network, with nothing '
        'beside them', () async {
      final id = await work();
      const geoip = 'http://files.example/geoip.dat';
      const geosite = 'https://192.168.1.5/geosite.dat';
      await (db.update(db.ruleGroups)..where((g) => g.id.equals(id))).write(
        const RuleGroupsCompanion(
          geoipUrl: Value(geoip),
          geositeUrl: Value(geosite),
        ),
      );

      final group = (await import(await exportAndDelete(id))).group;

      expect((group.geoipUrl, group.geositeUrl), (geoip, geosite));
    });

    test('keeps its switch and where it applies', () async {
      final acme = await provider('Acme');
      final id = await work();
      await rule(id, RuleKind.domain, 'a.example', RuleOutcome.direct);
      valueOf(await repository.setGroupAppliesToServerGroups(id, {acme}));
      valueOf(await repository.setGroupEnabled(id, false));

      final file = await exportAndDelete(id);
      expect(file.appliesTo, ['Acme']);
      final entry = await import(file, serverGroupIds: {acme});

      expect(entry.group.enabled, isFalse);
      expect(entry.serverGroupIds, {acme});
    });

    test(
      'that applied nowhere is not written as one for every server',
      () async {
        final id = await work();
        await rule(id, RuleKind.domain, 'a.example', RuleOutcome.direct);
        valueOf(await repository.setGroupAppliesToServerGroups(id, const {}));

        final file = await exportAndDelete(id);

        expect(file.appliesTo, isEmpty);
        expect((await import(file, serverGroupIds: {})).appliesNowhere, isTrue);
      },
    );

    test('leaves the rules to a server out and counts them', () async {
      final id = await work();
      await rule(
        id,
        RuleKind.domain,
        'a.example',
        RuleOutcome.route,
        target: RouteTarget.group(
          providerId: await provider('Acme'),
          name: 'Acme',
        ),
      );
      final alone = valueOf(await repository.exportGroup(id));
      expect(alone, (document: null, rulesToServers: 1));

      await rule(id, RuleKind.domain, 'b.example', RuleOutcome.proxy);
      final (:document, :rulesToServers) = valueOf(
        await repository.exportGroup(id),
      );
      expect(rulesToServers, 1);
      expect(document, isNot(contains('a.example')));
      // Readers of a profile refuse routes that belong to no subscription.
      expect(document, isNot(contains('routes')));
    });

    test('keeps an app on its first rule', () async {
      final id = await work();
      await db.batch(
        (batch) => batch.insertAll(db.rules, [
          for (final (index, outcome)
              in [RuleOutcome.proxy, RuleOutcome.direct].indexed)
            RulesCompanion.insert(
              groupId: id,
              kind: RuleKind.app,
              value: 'com.example',
              outcome: outcome,
              sortIndex: Value(index),
            ),
        ]),
      );

      final file = await exportAndDelete(id);

      expect(file.rules.map((rule) => rule.outcome), [RuleOutcome.proxy]);
    });
  });

  test("a provider's group is written for that provider's servers, its "
      'resolvers as a session asks them', () async {
    final acme = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Acme',
            kind: ProviderKind.subscription,
          ),
        );
    final id = await db
        .into(db.ruleGroups)
        .insert(
          RuleGroupsCompanion.insert(
            position: const Value(5),
            providerId: Value(acme),
            dnsServers: const Value('["https://dns.example/q#DIRECT"]'),
          ),
        );

    final file = valueOf(
      readRoutingFile(valueOf(await repository.exportGroup(id)).document!),
    );

    expect(file.appliesTo, ['Acme']);
    expect(file.dnsServers, ['https://dns.example/q']);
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
