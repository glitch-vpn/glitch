// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/geo/geo_defaults.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn/data/sources/routing_merge_plan.dart';
import 'package:glitch_vpn/data/sources/rule_content.dart';

import '../../support/results.dart';

void main() {
  late AppDatabase db;
  late RuleRepository repository;
  late int userGroup;

  setUp(() async {
    db = AppDatabase.inMemory();
    repository = RuleRepository(db);
    userGroup = await repository.userGroupId();
  });

  tearDown(() => db.close());

  Future<int> insertProvider([String name = 'Remote']) => db
      .into(db.providers)
      .insert(
        ProvidersCompanion.insert(name: name, kind: ProviderKind.subscription),
      );

  Future<int> addRule({
    int? groupId,
    RuleKind kind = RuleKind.domain,
    String value = 'example.com',
    RuleOutcome outcome = RuleOutcome.proxy,
  }) async {
    final result = await repository.addRule(
      groupId: groupId ?? userGroup,
      kind: kind,
      value: value,
      outcome: outcome,
    );
    expect(result, isA<Ok<void, RepositoryFailure>>());
    return (await db.select(db.rules).get()).last.id;
  }

  Future<int> provisionGroup(int providerId, List<RuleSpec> rules) async {
    final result = await repository.replaceProviderGroup(
      providerId,
      RuleGroupContent(rules: rules, name: 'Remote rules'),
    );
    expect(result, isA<Ok<void, RepositoryFailure>>());
    return (await (db.select(db.ruleGroups)
          ..where((g) => g.providerId.equals(providerId))).getSingle())
        .id;
  }

  group('the seeded group', () {
    test('is the one without a provider, carrying the geo defaults', () async {
      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(userGroup))).getSingle();

      expect(group.providerId, isNull);
      expect(group.enabled, isTrue);
      expect(group.geoipUrl, defaultGeoipUrl);
      expect(group.geositeUrl, defaultGeositeUrl);
    });

    test('is watched as loaded and empty, not as nothing', () async {
      final groups = await repository.watchGroups().first;

      expect(groups, hasLength(1));
      expect(groups.single.rules, isEmpty);
      expect(groups.single.providerName, isNull);
    });
  });

  group('adding a rule', () {
    test('appends rather than reordering what is there', () async {
      await addRule(value: 'one.example.com');
      await addRule(value: 'two.example.com');

      final rules = await db.select(db.rules).get();
      expect(rules.map((r) => r.sortIndex), [0, 1]);
    });

    test('stores the value without the whitespace around it', () async {
      await addRule(value: '  example.com  ');

      expect((await db.select(db.rules).getSingle()).value, 'example.com');
    });

    test('refuses a group that is gone', () async {
      final failure = failureOf(
        await repository.addRule(
          groupId: 4242,
          kind: RuleKind.domain,
          value: 'example.com',
          outcome: RuleOutcome.proxy,
        ),
      );

      expect(failure, isA<RuleGroupMissing>());
      expect((failure as RuleGroupMissing).id, 4242);
    });

    test("refuses a provider's group and names the provider", () async {
      final providerId = await insertProvider();
      final managed = await provisionGroup(providerId, const []);

      final failure = failureOf(
        await repository.addRule(
          groupId: managed,
          kind: RuleKind.domain,
          value: 'example.com',
          outcome: RuleOutcome.proxy,
        ),
      );

      expect(failure, isA<RuleGroupIsManaged>());
      expect((failure as RuleGroupIsManaged).name, 'Remote');
    });

    test('refuses a value that is only whitespace', () async {
      final failure = failureOf(
        await repository.addRule(
          groupId: userGroup,
          kind: RuleKind.domain,
          value: '   ',
          outcome: RuleOutcome.proxy,
        ),
      );

      expect(failure, isA<RuleValueEmpty>());
      expect(await db.select(db.rules).get(), isEmpty);
    });

    test('refuses to block an app, which VpnService cannot express', () async {
      final failure = failureOf(
        await repository.addRule(
          groupId: userGroup,
          kind: RuleKind.app,
          value: 'org.example.browser',
          outcome: RuleOutcome.reject,
        ),
      );

      expect(failure, isA<AppRuleCannotReject>());
    });

    test('accepts an app rule that routes', () async {
      final result = await repository.addRule(
        groupId: userGroup,
        kind: RuleKind.app,
        value: 'org.example.browser',
        outcome: RuleOutcome.direct,
      );

      expect(result, isA<Ok<void, RepositoryFailure>>());
    });

    test('refuses a matcher the core would silently ignore', () async {
      for (final (kind, value) in const [
        (RuleKind.geosite, '!cn'),
        (RuleKind.geoip, 'cn@ads'),
        (RuleKind.ip, '10.0.0.0/33'),
        (RuleKind.regexp, r'(unclosed'),
      ]) {
        final failure = failureOf(
          await repository.addRule(
            groupId: userGroup,
            kind: kind,
            value: value,
            outcome: RuleOutcome.proxy,
          ),
        );

        expect(failure, isA<RuleEntryInvalid>(), reason: '$kind $value');
        expect((failure as RuleEntryInvalid).value, value);
      }
      expect(await db.select(db.rules).get(), isEmpty);
    });

    test('takes the matchers the core does', () async {
      for (final (kind, value) in const [
        (RuleKind.geosite, 'geolocation-!cn'),
        (RuleKind.geosite, 'google@ads'),
        (RuleKind.geoip, '!ru'),
        (RuleKind.ip, '2001:db8::/64'),
        (RuleKind.ip, '10.0.0.0/8'),
        (RuleKind.regexp, r'^ads\.'),
      ]) {
        expect(
          await repository.addRule(
            groupId: userGroup,
            kind: kind,
            value: value,
            outcome: RuleOutcome.proxy,
          ),
          isA<Ok<void, RepositoryFailure>>(),
          reason: '$kind $value',
        );
      }
    });

    test('judges the value against the kind it is given', () async {
      expect(
        failureOf(
          await repository.addRule(
            groupId: userGroup,
            kind: RuleKind.geoip,
            value: 'geolocation-!cn',
            outcome: RuleOutcome.proxy,
          ),
        ),
        isA<RuleEntryInvalid>(),
      );
      expect(
        await repository.addRule(
          groupId: userGroup,
          kind: RuleKind.domain,
          value: 'geolocation-!cn',
          outcome: RuleOutcome.proxy,
        ),
        isA<Ok<void, RepositoryFailure>>(),
      );
    });
  });

  group('editing a rule', () {
    test('changes only the fields it was given', () async {
      final ruleId = await addRule(value: 'example.com');

      await repository.updateRule(ruleId, outcome: RuleOutcome.direct);

      final rule = await db.select(db.rules).getSingle();
      expect(rule.value, 'example.com');
      expect(rule.kind, RuleKind.domain);
      expect(rule.outcome, RuleOutcome.direct);
    });

    test('refuses a rule that is gone', () async {
      expect(
        failureOf(await repository.updateRule(4242, value: 'example.com')),
        isA<RuleMissing>(),
      );
    });

    test("refuses one inside a provider's group", () async {
      final providerId = await insertProvider();
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'example.com',
          outcome: RuleOutcome.proxy,
        ),
      ]);
      final ruleId = (await db.select(db.rules).getSingle()).id;

      expect(
        failureOf(await repository.updateRule(ruleId, value: 'other.example')),
        isA<RuleGroupIsManaged>(),
      );
    });

    test('refuses to empty the value', () async {
      final ruleId = await addRule();

      expect(
        failureOf(await repository.updateRule(ruleId, value: ' ')),
        isA<RuleValueEmpty>(),
      );
      expect((await db.select(db.rules).getSingle()).value, 'example.com');
    });

    test('judges the outcome against the kind it will have', () async {
      final ruleId = await addRule(
        kind: RuleKind.app,
        value: 'org.example.browser',
        outcome: RuleOutcome.direct,
      );

      expect(
        failureOf(
          await repository.updateRule(ruleId, outcome: RuleOutcome.reject),
        ),
        isA<AppRuleCannotReject>(),
      );
    });

    test('judges the value against the kind it will have', () async {
      final ruleId = await addRule(
        kind: RuleKind.geosite,
        value: 'geolocation-!cn',
      );

      expect(
        failureOf(await repository.updateRule(ruleId, kind: RuleKind.geoip)),
        isA<RuleEntryInvalid>(),
      );
      expect((await db.select(db.rules).getSingle()).kind, RuleKind.geosite);
    });

    test('judges the kind against the outcome it will have', () async {
      final ruleId = await addRule(
        value: 'ads.example.com',
        outcome: RuleOutcome.reject,
      );

      expect(
        failureOf(await repository.updateRule(ruleId, kind: RuleKind.app)),
        isA<AppRuleCannotReject>(),
      );
    });
  });

  group('deleting a rule', () {
    test('takes the row it names', () async {
      final ruleId = await addRule(value: 'one.example.com');
      await addRule(value: 'two.example.com');

      expect(
        await repository.deleteRule(ruleId),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await db.select(db.rules).get(), hasLength(1));
    });

    test('refuses a rule that is gone', () async {
      expect(failureOf(await repository.deleteRule(4242)), isA<RuleMissing>());
    });

    test("refuses one inside a provider's group", () async {
      final providerId = await insertProvider();
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.geosite,
          value: 'category-ads',
          outcome: RuleOutcome.reject,
        ),
      ]);
      final ruleId = (await db.select(db.rules).getSingle()).id;

      expect(
        failureOf(await repository.deleteRule(ruleId)),
        isA<RuleGroupIsManaged>(),
      );
    });
  });

  group('the geo addresses in use', () {
    test('always count the built-in pair, however groups are set', () async {
      expect(await repository.geoUrlsInUse(), {
        defaultGeoipUrl,
        defaultGeositeUrl,
      });

      await repository.setUserGeoUrls(
        geoipUrl: 'https://mirror.example/geoip.dat',
        geositeUrl: null,
      );

      expect(await repository.geoUrlsInUse(), {
        'https://mirror.example/geoip.dat',
        defaultGeoipUrl,
        defaultGeositeUrl,
      });
    });

    test('count what a provider delivered too', () async {
      final providerId = await insertProvider();
      await repository.replaceProviderGroup(
        providerId,
        const RuleGroupContent(
          rules: [],
          geoipUrl: 'https://provider.example/geoip.dat',
        ),
      );

      expect(
        await repository.geoUrlsInUse(),
        contains('https://provider.example/geoip.dat'),
      );
    });
  });

  group('the enabled switch', () {
    test("answers for a provider's group too", () async {
      final providerId = await insertProvider();
      final managed = await provisionGroup(providerId, const []);

      expect(
        await repository.setGroupEnabled(managed, false),
        isA<Ok<void, RepositoryFailure>>(),
      );
      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(managed))).getSingle();
      expect(group.enabled, isFalse);
    });

    test('refuses a group that is gone', () async {
      expect(
        failureOf(await repository.setGroupEnabled(4242, false)),
        isA<RuleGroupMissing>(),
      );
    });

    test("reads a provider's group as switched off only when it is", () async {
      final providerId = await insertProvider();
      expect(await repository.providerGroupSwitchedOff(providerId), isFalse);

      final managed = await provisionGroup(providerId, const []);
      expect(await repository.providerGroupSwitchedOff(providerId), isFalse);

      await repository.setGroupEnabled(managed, false);
      expect(await repository.providerGroupSwitchedOff(providerId), isTrue);
    });
  });

  group('the geo urls of the user group', () {
    test('are replaced by the pair given', () async {
      await repository.setUserGeoUrls(
        geoipUrl: 'https://example.com/geoip.dat',
        geositeUrl: 'https://example.com/geosite.dat',
      );

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(userGroup))).getSingle();
      expect(group.geoipUrl, 'https://example.com/geoip.dat');
      expect(group.geositeUrl, 'https://example.com/geosite.dat');
    });

    test('go back to nothing when the pair is empty', () async {
      await repository.setUserGeoUrls(geoipUrl: null, geositeUrl: null);

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(userGroup))).getSingle();
      expect(group.geoipUrl, isNull);
      expect(group.geositeUrl, isNull);
    });

    test("take an address on the user's own network", () async {
      expect(
        await repository.setUserGeoUrls(
          geoipUrl: 'http://192.168.1.10/geoip.dat',
          geositeUrl: 'http://localhost:8080/geosite.dat',
        ),
        isA<Ok<void, RepositoryFailure>>(),
      );

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(userGroup))).getSingle();
      expect(group.geoipUrl, 'http://192.168.1.10/geoip.dat');
    });

    test('refuse a scheme the app will not fetch', () async {
      final failure = failureOf(
        await repository.setUserGeoUrls(
          geoipUrl: 'file:///tmp/geoip.dat',
          geositeUrl: null,
        ),
      );

      expect(failure, isA<UrlSchemeUnsupported>());
      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(userGroup))).getSingle();
      expect(group.geoipUrl, defaultGeoipUrl);
    });

    test('refuse an address with no host', () async {
      expect(
        failureOf(
          await repository.setUserGeoUrls(
            geoipUrl: 'https://example.com/geoip.dat',
            geositeUrl: 'https:///geosite.dat',
          ),
        ),
        isA<UrlSchemeUnsupported>(),
      );
    });

    test("leave a provider's group alone", () async {
      final providerId = await insertProvider();
      await repository.replaceProviderGroup(
        providerId,
        const RuleGroupContent(
          rules: [],
          geoipUrl: 'https://provider.example.com/geoip.dat',
        ),
      );

      await repository.setUserGeoUrls(
        geoipUrl: 'https://example.com/geoip.dat',
        geositeUrl: null,
      );

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.providerId.equals(providerId))).getSingle();
      expect(group.geoipUrl, 'https://provider.example.com/geoip.dat');
    });
  });

  group('replacing the user rules of one outcome', () {
    Future<List<RoutingRule>> userRulesOf(RuleOutcome outcome) async =>
        (db.select(db.rules)
              ..where((r) => r.groupId.equals(userGroup))
              ..where((r) => r.outcome.equalsValue(outcome)))
            .get();

    test('swaps that outcome and leaves the others standing', () async {
      await addRule(value: 'keep.example.com', outcome: RuleOutcome.proxy);
      await addRule(value: 'old.example.com', outcome: RuleOutcome.direct);

      final result = await repository.replaceUserRulesForOutcome(
        RuleOutcome.direct,
        const [(RuleKind.ip, '10.0.0.0/8'), (RuleKind.geoip, '!ru')],
      );

      expect(result, isA<Ok<void, RepositoryFailure>>());
      expect((await userRulesOf(RuleOutcome.proxy)).map((r) => r.value), [
        'keep.example.com',
      ]);
      expect((await userRulesOf(RuleOutcome.direct)).map((r) => r.value), [
        '10.0.0.0/8',
        '!ru',
      ]);
    });

    test('clears the outcome when given no rules', () async {
      await addRule(value: 'a.example.com', outcome: RuleOutcome.direct);
      await addRule(value: 'b.example.com', outcome: RuleOutcome.direct);

      expect(
        await repository.replaceUserRulesForOutcome(
          RuleOutcome.direct,
          const [],
        ),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await userRulesOf(RuleOutcome.direct), isEmpty);
    });

    test('keeps the order it was given', () async {
      await repository.replaceUserRulesForOutcome(RuleOutcome.proxy, const [
        (RuleKind.domain, 'one.example.com'),
        (RuleKind.domain, 'two.example.com'),
        (RuleKind.domain, 'three.example.com'),
      ]);

      final proxy =
          await (db.select(db.rules)
                ..where((r) => r.outcome.equalsValue(RuleOutcome.proxy))
                ..orderBy([(r) => OrderingTerm.asc(r.sortIndex)]))
              .get();
      expect(proxy.map((r) => r.value), [
        'one.example.com',
        'two.example.com',
        'three.example.com',
      ]);
    });

    test('refuses a matcher the core would ignore and stores none', () async {
      await addRule(value: 'kept.example.com', outcome: RuleOutcome.direct);

      final failure = failureOf(
        await repository.replaceUserRulesForOutcome(RuleOutcome.direct, const [
          (RuleKind.domain, 'fresh.example.com'),
          (RuleKind.geoip, 'cn@ads'),
        ]),
      );

      expect(failure, isA<RuleEntryInvalid>());
      expect((await userRulesOf(RuleOutcome.direct)).map((r) => r.value), [
        'kept.example.com',
      ]);
    });

    test('refuses to block an app', () async {
      expect(
        failureOf(
          await repository.replaceUserRulesForOutcome(
            RuleOutcome.reject,
            const [(RuleKind.app, 'ru.oneme.app')],
          ),
        ),
        isA<AppRuleCannotReject>(),
      );
    });

    test("never touches a provider's group", () async {
      final providerId = await insertProvider();
      final managed = await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'provider.example.com',
          outcome: RuleOutcome.direct,
        ),
      ]);

      await repository.replaceUserRulesForOutcome(RuleOutcome.direct, const [
        (RuleKind.domain, 'user.example.com'),
      ]);

      final providerRules =
          await (db.select(db.rules)
            ..where((r) => r.groupId.equals(managed))).get();
      expect(providerRules.map((r) => r.value), ['provider.example.com']);
    });
  });

  group('a group delivered by a provider', () {
    test('lands with its rules in the order it listed them', () async {
      final providerId = await insertProvider();
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.geosite,
          value: 'category-ads',
          outcome: RuleOutcome.reject,
        ),
        RuleSpec(
          kind: RuleKind.geoip,
          value: 'private',
          outcome: RuleOutcome.direct,
        ),
      ]);

      final rules =
          await (db.select(db.rules)
            ..orderBy([(r) => OrderingTerm.asc(r.sortIndex)])).get();
      expect(rules.map((r) => r.value), ['category-ads', 'private']);
      expect(rules.map((r) => r.sortIndex), [0, 1]);
    });

    test('replaces the rules and the metadata together', () async {
      final providerId = await insertProvider();
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'old.example.com',
          outcome: RuleOutcome.proxy,
        ),
      ]);

      await repository.replaceProviderGroup(
        providerId,
        const RuleGroupContent(
          rules: [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'new.example.com',
              outcome: RuleOutcome.direct,
            ),
          ],
          name: 'Remote rules',
          domainStrategy: 'IPIfNonMatch',
          dnsServers: '["1.1.1.1"]',
        ),
      );

      final rules = await db.select(db.rules).get();
      expect(rules.map((r) => r.value), ['new.example.com']);

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.providerId.equals(providerId))).getSingle();
      expect(group.domainStrategy, 'IPIfNonMatch');
      expect(group.dnsServers, '["1.1.1.1"]');
      expect(await db.select(db.ruleGroups).get(), hasLength(2));
    });

    test('lands replaced when the user has not switched it off', () async {
      final providerId = await insertProvider();

      expect(
        valueOf(
          await repository.replaceProviderGroup(
            providerId,
            const RuleGroupContent(rules: [], name: 'Remote rules'),
          ),
        ),
        ProviderGroupReplacement.replaced,
      );
    });

    test(
      'is labelled with its profile name, whatever a later one is called',
      () async {
        final providerId = await insertProvider('Provider');
        Future<String?> labelOf() async =>
            (await repository.watchGroups().first)
                .singleWhere((g) => g.group.providerId == providerId)
                .label;

        await provisionGroup(providerId, const []);
        expect(await labelOf(), 'Remote rules');

        await repository.replaceProviderGroup(
          providerId,
          const RuleGroupContent(rules: [], name: 'Other name'),
        );
        expect(await labelOf(), 'Other name');

        await repository.replaceProviderGroup(
          providerId,
          const RuleGroupContent(rules: []),
        );
        expect(await labelOf(), 'Provider');
      },
    );

    test('is refused while the user has it switched off', () async {
      final providerId = await insertProvider();
      final managed = await provisionGroup(providerId, const []);
      await repository.setGroupEnabled(managed, false);

      final result = await repository.replaceProviderGroup(
        providerId,
        const RuleGroupContent(
          name: 'Later rules',
          rules: [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'example.com',
              outcome: RuleOutcome.proxy,
            ),
          ],
        ),
      );

      expect(valueOf(result), ProviderGroupReplacement.refusedSwitchedOff);
      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(managed))).getSingle();
      expect(group.enabled, isFalse);
      expect(group.name, 'Remote rules');
      expect(await db.select(db.rules).get(), isEmpty);
    });

    test(
      'names the entry it could not apply and stores none of them',
      () async {
        final providerId = await insertProvider();

        final failure = failureOf(
          await repository.replaceProviderGroup(
            providerId,
            const RuleGroupContent(
              rules: [
                RuleSpec(
                  kind: RuleKind.domain,
                  value: 'example.com',
                  outcome: RuleOutcome.proxy,
                ),
                RuleSpec(
                  kind: RuleKind.app,
                  value: 'org.example.browser',
                  outcome: RuleOutcome.reject,
                ),
              ],
            ),
          ),
        );

        expect(failure, isA<RuleEntryInvalid>());
        expect((failure as RuleEntryInvalid).value, 'org.example.browser');
        expect(await db.select(db.rules).get(), isEmpty);
        expect(await db.select(db.ruleGroups).get(), hasLength(1));
      },
    );

    test(
      'refuses a geo address it would not fetch without echoing it',
      () async {
        final providerId = await insertProvider();

        final failure = failureOf(
          await repository.replaceProviderGroup(
            providerId,
            const RuleGroupContent(
              rules: [],
              geositeUrl: 'file:///data/geosite.dat',
            ),
          ),
        );

        expect(failure, isA<UrlSchemeUnsupported>());
        expect(await db.select(db.ruleGroups).get(), hasLength(1));
      },
    );

    test('clamps the entry it names', () async {
      final providerId = await insertProvider();

      final failure =
          failureOf(
                await repository.replaceProviderGroup(
                  providerId,
                  RuleGroupContent(
                    rules: [
                      RuleSpec(
                        kind: RuleKind.geosite,
                        value: '\u202eevil\n${'a' * 200}',
                        outcome: RuleOutcome.proxy,
                      ),
                    ],
                  ),
                ),
              )
              as RuleEntryInvalid;

      expect(failure.value, hasLength(RuleEntryInvalid.valueLimit));
      expect(failure.value, startsWith('evil a'));
      expect(failure.value, endsWith('…'));
      expect(failure.value, isNot(contains('\u202e')));
      expect(failure.value, isNot(contains('\n')));
    });

    test('clamps the name it was delivered under', () async {
      final providerId = await insertProvider();

      await repository.replaceProviderGroup(
        providerId,
        RuleGroupContent(rules: const [], name: '  ${'R' * 200}  '),
      );

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.providerId.equals(providerId))).getSingle();
      expect(group.name, hasLength(128));
      expect(group.name, endsWith('…'));
    });

    test('refuses a provider that is gone', () async {
      expect(
        failureOf(
          await repository.replaceProviderGroup(
            4242,
            const RuleGroupContent(rules: []),
          ),
        ),
        isA<ProviderMissing>(),
      );
    });

    test('is emptied of everything it delivered, switch aside', () async {
      final providerId = await insertProvider();
      final groupId = await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'example.com',
          outcome: RuleOutcome.proxy,
        ),
      ]);
      await repository.setGroupEnabled(groupId, false);

      expect(
        await repository.clearProviderGroup(providerId),
        isA<Ok<void, RepositoryFailure>>(),
      );

      expect(await db.select(db.rules).get(), isEmpty);
      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.providerId.equals(providerId))).getSingle();
      expect(group.name, isNull);
      expect(group.geoipUrl, isNull);
      expect(group.geositeUrl, isNull);
      expect(group.domainStrategy, isNull);
      expect(group.dnsServers, isNull);
      expect(group.dnsDirectServers, isNull);
      expect(group.enabled, isFalse, reason: 'the switch is not theirs');
    });

    test('emptying one that was never delivered is a no-op success', () async {
      final providerId = await insertProvider();

      expect(
        await repository.clearProviderGroup(providerId),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await db.select(db.ruleGroups).get(), hasLength(1));
    });

    test('goes with the provider it came from', () async {
      final providerId = await insertProvider();
      await provisionGroup(providerId, const []);

      await (db.delete(db.providers)
        ..where((p) => p.id.equals(providerId))).go();

      expect(await db.select(db.ruleGroups).get(), hasLength(1));
    });
  });

  group('watching the groups', () {
    test('puts the user first, then the providers, rules in order', () async {
      await addRule(value: 'two.example.com');
      await addRule(value: 'one.example.com');
      final providerId = await insertProvider('Remote');
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.geosite,
          value: 'category-ads',
          outcome: RuleOutcome.reject,
        ),
      ]);

      final groups = await repository.watchGroups().first;

      expect(groups, hasLength(2));
      expect(groups.first.group.providerId, isNull);
      expect(groups.first.providerName, isNull);
      expect(groups.first.rules.map((r) => r.value), [
        'two.example.com',
        'one.example.com',
      ]);
      expect(groups.last.providerName, 'Remote');
      expect(groups.last.rules.map((r) => r.value), ['category-ads']);
    });

    test('a provider group carries the origin of its subscription', () async {
      await addRule(value: 'a.example.com');
      final providerId = await insertProvider('Remote');
      await db
          .into(db.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
              providerId: Value(providerId),
              url: 'https://sub.example/token',
            ),
          );
      await provisionGroup(providerId, const []);

      final groups = await repository.loadGroups();

      expect(groups.first.subscriptionOrigin, isNull);
      expect(groups.last.subscriptionOrigin?.host, 'sub.example');
    });

    test('a new rule reaches an open watcher', () async {
      final seen = <int>[];
      final subscription = repository.watchGroups().listen(
        (groups) => seen.add(groups.single.rules.length),
      );
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      await addRule();
      await pumpEventQueue();

      expect(seen, [0, 1]);
    });
  });

  group('loading the groups once', () {
    test('reads the seeded user group with its rules', () async {
      await addRule(value: 'one.example.com');
      await addRule(value: 'two.example.com');

      final groups = await repository.loadGroups();

      expect(groups, hasLength(1));
      expect(groups.single.group.id, userGroup);
      expect(groups.single.group.providerId, isNull);
      expect(groups.single.providerName, isNull);
      expect(groups.single.rules.map((r) => r.value), [
        'one.example.com',
        'two.example.com',
      ]);
    });

    test(
      'reads a provider group with its rules alongside the user one',
      () async {
        await addRule(value: 'user.example.com');
        final providerId = await insertProvider('Remote');
        final managed = await provisionGroup(providerId, const [
          RuleSpec(
            kind: RuleKind.geosite,
            value: 'category-ads',
            outcome: RuleOutcome.reject,
          ),
        ]);

        final groups = await repository.loadGroups();

        expect(groups, hasLength(2));
        expect(groups.first.group.id, userGroup);
        expect(groups.first.rules.map((r) => r.value), ['user.example.com']);
        expect(groups.last.group.id, managed);
        expect(groups.last.group.providerId, providerId);
        expect(groups.last.providerName, 'Remote');
        expect(groups.last.rules.map((r) => r.value), ['category-ads']);
      },
    );

    test('is a faithful one-shot of what the watcher would give', () async {
      await addRule(value: 'two.example.com');
      await addRule(value: 'one.example.com');
      final providerId = await insertProvider('Remote');
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.geosite,
          value: 'category-ads',
          outcome: RuleOutcome.reject,
        ),
      ]);

      final loaded = await repository.loadGroups();
      final watched = await repository.watchGroups().first;

      expect(loaded.map((g) => g.group.id), watched.map((g) => g.group.id));
      expect(
        loaded.map((g) => g.rules.map((r) => r.value).toList()),
        watched.map((g) => g.rules.map((r) => r.value).toList()),
      );
      expect(
        loaded.map((g) => g.providerName),
        watched.map((g) => g.providerName),
      );
    });
  });

  group('applyRoutingMerge', () {
    Future<List<(String, RuleOutcome)>> userRules() async => [
      for (final r
          in await (db.select(db.rules)
                ..where((r) => r.groupId.equals(userGroup))
                ..orderBy([(r) => OrderingTerm.asc(r.id)]))
              .get())
        (r.value, r.outcome),
    ];

    Future<Settings> settings() => db.select(db.appSettings).getSingle();

    RuleMergeRow ruleRow(
      String value,
      RuleOutcome outcome, {
      MergeStatus status = MergeStatus.added,
      RuleOutcome? userOutcome,
      RuleKind kind = RuleKind.domain,
    }) => RuleMergeRow(
      status: status,
      rule: RuleSpec(kind: kind, value: value, outcome: outcome),
      userOutcome: userOutcome,
    );

    test('writes the kept rows, DNS and strategy into the settings', () async {
      await addRule(value: 'mine.example', outcome: RuleOutcome.direct);
      await addRule(value: 'same.example');

      final result = await repository.applyRoutingMerge([
        ruleRow('new.example', RuleOutcome.proxy),
        ruleRow(
          'MINE.example',
          RuleOutcome.reject,
          status: MergeStatus.conflict,
          userOutcome: RuleOutcome.direct,
        ),
        const GeoAddressMergeRow(
          status: MergeStatus.conflict,
          kind: GeoAddressKind.geoip,
          url: 'https://geo.example.com/geoip.dat',
          userUrl: defaultGeoipUrl,
        ),
        const ResolversMergeRow(
          status: MergeStatus.added,
          role: ResolverRole.directServers,
          resolvers: ['9.9.9.9'],
          userResolvers: [],
        ),
        const ResolversMergeRow(
          status: MergeStatus.added,
          role: ResolverRole.servers,
          resolvers: ['8.8.8.8', '1.1.1.1'],
          userResolvers: [],
        ),
        const DomainStrategyMergeRow(
          status: MergeStatus.added,
          strategy: 'ipifnonmatch',
          userStrategy: null,
        ),
      ]);

      expect(result, isA<Ok<void, RepositoryFailure>>());
      expect(await userRules(), [
        ('mine.example', RuleOutcome.reject),
        ('same.example', RuleOutcome.proxy),
        ('new.example', RuleOutcome.proxy),
      ]);
      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(userGroup))).getSingle();
      expect(group.geoipUrl, 'https://geo.example.com/geoip.dat');
      expect(group.geositeUrl, defaultGeositeUrl);
      expect(group.dnsServers, isNull);
      expect(group.domainStrategy, isNull);

      final row = await settings();
      expect(row.dnsServers, '["8.8.8.8","1.1.1.1"]');
      expect(row.dnsDirectServers, '["9.9.9.9"]');
      expect(row.domainStrategy, 'ipifnonmatch');
    });

    test('is what the engine is handed at the next connect', () async {
      await repository.applyRoutingMerge([
        const ResolversMergeRow(
          status: MergeStatus.added,
          role: ResolverRole.servers,
          resolvers: ['8.8.8.8'],
          userResolvers: [],
        ),
        const ResolversMergeRow(
          status: MergeStatus.added,
          role: ResolverRole.directServers,
          resolvers: ['9.9.9.9'],
          userResolvers: [],
        ),
        const DomainStrategyMergeRow(
          status: MergeStatus.added,
          strategy: 'ipondemand',
          userStrategy: null,
        ),
        ruleRow('new.example', RuleOutcome.direct),
      ]);

      final assembled = const RoutingRulesService().assemble(
        engine: VpnEngine.xray,
        platform: RoutingPlatform.desktop,
        userRules: (await repository.loadGroups()).first,
        preferences: await SettingsRepository(db).read(),
      );

      expect(assembled.dns!.servers, ['8.8.8.8']);
      expect(assembled.dns!.directServers, ['9.9.9.9']);
      expect(assembled.domainStrategy, 'ipondemand');
      expect(assembled.routing!.tiers.single.direct, ['domain:new.example']);
    });

    test('writes nothing for a row that is the same', () async {
      await addRule(value: 'same.example');

      final result = await repository.applyRoutingMerge([
        ruleRow(
          'same.example',
          RuleOutcome.proxy,
          status: MergeStatus.same,
          userOutcome: RuleOutcome.proxy,
        ),
      ]);

      expect(result, isA<Ok<void, RepositoryFailure>>());
      expect(await userRules(), [('same.example', RuleOutcome.proxy)]);
    });

    test('writes nothing when a row is refused, and names it', () async {
      final result = await repository.applyRoutingMerge([
        ruleRow('fine.example', RuleOutcome.proxy),
        ruleRow('a, b', RuleOutcome.proxy, kind: RuleKind.regexp),
      ]);

      expect(
        failureOf(result),
        isA<RuleEntryInvalid>().having((f) => f.value, 'value', 'a, b'),
      );
      expect(await userRules(), isEmpty);
    });

    test('names which field of a link it refused, never the address', () async {
      Future<RepositoryFailure> refusal(MergeRow row) async =>
          failureOf(await repository.applyRoutingMerge([row]));

      expect(
        await refusal(
          const GeoAddressMergeRow(
            status: MergeStatus.added,
            kind: GeoAddressKind.geosite,
            url: 'http://geo.example.com/geosite.dat',
            userUrl: null,
          ),
        ),
        isA<GeoAddressRefused>().having(
          (f) => f.kind,
          'kind',
          GeoAddressKind.geosite,
        ),
      );
      for (final resolvers in const [
        ['192.168.1.1'],
        ['8.8.8.8#DIRECT'],
        <String>[],
      ]) {
        expect(
          await refusal(
            ResolversMergeRow(
              status: MergeStatus.added,
              role: ResolverRole.directServers,
              resolvers: resolvers,
              userResolvers: const [],
            ),
          ),
          isA<ResolverListRefused>().having(
            (f) => f.role,
            'role',
            ResolverRole.directServers,
          ),
          reason: '$resolvers',
        );
      }
      expect(
        await refusal(
          const DomainStrategyMergeRow(
            status: MergeStatus.added,
            strategy: 'bogus',
            userStrategy: null,
          ),
        ),
        isA<DomainStrategyRefused>(),
      );
    });

    group('a plan gone stale', () {
      test('refuses a rule the user added since', () async {
        await addRule(value: 'a.example', outcome: RuleOutcome.direct);

        final result = await repository.applyRoutingMerge([
          ruleRow('a.example', RuleOutcome.proxy),
          ruleRow('other.example', RuleOutcome.proxy),
        ]);

        expect(failureOf(result), isA<RoutingMergeStale>());
        expect(await userRules(), [('a.example', RuleOutcome.direct)]);
      });

      test('refuses a rule whose outcome the user changed since', () async {
        await addRule(value: 'a.example', outcome: RuleOutcome.reject);

        final result = await repository.applyRoutingMerge([
          ruleRow(
            'a.example',
            RuleOutcome.proxy,
            status: MergeStatus.conflict,
            userOutcome: RuleOutcome.direct,
          ),
        ]);

        expect(failureOf(result), isA<RoutingMergeStale>());
        expect(await userRules(), [('a.example', RuleOutcome.reject)]);
      });

      test(
        'refuses a geo address, resolvers and a strategy that moved',
        () async {
          await repository.setUserGeoUrls(
            geoipUrl: 'https://mine.example.com/geoip.dat',
            geositeUrl: null,
          );
          await SettingsRepository(db).setDnsServers('["4.4.4.4"]');
          await SettingsRepository(db).setDomainStrategy('asis');

          for (final row in const <MergeRow>[
            GeoAddressMergeRow(
              status: MergeStatus.conflict,
              kind: GeoAddressKind.geoip,
              url: 'https://geo.example.com/geoip.dat',
              userUrl: defaultGeoipUrl,
            ),
            ResolversMergeRow(
              status: MergeStatus.conflict,
              role: ResolverRole.servers,
              resolvers: ['8.8.8.8'],
              userResolvers: ['3.3.3.3'],
            ),
            DomainStrategyMergeRow(
              status: MergeStatus.added,
              strategy: 'ipondemand',
              userStrategy: null,
            ),
          ]) {
            expect(
              failureOf(await repository.applyRoutingMerge([row])),
              isA<RoutingMergeStale>(),
              reason: '$row',
            );
          }
          expect((await settings()).dnsServers, '["4.4.4.4"]');
        },
      );
    });

    test('rolls back every earlier write when the store refuses one', () async {
      await db.customStatement(
        "CREATE TRIGGER refuse_boom BEFORE INSERT ON rules "
        "WHEN NEW.value = 'boom.example' "
        "BEGIN SELECT RAISE(ABORT, 'refused'); END",
      );
      await addRule(value: 'mine.example', outcome: RuleOutcome.direct);

      final result = await repository.applyRoutingMerge([
        ruleRow(
          'mine.example',
          RuleOutcome.proxy,
          status: MergeStatus.conflict,
          userOutcome: RuleOutcome.direct,
        ),
        ruleRow('fine.example', RuleOutcome.proxy),
        ruleRow('boom.example', RuleOutcome.proxy),
      ]);

      expect(failureOf(result), isA<StoreUnavailable>());
      expect(await userRules(), [('mine.example', RuleOutcome.direct)]);
    });

    test('touches no provider group', () async {
      final providerId = await insertProvider();
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'theirs.example',
          outcome: RuleOutcome.proxy,
        ),
      ]);

      await repository.applyRoutingMerge([
        ruleRow('theirs.example', RuleOutcome.reject),
      ]);

      final theirs =
          await (db.select(db.rules)
            ..where((r) => r.groupId.equals(userGroup).not())).get();
      expect(theirs.single.value, 'theirs.example');
      expect(theirs.single.outcome, RuleOutcome.proxy);
    });
  });
}
