// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/route_target.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/sources/rule_content.dart';

import '../../support/results.dart';

const _direct = RuleOutcome.direct;
const _proxy = RuleOutcome.proxy;
const _reject = RuleOutcome.reject;

RuleSpec _spec(
  RuleOutcome outcome,
  String value, [
  RuleKind kind = RuleKind.domain,
]) => RuleSpec(kind: kind, value: value, outcome: outcome);

/// The list of B-0344: outcomes mixed, the way a user keeps them.
final _mixed = [
  _spec(_direct, 'category-ru', RuleKind.geosite),
  _spec(_direct, 'ru', RuleKind.geoip),
  _spec(_reject, 'category-ads-all', RuleKind.geosite),
  _spec(_direct, 'steam.exe', RuleKind.process),
  _spec(_proxy, 'chrome.exe', RuleKind.process),
  _spec(_direct, 'Despotism3k.exe', RuleKind.process),
];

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

  Future<void> seed(List<RuleSpec> rules, {int? groupId}) async {
    for (final rule in rules) {
      final result = await repository.addRule(
        groupId: groupId ?? userGroup,
        kind: rule.kind,
        value: rule.value,
        outcome: rule.outcome,
      );
      expect(result, isA<Ok<void, RepositoryFailure>>());
    }
  }

  Future<List<RoutingRule>> stored([int? groupId]) =>
      (db.select(db.rules)
            ..where((r) => r.groupId.equals(groupId ?? userGroup))
            ..orderBy([
              (r) => OrderingTerm.asc(r.sortIndex),
              (r) => OrderingTerm.asc(r.id),
            ]))
          .get();

  Future<List<String>> order([int? groupId]) async => [
    for (final rule in await stored(groupId)) rule.value,
  ];

  Future<int> providerGroup(List<RuleSpec> rules) async {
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
        RuleGroupContent(name: 'Remote rules', rules: rules),
      ),
    );
    return (await (db.select(db.ruleGroups)
          ..where((g) => g.providerId.equals(providerId))).getSingle())
        .id;
  }

  test('a round trip keeps every rule where it stood', () async {
    await seed(_mixed);
    final before = [for (final rule in await stored()) rule.id];

    final result = await repository.replaceGroupRules(userGroup, _mixed);

    expect(result, isA<Ok<void, RepositoryFailure>>());
    expect(await order(), [for (final rule in _mixed) rule.value]);
    expect(
      [for (final rule in await stored()) rule.id],
      before,
      reason: 'an untouched rule is not rewritten',
    );
  });

  test('a line added in the middle moves nothing else', () async {
    await seed(_mixed);

    await repository.replaceGroupRules(userGroup, [
      ..._mixed.take(3),
      _spec(_proxy, 'new.example'),
      ..._mixed.skip(3),
    ]);

    expect(await order(), [
      'category-ru',
      'ru',
      'category-ads-all',
      'new.example',
      'steam.exe',
      'chrome.exe',
      'Despotism3k.exe',
    ]);
  });

  test('a line added at the end lands last', () async {
    await seed(_mixed);

    await repository.replaceGroupRules(userGroup, [
      ..._mixed,
      _spec(_direct, 'last.example'),
    ]);

    expect((await order()).last, 'last.example');
    expect(await order(), hasLength(7));
  });

  test('a line removed leaves the others in order', () async {
    await seed(_mixed);

    await repository.replaceGroupRules(userGroup, [
      for (final (index, rule) in _mixed.indexed)
        if (index != 2) rule,
    ]);

    expect(await order(), [
      'category-ru',
      'ru',
      'steam.exe',
      'chrome.exe',
      'Despotism3k.exe',
    ]);
  });

  test('a line edited in place keeps its place', () async {
    await seed(_mixed);

    await repository.replaceGroupRules(userGroup, [
      for (final (index, rule) in _mixed.indexed)
        if (index == 4)
          _spec(_proxy, 'firefox.exe', RuleKind.process)
        else
          rule,
    ]);

    expect((await order())[4], 'firefox.exe');
    expect(await order(), hasLength(6));
  });

  test('lines reordered by hand take the order written', () async {
    await seed(_mixed);

    await repository.replaceGroupRules(userGroup, _mixed.reversed.toList());

    expect(await order(), [for (final rule in _mixed.reversed) rule.value]);
  });

  test('a rule that routes to a server keeps its place', () async {
    await seed([_spec(_direct, 'a.example')]);
    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );
    final server = await db
        .into(db.servers)
        .insert(
          ServersCompanion.insert(
            providerId: providerId,
            rawLink: 'vless://uuid@berlin.example.com:443#Berlin',
            protocol: ServerProtocol.vless,
            name: 'Berlin',
            host: 'berlin.example.com',
            port: 443,
            addedAt: DateTime.utc(2026),
          ),
        );
    expect(
      await repository.addRule(
        groupId: userGroup,
        kind: RuleKind.domain,
        value: 'routed.example',
        outcome: RuleOutcome.route,
        target: RouteTarget.server(serverId: server, name: 'Berlin'),
      ),
      isA<Ok<void, RepositoryFailure>>(),
    );
    await seed([_spec(_proxy, 'b.example')]);

    await repository.replaceGroupRules(userGroup, [
      _spec(_proxy, 'top.example'),
      _spec(_direct, 'a.example'),
      _spec(_proxy, 'b.example'),
    ]);

    expect(await order(), [
      'top.example',
      'a.example',
      'routed.example',
      'b.example',
    ]);

    await repository.replaceGroupRules(userGroup, const []);

    expect(await order(), ['routed.example']);
  });

  test('refuses a matcher the core would ignore and writes nothing', () async {
    await seed(_mixed);

    final failure = failureOf(
      await repository.replaceGroupRules(userGroup, [
        _spec(_direct, 'fresh.example.com'),
        _spec(_direct, 'cn@ads', RuleKind.geoip),
      ]),
    );

    expect(failure, isA<RuleEntryInvalid>());
    expect(await order(), [for (final rule in _mixed) rule.value]);
  });

  test('refuses to block an app', () async {
    expect(
      failureOf(
        await repository.replaceGroupRules(userGroup, [
          _spec(_reject, 'ru.oneme.app', RuleKind.app),
        ]),
      ),
      isA<AppRuleCannotReject>(),
    );
  });

  test("rewrites a provider's group and no other group", () async {
    final managed = await providerGroup([
      _spec(_proxy, 'example.com'),
      _spec(_direct, 'direct.example'),
    ]);
    await seed([_spec(_direct, 'user.example.com')]);

    valueOf(
      await repository.replaceGroupRules(managed, [
        _spec(_direct, 'direct.example'),
        _spec(_proxy, 'a.example'),
      ]),
    );

    expect(await order(managed), ['direct.example', 'a.example']);
    expect(await order(), ['user.example.com']);
  });

  test('says so for a group that is not there', () async {
    final result = await repository.replaceGroupRules(999, const []);

    expect(failureOf(result), isA<RuleGroupMissing>());
  });
}
