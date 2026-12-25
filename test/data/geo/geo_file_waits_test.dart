// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/geo/geo_file_waits.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';

import '../../support/fixtures.dart';
import '../../support/geo_downloads.dart';
import '../../support/results.dart';

void main() {
  RuleGroupWithRules countryAndAds() => ruleGroupWithRules(
    geoipUrl: typedGeoipUrl,
    geositeUrl: typedGeositeUrl,
    rules: [
      routingRule(
        1,
        RuleKind.geoip,
        'ru',
        RuleOutcome.direct,
        geoFileHeld: false,
      ),
      routingRule(
        2,
        RuleKind.geosite,
        'ru',
        RuleOutcome.direct,
        geoFileHeld: false,
      ),
      routingRule(
        3,
        RuleKind.geosite,
        'category-ads-all',
        RuleOutcome.reject,
        geoFileHeld: false,
      ),
      routingRule(4, RuleKind.domain, 'example.org', RuleOutcome.direct),
    ],
  );

  late GeoDownloads downloads;
  setUp(() => downloads = GeoDownloads());

  GeoFileWaits read() => GeoFileWaits.read([countryAndAds()], downloads);

  test('two rules that wait for one file say the same', () {
    downloads.progress(
      typedGeositeUrl,
      const GeoTransfer(received: 1, total: 4),
    );

    const coming = GeoFileComing(received: 1, total: 4);
    expect(read().ofRules({3}), coming);
    expect(read().ofRules({2}), coming);
  });

  test('a country adds up the sizes of its two files, and says none while one '
      'is not known', () {
    downloads
      ..expect([typedGeoipUrl, typedGeositeUrl])
      ..progress(typedGeoipUrl, const GeoTransfer(received: 1, total: 4));
    expect(read().ofRules({1, 2}), const GeoFileComing(received: 1));

    downloads.progress(
      typedGeositeUrl,
      const GeoTransfer(received: 2, total: 6),
    );
    expect(read().ofRules({1, 2}), const GeoFileComing(received: 3, total: 10));
  });

  test('a file that did not come says why, by rule, by group and by '
      'address', () {
    const unreachable = GeoRefreshUnreachable();
    downloads.finish(typedGeositeUrl, failure: unreachable);

    final waits = read();
    expect(waits.ofRules({3}), const GeoFileFailed(unreachable));
    expect(waits.ofGroup(1), const GeoFileFailed(unreachable));
    expect(waits.file(typedGeositeUrl)!.failure, unreachable);
    expect(waits.ofRules({1}), isA<GeoFileNotDownloaded>());
  });

  test('a rule whose list the engine could not read says so, beside one of the '
      'same file that runs', () {
    downloads.setUnread({'1 geosite:category-ads-all': typedGeositeUrl});
    GeoFileWaits held() => GeoFileWaits.read([
      ruleGroupWithRules(
        geositeUrl: typedGeositeUrl,
        rules: [
          routingRule(2, RuleKind.geosite, 'ru', RuleOutcome.direct),
          routingRule(
            3,
            RuleKind.geosite,
            'Category-Ads-All',
            RuleOutcome.reject,
          ),
        ],
      ),
    ], downloads);

    expect(held().ofRules({3}), const GeoFileFailed(geoListUnread));
    expect(held().ofRules({2}), isNull);
    expect(held().ofGroup(1), const GeoFileFailed(geoListUnread));

    downloads.progress(typedGeositeUrl, const GeoTransfer(received: 1));
    expect(held().ofRules({3}), const GeoFileComing(received: 1));

    downloads
      ..finish(typedGeositeUrl)
      ..setUnread(const {});
    expect(held().ofRules({3}), isNull);
  });

  test(
    'a list is known by its attribute, and a rule beside it that waits for a '
    'download says its own',
    () {
      RoutingRule rule(int id, String value, {bool? present = true}) =>
          routingRule(
            id,
            RuleKind.geosite,
            value,
            RuleOutcome.reject,
          ).copyWith(geoTagPresent: Value(present));
      downloads
        ..finish(typedGeositeUrl, failure: const GeoRefreshUnreachable())
        ..setUnread({
          '1 geosite:mix@drop': typedGeositeUrl,
          '1 geosite:gone': typedGeositeUrl,
        });
      final waits = GeoFileWaits.read([
        ruleGroupWithRules(
          geositeUrl: typedGeositeUrl,
          rules: [
            rule(1, 'mix'),
            rule(2, 'Mix@Drop'),
            rule(3, 'mix@keep'),
            rule(4, 'other', present: null),
            rule(5, 'gone', present: false),
          ],
        ),
      ], downloads);

      expect(waits.ofRules({1}), isNull);
      expect(waits.ofRules({2}), const GeoFileFailed(geoListUnread));
      expect(waits.ofRules({3}), isNull);
      expect(waits.ofRules({4}), const GeoFileFailed(GeoRefreshUnreachable()));
      expect(waits.ofRules({5}), isNull);
    },
  );

  test('a rule that reads no geo file waits for none', () {
    expect(read().ofRules({4}), isNull);
  });

  test(
    'the first word after a download that landed is that nothing waits',
    () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final rules = RuleRepository(db);
      final geo = GeoRepository(db);
      await typeGeoAddresses(rules);
      valueOf(
        await rules.addRule(
          groupId: await rules.defaultGroupId(),
          kind: RuleKind.geosite,
          value: 'ru',
          outcome: RuleOutcome.direct,
        ),
      );
      downloads.progress(typedGeositeUrl, const GeoTransfer(received: 0));
      final said = <GeoFileWait?>[];
      final subscription = watchGeoFileWaits(rules, downloads).listen(
        (waits) => said.add(
          waits.ofRules({for (final waiting in waits.rules) waiting.rule.id}),
        ),
      );
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      expect(said.toSet(), {const GeoFileComing(received: 0)});

      final source = valueOf(await geo.ensureSource(typedGeositeUrl));
      valueOf(
        await geo.replaceTags(source.id, const [
          GeoTagSpec(kind: GeoTagKind.site, tag: 'RU', entries: 1, bytes: 1),
        ]),
      );
      downloads.finish(typedGeositeUrl);
      await pumpEventQueue();

      expect(said.toSet(), {const GeoFileComing(received: 0), null});
    },
  );
}
