// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_rule_validation.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';

import '../../support/results.dart';

RoutingRule _rule(
  int id,
  RuleKind kind,
  String value, {
  RuleOutcome outcome = RuleOutcome.proxy,
}) => RoutingRule(
  id: id,
  groupId: 1,
  kind: kind,
  value: value,
  outcome: outcome,
  sortIndex: 0,
  fromAppList: false,
);

void main() {
  group('validateGeoRules (pure)', () {
    test('a tag present in the inventory is ok', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geoip, 'ru')],
        geoipTags: {'ru', 'us'},
        geositeTags: null,
      );

      expect(result, {1: GeoRuleStatus.ok});
    });

    test('a tag absent from a present inventory is missing', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geoip, 'jp')],
        geoipTags: {'ru', 'us'},
        geositeTags: null,
      );

      expect(result, {1: GeoRuleStatus.tagMissing});
    });

    test('a null inventory is unknown, never a false red', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geoip, 'ru')],
        geoipTags: null,
        geositeTags: null,
      );

      expect(result[1], GeoRuleStatus.unknownNoInventory);
      expect(result[1], isNot(GeoRuleStatus.tagMissing));
    });

    test('a tag the source lists and the held file lacks is not held', () {
      final result = validateGeoRules(
        [
          _rule(1, RuleKind.geoip, 'ru'),
          _rule(2, RuleKind.geoip, 'us'),
          _rule(3, RuleKind.geoip, 'jp'),
        ],
        geoipTags: {'ru', 'us'},
        geoipHeldTags: {'RU'},
        geositeTags: null,
      );

      expect(result, {
        1: GeoRuleStatus.ok,
        2: GeoRuleStatus.notHeld,
        3: GeoRuleStatus.tagMissing,
      });
    });

    test('a held file that is the whole source holds every tag', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geosite, 'cn')],
        geoipTags: null,
        geositeTags: {'cn'},
      );

      expect(result, {1: GeoRuleStatus.ok});
    });

    test('an empty inventory is fetched-but-missing, not unknown', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geoip, 'ru')],
        geoipTags: const {},
        geositeTags: null,
      );

      expect(result, {1: GeoRuleStatus.tagMissing});
    });

    test('matching is case-insensitive against the stored casing', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geoip, 'ru')],
        geoipTags: {'RU'},
        geositeTags: null,
      );

      expect(result, {1: GeoRuleStatus.ok});
    });

    test('a geoip inverse validates the tag without its leading !', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geoip, '!ru'), _rule(2, RuleKind.geoip, '!jp')],
        geoipTags: {'ru'},
        geositeTags: null,
      );

      expect(result, {1: GeoRuleStatus.ok, 2: GeoRuleStatus.tagMissing});
    });

    test('a geosite attribute validates the base tag before @', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geosite, 'cn@ads')],
        geoipTags: null,
        geositeTags: {'cn'},
      );

      expect(result, {1: GeoRuleStatus.ok});
    });

    test('an interior ! in a geosite tag is kept whole', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geosite, 'geolocation-!cn')],
        geoipTags: null,
        geositeTags: {'geolocation-!cn'},
      );

      expect(result, {1: GeoRuleStatus.ok});
    });

    test('a geoip rule is checked against the geoip inventory only', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geoip, 'ru')],
        geoipTags: null,
        geositeTags: {'ru'},
      );

      expect(result[1], GeoRuleStatus.unknownNoInventory);
    });

    test('a geosite rule is checked against the geosite inventory only', () {
      final result = validateGeoRules(
        [_rule(1, RuleKind.geosite, 'ru')],
        geoipTags: {'ru'},
        geositeTags: null,
      );

      expect(result[1], GeoRuleStatus.unknownNoInventory);
    });

    test('non-geo rules are absent from the result', () {
      final result = validateGeoRules(
        [
          _rule(1, RuleKind.domain, 'example.com'),
          _rule(2, RuleKind.app, 'org.example.app'),
          _rule(3, RuleKind.ip, '10.0.0.0/8'),
          _rule(4, RuleKind.geoip, 'ru'),
        ],
        geoipTags: {'ru'},
        geositeTags: {'cn'},
      );

      expect(result.keys, {4});
      expect(result[4], GeoRuleStatus.ok);
    });

    test('a mixed group resolves each rule independently', () {
      final result = validateGeoRules(
        [
          _rule(1, RuleKind.geoip, 'ru'),
          _rule(2, RuleKind.geoip, 'zz'),
          _rule(3, RuleKind.geosite, 'category-ads-all'),
          _rule(4, RuleKind.geosite, 'unknown-list'),
        ],
        geoipTags: {'ru', 'us'},
        geositeTags: {'category-ads-all', 'cn'},
      );

      expect(result, {
        1: GeoRuleStatus.ok,
        2: GeoRuleStatus.tagMissing,
        3: GeoRuleStatus.ok,
        4: GeoRuleStatus.tagMissing,
      });
    });
  });

  group('the recorded check (in-memory database)', () {
    test('a tag the held file lacks is recorded as not yet known', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final geo = GeoRepository(db);
      final rules = RuleRepository(db);
      final groupId = await rules.defaultGroupId();
      const address = 'https://example.test/held.dat';
      valueOf(await rules.setUserGeoUrls(geoipUrl: address, geositeUrl: null));
      for (final value in ['ru', 'us']) {
        valueOf(
          await rules.addRule(
            groupId: groupId,
            kind: RuleKind.geoip,
            value: value,
            outcome: RuleOutcome.direct,
          ),
        );
      }
      final id = valueOf(await geo.ensureSource(address)).id;

      valueOf(
        await geo.replaceTags(id, const [
          GeoTagSpec(kind: GeoTagKind.ip, tag: 'ru', entries: 1, bytes: 6),
          GeoTagSpec(
            kind: GeoTagKind.ip,
            tag: 'us',
            entries: 1,
            bytes: 6,
            held: false,
          ),
        ]),
      );

      final verdicts = {
        for (final rule in (await rules.loadGroups()).single.rules)
          rule.value: rule.geoTagPresent,
      };
      expect(verdicts, {'ru': true, 'us': null});
    });

    const url = 'https://example.test/geoip.dat';

    late AppDatabase db;
    late GeoRepository geo;
    late RuleRepository rules;

    setUp(() {
      db = AppDatabase.inMemory();
      geo = GeoRepository(db);
      rules = RuleRepository(db);
    });

    tearDown(() => db.close());

    Future<int> sourceFor(String address) async =>
        valueOf(await geo.ensureSource(address)).id;

    Future<void> record(String address, List<String> tags) async {
      final id = await sourceFor(address);
      await geo.replaceTags(id, [
        for (final tag in tags)
          GeoTagSpec(kind: GeoTagKind.ip, tag: tag, entries: 1, bytes: 6),
      ]);
    }

    Future<void> deliver(List<String> tags, {String? geoipUrl = url}) async {
      final providerId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      valueOf(
        await rules.replaceProviderGroup(
          providerId,
          RuleGroupContent(
            geoipUrl: geoipUrl,
            rules: [
              for (final tag in tags)
                RuleSpec(
                  kind: RuleKind.geoip,
                  value: tag,
                  outcome: RuleOutcome.direct,
                ),
              const RuleSpec(
                kind: RuleKind.domain,
                value: 'example.com',
                outcome: RuleOutcome.proxy,
              ),
            ],
          ),
        ),
      );
    }

    test('a rule on a file the app carries never waits: it is judged by the '
        'carried release and the fetched one', () async {
      Future<GeoRuleStatus?> statusOf(String category) async {
        valueOf(
          await rules.addRule(
            groupId: await rules.defaultGroupId(),
            kind: RuleKind.geoip,
            value: category,
            outcome: RuleOutcome.direct,
          ),
        );
        return recordedGeoStatus(
          (await db.select(db.rules).get()).singleWhere(
            (rule) => rule.value == category,
          ),
        );
      }

      expect(await statusOf('ru'), GeoRuleStatus.ok);
      expect(await statusOf('no-such-category'), GeoRuleStatus.tagMissing);

      final source = valueOf(await geo.ensureSource(builtInGeoip.url));
      valueOf(
        await geo.replaceTags(source.id, const [
          GeoTagSpec(kind: GeoTagKind.ip, tag: 'NEWER', entries: 1, bytes: 1),
          GeoTagSpec(
            kind: GeoTagKind.ip,
            tag: 'EMPTY',
            entries: 0,
            bytes: 1,
            held: false,
          ),
        ]),
      );

      expect(await statusOf('newer'), GeoRuleStatus.ok);
      expect(await statusOf('us'), GeoRuleStatus.ok);
      expect(await statusOf('empty'), GeoRuleStatus.tagMissing);
    });

    Future<Map<String, GeoRuleStatus?>> statuses() async => {
      for (final rule in await db.select(db.rules).get())
        if (rule.kind != RuleKind.domain) rule.value: recordedGeoStatus(rule),
    };

    test('a profile that arrives after its file is known is checked on '
        'arrival', () async {
      await record(url, ['ru']);

      await deliver(['ru', 'jp']);

      expect(await statuses(), {
        'ru': GeoRuleStatus.ok,
        'jp': GeoRuleStatus.tagMissing,
      });
    });

    test(
      'a profile whose file was never fetched reads as unverified',
      () async {
        await deliver(['ru']);

        expect(await statuses(), {'ru': GeoRuleStatus.unknownNoInventory});
      },
    );

    test('a source with no tag rows yet reads as unverified', () async {
      await sourceFor(url);

      await deliver(['ru']);

      expect(await statuses(), {'ru': GeoRuleStatus.unknownNoInventory});
    });

    test(
      'recording the file afterwards settles the rules that waited',
      () async {
        await deliver(['ru', 'jp']);

        await record(url, ['ru']);

        expect(await statuses(), {
          'ru': GeoRuleStatus.ok,
          'jp': GeoRuleStatus.tagMissing,
        });
      },
    );

    test('a file that can no longer be read returns its rules to '
        'unverified', () async {
      await record(url, ['ru']);
      await deliver(['ru']);

      await geo.replaceTags(await sourceFor(url), const []);

      expect(await statuses(), {'ru': GeoRuleStatus.unknownNoInventory});
    });

    test(
      'a file recorded for another address leaves the rules alone',
      () async {
        await deliver(['ru']);

        await record('https://other.test/geoip.dat', ['jp']);

        expect(await statuses(), {'ru': GeoRuleStatus.unknownNoInventory});
      },
    );

    test(
      'the rule kinds the check does not concern carry no verdict',
      () async {
        await record(url, ['ru']);
        await deliver(['ru']);

        final domain = (await db.select(db.rules).get()).singleWhere(
          (rule) => rule.kind == RuleKind.domain,
        );
        expect(recordedGeoStatus(domain), isNull);
      },
    );

    test('a rule the user adds or changes is checked at once', () async {
      await record(url, ['ru']);
      valueOf(await rules.setUserGeoUrls(geoipUrl: url, geositeUrl: null));
      final groupId = await rules.defaultGroupId();

      valueOf(
        await rules.addRule(
          groupId: groupId,
          kind: RuleKind.geoip,
          value: 'jp',
          outcome: RuleOutcome.direct,
        ),
      );
      final added = (await db.select(db.rules).get()).single;
      expect(recordedGeoStatus(added), GeoRuleStatus.tagMissing);

      valueOf(await rules.updateRule(added.id, value: 'ru'));
      final changed = (await db.select(db.rules).get()).single;
      expect(recordedGeoStatus(changed), GeoRuleStatus.ok);

      valueOf(await rules.updateRule(added.id, kind: RuleKind.domain));
      final retyped = (await db.select(db.rules).get()).single;
      expect(recordedGeoStatus(retyped), isNull);
    });

    test('changing the group\'s geo address checks its rules again', () async {
      await record(url, ['ru']);
      final groupId = await rules.defaultGroupId();
      valueOf(
        await rules.addRule(
          groupId: groupId,
          kind: RuleKind.geoip,
          value: 'jp',
          outcome: RuleOutcome.direct,
        ),
      );
      expect(
        recordedGeoStatus((await db.select(db.rules).get()).single),
        GeoRuleStatus.ok,
      );

      valueOf(await rules.setUserGeoUrls(geoipUrl: url, geositeUrl: null));

      expect(
        recordedGeoStatus((await db.select(db.rules).get()).single),
        GeoRuleStatus.tagMissing,
      );
    });
  });
}
