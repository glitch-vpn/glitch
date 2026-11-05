// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/features/settings/application/add_rule_flow.dart';
import 'package:glitch_vpn/features/settings/application/standard_routing.dart';

import '../../support/fixtures.dart';

void main() {
  late AppDatabase db;
  late RuleRepository rules;
  late StandardRoutingEditor editor;
  late int mine;

  setUp(() async {
    db = AppDatabase.inMemory();
    rules = RuleRepository(db);
    editor = StandardRoutingEditor(rules, appKind: RuleKind.app);
    mine = await rules.defaultGroupId();
  });

  tearDown(() => db.close());

  Future<StandardProjection> read({CatchAll mode = CatchAll.proxyAll}) async =>
      StandardProjection.read(
        groups: await rules.loadGroups(),
        mode: mode,
        appKind: RuleKind.app,
      );

  Future<List<(RuleKind, String, RuleOutcome)>> stored() async => [
    for (final rule in (await rules.loadGroups()).first.rules)
      (rule.kind, rule.value, rule.outcome),
  ];

  test('a mode lists the rules that go its way and counts the rest', () async {
    await rules.addRule(
      groupId: mine,
      kind: RuleKind.domain,
      value: 'sberbank.ru',
      outcome: RuleOutcome.direct,
    );
    await rules.addRule(
      groupId: mine,
      kind: RuleKind.domain,
      value: 'youtube.com',
      outcome: RuleOutcome.proxy,
    );
    await rules.addRule(
      groupId: mine,
      kind: RuleKind.keyword,
      value: 'ads',
      outcome: RuleOutcome.reject,
    );

    final bypass = await read();
    expect(bypass.listed.map((entry) => entry.value), ['sberbank.ru']);
    expect(bypass.hiddenRuleCount, 2);

    final through = await read(mode: CatchAll.directAll);
    expect(through.listed.map((entry) => entry.value), ['youtube.com']);
    expect(through.hiddenRuleCount, 2);
  });

  test('Standard leaves a rule it cannot show as it was', () async {
    await rules.addRule(
      groupId: mine,
      kind: RuleKind.regexp,
      value: r'^ads\d+\.example$',
      outcome: RuleOutcome.reject,
    );
    await rules.addRule(
      groupId: mine,
      kind: RuleKind.geosite,
      value: 'category-ru',
      outcome: RuleOutcome.direct,
    );

    await editor.add(
      kind: StandardEntryKind.site,
      value: 'sberbank.ru',
      outcome: RuleOutcome.direct,
    );
    await editor.setAdsBlocked(await read(), blocked: true);
    await editor.setAdsBlocked(await read(), blocked: false);
    await editor.remove((await read()).listed.single);

    expect(await stored(), [
      (RuleKind.regexp, r'^ads\d+\.example$', RuleOutcome.reject),
      (RuleKind.geosite, 'category-ru', RuleOutcome.direct),
    ]);
    expect((await read()).hiddenRuleCount, 2);
  });

  test('the wizard writes a site, an address, an app and a country', () async {
    for (final (kind, value) in [
      (StandardEntryKind.site, 'sberbank.ru'),
      (StandardEntryKind.address, '10.0.0.0/8'),
      (StandardEntryKind.app, 'org.telegram.messenger'),
      (StandardEntryKind.country, 'tr'),
    ]) {
      await editor.add(kind: kind, value: value, outcome: RuleOutcome.direct);
    }

    expect(await stored(), [
      (RuleKind.domain, 'sberbank.ru', RuleOutcome.direct),
      (RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
      (RuleKind.app, 'org.telegram.messenger', RuleOutcome.direct),
      (RuleKind.geoip, 'tr', RuleOutcome.direct),
      (RuleKind.geosite, 'tr', RuleOutcome.direct),
    ]);
    final standard = await read();
    expect(standard.listed.map((entry) => entry.kind), [
      StandardEntryKind.site,
      StandardEntryKind.address,
      StandardEntryKind.app,
      StandardEntryKind.country,
    ]);
    expect(standard.listed.last.ruleIds, hasLength(2));
    expect(standard.hiddenRuleCount, 0);
  });

  test('adding what another list holds moves it and writes no copy', () async {
    await editor.add(
      kind: StandardEntryKind.site,
      value: 'youtube.com',
      outcome: RuleOutcome.direct,
    );
    await editor.add(
      kind: StandardEntryKind.site,
      value: 'youtube.com',
      outcome: RuleOutcome.reject,
    );

    expect(await stored(), [
      (RuleKind.domain, 'youtube.com', RuleOutcome.reject),
    ]);
  });

  test('Priority puts My rules first or last among the groups', () async {
    final provider = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'ACME',
            kind: ProviderKind.subscription,
          ),
        );
    await db
        .into(db.ruleGroups)
        .insert(RuleGroupsCompanion.insert(providerId: Value(provider)));

    await editor.setPriority(await read(), StandardPriority.provider);
    expect((await read()).priority, StandardPriority.provider);
    expect((await rules.loadGroups()).last.group.isDefault, isTrue);

    await editor.setPriority(await read(), StandardPriority.mine);
    expect((await read()).priority, StandardPriority.mine);
    expect((await rules.loadGroups()).first.group.isDefault, isTrue);
  });

  test('the ads preset is one geosite reject rule', () async {
    await editor.setAdsBlocked(await read(), blocked: true);

    expect(await stored(), [
      (RuleKind.geosite, adsGeositeTag, RuleOutcome.reject),
    ]);
    expect((await read()).adsBlocked, isTrue);
  });

  test('a provider rule the user overrides is named', () {
    final groups = [
      ruleGroupWithRules(
        rules: [
          routingRule(
            1,
            RuleKind.domain,
            'youtube.com',
            RuleOutcome.direct,
            groupId: 1,
          ),
        ],
      ),
      ruleGroupWithRules(
        id: 2,
        provider: true,
        position: 1,
        rules: [
          routingRule(
            2,
            RuleKind.domain,
            'youtube.com',
            RuleOutcome.proxy,
            groupId: 2,
          ),
        ],
      ),
    ];
    final standard = StandardProjection.read(
      groups: groups,
      mode: CatchAll.proxyAll,
      appKind: RuleKind.app,
    );

    expect(standard.overriddenProvider(standard.listed.single), 'ACME');
  });

  group('what the wizard reads', () {
    test('a site is its host', () {
      expect(readSite('https://www.Sberbank.ru/path?q=1'), 'sberbank.ru');
      expect(readSite('sberbank'), isNull);
      expect(readSite('sber bank.ru'), isNull);
    });

    test('an address is a range the core takes', () {
      expect(readAddress('192.168.0.0/16'), '192.168.0.0/16');
      expect(readAddress('not an ip'), isNull);
    });

    test('resolvers are an address or a URL of a scheme the cores speak', () {
      expect(dnsServersRead('1.1.1.1\nhttps://dns.nextdns.io/3f9a1c'), isTrue);
      expect(dnsServersRead('1.1.1.1:5353, [2606:4700::1111]:53'), isTrue);
      expect(dnsServersRead('dns.example'), isFalse);
    });

    test('the device region leads the countries when the design names it', () {
      expect(countryChoices('DE').first, 'de');
      expect(countryChoices('US').first, 'ru');
      expect(countryChoices('ru').where((code) => code == 'ru'), hasLength(1));
    });
  });
}
