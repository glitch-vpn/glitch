// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/geo/geo_rule_validation.dart';
import 'package:glitch_vpn/data/repositories/geo_repository.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';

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
);

RuleGroup _group({String? geoipUrl, String? geositeUrl}) =>
    RuleGroup(id: 1, enabled: true, geoipUrl: geoipUrl, geositeUrl: geositeUrl);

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

  group('validateGroupGeoRules (adapter)', () {
    test('a group with no geo URL reads its geo rules as unknown', () async {
      final result = await validateGroupGeoRules(
        RuleGroupWithRules(
          group: _group(),
          rules: [_rule(1, RuleKind.geoip, 'ru')],
        ),
        (kind, url) async => {'ru'},
      );

      expect(result[1], GeoRuleStatus.unknownNoInventory);
    });

    test('each kind reads the inventory of its own URL', () async {
      final result = await validateGroupGeoRules(
        RuleGroupWithRules(
          group: _group(geoipUrl: 'ip.dat', geositeUrl: 'site.dat'),
          rules: [
            _rule(1, RuleKind.geoip, 'ru'),
            _rule(2, RuleKind.geosite, 'cn'),
          ],
        ),
        (kind, url) async => switch (kind) {
          GeoTagKind.ip => {'ru'},
          GeoTagKind.site => {'jp'},
        },
      );

      expect(result, {1: GeoRuleStatus.ok, 2: GeoRuleStatus.tagMissing});
    });
  });

  group('storedGeoInventory (in-memory database)', () {
    late AppDatabase db;
    late GeoRepository geo;

    setUp(() {
      db = AppDatabase.inMemory();
      geo = GeoRepository(db);
    });

    tearDown(() => db.close());

    Future<int> sourceFor(String url) async =>
        valueOf(await geo.ensureSource(url)).id;

    test('a source that was never fetched reads as unknown', () async {
      final result = await validateGroupGeoRules(
        RuleGroupWithRules(
          group: _group(geoipUrl: 'https://example.test/geoip.dat'),
          rules: [_rule(1, RuleKind.geoip, 'ru')],
        ),
        storedGeoInventory(geo),
      );

      expect(result[1], GeoRuleStatus.unknownNoInventory);
    });

    test('a source with no tag rows yet reads as unknown', () async {
      const url = 'https://example.test/geoip.dat';
      await sourceFor(url);

      final result = await validateGroupGeoRules(
        RuleGroupWithRules(
          group: _group(geoipUrl: url),
          rules: [_rule(1, RuleKind.geoip, 'ru')],
        ),
        storedGeoInventory(geo),
      );

      expect(result[1], GeoRuleStatus.unknownNoInventory);
    });

    test('a fetched source resolves present and absent tags', () async {
      const url = 'https://example.test/geoip.dat';
      final id = await sourceFor(url);
      await geo.replaceTags(id, const [
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'RU', entries: 3, bytes: 10),
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'US', entries: 5, bytes: 20),
      ]);

      final result = await validateGroupGeoRules(
        RuleGroupWithRules(
          group: _group(geoipUrl: url),
          rules: [
            _rule(1, RuleKind.geoip, 'ru'),
            _rule(2, RuleKind.geoip, 'jp'),
          ],
        ),
        storedGeoInventory(geo),
      );

      expect(result, {1: GeoRuleStatus.ok, 2: GeoRuleStatus.tagMissing});
    });

    test(
      'a geoip URL does not resolve geosite tags stored elsewhere',
      () async {
        const geoipUrl = 'https://example.test/geoip.dat';
        const geositeUrl = 'https://example.test/geosite.dat';
        final geoipId = await sourceFor(geoipUrl);
        final geositeId = await sourceFor(geositeUrl);
        await geo.replaceTags(geoipId, const [
          GeoTagSpec(kind: GeoTagKind.ip, tag: 'ru', entries: 1, bytes: 6),
        ]);
        await geo.replaceTags(geositeId, const [
          GeoTagSpec(kind: GeoTagKind.site, tag: 'cn', entries: 1, bytes: 6),
        ]);

        final result = await validateGroupGeoRules(
          RuleGroupWithRules(
            group: _group(geoipUrl: geoipUrl, geositeUrl: geositeUrl),
            rules: [
              _rule(1, RuleKind.geoip, 'ru'),
              _rule(2, RuleKind.geoip, 'cn'),
              _rule(3, RuleKind.geosite, 'cn'),
            ],
          ),
          storedGeoInventory(geo),
        );

        expect(result, {
          1: GeoRuleStatus.ok,
          2: GeoRuleStatus.tagMissing,
          3: GeoRuleStatus.ok,
        });
      },
    );
  });
}
