// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';

void main() {
  late AppDatabase db;
  late RuleRepository repository;
  late int userGroup;
  late int provider;

  setUp(() async {
    db = AppDatabase.inMemory();
    repository = RuleRepository(db);
    userGroup = await repository.defaultGroupId();
    provider = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );
  });

  tearDown(() => db.close());

  Future<int> insertServer(String name) => db
      .into(db.servers)
      .insert(
        ServersCompanion.insert(
          providerId: provider,
          rawLink: 'vless://uuid@$name.example.com:443#$name',
          protocol: ServerProtocol.vless,
          name: name,
          host: '$name.example.com',
          port: 443,
          addedAt: DateTime.utc(2026),
        ),
      );

  Future<void> addDomain(String value, {RouteTarget? target}) async {
    final result = await repository.addRule(
      groupId: userGroup,
      kind: RuleKind.domain,
      value: value,
      outcome: target == null ? RuleOutcome.proxy : RuleOutcome.route,
      target: target,
    );
    expect(result, isA<Ok<void, RepositoryFailure>>());
  }

  Future<RuleGroupWithRules> userRules() async =>
      (await repository.loadGroups()).firstWhere((g) => g.group.isDefault);

  Future<List<String>> values() async => [
    for (final rule in (await userRules()).rules) rule.value,
  ];

  Future<RuleGroupWithRules> ruleGroupOf(int groupId) async =>
      (await repository.loadGroups()).firstWhere((g) => g.group.id == groupId);

  Future<RemovedRule> remove(String value) async {
    final rule = (await userRules()).rules.firstWhere((r) => r.value == value);
    final result = await repository.deleteRule(rule.id);
    return (result as Ok<RemovedRule, RepositoryFailure>).value;
  }

  test('a removed plain rule comes back in its place', () async {
    await addDomain('a.example');
    await addDomain('b.example');
    await addDomain('c.example');

    final removed = await remove('b.example');
    expect(await values(), ['a.example', 'c.example']);
    final result = await repository.restoreRules([removed]);

    expect(result, isA<Ok<void, RepositoryFailure>>());
    expect(await values(), ['a.example', 'b.example', 'c.example']);
  });

  test('a removed rule through a server comes back with its target', () async {
    final berlin = await insertServer('Berlin');
    final target = RouteTarget.server(serverId: berlin, name: 'Berlin');
    await addDomain('api.ipify.org', target: target);
    await addDomain('b.example');

    final removed = await remove('api.ipify.org');
    await repository.restoreRules([removed]);

    final group = await userRules();
    final rule = group.rules.first;
    expect(rule.value, 'api.ipify.org');
    expect(rule.outcome, RuleOutcome.route);
    expect(group.targets[rule.id], target);
  });

  test('a removed rule through a chain comes back with every hop', () async {
    final berlin = await insertServer('Berlin');
    final paris = await insertServer('Paris');
    final oslo = await insertServer('Oslo');
    final target = RouteTarget.chain([
      RouteHop(serverId: berlin, label: 'Berlin'),
      RouteHop(serverId: paris, label: 'Paris'),
      RouteHop(serverId: oslo, label: 'Oslo'),
    ]);
    await addDomain('a.example');
    await addDomain('chained.example', target: target);

    final removed = await remove('chained.example');
    await repository.restoreRules([removed]);

    final group = await userRules();
    final rule = group.rules.last;
    expect(rule.value, 'chained.example');
    expect(group.targets[rule.id], target);
  });

  test('several removed rules come back in their places at once', () async {
    await addDomain('a.example');
    await addDomain('b.example');
    await addDomain('c.example');
    await addDomain('d.example');

    final removed = [await remove('b.example'), await remove('c.example')];
    final result = await repository.restoreRules(removed);

    expect(result, isA<Ok<void, RepositoryFailure>>());
    expect(await values(), [
      'a.example',
      'b.example',
      'c.example',
      'd.example',
    ]);
  });

  test('a rule whose server went meanwhile comes back with a missing '
      'target', () async {
    final berlin = await insertServer('Berlin');
    await addDomain(
      'a.example',
      target: RouteTarget.server(serverId: berlin, name: 'Berlin'),
    );

    final removed = await remove('a.example');
    await (db.delete(db.servers)..where((s) => s.id.equals(berlin))).go();
    final result = await repository.restoreRules([removed]);

    expect(result, isA<Ok<void, RepositoryFailure>>());
    final group = await userRules();
    expect(
      group.targets[group.rules.single.id],
      const RouteTarget.server(serverId: null, name: 'Berlin'),
    );
  });

  test('a chain whose hop went meanwhile keeps the hop as missing', () async {
    final berlin = await insertServer('Berlin');
    final paris = await insertServer('Paris');
    await addDomain(
      'a.example',
      target: RouteTarget.chain([
        RouteHop(serverId: berlin, label: 'Berlin'),
        RouteHop(serverId: paris, label: 'Paris'),
      ]),
    );

    final removed = await remove('a.example');
    await (db.delete(db.servers)..where((s) => s.id.equals(paris))).go();
    await repository.restoreRules([removed]);

    final group = await userRules();
    expect(
      group.targets[group.rules.single.id],
      RouteTarget.chain([
        RouteHop(serverId: berlin, label: 'Berlin'),
        const RouteHop(serverId: null, label: 'Paris'),
      ]),
    );
  });

  test('a rule whose group was deleted meanwhile is refused, and the rules '
      'before it are not restored either', () async {
    final created = await repository.createEmptyGroup(
      'Other',
      defaultGroupTitle: 'Rules',
    );
    final other = (created as Ok<int, RepositoryFailure>).value;
    await addDomain('a.example');
    await repository.addRule(
      groupId: other,
      kind: RuleKind.domain,
      value: 'z.example',
      outcome: RuleOutcome.direct,
    );

    final removed = [
      await remove('a.example'),
      RemovedRule(
        rule: (await ruleGroupOf(other)).rules.single,
        target: null,
        hops: const [],
      ),
    ];
    await (db.delete(db.ruleGroups)..where((g) => g.id.equals(other))).go();
    final result = await repository.restoreRules(removed);

    expect(result, isA<Err<void, RepositoryFailure>>());
    expect(
      (result as Err<void, RepositoryFailure>).failure,
      isA<RuleGroupMissing>(),
    );
    expect(await values(), isEmpty);
  });
}
