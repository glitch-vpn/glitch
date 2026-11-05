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
import 'package:glitch_vpn/data/sources/routing_link_import.dart';
import 'package:glitch_vpn/data/sources/rule_content.dart';

import '../../support/results.dart';

const _defaultTitle = 'My rules';

Future<Result<int, RepositoryFailure>> _create(
  RuleRepository repository,
  RoutingLinkImport link,
  String name,
) => repository.createGroupFromRoutingLink(
  link,
  name,
  defaultGroupTitle: _defaultTitle,
);

Future<Result<void, RepositoryFailure>> _rename(
  RuleRepository repository,
  int groupId,
  String name,
) => repository.renameGroup(groupId, name, defaultGroupTitle: _defaultTitle);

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

    test("takes one into a provider's group", () async {
      final providerId = await insertProvider();
      final managed = await provisionGroup(providerId, const []);

      await addRule(groupId: managed, value: 'mine.example.com');

      final rules = await db.select(db.rules).get();
      expect(rules.single.groupId, managed);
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
        (RuleKind.keyword, 'domain:example.com'),
        (RuleKind.geoip, 'рф'),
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

    test("changes one inside a provider's group", () async {
      final providerId = await insertProvider();
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'example.com',
          outcome: RuleOutcome.proxy,
        ),
      ]);
      final ruleId = (await db.select(db.rules).getSingle()).id;

      valueOf(await repository.updateRule(ruleId, value: 'other.example'));

      expect((await db.select(db.rules).getSingle()).value, 'other.example');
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

    test("removes one inside a provider's group", () async {
      final providerId = await insertProvider();
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.geosite,
          value: 'category-ads',
          outcome: RuleOutcome.reject,
        ),
      ]);
      final ruleId = (await db.select(db.rules).getSingle()).id;

      valueOf(await repository.deleteRule(ruleId));

      expect(await db.select(db.rules).get(), isEmpty);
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

      final result = await repository.replaceGroupRulesForOutcome(
        userGroup,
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
        await repository.replaceGroupRulesForOutcome(
          userGroup,
          RuleOutcome.direct,
          const [],
        ),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await userRulesOf(RuleOutcome.direct), isEmpty);
    });

    test('keeps the order it was given', () async {
      await repository
          .replaceGroupRulesForOutcome(userGroup, RuleOutcome.proxy, const [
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
        await repository.replaceGroupRulesForOutcome(
          userGroup,
          RuleOutcome.direct,
          const [
            (RuleKind.domain, 'fresh.example.com'),
            (RuleKind.geoip, 'cn@ads'),
          ],
        ),
      );

      expect(failure, isA<RuleEntryInvalid>());
      expect((await userRulesOf(RuleOutcome.direct)).map((r) => r.value), [
        'kept.example.com',
      ]);
    });

    test('refuses to block an app', () async {
      expect(
        failureOf(
          await repository.replaceGroupRulesForOutcome(
            userGroup,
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

      await repository.replaceGroupRulesForOutcome(
        userGroup,
        RuleOutcome.direct,
        const [(RuleKind.domain, 'user.example.com')],
      );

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

  group('a group created from a routing link', () {
    RoutingLinkImport link({
      List<RuleSpec> rules = const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'one.example',
          outcome: RuleOutcome.proxy,
        ),
      ],
      String? geoipUrl,
      String? geositeUrl,
      List<String> dnsServers = const [],
      List<String> dnsDirectServers = const [],
      String? domainStrategy,
    }) => RoutingLinkImport(
      rules: rules,
      geoipUrl: geoipUrl,
      geositeUrl: geositeUrl,
      dnsServers: dnsServers,
      dnsDirectServers: dnsDirectServers,
      domainStrategy: domainStrategy,
    );

    Future<int> groupCount() async =>
        (await db.select(db.ruleGroups).get()).length;

    test('holds what the link carries, as a group of its own', () async {
      final result = await _create(
        repository,
        link(
          rules: const [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'a.example',
              outcome: RuleOutcome.reject,
            ),
            RuleSpec(
              kind: RuleKind.geoip,
              value: 'ru',
              outcome: RuleOutcome.direct,
            ),
          ],
          geoipUrl: 'https://geo.example.com/geoip.dat',
          geositeUrl: 'https://geo.example.com/geosite.dat',
          dnsServers: const ['https://dns.example/q', '1.1.1.1'],
          dnsDirectServers: const ['77.88.8.8'],
          domainStrategy: 'ipifnonmatch',
        ),
        '  Spellbox routing ',
      );

      final id = valueOf(result);
      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(id))).getSingle();
      expect(group.providerId, isNull);
      expect(group.isDefault, isFalse);
      expect(group.enabled, isTrue);
      expect(group.name, 'Spellbox routing');
      expect(group.geoipUrl, 'https://geo.example.com/geoip.dat');
      expect(group.geositeUrl, 'https://geo.example.com/geosite.dat');
      expect(group.dnsServers, '["https://dns.example/q","1.1.1.1"]');
      expect(group.dnsDirectServers, '["77.88.8.8"]');
      expect(group.domainStrategy, 'ipifnonmatch');
      final rules =
          await (db.select(db.rules)
                ..where((r) => r.groupId.equals(id))
                ..orderBy([(r) => OrderingTerm.asc(r.sortIndex)]))
              .get();
      expect(
        [for (final r in rules) (r.kind, r.value, r.outcome)],
        [
          (RuleKind.domain, 'a.example', RuleOutcome.reject),
          (RuleKind.geoip, 'ru', RuleOutcome.direct),
        ],
      );
    });

    test(
      'leaves the default group, the settings and a provider alone',
      () async {
        await addRule(value: 'mine.example', outcome: RuleOutcome.direct);
        final providerId = await insertProvider();
        await provisionGroup(providerId, const [
          RuleSpec(
            kind: RuleKind.domain,
            value: 'theirs.example',
            outcome: RuleOutcome.proxy,
          ),
        ]);
        final before = await db.select(db.ruleGroups).get();

        valueOf(
          await _create(
            repository,
            link(
              geoipUrl: 'https://geo.example.com/geoip.dat',
              dnsServers: const ['1.1.1.1'],
              domainStrategy: 'asis',
            ),
            'Imported',
          ),
        );

        final after = await db.select(db.ruleGroups).get();
        expect(after, hasLength(before.length + 1));
        for (final group in before) {
          expect(after, contains(group));
        }
        final defaultGroup =
            await (db.select(db.ruleGroups)
              ..where((g) => g.isDefault.equals(true))).getSingle();
        expect(defaultGroup.dnsServers, isNull);
        expect(defaultGroup.domainStrategy, isNull);
        expect([
          for (final r
              in await (db.select(db.rules)
                ..where((r) => r.groupId.isIn([userGroup, providerId]))).get())
            r.value,
        ], unorderedEquals(['mine.example', 'theirs.example']));
      },
    );

    test('comes after the default group and each earlier one', () async {
      final first = valueOf(await _create(repository, link(), 'First'));
      final second = valueOf(await _create(repository, link(), 'Second'));
      await provisionGroup(await insertProvider(), const []);

      final groups = await repository.loadGroups();

      expect(
        [
          for (final g in groups.where((g) => g.group.providerId == null))
            g.group.id,
        ],
        [userGroup, first, second],
      );
      expect(groups.last.group.providerId, isNotNull);
    });

    group('refuses it whole, and writes nothing,', () {
      Future<void> refused(
        RoutingLinkImport import,
        Matcher failure, {
        String reason = '',
      }) async {
        final result = await _create(repository, import, 'Imported');
        expect(failureOf(result), failure, reason: reason);
        expect(await groupCount(), 1, reason: reason);
        expect(await db.select(db.rules).get(), isEmpty, reason: reason);
      }

      test('on a rule the core refuses', () async {
        await refused(
          link(
            rules: const [
              RuleSpec(
                kind: RuleKind.domain,
                value: 'ok.example',
                outcome: RuleOutcome.proxy,
              ),
              RuleSpec(
                kind: RuleKind.regexp,
                value: 'a, b',
                outcome: RuleOutcome.proxy,
              ),
            ],
          ),
          isA<RuleEntryInvalid>(),
        );
        await refused(
          link(
            rules: const [
              RuleSpec(
                kind: RuleKind.app,
                value: 'com.example.app',
                outcome: RuleOutcome.reject,
              ),
            ],
          ),
          isA<AppRuleCannotReject>(),
        );
      });

      test('on a geo address that is cleartext, local or not http', () async {
        for (final address in const [
          'http://geo.example.com/geoip.dat',
          'https://192.168.1.1/geoip.dat',
          'https://localhost/geoip.dat',
          'file:///etc/passwd',
        ]) {
          await refused(
            link(geoipUrl: address),
            isA<GeoAddressRefused>().having(
              (f) => f.kind,
              'kind',
              GeoAddressKind.geoip,
            ),
            reason: address,
          );
          await refused(
            link(geositeUrl: address),
            isA<GeoAddressRefused>().having(
              (f) => f.kind,
              'kind',
              GeoAddressKind.geosite,
            ),
            reason: address,
          );
        }
      });

      test(
        'on a resolver that is local, cleartext or has a fragment',
        () async {
          for (final entry in const [
            '192.168.1.1',
            'http://8.8.8.8/q',
            'tcp+local://8.8.4.4',
            '8.8.8.8#DIRECT',
            'localhost',
          ]) {
            await refused(
              link(dnsServers: ['1.1.1.1', entry]),
              isA<ResolverListRefused>().having(
                (f) => f.role,
                'role',
                ResolverRole.servers,
              ),
              reason: entry,
            );
            await refused(
              link(dnsDirectServers: [entry]),
              isA<ResolverListRefused>().having(
                (f) => f.role,
                'role',
                ResolverRole.directServers,
              ),
              reason: entry,
            );
          }
        },
      );

      test('on a resolver list that repeats an entry', () async {
        await refused(
          link(dnsServers: const ['1.1.1.1', '1.1.1.1']),
          isA<ResolverListRefused>(),
        );
      });

      test('on a domain strategy the engine does not list', () async {
        await refused(
          link(domainStrategy: 'bogus'),
          isA<DomainStrategyRefused>(),
        );
      });
    });

    group('answers to the name', () {
      test('refusing an empty one', () async {
        for (final name in const ['', '   ']) {
          expect(
            failureOf(await _create(repository, link(), name)),
            isA<RuleGroupNameEmpty>(),
          );
        }
        expect(await groupCount(), 1);
      });

      test('refusing one another group has, without regard to case', () async {
        valueOf(await _create(repository, link(), 'Work'));

        final result = await _create(repository, link(), ' work ');

        expect(failureOf(result), isA<RuleGroupNameTaken>());
        expect(await groupCount(), 2);
      });

      test('refusing the title the default group is drawn under', () async {
        for (final name in const ['My rules', ' my RULES ']) {
          expect(
            failureOf(await _create(repository, link(), name)),
            isA<RuleGroupNameTaken>(),
            reason: name,
          );
        }
        expect(await groupCount(), 1);
      });

      test('refusing the name of a provider\'s group', () async {
        await provisionGroup(await insertProvider(), const []);

        final result = await _create(repository, link(), 'remote RULES');

        expect(failureOf(result), isA<RuleGroupNameTaken>());
      });
    });

    test('rolls back the group when the store refuses a rule', () async {
      await db.customStatement(
        "CREATE TRIGGER refuse_boom BEFORE INSERT ON rules "
        "WHEN NEW.value = 'boom.example' "
        "BEGIN SELECT RAISE(ABORT, 'refused'); END",
      );

      final result = await _create(
        repository,
        link(
          rules: const [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'boom.example',
              outcome: RuleOutcome.proxy,
            ),
          ],
        ),
        'Imported',
      );

      expect(failureOf(result), isA<StoreUnavailable>());
      expect(await groupCount(), 1);
    });
  });

  group('renaming and deleting a group of the user\'s own', () {
    late int imported;

    setUp(() async {
      imported = valueOf(
        await _create(
          repository,
          const RoutingLinkImport(
            rules: [
              RuleSpec(
                kind: RuleKind.domain,
                value: 'one.example',
                outcome: RuleOutcome.proxy,
              ),
            ],
          ),
          'Imported',
        ),
      );
    });

    Future<String?> nameOf(int id) async =>
        (await (db.select(db.ruleGroups)
              ..where((g) => g.id.equals(id))).getSingle())
            .name;

    test('renames it, and keeps its own name as free', () async {
      expect(
        await _rename(repository, imported, ' Renamed '),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await nameOf(imported), 'Renamed');

      expect(
        await _rename(repository, imported, 'RENAMED'),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await nameOf(imported), 'RENAMED');
    });

    test('refuses a name another group has, or an empty one', () async {
      valueOf(
        await _create(repository, const RoutingLinkImport(rules: []), 'Other'),
      );

      expect(
        failureOf(await _rename(repository, imported, 'other')),
        isA<RuleGroupNameTaken>(),
      );
      expect(
        failureOf(await _rename(repository, imported, ' ')),
        isA<RuleGroupNameEmpty>(),
      );
      expect(await nameOf(imported), 'Imported');
    });

    test('deletes it with its rules, and no other group', () async {
      await addRule(value: 'mine.example');

      expect(
        await repository.deleteGroup(imported),
        isA<Ok<void, RepositoryFailure>>(),
      );

      expect(await db.select(db.ruleGroups).get(), hasLength(1));
      expect(
        [for (final r in await db.select(db.rules).get()) r.value],
        ['mine.example'],
      );
    });

    test('refuses the title the default group is drawn under', () async {
      expect(
        failureOf(await _rename(repository, imported, 'My Rules')),
        isA<RuleGroupNameTaken>(),
      );
      expect(await nameOf(imported), 'Imported');
    });

    test('refuses the default group', () async {
      expect(
        failureOf(await _rename(repository, userGroup, 'Mine')),
        isA<RuleGroupIsDefault>(),
      );
      expect(
        failureOf(await repository.deleteGroup(userGroup)),
        isA<RuleGroupIsDefault>(),
      );
      expect(await nameOf(userGroup), isNull);
    });

    test('refuses a provider\'s group', () async {
      final providerId = await insertProvider('Remote');
      final providerGroup = await provisionGroup(providerId, const []);

      expect(
        failureOf(await _rename(repository, providerGroup, 'Mine')),
        isA<RuleGroupIsManaged>(),
      );
      expect(
        failureOf(await repository.deleteGroup(providerGroup)),
        isA<RuleGroupIsManaged>(),
      );
    });

    test('answers a group that is gone', () async {
      expect(
        failureOf(await repository.deleteGroup(9999)),
        isA<RuleGroupMissing>(),
      );
      expect(
        failureOf(await _rename(repository, 9999, 'x')),
        isA<RuleGroupMissing>(),
      );
    });
  });

  group('where a group applies', () {
    Future<RuleGroup> row(int id) =>
        (db.select(db.ruleGroups)..where((g) => g.id.equals(id))).getSingle();

    test('applies-to refused on own groups', () async {
      expect(
        failureOf(await repository.setAppliesToAllServers(userGroup, true)),
        isA<RuleGroupAppliesEverywhere>(),
      );
      final own = valueOf(
        await _create(repository, const RoutingLinkImport(rules: []), 'Mine'),
      );
      expect(
        failureOf(await repository.setAppliesToAllServers(own, true)),
        isA<RuleGroupAppliesEverywhere>(),
      );
      expect((await row(own)).appliesToAllServers, isFalse);
    });

    test('a provider group is switched to all servers and back', () async {
      final group = await provisionGroup(await insertProvider(), const []);

      valueOf(await repository.setAppliesToAllServers(group, true));
      expect((await row(group)).appliesToAllServers, isTrue);

      valueOf(await repository.setAppliesToAllServers(group, false));
      expect((await row(group)).appliesToAllServers, isFalse);
    });

    test('a group that is gone is refused', () async {
      expect(
        failureOf(await repository.setAppliesToAllServers(4242, true)),
        isA<RuleGroupMissing>(),
      );
    });

    test("an update keeps the user's choice of all servers", () async {
      final providerId = await insertProvider();
      final group = await provisionGroup(providerId, const []);
      valueOf(await repository.setAppliesToAllServers(group, true));

      await repository.replaceProviderGroup(
        providerId,
        const RuleGroupContent(
          rules: [],
          name: 'Again',
          domainStrategy: 'IPIfNonMatch',
        ),
      );
      await repository.parkProviderProfile(
        providerId,
        const RuleGroupContent(
          rules: [],
          name: 'Parked',
          domainStrategy: 'AsIs',
        ),
      );
      await repository.applyPendingProfile(group);
      await repository.clearProviderGroup(providerId);

      expect((await row(group)).appliesToAllServers, isTrue);
    });
  });

  group('the order of the groups', () {
    Future<List<int>> order() async => [
      for (final entry in await repository.loadGroups()) entry.group.id,
    ];

    test('a new provider group joins at the end', () async {
      final first = await provisionGroup(await insertProvider('A'), const []);
      final own = valueOf(
        await _create(repository, const RoutingLinkImport(rules: []), 'Mine'),
      );
      final last = await provisionGroup(await insertProvider('B'), const []);

      expect(await order(), [userGroup, first, own, last]);
    });

    test(
      'a new provider group joins before a default group left last',
      () async {
        final first = await provisionGroup(await insertProvider('A'), const []);
        valueOf(await repository.reorderGroups([first, userGroup]));

        final second = await provisionGroup(
          await insertProvider('B'),
          const [],
        );
        await repository.replaceProviderAppList(
          await insertProvider('C'),
          const ['a.b'],
          outcome: RuleOutcome.direct,
        );
        final third = (await order()).where(
          (id) => ![first, second, userGroup].contains(id),
        );

        expect(await order(), [first, second, ...third, userGroup]);
        expect(third, hasLength(1));
      },
    );

    test('a group made from an app list joins at the end', () async {
      final own = valueOf(
        await _create(repository, const RoutingLinkImport(rules: []), 'Mine'),
      );
      await repository.replaceProviderAppList(await insertProvider(), const [
        'a.b',
      ], outcome: RuleOutcome.direct);

      final ids = await order();
      expect(ids.take(2), [userGroup, own]);
      expect(ids, hasLength(3));
    });

    test(
      'reordering writes the list given and keeps the rest after it',
      () async {
        final a = await provisionGroup(await insertProvider('A'), const []);
        final b = await provisionGroup(await insertProvider('B'), const []);

        valueOf(await repository.reorderGroups([b, userGroup]));

        expect(await order(), [b, userGroup, a]);
      },
    );

    test('the default group goes last', () async {
      final a = await provisionGroup(await insertProvider('A'), const []);

      valueOf(await repository.reorderGroups([a, userGroup]));

      expect(await order(), [a, userGroup]);
    });
  });

  group('records', () {
    test('records refused outside the default group', () async {
      final provider = await provisionGroup(await insertProvider(), const []);
      final own = valueOf(
        await _create(repository, const RoutingLinkImport(rules: []), 'Mine'),
      );

      for (final id in [provider, own]) {
        expect(
          failureOf(await repository.setGroupDnsHosts(id, '{"a":"1.1.1.1"}')),
          isA<RecordsOnlyInDefaultGroup>(),
        );
      }
      valueOf(await repository.setGroupDnsHosts(userGroup, '{"a":"1.1.1.1"}'));
      final stored =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(userGroup))).getSingle();
      expect(stored.dnsHosts, '{"a":"1.1.1.1"}');
    });

    test('the other DNS fields are set on any group', () async {
      final provider = await provisionGroup(await insertProvider(), const []);

      valueOf(await repository.setGroupDnsServers(provider, '["1.1.1.1"]'));
      valueOf(
        await repository.setGroupDnsDirectServers(provider, '["9.9.9.9"]'),
      );
      valueOf(await repository.setGroupDomainStrategy(provider, 'AsIs'));

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(provider))).getSingle();
      expect(group.dnsServers, '["1.1.1.1"]');
      expect(group.dnsDirectServers, '["9.9.9.9"]');
      expect(group.domainStrategy, 'AsIs');
    });
  });

  group('a provider profile that waits', () {
    const profile = RuleGroupContent(
      name: 'Remote rules',
      domainStrategy: 'IPIfNonMatch',
      dnsServers: '["https://dns.example/q"]',
      droppedEntryCount: 2,
      rules: [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'waits.example.com',
          outcome: RuleOutcome.direct,
        ),
      ],
    );

    Future<RuleGroup> groupOf(int providerId) =>
        (db.select(db.ruleGroups)
          ..where((g) => g.providerId.equals(providerId))).getSingle();

    Future<void> park(int providerId) async =>
        valueOf(await repository.parkProviderProfile(providerId, profile));

    Future<void> tap(int providerId) async => valueOf(
      await repository.applyPendingProfile((await groupOf(providerId)).id),
    );

    test('is parked without touching what is applied', () async {
      final providerId = await insertProvider();
      await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'applied.example.com',
          outcome: RuleOutcome.proxy,
        ),
      ]);

      await park(providerId);

      final group = await groupOf(providerId);
      expect(group.pendingProfile, profile.toCanonicalJson());
      expect(group.name, 'Remote rules');
      expect(group.dnsServers, isNull);
      expect((await db.select(db.rules).get()).map((r) => r.value), [
        'applied.example.com',
      ]);
    });

    test(
      'creates the group at the end of the list when there is none',
      () async {
        final providerId = await insertProvider();

        await park(providerId);

        final last = (await repository.loadGroups()).last;
        expect(last.group.providerId, providerId);
        expect(last.rules, isEmpty);
        expect(last.group.enabled, isTrue);
      },
    );

    test('applies exactly what was parked and records its digest', () async {
      final providerId = await insertProvider();
      await park(providerId);

      await tap(providerId);

      final applied = await groupOf(providerId);
      expect(applied.pendingProfile, isNull);
      expect(applied.profileSha256, profile.digest);
      expect(applied.name, 'Remote rules');
      expect(applied.domainStrategy, 'IPIfNonMatch');
      expect(applied.dnsServers, '["https://dns.example/q"]');
      expect(applied.droppedEntryCount, 2);
      expect((await db.select(db.rules).get()).map((r) => r.value), [
        'waits.example.com',
      ]);
    });

    test('keeps the rules an app list made when it is applied', () async {
      final providerId = await insertProvider();
      await repository.replaceProviderAppList(providerId, const [
        'a.b',
      ], outcome: RuleOutcome.direct);
      await park(providerId);

      await tap(providerId);

      expect(
        (await db.select(db.rules).get()).map((r) => r.value),
        containsAll(['a.b', 'waits.example.com']),
      );
    });

    test('a group with nothing parked refuses the tap', () async {
      final group = await provisionGroup(await insertProvider(), const []);

      expect(
        failureOf(await repository.applyPendingProfile(group)),
        isA<RuleGroupMissing>(),
      );
    });

    test('is counted among the entries left out while it waits', () async {
      final providerId = await insertProvider();
      await repository.replaceProviderGroup(
        providerId,
        const RuleGroupContent(
          rules: [],
          name: 'x',
          domainStrategy: 'AsIs',
          droppedEntryCount: 5,
        ),
      );
      expect((await repository.loadGroups()).last.leftOutEntries, 5);

      await park(providerId);
      expect((await repository.loadGroups()).last.leftOutEntries, 2);

      await tap(providerId);
      expect((await repository.loadGroups()).last.leftOutEntries, 2);
    });

    test('an https delivery supersedes it and records its digest', () async {
      final providerId = await insertProvider();
      await park(providerId);

      await repository.replaceProviderGroup(providerId, profile);

      final group = await groupOf(providerId);
      expect(group.pendingProfile, isNull);
      expect(group.profileSha256, profile.digest);
    });

    test("taking the provider's rules back drops what waits", () async {
      final providerId = await insertProvider();
      await park(providerId);
      await tap(providerId);
      await park(providerId);

      valueOf(await repository.clearProviderGroup(providerId));

      final group = await groupOf(providerId);
      expect(group.pendingProfile, isNull);
      expect(group.profileSha256, isNull);
    });

    test('a group switched off takes no parked profile', () async {
      final providerId = await insertProvider();
      final group = await provisionGroup(providerId, const []);
      await repository.setGroupEnabled(group, false);

      expect(
        valueOf(await repository.parkProviderProfile(providerId, profile)),
        ProviderGroupReplacement.refusedSwitchedOff,
      );
      expect((await groupOf(providerId)).pendingProfile, isNull);
    });

    test('a rule the app refuses is not parked', () async {
      final providerId = await insertProvider();

      final result = await repository.parkProviderProfile(
        providerId,
        const RuleGroupContent(
          rules: [
            RuleSpec(
              kind: RuleKind.app,
              value: 'a.b',
              outcome: RuleOutcome.reject,
            ),
          ],
        ),
      );

      expect(failureOf(result), isA<RuleEntryInvalid>());
    });

    group('with an app list', () {
      Future<List<String>> appRules(int providerId) async => [
        for (final rule
            in await (db.select(db.rules)
              ..where((r) => r.fromAppList.equals(true))).get())
          rule.value,
      ];

      Future<void> parkApps(int providerId, List<String> apps) async => valueOf(
        await repository.parkProviderAppList(
          providerId,
          apps,
          outcome: RuleOutcome.direct,
        ),
      );

      test('parks the list and leaves the applied one in force', () async {
        final providerId = await insertProvider();
        await repository.replaceProviderAppList(providerId, const [
          'applied.app',
        ], outcome: RuleOutcome.direct);

        await parkApps(providerId, const ['waits.app']);

        expect(await appRules(providerId), ['applied.app']);
        expect((await groupOf(providerId)).pendingProfile, isNotNull);
      });

      test('applies the parked list with the tap', () async {
        final providerId = await insertProvider();
        await repository.replaceProviderAppList(providerId, const [
          'applied.app',
        ], outcome: RuleOutcome.direct);
        await park(providerId);
        await parkApps(providerId, const ['waits.app', 'also.app']);

        await tap(providerId);

        expect(await appRules(providerId), ['waits.app', 'also.app']);
        expect(
          (await db.select(db.rules).get())
              .where((r) => !r.fromAppList)
              .map((r) => r.value),
          ['waits.example.com'],
        );
      });

      test('is kept when a profile is parked after it', () async {
        final providerId = await insertProvider();
        await parkApps(providerId, const ['waits.app']);

        await park(providerId);
        await tap(providerId);

        expect(await appRules(providerId), ['waits.app']);
      });

      test('is kept by the profile it was parked beside', () async {
        final providerId = await insertProvider();
        await park(providerId);
        await parkApps(providerId, const ['waits.app']);

        await park(providerId);
        await tap(providerId);

        expect(await appRules(providerId), ['waits.app']);
      });

      test('removes the applied list when an empty one is parked', () async {
        final providerId = await insertProvider();
        await repository.replaceProviderAppList(providerId, const [
          'applied.app',
        ], outcome: RuleOutcome.direct);

        await parkApps(providerId, const []);
        expect(await appRules(providerId), ['applied.app']);

        await tap(providerId);
        expect(await appRules(providerId), isEmpty);
      });

      test('parks nothing when the applied list is the same', () async {
        final providerId = await insertProvider();
        await repository.replaceProviderAppList(providerId, const [
          'applied.app',
        ], outcome: RuleOutcome.direct);

        await parkApps(providerId, const ['applied.app']);

        expect((await groupOf(providerId)).pendingProfile, isNull);
      });

      test('a group switched off takes no parked list', () async {
        final providerId = await insertProvider();
        final group = await provisionGroup(providerId, const []);
        await repository.setGroupEnabled(group, false);

        expect(
          valueOf(
            await repository.parkProviderAppList(providerId, const [
              'waits.app',
            ], outcome: RuleOutcome.direct),
          ),
          ProviderGroupReplacement.refusedSwitchedOff,
        );
        expect((await groupOf(providerId)).pendingProfile, isNull);
      });

      test('does not change the digest of the profile beside it', () async {
        final providerId = await insertProvider();
        await park(providerId);
        await parkApps(providerId, const ['waits.app']);

        await tap(providerId);

        expect((await groupOf(providerId)).profileSha256, profile.digest);
      });
    });

    test('is the content its canonical text reads back as', () {
      final read =
          RuleGroupContent.fromCanonicalJson(profile.toCanonicalJson())!;

      expect(read.toCanonicalJson(), profile.toCanonicalJson());
      expect(read.digest, profile.digest);
      expect(RuleGroupContent.fromCanonicalJson('nope'), isNull);
      expect(RuleGroupContent.fromCanonicalJson('{"rules": 1}'), isNull);
    });
  });
}
