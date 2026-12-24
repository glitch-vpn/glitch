// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_wanted_tags.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';

import '../../support/results.dart';

void main() {
  const ownGeoip = 'https://own.example/geoip.dat';
  const providerGeoip = 'https://provider.example/geoip.dat';
  const providerGeosite = 'https://provider.example/geosite.dat';

  late AppDatabase db;
  late RuleRepository rules;

  setUp(() {
    db = AppDatabase.inMemory();
    rules = RuleRepository(db);
  });

  tearDown(() => db.close());

  Future<Map<String, Set<String>>> wanted() async =>
      geoTagsWantedByUrl(await rules.loadGroups());

  Future<int> providerGroup({
    String? geoipUrl,
    String? geositeUrl,
    List<(RuleKind, String)> geoRules = const [],
  }) async {
    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote $geoipUrl',
            kind: ProviderKind.subscription,
          ),
        );
    valueOf(
      await rules.replaceProviderGroup(
        providerId,
        RuleGroupContent(
          geoipUrl: geoipUrl,
          geositeUrl: geositeUrl,
          rules: [
            for (final (kind, value) in geoRules)
              RuleSpec(kind: kind, value: value, outcome: RuleOutcome.direct),
          ],
        ),
      ),
    );
    return (await rules.loadGroups())
        .firstWhere((entry) => entry.group.providerId == providerId)
        .group
        .id;
  }

  test('an address no rule reads from is absent', () async {
    expect(await wanted(), isEmpty);
  });

  test('a group reads its categories from the address it names', () async {
    await providerGroup(
      geoipUrl: providerGeoip,
      geositeUrl: providerGeosite,
      geoRules: [(RuleKind.geoip, 'ru'), (RuleKind.geosite, 'category-ads')],
    );

    expect(await wanted(), {
      providerGeoip: {'ru'},
      providerGeosite: {'category-ads'},
    });
  });

  test('the codes of every group naming one address are joined', () async {
    await providerGroup(
      geoipUrl: providerGeoip,
      geoRules: [(RuleKind.geoip, 'ru')],
    );
    await providerGroup(
      geoipUrl: providerGeoip,
      geoRules: [(RuleKind.geoip, 'us')],
    );

    expect((await wanted())[providerGeoip], {'ru', 'us'});
  });

  test('a switched-off group reads nothing', () async {
    final id = await providerGroup(
      geoipUrl: providerGeoip,
      geoRules: [(RuleKind.geoip, 'ru')],
    );
    valueOf(await rules.setGroupEnabled(id, false));

    expect(await wanted(), isEmpty);
  });

  test('a group naming no address reads the default group\'s', () async {
    valueOf(await rules.setUserGeoUrls(geoipUrl: ownGeoip, geositeUrl: null));
    await providerGroup(geoRules: [(RuleKind.geoip, 'ru')]);

    expect((await wanted())[ownGeoip], {'ru'});
  });

  test('with the default group switched off, the built-in address', () async {
    valueOf(await rules.setUserGeoUrls(geoipUrl: ownGeoip, geositeUrl: null));
    await providerGroup(geoRules: [(RuleKind.geoip, 'ru')]);

    valueOf(await rules.setGroupEnabled(await rules.defaultGroupId(), false));

    expect(await wanted(), {
      builtInGeoip.url: {'ru'},
    });
  });

  test('with the default group naming none, the built-in address', () async {
    valueOf(await rules.setUserGeoUrls(geoipUrl: null, geositeUrl: null));
    await providerGroup(
      geoRules: [(RuleKind.geoip, 'ru'), (RuleKind.geosite, 'category-ads')],
    );

    expect(await wanted(), {
      builtInGeoip.url: {'ru'},
      builtInGeosite.url: {'category-ads'},
    });
  });

  test('a code is the list a rule tests, lower-cased', () async {
    await providerGroup(
      geoipUrl: providerGeoip,
      geositeUrl: providerGeosite,
      geoRules: [
        (RuleKind.geoip, '!RU'),
        (RuleKind.geosite, 'CN@ads'),
        (RuleKind.geosite, 'geolocation-!cn'),
      ],
    );

    expect(await wanted(), {
      providerGeoip: {'ru'},
      providerGeosite: {'cn', 'geolocation-!cn'},
    });
  });

  test('a rule of another kind reads nothing from a geo address', () async {
    await providerGroup(
      geoipUrl: providerGeoip,
      geoRules: [(RuleKind.domain, 'example.com')],
    );

    expect(await wanted(), isEmpty);
  });
}
