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
import 'package:glitch/data/sources/rule_content.dart';

import '../../support/results.dart';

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

  Future<Result<void, RepositoryFailure>> addRoute(
    RouteTarget? target, {
    RuleKind kind = RuleKind.domain,
    String value = 'a.example',
  }) => repository.addRule(
    groupId: userGroup,
    kind: kind,
    value: value,
    outcome: RuleOutcome.route,
    target: target,
  );

  Future<RuleGroupWithRules> userRules() async =>
      (await repository.loadGroups()).firstWhere((g) => g.group.isDefault);

  test('stores a server and reads it back with the rule', () async {
    final server = await insertServer('Berlin');

    await addRoute(RouteTarget.server(serverId: server, name: 'Berlin'));

    final group = await userRules();
    final rule = group.rules.single;
    expect(rule.outcome, RuleOutcome.route);
    expect(
      group.targets[rule.id],
      RouteTarget.server(serverId: server, name: 'Berlin'),
    );
  });

  test('keeps a chain in the order its hops were given', () async {
    final first = await insertServer('Berlin');
    final second = await insertServer('Oslo');
    final third = await insertServer('Riga');
    final chain = RouteTarget.chain([
      RouteHop(serverId: third, label: 'Riga'),
      RouteHop(serverId: first, label: 'Berlin'),
      RouteHop(serverId: second, label: 'Oslo'),
    ]);

    await addRoute(chain);
    await repository.addRule(
      groupId: userGroup,
      kind: RuleKind.domain,
      value: 'b.example',
      outcome: RuleOutcome.proxy,
    );

    final group = await userRules();
    expect(group.rules, hasLength(2));
    expect(group.targets[group.rules.first.id], chain);
    expect(group.targets, hasLength(1));
  });

  test('loses the reference, not the rule, with a deleted server', () async {
    final kept = await insertServer('Berlin');
    final gone = await insertServer('Oslo');
    await addRoute(
      RouteTarget.chain([
        RouteHop(serverId: kept, label: 'Berlin'),
        RouteHop(serverId: gone, label: 'Oslo'),
      ]),
    );

    await (db.delete(db.servers)..where((s) => s.id.equals(gone))).go();

    final group = await userRules();
    final target = group.targets[group.rules.single.id]!;
    expect(target.isMissing, isTrue);
    expect(target.hops.last, const RouteHop(serverId: null, label: 'Oslo'));
    expect(target.hops.first.serverId, kept);
  });

  test('loses the provider of a group with the provider', () async {
    await addRoute(RouteTarget.group(providerId: provider, name: 'Remote'));

    await (db.delete(db.providers)..where((p) => p.id.equals(provider))).go();

    final group = await userRules();
    expect(group.targets[group.rules.single.id]!.isMissing, isTrue);
  });

  test('is refused with no target or one that is not well formed', () async {
    final only = await insertServer('Berlin');
    for (final target in <RouteTarget?>[
      null,
      RouteTarget.chain([RouteHop(serverId: only, label: 'Berlin')]),
      RouteTarget.chain([
        RouteHop(serverId: only, label: 'Berlin'),
        RouteHop(serverId: only, label: 'Berlin'),
      ]),
      const RouteTarget.server(serverId: null, name: 'Gone'),
    ]) {
      expect(await addRoute(target), isA<Err<void, RepositoryFailure>>());
    }
    expect(await db.select(db.rules).get(), isEmpty);
  });

  test('is refused for an app or a process', () async {
    final server = await insertServer('Berlin');
    for (final kind in [RuleKind.app, RuleKind.process]) {
      final result = await addRoute(
        RouteTarget.server(serverId: server, name: 'Berlin'),
        kind: kind,
        value: 'some.thing',
      );
      expect(result, isA<Err<void, RepositoryFailure>>());
    }
  });

  test('leaves no target behind once the rule goes direct', () async {
    final server = await insertServer('Berlin');
    await addRoute(RouteTarget.server(serverId: server, name: 'Berlin'));
    final ruleId = (await db.select(db.rules).get()).single.id;

    await repository.updateRule(ruleId, outcome: RuleOutcome.direct);

    expect(await db.select(db.ruleTargets).get(), isEmpty);
  });

  test('keeps its target when only the value changes', () async {
    final server = await insertServer('Berlin');
    await addRoute(RouteTarget.server(serverId: server, name: 'Berlin'));
    final ruleId = (await db.select(db.rules).get()).single.id;

    await repository.updateRule(ruleId, value: 'b.example');

    final group = await userRules();
    expect(group.rules.single.value, 'b.example');
    expect(group.targets[ruleId]!.serverId, server);
  });

  test('moves to another target when the user picks one', () async {
    final server = await insertServer('Berlin');
    await addRoute(RouteTarget.server(serverId: server, name: 'Berlin'));
    final ruleId = (await db.select(db.rules).get()).single.id;

    await repository.updateRule(
      ruleId,
      target: RouteTarget.group(providerId: provider, name: 'Remote'),
    );

    final target = (await userRules()).targets[ruleId]!;
    expect(target.kind, RuleTargetKind.group);
    expect(target.providerId, provider);
    expect(await db.select(db.ruleTargetHops).get(), isEmpty);
  });

  group('a profile that names servers', () {
    const direct = RuleSpec(
      kind: RuleKind.domain,
      value: 'direct.example',
      outcome: RuleOutcome.direct,
    );
    const toServer = RuleSpec(
      kind: RuleKind.domain,
      value: 'a.example',
      outcome: RuleOutcome.route,
      routeNames: ['🇳🇱 Amsterdam'],
    );
    const toChain = RuleSpec(
      kind: RuleKind.domain,
      value: 'b.example',
      outcome: RuleOutcome.route,
      routeNames: ['Berlin', '🇳🇱 Amsterdam'],
    );

    Future<Result<void, RepositoryFailure>> deliver(List<RuleSpec> rules) =>
        repository.replaceProviderGroup(
          provider,
          RuleGroupContent(rules: rules),
        );

    Future<RuleGroupWithRules> delivered() async =>
        (await repository.loadGroups()).firstWhere(
          (group) => group.group.providerId == provider,
        );

    Map<String, RouteTarget> targetsOf(RuleGroupWithRules group) => {
      for (final rule in group.rules)
        if (group.targets[rule.id] case final target?) rule.value: target,
    };

    Map<String, RouteTarget> expected() => {
      'a.example': RouteTarget.providerName(
        providerId: provider,
        name: '🇳🇱 Amsterdam',
      ),
      'b.example': RouteTarget.namedChain(
        providerId: provider,
        names: const ['Berlin', '🇳🇱 Amsterdam'],
      ),
    };

    test('stores each name with the provider that sent it', () async {
      expect(
        await deliver([direct, toServer, toChain]),
        isA<Ok<void, RepositoryFailure>>(),
      );

      final group = await delivered();
      expect(targetsOf(group), expected());
      expect(group.targets.values.any((target) => target.isMissing), isFalse);
    });

    test('replaces them with the next one, and leaves none behind', () async {
      await deliver([toServer, toChain]);
      await deliver([direct, toChain]);
      expect(targetsOf(await delivered()), {
        'b.example': expected()['b.example'],
      });

      await deliver([direct]);
      expect(await db.select(db.ruleTargets).get(), isEmpty);
      expect(await db.select(db.ruleTargetHops).get(), isEmpty);
    });

    test('leaves none behind when it is withdrawn', () async {
      await deliver([toServer, toChain]);
      expect(await db.select(db.ruleTargets).get(), hasLength(2));
      expect(await db.select(db.ruleTargetHops).get(), hasLength(2));

      await repository.clearProviderGroup(provider);

      expect(await db.select(db.ruleTargets).get(), isEmpty);
      expect(await db.select(db.ruleTargetHops).get(), isEmpty);
    });

    test('is copied into the user\'s group, and reads as missing once the '
        'provider is gone', () async {
      await deliver([toServer, toChain]);
      final copyId = valueOf(
        await repository.createGroupCopyingRules(
          sourceGroupId: (await delivered()).group.id,
          name: 'Mine',
          defaultGroupTitle: 'My rules',
        ),
      );
      Future<RuleGroupWithRules> copy() async => (await repository.loadGroups())
          .firstWhere((group) => group.group.id == copyId);
      expect(targetsOf(await copy()), expected());

      await (db.delete(db.providers)..where((p) => p.id.equals(provider))).go();

      final orphaned = targetsOf(await copy()).values;
      expect(orphaned, hasLength(2));
      expect(orphaned.every((target) => target.isMissing), isTrue);
    });

    test('is refused with a route that names nothing', () async {
      final result = await deliver([
        const RuleSpec(
          kind: RuleKind.domain,
          value: 'a.example',
          outcome: RuleOutcome.route,
        ),
      ]);
      expect(result, isA<Err<void, RepositoryFailure>>());
    });
  });
}
