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
import 'package:glitch_vpn/data/repositories/route_target.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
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

    test('lands in a group the user switched off, which stays off', () async {
      final providerId = await insertProvider();
      final managed = await provisionGroup(providerId, const []);
      await repository.setGroupEnabled(managed, false);

      valueOf(
        await repository.replaceProviderGroup(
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
        ),
      );

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(managed))).getSingle();
      expect(group.enabled, isFalse);
      expect(group.name, 'Later rules');
      expect((await db.select(db.rules).get()).map((r) => r.value), [
        'example.com',
      ]);
    });

    test('replaces the app list of a group the user switched off', () async {
      final providerId = await insertProvider();
      final managed = await provisionGroup(providerId, const []);
      valueOf(
        await repository.replaceProviderAppList(providerId, const [
          'a.b',
        ], outcome: RuleOutcome.direct),
      );
      await repository.setGroupEnabled(managed, false);

      valueOf(
        await repository.replaceProviderAppList(providerId, const [
          'c.d',
        ], outcome: RuleOutcome.direct),
      );

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(managed))).getSingle();
      expect(group.enabled, isFalse);
      expect((await db.select(db.rules).get()).map((r) => r.value), ['c.d']);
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
    Future<RuleGroupWithRules> entry(int id) async =>
        (await repository.loadGroups()).firstWhere(
          (entry) => entry.group.id == id,
        );

    Future<int> createOwn([String name = 'Mine']) async => valueOf(
      await _create(repository, const RoutingLinkImport(rules: []), name),
    );

    test('a group of the user\'s own starts on All servers', () async {
      final own = await createOwn();

      expect((await entry(own)).serverGroupIds, isNull);
      expect((await entry(own)).appliesNowhere, isFalse);
      expect((await entry(userGroup)).serverGroupIds, isNull);
    });

    test('a provider\'s group has no scope to choose', () async {
      final providerId = await insertProvider();
      final group = await provisionGroup(providerId, const []);

      expect(
        failureOf(await repository.setGroupAppliesToAllServers(group)),
        isA<RuleGroupScopeFixed>(),
      );
      expect(
        failureOf(
          await repository.setGroupAppliesToServerGroups(group, {providerId}),
        ),
        isA<RuleGroupScopeFixed>(),
      );
      expect((await entry(group)).serverGroupIds, isNull);
    });

    test('a group that is gone is refused', () async {
      expect(
        failureOf(await repository.setGroupAppliesToAllServers(4242)),
        isA<RuleGroupMissing>(),
      );
      expect(
        failureOf(await repository.setGroupAppliesToServerGroups(4242, {})),
        isA<RuleGroupMissing>(),
      );
    });

    test(
      'a set holds the chosen server groups, the default group\'s too',
      () async {
        final one = await insertProvider('One');
        final two = await insertProvider('Two');
        final own = await createOwn();

        valueOf(
          await repository.setGroupAppliesToServerGroups(own, {one, two}),
        );
        valueOf(
          await repository.setGroupAppliesToServerGroups(userGroup, {two}),
        );

        expect((await entry(own)).serverGroupIds, {one, two});
        expect((await entry(userGroup)).serverGroupIds, {two});
      },
    );

    test('a set is replaced whole, and All servers clears it', () async {
      final one = await insertProvider('One');
      final two = await insertProvider('Two');
      final own = await createOwn();

      valueOf(await repository.setGroupAppliesToServerGroups(own, {one}));
      valueOf(await repository.setGroupAppliesToServerGroups(own, {two}));
      expect((await entry(own)).serverGroupIds, {two});

      valueOf(await repository.setGroupAppliesToAllServers(own));
      expect((await entry(own)).serverGroupIds, isNull);
      expect(await db.select(db.ruleGroupScopes).get(), isEmpty);
    });

    test('an empty set applies nowhere and is not All servers', () async {
      final own = await createOwn();

      valueOf(await repository.setGroupAppliesToServerGroups(own, {}));

      expect((await entry(own)).serverGroupIds, isEmpty);
      expect((await entry(own)).appliesNowhere, isTrue);
    });

    test(
      'a toggle applies to the stored set, so two in a row both hold',
      () async {
        final one = await insertProvider('One');
        final two = await insertProvider('Two');
        final three = await insertProvider('Three');
        final own = await createOwn();
        valueOf(await repository.setGroupAppliesToServerGroups(own, {one}));

        await Future.wait([
          repository.toggleGroupServerGroup(own, two),
          repository.toggleGroupServerGroup(own, three),
        ]);
        expect((await entry(own)).serverGroupIds, {one, two, three});

        valueOf(await repository.toggleGroupServerGroup(own, one));
        valueOf(await repository.toggleGroupServerGroup(own, three));
        expect((await entry(own)).serverGroupIds, {two});

        valueOf(await repository.toggleGroupServerGroup(own, two));
        expect((await entry(own)).serverGroupIds, isEmpty);
        expect((await entry(own)).appliesNowhere, isTrue);
      },
    );

    test('a toggle refuses a provider group, a gone group or provider, and '
        'leaves All servers alone', () async {
      final one = await insertProvider('One');
      final own = await createOwn();
      final providerGroup = await provisionGroup(one, const []);

      expect(
        failureOf(await repository.toggleGroupServerGroup(providerGroup, one)),
        isA<RuleGroupScopeFixed>(),
      );
      expect(
        failureOf(await repository.toggleGroupServerGroup(4242, one)),
        isA<RuleGroupMissing>(),
      );
      valueOf(await repository.setGroupAppliesToServerGroups(own, {}));
      expect(
        failureOf(await repository.toggleGroupServerGroup(own, 4242)),
        isA<ProviderMissing>(),
      );
      valueOf(await repository.setGroupAppliesToAllServers(own));
      valueOf(await repository.toggleGroupServerGroup(own, one));
      expect((await entry(own)).serverGroupIds, isNull);
    });

    test('a set naming a provider that is gone is refused whole', () async {
      final one = await insertProvider('One');
      final own = await createOwn();

      expect(
        failureOf(
          await repository.setGroupAppliesToServerGroups(own, {one, 4242}),
        ),
        isA<ProviderMissing>(),
      );
      expect((await entry(own)).serverGroupIds, isNull);
    });

    test('deleting a provider takes it out of every set', () async {
      final one = await insertProvider('One');
      final two = await insertProvider('Two');
      final first = await createOwn('First');
      final second = await createOwn('Second');
      valueOf(
        await repository.setGroupAppliesToServerGroups(first, {one, two}),
      );
      valueOf(await repository.setGroupAppliesToServerGroups(second, {one}));

      await (db.delete(db.providers)..where((p) => p.id.equals(one))).go();

      expect((await entry(first)).serverGroupIds, {two});
      expect((await entry(second)).serverGroupIds, isEmpty);
      expect((await entry(second)).appliesNowhere, isTrue);
    });

    test('deleting a group takes its set with it', () async {
      final one = await insertProvider('One');
      final own = await createOwn();
      valueOf(await repository.setGroupAppliesToServerGroups(own, {one}));

      valueOf(await repository.deleteGroup(own));

      expect(await db.select(db.ruleGroupScopes).get(), isEmpty);
    });

    test('a chain keeps its hops once in a group of any set size', () async {
      final one = await insertProvider('One');
      final two = await insertProvider('Two');
      final three = await insertProvider('Three');
      Future<int> insertServer(int providerId, String name) => db
          .into(db.servers)
          .insert(
            ServersCompanion.insert(
              providerId: providerId,
              rawLink: 'vless://u@$name.example:443#$name',
              protocol: ServerProtocol.vless,
              name: name,
              host: '$name.example',
              port: 443,
              addedAt: DateTime(2026),
            ),
          );
      final first = await insertServer(one, 'a');
      final second = await insertServer(two, 'b');
      valueOf(
        await repository.addRule(
          groupId: userGroup,
          kind: RuleKind.domain,
          value: 'chain.example',
          outcome: RuleOutcome.route,
          target: RouteTarget.chain([
            RouteHop(serverId: first, label: 'a'),
            RouteHop(serverId: second, label: 'b'),
          ]),
        ),
      );

      for (final set in [
        <int>{},
        {one},
        {one, two},
        {one, two, three},
      ]) {
        valueOf(await repository.setGroupAppliesToServerGroups(userGroup, set));
        final target = (await entry(userGroup)).targets.values.single;
        expect(
          [for (final hop in target.hops) hop.serverId],
          [first, second],
          reason: 'a set of ${set.length}',
        );
        expect(target.isWellFormed, isTrue);
      }
    });

    test('the stream carries a change of the set', () async {
      final one = await insertProvider('One');
      final own = await createOwn();
      final seen = <Set<int>?>[];
      final subscription = repository.watchGroups().listen(
        (groups) => seen.add(
          groups.firstWhere((entry) => entry.group.id == own).serverGroupIds,
        ),
      );
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      valueOf(await repository.setGroupAppliesToServerGroups(own, {one}));
      await pumpEventQueue();

      expect(seen.last, {one});
    });
  });

  group('a copy of another group\'s rules', () {
    Future<RuleGroupWithRules> entry(int id) async =>
        (await repository.loadGroups()).firstWhere(
          (entry) => entry.group.id == id,
        );

    Future<Result<int, RepositoryFailure>> copy(int source, String name) =>
        repository.createGroupCopyingRules(
          sourceGroupId: source,
          name: name,
          defaultGroupTitle: _defaultTitle,
        );

    test('is a group of the user\'s own holding the rules in order', () async {
      final providerId = await insertProvider();
      final source = await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'one.example',
          outcome: RuleOutcome.direct,
        ),
        RuleSpec(
          kind: RuleKind.geoip,
          value: 'ru',
          outcome: RuleOutcome.reject,
        ),
      ]);

      final created = await entry(valueOf(await copy(source, 'Mine')));

      expect(created.group.providerId, isNull);
      expect(created.group.isDefault, isFalse);
      expect(created.label, 'Mine');
      expect(created.serverGroupIds, isNull);
      expect(
        [
          for (final rule in created.rules)
            (rule.kind, rule.value, rule.outcome),
        ],
        [
          (RuleKind.domain, 'one.example', RuleOutcome.direct),
          (RuleKind.geoip, 'ru', RuleOutcome.reject),
        ],
      );
    });

    test(
      'takes the rules only, not geo addresses, resolvers or strategy',
      () async {
        final providerId = await insertProvider();
        valueOf(
          await repository.replaceProviderGroup(
            providerId,
            const RuleGroupContent(
              rules: [
                RuleSpec(
                  kind: RuleKind.domain,
                  value: 'one.example',
                  outcome: RuleOutcome.direct,
                ),
              ],
              geoipUrl: 'https://geo.example/geoip.dat',
              dnsServers: '["1.1.1.1"]',
              domainStrategy: 'IPIfNonMatch',
            ),
          ),
        );
        final source =
            (await repository.loadGroups())
                .firstWhere((entry) => entry.group.providerId == providerId)
                .group
                .id;

        final created =
            (await entry(valueOf(await copy(source, 'Mine')))).group;

        expect(created.geoipUrl, isNull);
        expect(created.dnsServers, isNull);
        expect(created.domainStrategy, isNull);
      },
    );

    test('keeps the target of a route rule', () async {
      final providerId = await insertProvider();
      valueOf(
        await repository.addRule(
          groupId: userGroup,
          kind: RuleKind.domain,
          value: 'one.example',
          outcome: RuleOutcome.route,
          target: RouteTarget.group(providerId: providerId, name: 'Remote'),
        ),
      );

      final created = await entry(valueOf(await copy(userGroup, 'Mine')));

      final target = created.targets[created.rules.single.id]!;
      expect(target.kind, RuleTargetKind.group);
      expect(target.providerId, providerId);
    });

    test('does not follow the source\'s later updates', () async {
      final providerId = await insertProvider();
      final source = await provisionGroup(providerId, const [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'one.example',
          outcome: RuleOutcome.direct,
        ),
      ]);
      final created = valueOf(await copy(source, 'Mine'));

      valueOf(
        await repository.replaceProviderGroup(
          providerId,
          const RuleGroupContent(
            rules: [
              RuleSpec(
                kind: RuleKind.domain,
                value: 'two.example',
                outcome: RuleOutcome.proxy,
              ),
            ],
          ),
        ),
      );
      await addRule(groupId: source, value: 'three.example');

      expect(
        [for (final rule in (await entry(created)).rules) rule.value],
        ['one.example'],
      );
    });

    test(
      'refuses a name another group answers to, and a source that is gone',
      () async {
        final providerId = await insertProvider();
        final source = await provisionGroup(providerId, const []);

        expect(
          failureOf(await copy(source, 'remote rules')),
          isA<RuleGroupNameTaken>(),
        );
        expect(failureOf(await copy(source, ' ')), isA<RuleGroupNameEmpty>());
        expect(failureOf(await copy(4242, 'Mine')), isA<RuleGroupMissing>());
        expect(await repository.loadGroups(), hasLength(2));
      },
    );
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

  group("a provider's profile", () {
    const profile = RuleGroupContent(
      name: 'Remote rules',
      domainStrategy: 'IPIfNonMatch',
      dnsServers: '["https://dns.example/q"]',
      droppedEntryCount: 2,
      rules: [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'applies.example.com',
          outcome: RuleOutcome.direct,
        ),
      ],
    );

    Future<RuleGroup> groupOf(int providerId) =>
        (db.select(db.ruleGroups)
          ..where((g) => g.providerId.equals(providerId))).getSingle();

    test('applies at once and is labelled by its own name', () async {
      final providerId = await insertProvider('Remote');

      valueOf(await repository.replaceProviderGroup(providerId, profile));

      final group = await groupOf(providerId);
      expect(group.name, 'Remote rules');
      expect(group.droppedEntryCount, 2);
      final loaded = (await repository.loadGroups()).last;
      expect(loaded.label, 'Remote rules');
      expect(loaded.rules.map((r) => r.value), ['applies.example.com']);
    });

    test(
      'carrying no name leaves the group labelled by its provider',
      () async {
        final providerId = await insertProvider('Remote');

        valueOf(
          await repository.replaceProviderGroup(
            providerId,
            const RuleGroupContent(rules: [], domainStrategy: 'AsIs'),
          ),
        );

        expect((await groupOf(providerId)).name, isNull);
        expect((await repository.loadGroups()).last.label, 'Remote');
      },
    );

    test(
      'a name that is nothing but invisible characters is no name',
      () async {
        final providerId = await insertProvider('Remote');

        valueOf(
          await repository.replaceProviderGroup(
            providerId,
            const RuleGroupContent(
              rules: [],
              name: '​‍',
              domainStrategy: 'AsIs',
            ),
          ),
        );

        expect((await groupOf(providerId)).name, isNull);
        expect((await repository.loadGroups()).last.label, 'Remote');
      },
    );

    test(
      'a group made from a per-app list is labelled by its provider',
      () async {
        final providerId = await insertProvider('Remote');

        valueOf(
          await repository.replaceProviderAppList(providerId, const [
            'a.b',
          ], outcome: RuleOutcome.direct),
        );

        expect((await groupOf(providerId)).name, isNull);
        expect((await repository.loadGroups()).last.label, 'Remote');
      },
    );

    test('is taken back at once, with the rules and the name', () async {
      final providerId = await insertProvider();
      valueOf(await repository.replaceProviderGroup(providerId, profile));

      valueOf(await repository.clearProviderGroup(providerId));

      final group = await groupOf(providerId);
      expect(group.name, isNull);
      expect(group.domainStrategy, isNull);
      expect(await db.select(db.rules).get(), isEmpty);
    });

    test('a rule the app refuses is not written', () async {
      final providerId = await insertProvider();

      final result = await repository.replaceProviderGroup(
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
  });
}
