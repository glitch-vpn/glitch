// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/rule_values.dart';
import 'package:glitch/features/settings/application/add_rule_flow.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';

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

  test('Selected only with nothing sent through the VPN is all direct', () {
    bool allDirect({
      CatchAll mode = CatchAll.directAll,
      List<RuleGroupWithRules> groups = const [],
    }) =>
        StandardProjection.read(
          groups: [ruleGroupWithRules(), ...groups],
          mode: mode,
          appKind: RuleKind.app,
        ).allTrafficDirect;

    RuleGroupWithRules provider(RuleOutcome outcome, {bool enabled = true}) =>
        ruleGroupWithRules(
          id: 2,
          provider: true,
          enabled: enabled,
          position: 1,
          rules: [
            routingRule(
              1,
              RuleKind.domain,
              'site.example',
              outcome,
              groupId: 2,
            ),
          ],
        );

    expect(allDirect(), isTrue);
    expect(allDirect(groups: [provider(RuleOutcome.direct)]), isTrue);
    expect(allDirect(groups: [provider(RuleOutcome.reject)]), isTrue);
    expect(
      allDirect(groups: [provider(RuleOutcome.proxy, enabled: false)]),
      isTrue,
    );
    expect(allDirect(groups: [provider(RuleOutcome.proxy)]), isFalse);
    expect(allDirect(groups: [provider(RuleOutcome.route)]), isFalse);
    expect(allDirect(mode: CatchAll.proxyAll), isFalse);
  });

  test(
    'a rule Advanced alone shows that goes through the VPN counts',
    () async {
      await rules.addRule(
        groupId: mine,
        kind: RuleKind.keyword,
        value: 'video',
        outcome: RuleOutcome.proxy,
      );

      expect((await read(mode: CatchAll.directAll)).allTrafficDirect, isFalse);
    },
  );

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

  test('a provider\'s route is counted, not listed', () {
    final provider = ruleGroupWithRules(
      id: 2,
      provider: true,
      position: 1,
      rules: [
        routingRule(1, RuleKind.domain, 'a.example', RuleOutcome.route),
        routingRule(2, RuleKind.domain, 'b.example', RuleOutcome.route),
        routingRule(3, RuleKind.domain, 'c.example', RuleOutcome.proxy),
      ],
    );
    final standard = StandardProjection.read(
      groups: [ruleGroupWithRules(), provider],
      mode: CatchAll.proxyAll,
      appKind: RuleKind.app,
    );

    expect(standard.hiddenRuleCount, 2);
    expect(
      StandardProjection.entriesOf(
        provider.rules,
        RuleKind.app,
      ).map((entry) => entry.value),
      ['c.example'],
    );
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

    expect(
      standard.overrides[StandardProjection.overrideKeyOf(
        standard.listed.single,
      )],
      'ACME',
    );
  });

  test(
    'an override read from the map matches a scan of 5000 provider rules',
    () {
      const filler = 4997;
      final groups = [
        ruleGroupWithRules(
          rules: [
            routingRule(
              1,
              RuleKind.domain,
              'first.example',
              RuleOutcome.direct,
            ),
            routingRule(2, RuleKind.domain, 'same.example', RuleOutcome.direct),
            routingRule(
              3,
              RuleKind.domain,
              'later.example',
              RuleOutcome.direct,
            ),
            routingRule(
              4,
              RuleKind.domain,
              'only-disabled.example',
              RuleOutcome.direct,
            ),
            routingRule(5, RuleKind.geoip, 'tr', RuleOutcome.direct),
            routingRule(6, RuleKind.geosite, 'tr', RuleOutcome.direct),
            routingRule(
              7,
              RuleKind.domain,
              'blocked.example',
              RuleOutcome.reject,
            ),
            for (var index = 0; index < 24; index++)
              routingRule(
                100 + index,
                RuleKind.domain,
                'user$index.example',
                RuleOutcome.direct,
              ),
          ],
        ),
        ruleGroupWithRules(
          id: 2,
          provider: true,
          providerId: 2,
          name: 'North',
          position: 1,
          rules: [
            routingRule(
              1000,
              RuleKind.domain,
              'first.example',
              RuleOutcome.proxy,
              groupId: 2,
            ),
            routingRule(
              1001,
              RuleKind.domain,
              'same.example',
              RuleOutcome.direct,
              groupId: 2,
            ),
            routingRule(
              1002,
              RuleKind.domain,
              'later.example',
              RuleOutcome.direct,
              groupId: 2,
            ),
            for (var index = 0; index < filler; index++)
              routingRule(
                2000 + index,
                RuleKind.domain,
                'p$index.example',
                RuleOutcome.proxy,
                groupId: 2,
              ),
          ],
        ),
        ruleGroupWithRules(
          id: 3,
          provider: true,
          providerId: 3,
          name: 'South',
          position: 2,
          rules: [
            routingRule(
              8000,
              RuleKind.domain,
              'first.example',
              RuleOutcome.reject,
              groupId: 3,
            ),
            routingRule(
              8001,
              RuleKind.domain,
              'later.example',
              RuleOutcome.proxy,
              groupId: 3,
            ),
            routingRule(
              8002,
              RuleKind.geosite,
              'tr',
              RuleOutcome.proxy,
              groupId: 3,
            ),
            routingRule(
              8003,
              RuleKind.domain,
              'blocked.example',
              RuleOutcome.direct,
              groupId: 3,
            ),
          ],
        ),
        ruleGroupWithRules(
          id: 4,
          provider: true,
          providerId: 4,
          name: 'Off',
          position: 3,
          enabled: false,
          rules: [
            routingRule(
              9000,
              RuleKind.domain,
              'only-disabled.example',
              RuleOutcome.proxy,
              groupId: 4,
            ),
          ],
        ),
      ];
      final standard = StandardProjection.read(
        groups: groups,
        mode: CatchAll.proxyAll,
        appKind: RuleKind.app,
      );

      String? of(String value, StandardEntryKind kind) {
        final entry = standard.holding(kind, value)!;
        return standard.overrides[StandardProjection.overrideKeyOf(entry)];
      }

      expect(of('first.example', StandardEntryKind.site), 'North');
      expect(of('same.example', StandardEntryKind.site), isNull);
      expect(of('later.example', StandardEntryKind.site), 'South');
      expect(of('only-disabled.example', StandardEntryKind.site), isNull);
      expect(of('tr', StandardEntryKind.country), 'South');
      expect(of('blocked.example', StandardEntryKind.site), 'South');
      for (final entry in [...standard.listed, ...standard.blocked]) {
        expect(
          standard.overrides[StandardProjection.overrideKeyOf(entry)],
          _scannedOverride(standard, entry),
          reason: entry.value,
        );
      }

      final providerFirst = StandardProjection.read(
        groups: [groups[1], groups[0], groups[2]],
        mode: CatchAll.proxyAll,
        appKind: RuleKind.app,
      );
      expect(providerFirst.priority, StandardPriority.provider);
      expect(
        providerFirst.overrides[StandardProjection.overrideKeyOf(
          providerFirst.listed.first,
        )],
        isNull,
      );
    },
  );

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

/// The scan each row used to run: every rule of every enabled provider, the
/// first opposite outcome winning.
String? _scannedOverride(StandardProjection standard, StandardEntry entry) {
  if (standard.priority != StandardPriority.mine) return null;
  final keys = {
    for (final (kind, value) in rulesOfEntry(
      entry.kind,
      entry.value,
      standard.appKind,
    ))
      matcherKey(kind, value),
  };
  for (final provider in standard.providers) {
    if (!provider.group.enabled) continue;
    for (final rule in provider.rules) {
      if (rule.outcome != entry.outcome &&
          keys.contains(matcherKey(rule.kind, rule.value))) {
        return provider.label;
      }
    }
  }
  return null;
}
