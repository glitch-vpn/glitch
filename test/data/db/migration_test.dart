// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:drift/drift.dart'
    show GeneratedDatabase, OrderingTerm, QueryExecutor;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/hotspot_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import '../../support/results.dart';
import 'schema/schema.dart';
import 'schema/schema_v1.dart';
import 'schema/schema_v2.dart';
import 'schema/schema_v3.dart';
import 'schema/schema_v4.dart';
import 'schema/schema_v5.dart';
import 'schema/schema_v6.dart';
import 'schema/schema_v7.dart';
import 'schema/schema_v8.dart';
import 'schema/schema_v10.dart';
import 'schema/schema_v11.dart';
import 'schema/schema_v12.dart';
import 'schema/schema_v13.dart';
import 'schema/schema_v14.dart';
import 'schema/schema_v15.dart';
import 'schema/schema_v16.dart';
import 'schema/schema_v17.dart';
import 'schema/schema_v18.dart';
import 'schema/schema_v19.dart';
import 'schema/schema_v20.dart';
import 'schema/schema_v21.dart';
import 'schema/schema_v22.dart';
import 'schema/schema_v23.dart';
import 'schema/schema_v24.dart';
import 'schema/schema_v25.dart';
import 'schema/schema_v26.dart';
import 'schema/schema_v27.dart';
import 'schema/schema_v28.dart';
import 'schema/schema_v29.dart';
import 'schema/schema_v30.dart';
import 'schema/schema_v31.dart';
import 'schema/schema_v32.dart';
import 'schema/schema_v33.dart';
import 'schema/schema_v34.dart';
import 'schema/schema_v35.dart';
import 'schema/schema_v36.dart';
import 'schema/schema_v37.dart';
import 'schema/schema_v38.dart';
import 'schema/schema_v39.dart';
import 'schema/schema_v40.dart';
import 'schema/schema_v41.dart';
import 'schema/schema_v42.dart';
import 'schema/schema_v43.dart';
import 'schema/schema_v44.dart';
import 'schema/schema_v45.dart';
import 'schema/schema_v46.dart';
import 'schema/schema_v47.dart';
import 'schema/schema_v48.dart';
import 'schema/schema_v49.dart';
import 'schema/schema_v50.dart';
import 'schema/schema_v51.dart';
import 'schema/schema_v52.dart';
import 'schema/schema_v53.dart';
import 'schema/schema_v54.dart';
import 'schema/schema_v55.dart';
import 'schema/schema_v9.dart';

const _link = 'vless://uuid@a.example.com:443#One';
const _otherLink = 'vless://uuid@b.example.com:443#Two';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  for (var version = 1; version < AppDatabase.latestSchemaVersion; version++) {
    test('schema migrates from v$version to the current snapshot', () async {
      final connection = await verifier.startAt(version);
      final db = AppDatabase(connection);
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
    });
  }

  group('v52 blanks the seeded addresses of the app\'s own geo files', () {
    const seededGeoip =
        'https://github.com/v2fly/geoip/releases/download/202607050337/'
        'geoip.dat';
    const seededGeosite =
        'https://github.com/v2fly/domain-list-community/releases/download/'
        '20260711103457/dlc.dat';
    const typed = 'https://files.example.com/geo.dat';

    Future<List<RuleGroup>> upgraded(
      List<(bool isDefault, String? geoip, String? geosite)> stored,
    ) async {
      final schema = await verifier.schemaAt(51);
      final old = DatabaseAtV51(schema.newConnection());
      for (final (isDefault, geoip, geosite) in stored) {
        await old.customStatement(
          'INSERT INTO rule_groups (is_default, geoip_url, geosite_url) '
          'VALUES (?, ?, ?)',
          [isDefault ? 1 : 0, geoip, geosite],
        );
      }
      await old.close();
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      return (db.select(db.ruleGroups)
        ..orderBy([(g) => OrderingTerm.asc(g.id)])).get();
    }

    test('both of them', () async {
      final group =
          (await upgraded([(true, seededGeoip, seededGeosite)])).single;

      expect(group.geoipUrl, isNull);
      expect(group.geositeUrl, isNull);
    });

    test('and keeps the one the user typed beside it', () async {
      final group = (await upgraded([(true, typed, seededGeosite)])).single;

      expect(group.geoipUrl, typed);
      expect(group.geositeUrl, isNull);
    });

    /// A v51 store as a build of that version leaves it: the default group with
    /// the seeded text, a provider's group and a link's, both naming the seeded
    /// address of geosite, and one that inherits it. The file of that address is
    /// held, and the rule each group has on it is marked present.
    Future<void> store51(DatabaseAtV51 old) async {
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (7, 'P', 'subscription')",
      );
      for (final (id, isDefault, providerId, geosite) in [
        (1, 1, null, seededGeosite),
        (2, 0, 7, seededGeosite),
        (3, 0, null, seededGeosite),
        (4, 0, null, null),
      ]) {
        await old.customStatement(
          'INSERT INTO rule_groups '
          '(id, is_default, provider_id, geoip_url, geosite_url) '
          'VALUES (?, ?, ?, ?, ?)',
          [id, isDefault, providerId, null, geosite],
        );
        await old.customStatement(
          'INSERT INTO "rules" '
          '(group_id, kind, value, outcome, geo_tag_present) '
          "VALUES (?, 'geosite', 'category-ads-all', 'reject', 1)",
          [id],
        );
      }
      await old.customStatement(
        'INSERT INTO geo_sources (id, url, sha256) VALUES (1, ?, ?)',
        [seededGeosite, 'a' * 64],
      );
      await old.customStatement(
        'INSERT INTO geo_tags (source_id, kind, tag, entries, bytes) '
        "VALUES (1, 'site', 'category-ads-all', 1, 6)",
      );
    }

    Future<Map<int, (String?, bool?)>> addressesAndMarks(AppDatabase db) async {
      final groups = await db.select(db.ruleGroups).get();
      final rules = await db.select(db.rules).get();
      return {
        for (final group in groups)
          group.id: (
            group.geositeUrl,
            rules.singleWhere((rule) => rule.groupId == group.id).geoTagPresent,
          ),
      };
    }

    const migrated = {
      1: (null, true),
      2: (seededGeosite, true),
      3: (seededGeosite, true),
      4: (null, true),
    };

    test(
      'and keeps what a provider and a link named, while the rules that read '
      'the app\'s own file are judged by it',
      () async {
        final schema = await verifier.schemaAt(51);
        final old = DatabaseAtV51(schema.newConnection());
        await store51(old);
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

        expect(await addressesAndMarks(db), migrated);
      },
    );

    test('and on the way back from an older build does so again, and forgets '
        'what that one held for the app\'s own address', () async {
      final schema = await verifier.schemaAt(51);
      final old = DatabaseAtV51(schema.newConnection());
      await store51(old);
      await old.close();
      final first = AppDatabase(schema.newConnection());
      final repository = GeoRepository(first);
      final own = valueOf(await repository.ensureSource(builtInGeosite.url));
      valueOf(
        await repository.recordFetch(
          own.id,
          sha256: 'b' * 64,
          bytes: 1,
          at: DateTime.utc(2026, 12, 24),
          tags: const [
            GeoTagSpec(
              kind: GeoTagKind.site,
              tag: 'category-ads-all',
              entries: 1,
              bytes: 6,
            ),
          ],
        ),
      );
      // An older build stores its own version number and reads the blank as the
      // July address, whose verdict it marks the rules with.
      await first.customStatement('UPDATE "rules" SET geo_tag_present = 0');
      await first.customStatement('PRAGMA user_version = 51');
      await first.close();
      final back = AppDatabase(schema.newConnection());
      addTearDown(back.close);
      await verifier.migrateAndValidate(back, AppDatabase.latestSchemaVersion);

      expect(await addressesAndMarks(back), migrated);
      final sources = await back.select(back.geoSources).get();
      expect(sources.map((source) => source.url), [seededGeosite]);
      expect(await back.select(back.geoTags).get(), hasLength(1));
    });
  });

  group('v52 gives a country the names its sites go by', () {
    const seededGeosite =
        'https://github.com/v2fly/domain-list-community/releases/download/'
        '20260711103457/dlc.dat';
    const typed = 'https://files.example.com/geosite.dat';

    /// The rules of the default group and then of another after the upgrade, from
    /// [held] in both of them as a v51 build left it.
    Future<List<List<String>>> upgraded(
      List<(String kind, String value, String outcome)> held, {
      String? geosite = seededGeosite,
      bool? present = false,
      List<String> listed = const [],
    }) async {
      final schema = await verifier.schemaAt(51);
      final old = DatabaseAtV51(schema.newConnection());
      for (final (id, isDefault) in [(1, 1), (2, 0)]) {
        await old.customStatement(
          'INSERT INTO rule_groups (id, is_default, geosite_url) '
          'VALUES (?, ?, ?)',
          [id, isDefault, geosite],
        );
        for (final (index, (kind, value, outcome)) in held.indexed) {
          await old.customStatement(
            'INSERT INTO "rules" (group_id, kind, value, outcome, sort_index, '
            'geo_tag_present) VALUES (?, ?, ?, ?, ?, ?)',
            [
              id,
              kind,
              value,
              outcome,
              index,
              if (kind == 'geosite' && present != null)
                present ? 1 : 0
              else
                null,
            ],
          );
        }
      }
      if (listed.isNotEmpty) {
        await old.customStatement(
          'INSERT INTO geo_sources (id, url, sha256) VALUES (1, ?, ?)',
          [geosite, 'a' * 64],
        );
      }
      for (final tag in listed) {
        await old.customStatement(
          'INSERT INTO geo_tags (source_id, kind, tag, entries, bytes) '
          "VALUES (1, 'site', ?, 1, 6)",
          [tag],
        );
      }
      await old.close();

      Future<List<List<String>>> open() async {
        final db = AppDatabase(schema.newConnection());
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
        final rules =
            await (db.select(db.rules)..orderBy([
              (r) => OrderingTerm.asc(r.sortIndex),
              (r) => OrderingTerm.asc(r.id),
            ])).get();
        List<String> of(int group) => [
          for (final rule in rules)
            if (rule.groupId == group)
              '${rule.kind.name}:${rule.value} ${rule.outcome.name} '
                  '${rule.geoTagPresent}',
        ];
        final read = [of(1), of(2)];
        await db.customStatement('PRAGMA user_version = 51');
        await db.close();
        return read;
      }

      final first = await open();
      expect(await open(), first, reason: 'the way back from an older build');
      return first;
    }

    List<(String, String, String)> pair(String code, [String out = 'direct']) =>
        [('geoip', code, out), ('geosite', code, out)];

    test('in the default group alone, each in the list it was in', () async {
      final [mine, other] = await upgraded([
        ...pair('ru'),
        ...pair('tr', 'reject'),
        ...pair('by', 'proxy'),
        ...pair('cn'),
      ]);

      expect(mine, [
        'geoip:ru direct true',
        'geoip:tr reject true',
        'geoip:by proxy true',
        'geoip:cn direct true',
        'geosite:cn direct true',
        'geosite:category-ru direct true',
        'domain:tr reject null',
        'domain:by proxy null',
        'domain:xn--90ais proxy null',
      ]);
      expect(other, contains(startsWith('geosite:ru direct')));
    });

    test('and drops the empty one where the user already typed the '
        'name', () async {
      final [mine, _] = await upgraded([
        ...pair('ru'),
        ('geosite', 'category-ru', 'direct'),
        ...pair('tr'),
        ('domain', '.tr', 'reject'),
      ]);

      expect(mine, [
        'geoip:ru direct true',
        'geosite:category-ru direct true',
        'geoip:tr direct true',
        'domain:.tr reject null',
      ]);
    });

    test('in both lists, where it was in both', () async {
      final [mine, _] = await upgraded([
        ...pair('tr'),
        ...pair('tr', 'reject'),
      ]);

      expect(mine, [
        'geoip:tr direct true',
        'geoip:tr reject true',
        'domain:tr direct null',
        'domain:tr reject null',
      ]);
    });

    test('and leaves a two-letter category that the app\'s own file '
        'has', () async {
      const codes = ['sb', 'hm', 'st'];
      for (final present in [true, null]) {
        final [mine, _] = await upgraded([
          for (final code in codes) ...pair(code),
        ], present: present);

        expect(mine, [
          for (final code in codes) ...[
            'geoip:$code direct true',
            'geosite:$code direct true',
          ],
        ]);
      }
    });

    test('and leaves a country Standard never offered', () async {
      final [mine, _] = await upgraded(pair('fr'));

      expect(mine, ['geoip:fr direct true', 'geosite:fr direct false']);
    });

    test('and leaves a code that is not beside its addresses', () async {
      final [mine, _] = await upgraded([
        ('geosite', 'ru', 'direct'),
        ('geoip', 'tr', 'direct'),
        ('geosite', 'tr', 'reject'),
      ]);

      expect(mine, [
        'geosite:ru direct false',
        'geoip:tr direct true',
        'geosite:tr reject false',
      ]);
    });

    test('and leaves the category a file of the user\'s own has', () async {
      final [mine, _] = await upgraded(
        pair('ru'),
        geosite: typed,
        present: true,
        listed: ['RU'],
      );

      expect(mine, ['geoip:ru direct true', 'geosite:ru direct true']);
    });

    test('and one such a file was not asked about yet', () async {
      final [mine, _] = await upgraded(
        pair('ru'),
        geosite: typed,
        present: null,
      );

      expect(mine, ['geoip:ru direct true', 'geosite:ru direct null']);
    });

    test('but not one such a file is known to lack', () async {
      final [mine, _] = await upgraded(
        pair('ru'),
        geosite: typed,
        listed: ['CATEGORY-RU'],
      );

      expect(mine, ['geoip:ru direct true', 'geosite:category-ru direct true']);
    });
  });

  test('a v1 group keeps its rows', () async {
    final schema = await verifier.schemaAt(1);
    final old = DatabaseAtV1(schema.newConnection());
    await old.customStatement(
      "INSERT INTO providers (name, kind) VALUES ('My configs', ?)",
      [ProviderKind.manual.name],
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final providers = await db.select(db.providers).get();
    expect(providers, hasLength(1));
    expect(providers.single.name, 'My configs');
  });

  group('v2 settings survive the rebuild that adds the balancer selection', () {
    late AppDatabase db;

    setUp(() async {
      final schema = await verifier.schemaAt(2);
      final old = DatabaseAtV2(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?)',
        ['My configs', ProviderKind.manual.name],
      );
      await old.customStatement(
        'INSERT INTO servers (id, provider_id, raw_link, protocol, name, host, '
        'port, added_at) VALUES (7, 1, ?, ?, ?, ?, 443, 0)',
        [
          'vless://uuid@a.example.com:443',
          ServerProtocol.vless.name,
          'A',
          'a.example.com',
        ],
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, theme_mode, light_palette, '
        'interface_scale, locale_code, engine_mode, selected_server_id, '
        'balancer_enabled) VALUES (0, ?, ?, 1.25, ?, ?, 7, 0)',
        [
          AppThemeMode.light.name,
          LightPalette.cyan.name,
          'ru',
          EngineMode.mihomo.name,
        ],
      );
      await old.close();

      db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
    });

    test('every kept column arrives with its value', () async {
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.themeMode, AppThemeMode.light);
      expect(settings.lightPalette, LightPalette.cyan);
      expect(settings.interfaceScale, 1.25);
      expect(settings.localeCode, 'ru');
      expect(settings.selectedServerId, 7);
      expect(settings.selectedBalancerProviderId, isNull);
    });

    test('the rebuilt table refuses a server and a balancer at once', () async {
      await expectLater(
        db.customStatement(
          'UPDATE app_settings SET selected_balancer_provider_id = 1',
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('the selected server still clears itself when deleted', () async {
      await db.customStatement('DELETE FROM servers WHERE id = 7');

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.selectedServerId, isNull);
    });
  });

  group('v3 rows holding the same link fold into one', () {
    late AppDatabase db;

    setUp(() async {
      final schema = await verifier.schemaAt(3);
      final old = DatabaseAtV3(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?), (2, ?, ?)',
        [
          'My configs',
          ProviderKind.manual.name,
          'Remote',
          ProviderKind.subscription.name,
        ],
      );
      for (final row in [
        [1, 1, _link, 'One'],
        [2, 1, _link, 'One again'],
        [3, 2, _link, 'Elsewhere'],
        [4, 1, _otherLink, 'Two'],
      ]) {
        await old.customStatement(
          'INSERT INTO servers (id, provider_id, raw_link, protocol, name, '
          'host, port, added_at) VALUES (?, ?, ?, ?, ?, ?, 443, 0)',
          [...row.sublist(0, 3), ServerProtocol.vless.name, row[3], 'a.test'],
        );
      }
      await old.customStatement(
        'INSERT INTO app_settings (id, selected_server_id) VALUES (0, 2)',
      );
      await old.close();

      db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
    });

    test('the oldest row survives and the copy is dropped', () async {
      final servers = await db.select(db.servers).get();

      expect(servers.map((s) => s.id), [1, 3, 4]);
    });

    test('the same link under another group is left alone', () async {
      final elsewhere =
          await (db.select(db.servers)
            ..where((s) => s.providerId.equals(2))).getSingle();

      expect(elsewhere.rawLink, _link);
    });

    test(
      'a selection resting on the dropped copy moves to the survivor',
      () async {
        final settings = await db.select(db.appSettings).getSingle();

        expect(settings.selectedServerId, 1);
      },
    );

    test('a duplicate is refused from here on', () async {
      await expectLater(
        db.customStatement(
          'INSERT INTO servers (provider_id, raw_link, protocol, name, host, '
          'port, added_at) VALUES (1, ?, ?, ?, ?, 443, 0)',
          [_link, ServerProtocol.vless.name, 'One more', 'a.test'],
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('v4 rows survive the schema that adds subscriptions and rules', () {
    late AppDatabase db;

    setUp(() async {
      final schema = await verifier.schemaAt(4);
      final old = DatabaseAtV4(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?)',
        ['Remote', ProviderKind.subscription.name],
      );
      await old.customStatement(
        'INSERT INTO servers (id, provider_id, raw_link, protocol, name, host, '
        'port, added_at) VALUES (7, 1, ?, ?, ?, ?, 443, 0)',
        [_link, ServerProtocol.vless.name, 'One', 'a.example.com'],
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, theme_mode, engine_mode, '
        'selected_server_id) VALUES (0, ?, ?, 7)',
        [AppThemeMode.light.name, EngineMode.mihomo.name],
      );
      await old.close();

      db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
    });

    test('the server keeps its row and is not marked for removal', () async {
      final server = await db.select(db.servers).getSingle();

      expect(server.id, 7);
      expect(server.providerId, 1);
      expect(server.rawLink, _link);
      expect(server.pendingRemoval, isFalse);
    });

    test('settings keep their values and gain the new defaults', () async {
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.themeMode, AppThemeMode.light);
      expect(settings.engineMode, EngineMode.mihomo);
      expect(settings.selectedServerId, 7);
      expect(settings.catchAll, CatchAll.proxyAll);
      expect(settings.shareHwid, isTrue);
      expect(settings.hwid, isNull);
      expect(settings.disableIpv6, isFalse);
      expect(settings.disableUdp, isFalse);
    });

    test('the user rule group arrives once and names no geo address', () async {
      final groups = await db.select(db.ruleGroups).get();

      expect(groups, hasLength(1));
      expect(groups.single.providerId, isNull);
      expect(groups.single.name, isNull);
      expect(groups.single.enabled, isTrue);
      expect(groups.single.geoipUrl, isNull);
      expect(groups.single.geositeUrl, isNull);
    });
  });

  group('v5 settings survive the schema that adds global DNS', () {
    late AppDatabase db;

    setUp(() async {
      final schema = await verifier.schemaAt(5);
      final old = DatabaseAtV5(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings (id, theme_mode, engine_mode, catch_all, '
        'share_hwid, disable_ipv6, disable_udp) VALUES (0, ?, ?, ?, 0, 1, 1)',
        [
          AppThemeMode.light.name,
          EngineMode.mihomo.name,
          CatchAll.directAll.name,
        ],
      );
      await old.close();

      db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
    });

    test('keeps every value and defaults what is new', () async {
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.themeMode, AppThemeMode.light);
      expect(settings.engineMode, EngineMode.mihomo);
      expect(settings.catchAll, CatchAll.directAll);
      expect(settings.shareHwid, isFalse);
      expect(settings.disableIpv6, isTrue);
      expect(settings.disableUdp, isTrue);
      expect(settings.fakeIp, isTrue);
    });
  });

  group('v6 subscriptions survive the schema that adds the refill date', () {
    late AppDatabase db;
    final expires = DateTime.fromMillisecondsSinceEpoch(
      1790951622000,
      isUtc: true,
    );

    setUp(() async {
      final schema = await verifier.schemaAt(6);
      final old = DatabaseAtV6(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?)',
        ['Remote', ProviderKind.subscription.name],
      );
      await old.customStatement(
        'INSERT INTO subscriptions (provider_id, url, etag, '
        'update_interval_hours, state, traffic_up, traffic_down, '
        'traffic_total, expires_at, hide_traffic) '
        'VALUES (1, ?, ?, 12, ?, 10, 20, 100, ?, 1)',
        [
          'https://panel.example.com/sub',
          'W/"abc"',
          SubscriptionState.ok.name,
          expires.millisecondsSinceEpoch ~/ 1000,
        ],
      );
      await old.close();

      db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
    });

    test('keeps every value and defaults what is new', () async {
      final row = await db.select(db.subscriptions).getSingle();

      expect(row.providerId, 1);
      expect(row.url, 'https://panel.example.com/sub');
      expect(row.updateIntervalHours, 12);
      expect(row.state, SubscriptionState.ok);
      expect(row.trafficUp, 10);
      expect(row.trafficDown, 20);
      expect(row.trafficTotal, 100);
      expect(row.expiresAt!.isAtSameMomentAs(expires), isTrue);
      expect(row.hideTraffic, isTrue);
      expect(row.refillAt, isNull);
    });
  });

  group('v7 settings survive the schema that adds the desktop shell mode', () {
    late AppDatabase db;

    setUp(() async {
      final schema = await verifier.schemaAt(7);
      final old = DatabaseAtV7(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings (id, interface_scale, share_hwid, '
        'disable_ipv6, disable_udp, fake_ip, allow_provider_dns_settings) '
        'VALUES (0, 1.25, 0, 1, 0, 0, 1)',
      );
      await old.close();

      db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
    });

    test('keeps every value and defaults what is new', () async {
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.interfaceScale, 1.25);
      expect(settings.shareHwid, isFalse);
      expect(settings.disableIpv6, isTrue);
      expect(settings.fakeIp, isFalse);
      expect(settings.standardDns, StandardDns.provider);
      expect(settings.desktopAdvanced, isFalse);
    });
  });

  group('v8 groups survive the schema that adds the last-used date', () {
    late AppDatabase db;

    setUp(() async {
      final schema = await verifier.schemaAt(8);
      final old = DatabaseAtV8(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind, pinned, sort_index, '
        'deletable, balancer_strategy) '
        "VALUES (7, 'Kept', 'subscription', 1, 3, 0, 'least-ping')",
      );
      await old.close();

      db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
    });

    test('keeps every value and defaults what is new', () async {
      final row =
          await (db.select(db.providers)
            ..where((provider) => provider.id.equals(7))).getSingle();

      expect(row.name, 'Kept');
      expect(row.pinned, isTrue);
      expect(row.sortIndex, 3);
      expect(row.deletable, isFalse);
      expect(row.lastUsedAt, isNull);
    });
  });

  group(
    'v9 rows survive the schema that adds the fingerprint, the autorouting address and the connected servers',
    () {
      late AppDatabase db;

      setUp(() async {
        final schema = await verifier.schemaAt(9);
        final old = DatabaseAtV9(schema.newConnection());
        await old.customStatement(
          'INSERT INTO providers (id, name, kind, balancer_strategy) '
          "VALUES (4, 'Kept', 'subscription', 'least-ping')",
        );
        await old.customStatement(
          'INSERT INTO subscriptions (provider_id, url, fallback_url, etag) '
          "VALUES (4, 'https://panel.example.com/sub', "
          "'https://backup.example.com/sub', 'W/\"abc\"')",
        );
        await old.customStatement(
          'INSERT INTO app_settings (id, selected_balancer_provider_id) '
          'VALUES (0, 4)',
        );
        await old.close();

        db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
      });

      test('keeps every value and defaults what is new', () async {
        final provider = await db.select(db.providers).getSingle();
        final subscription = await db.select(db.subscriptions).getSingle();
        final settings = await db.select(db.appSettings).getSingle();

        expect(provider.name, 'Kept');
        expect(subscription.url, 'https://panel.example.com/sub');
        expect(subscription.fallbackUrl, 'https://backup.example.com/sub');
        expect(settings.selectedBalancerProviderId, 4);
        expect(provider.fingerprint, isNull);
        expect(subscription.autoroutingUrl, isNull);
        expect(settings.connectedServerIds, isNull);
      });
    },
  );

  group('an upgrade half-applied by a killed run still opens', () {
    test('to 8', () async {
      final schema = await verifier.schemaAt(7);
      final old = DatabaseAtV7(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN desktop_advanced INTEGER NOT NULL '
        'DEFAULT 0 CHECK (desktop_advanced IN (0, 1))',
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, desktop_advanced) VALUES (0, 1)',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.desktopAdvanced, isTrue);
    });

    test('to 9', () async {
      final lastUsed = DateTime.fromMillisecondsSinceEpoch(
        1790951622000,
        isUtc: true,
      );
      final schema = await verifier.schemaAt(8);
      final old = DatabaseAtV8(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE providers ADD COLUMN last_used_at INTEGER NULL',
      );
      await old.customStatement(
        'INSERT INTO providers (name, kind, last_used_at) '
        "VALUES ('Remote', ?, ?)",
        [
          ProviderKind.subscription.name,
          lastUsed.millisecondsSinceEpoch ~/ 1000,
        ],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final providers = await db.select(db.providers).get();
      expect(providers.single.name, 'Remote');
      expect(providers.single.lastUsedAt?.toUtc(), lastUsed);
    });

    /// Each of the three columns v10 adds is already there in turn, so a step
    /// that adds any of them without looking fails to open.
    final alreadyAdded = <
      String,
      ({
        String addColumn,
        String seed,
        Future<Object?> Function(AppDatabase db) stored,
        Object? expected,
      })
    >{
      'the fingerprint': (
        addColumn: 'ALTER TABLE providers ADD COLUMN fingerprint TEXT NULL',
        seed: "UPDATE providers SET fingerprint = 'chrome' WHERE id = 1",
        stored:
            (db) async =>
                (await db.select(db.providers).getSingle()).fingerprint,
        expected: 'chrome',
      ),
      'the autorouting address': (
        addColumn:
            'ALTER TABLE subscriptions ADD COLUMN autorouting_url TEXT NULL',
        seed:
            'INSERT INTO subscriptions (provider_id, url, autorouting_url) '
            "VALUES (1, 'https://panel.example.com/sub', "
            "'https://rules.example.com/r')",
        stored:
            (db) async =>
                (await db.select(db.subscriptions).getSingle()).autoroutingUrl,
        expected: 'https://rules.example.com/r',
      ),
      'the connected servers': (
        addColumn:
            'ALTER TABLE app_settings ADD COLUMN connected_server_ids TEXT NULL',
        seed:
            'INSERT INTO app_settings (id, connected_server_ids) '
            "VALUES (0, '[1, 2]')",
        stored:
            (db) async =>
                (await db.select(db.appSettings).getSingle())
                    .connectedServerIds,
        expected: '[1, 2]',
      ),
    };

    for (final MapEntry(key: name, value: alreadyThere)
        in alreadyAdded.entries) {
      test('to 10 with $name already added', () async {
        final schema = await verifier.schemaAt(9);
        final old = DatabaseAtV9(schema.newConnection());
        await old.customStatement(
          'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?)',
          ['Remote', ProviderKind.subscription.name],
        );
        await old.customStatement(alreadyThere.addColumn);
        await old.customStatement(alreadyThere.seed);
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);

        expect(await alreadyThere.stored(db), alreadyThere.expected);
      });
    }
  });

  group('v11', () {
    test(
      'adds the announcement, on for every provider already there',
      () async {
        final schema = await verifier.schemaAt(10);
        final old = DatabaseAtV10(schema.newConnection());
        await old.customStatement(
          'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?)',
          ['Remote', ProviderKind.subscription.name],
        );
        await old.customStatement(
          'INSERT INTO subscriptions (provider_id, url) '
          "VALUES (1, 'https://panel.example.com/sub')",
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);

        final row = await db.select(db.subscriptions).getSingle();
        expect(await db.select(db.notices).get(), isEmpty);
        expect(row.announceEnabled, isTrue);
      },
    );

    test('opens with the announcement already added', () async {
      final schema = await verifier.schemaAt(10);
      final old = DatabaseAtV10(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?)',
        ['Remote', ProviderKind.subscription.name],
      );
      await old.customStatement(
        'ALTER TABLE subscriptions ADD COLUMN announce TEXT NULL',
      );
      await old.customStatement(
        'INSERT INTO subscriptions (provider_id, url, announce) '
        "VALUES (1, 'https://panel.example.com/sub', 'Maintenance at 02:00')",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final row = await db.select(db.subscriptions).getSingle();
      expect(
        (await db.select(db.notices).getSingle()).body,
        'Maintenance at 02:00',
      );
      expect(row.announceEnabled, isTrue);
    });
  });

  group('v12', () {
    test('records the verdict of every stored geo rule', () async {
      final schema = await verifier.schemaAt(11);
      final old = DatabaseAtV11(schema.newConnection());
      await old.customStatement(
        'INSERT INTO rule_groups (id, geoip_url, geosite_url) '
        "VALUES (1, 'https://a.test/ip.dat', 'https://a.test/site.dat')",
      );
      await old.customStatement(
        "INSERT INTO geo_sources (id, url) VALUES (1, 'https://a.test/ip.dat')",
      );
      await old.customStatement(
        'INSERT INTO geo_tags (source_id, kind, tag, entries, bytes) '
        "VALUES (1, 'ip', 'RU', 1, 6)",
      );
      for (final (kind, value) in [
        ('geoip', 'ru'),
        ('geoip', 'jp'),
        ('geosite', 'category-ru'),
        ('domain', 'example.com'),
      ]) {
        await old.customStatement(
          'INSERT INTO "rules" (group_id, kind, value, outcome) '
          "VALUES (1, '$kind', '$value', 'direct')",
        );
      }
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final verdicts = {
        for (final rule in await db.select(db.rules).get())
          rule.value: rule.geoTagPresent,
      };
      expect(verdicts, {
        'ru': true,
        'jp': false,
        'category-ru': null,
        'example.com': null,
      });
    });

    test('opens with the column already added and re-checks its marks', () async {
      final schema = await verifier.schemaAt(11);
      final old = DatabaseAtV11(schema.newConnection());
      await old.customStatement(
        "INSERT INTO rule_groups (id, geoip_url) VALUES (1, 'https://a.test/ip.dat')",
      );
      await old.customStatement(
        'ALTER TABLE "rules" ADD COLUMN geo_tag_present INTEGER NULL',
      );
      await old.customStatement(
        'INSERT INTO "rules" (group_id, kind, value, outcome, geo_tag_present) '
        "VALUES (1, 'geoip', 'ru', 'direct', 0)",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      expect((await db.select(db.rules).getSingle()).geoTagPresent, isNull);
    });
  });

  group('v13', () {
    test('keeps every stored group unfolded', () async {
      final schema = await verifier.schemaAt(12);
      final old = DatabaseAtV12(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (7, 'Mug VPN', 'subscription')",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final folded =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(7))).map((p) => p.folded).getSingle();
      expect(folded, isFalse);
    });
  });

  group('v14', () {
    test('keeps the selection and starts without an all-providers one', () async {
      final schema = await verifier.schemaAt(13);
      final old = DatabaseAtV13(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (7, 'Mug VPN', 'subscription')",
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, selected_balancer_provider_id) '
        'VALUES (0, 7)',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.selectedBalancerProviderId, 7);
      expect(settings.selectedAllProviders, isFalse);
      expect(settings.xrayBalancerStrategy, isNull);
    });

    test('opens a database a killed run left with the columns added', () async {
      final schema = await verifier.schemaAt(13);
      final old = DatabaseAtV13(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN selected_all_providers INTEGER '
        'NOT NULL DEFAULT 0 CHECK (selected_all_providers IN (0, 1))',
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN all_providers_balancer_strategy '
        'TEXT NULL',
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, selected_all_providers) VALUES (0, 1)',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.selectedAllProviders, isTrue);
    });
  });

  group('v15 collapses the stored balancer strategies into one', () {
    Future<AppDatabase> openFromV14({
      String? allProviders,
      List<String?> providerStrategies = const [],
    }) async {
      final schema = await verifier.schemaAt(14);
      final old = DatabaseAtV14(schema.newConnection());
      for (final (index, strategy) in providerStrategies.indexed) {
        await old.customStatement(
          'INSERT INTO providers (id, name, kind, balancer_strategy) '
          "VALUES (?, 'P', 'subscription', ?)",
          [index + 1, strategy],
        );
      }
      await old.customStatement(
        'INSERT INTO app_settings (id, all_providers_balancer_strategy) '
        'VALUES (0, ?)',
        [allProviders],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      return db;
    }

    test('takes the all-providers strategy when it is set', () async {
      final db = await openFromV14(
        allProviders: 'random',
        providerStrategies: ['leastping', 'leastping'],
      );

      expect(
        (await db.select(db.appSettings).getSingle()).xrayBalancerStrategy,
        'random',
      );
    });

    test('else takes the strategy most providers carry', () async {
      final db = await openFromV14(
        providerStrategies: ['random', null, 'roundrobin', 'roundrobin'],
      );

      expect(
        (await db.select(db.appSettings).getSingle()).xrayBalancerStrategy,
        'roundrobin',
      );
    });

    test('else keeps the engine default', () async {
      final db = await openFromV14(providerStrategies: [null]);

      expect(
        (await db.select(db.appSettings).getSingle()).xrayBalancerStrategy,
        isNull,
      );
    });

    test('opens a database a killed run left half-migrated', () async {
      final schema = await verifier.schemaAt(14);
      final old = DatabaseAtV14(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN balancer_strategy TEXT NULL',
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, balancer_strategy) VALUES (0, ?)',
        ['random'],
      );
      await old.customStatement(
        'ALTER TABLE app_settings DROP COLUMN all_providers_balancer_strategy',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      expect(
        (await db.select(db.appSettings).getSingle()).xrayBalancerStrategy,
        'random',
      );
    });
  });

  group('v16 marks the own group of the user as the default one', () {
    test(
      'keeps the group, its rules and its addresses, and marks it',
      () async {
        final schema = await verifier.schemaAt(15);
        final old = DatabaseAtV15(schema.newConnection());
        await old.customStatement(
          'INSERT INTO rule_groups (id, geoip_url) '
          "VALUES (1, 'https://a.test/ip.dat')",
        );
        await old.customStatement(
          'INSERT INTO rules (group_id, kind, value, outcome) '
          "VALUES (1, 'domain', 'a.test', 'direct')",
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);

        final group = await db.select(db.ruleGroups).getSingle();
        expect(group.id, 1);
        expect(group.isDefault, isTrue);
        expect(group.name, isNull);
        expect(group.geoipUrl, 'https://a.test/ip.dat');
        expect(await db.select(db.rules).get(), hasLength(1));
      },
    );

    test('does not mark the group of a provider', () async {
      final schema = await verifier.schemaAt(15);
      final old = DatabaseAtV15(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
      );
      await old.customStatement('INSERT INTO rule_groups (id) VALUES (1)');
      await old.customStatement(
        'INSERT INTO rule_groups (id, provider_id) VALUES (2, 1)',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final defaults =
          await (db.select(db.ruleGroups)
            ..where((g) => g.isDefault.equals(true))).get();
      expect([for (final group in defaults) group.id], [1]);
    });

    test('survives a run killed after the column was added', () async {
      final schema = await verifier.schemaAt(15);
      final old = DatabaseAtV15(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE rule_groups ADD COLUMN is_default INTEGER NOT NULL '
        'DEFAULT 0 CHECK (is_default IN (0, 1))',
      );
      await old.customStatement('INSERT INTO rule_groups (id) VALUES (1)');
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      expect((await db.select(db.ruleGroups).getSingle()).isDefault, isTrue);
    });
  });

  group('v17 clears the validators of every subscription', () {
    Future<void> seed(DatabaseAtV16 old) async {
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
      );
      await old.customStatement(
        'INSERT INTO subscriptions '
        '(provider_id, url, autorouting_url, etag, last_modified) '
        "VALUES (1, 'https://p.test/sub', 'https://p.test/rules', "
        "'W/\"abc\"', 'Mon, 26 Oct 2026 10:00:00 GMT')",
      );
      await old.customStatement(
        'INSERT INTO geo_sources (url, etag, last_modified) '
        "VALUES ('https://p.test/geoip.dat', '\"geo\"', 'Mon')",
      );
    }

    test('clears them and keeps the rest of the row', () async {
      final schema = await verifier.schemaAt(16);
      final old = DatabaseAtV16(schema.newConnection());
      await seed(old);
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final subscription = await db.select(db.subscriptions).getSingle();
      expect(subscription.etag, isNull);
      expect(subscription.lastModified, isNull);
      expect(subscription.url, 'https://p.test/sub');
      expect(subscription.autoroutingUrl, 'https://p.test/rules');
      expect(await db.select(db.providers).get(), hasLength(1));
    });

    test('leaves the validators of a geo file alone', () async {
      final schema = await verifier.schemaAt(16);
      final old = DatabaseAtV16(schema.newConnection());
      await seed(old);
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final source = await db.select(db.geoSources).getSingle();
      expect(source.etag, '"geo"');
      expect(source.lastModified, 'Mon');
    });

    test('clears the rest after a run killed part way', () async {
      final schema = await verifier.schemaAt(16);
      final old = DatabaseAtV16(schema.newConnection());
      await seed(old);
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (2, 'Q', 'subscription')",
      );
      await old.customStatement(
        'INSERT INTO subscriptions (provider_id, url, etag) '
        "VALUES (2, 'https://q.test/sub', 'W/\"def\"')",
      );
      await old.customStatement(
        'UPDATE subscriptions SET etag = NULL, last_modified = NULL '
        'WHERE provider_id = 1',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final rows = await db.select(db.subscriptions).get();
      expect(rows, hasLength(2));
      expect(rows.every((row) => row.etag == null), isTrue);
    });
  });

  group('v18 gives mihomo a balancer strategy of its own', () {
    test(
      'keeps the stored strategy as xray\'s and starts mihomo\'s empty',
      () async {
        final schema = await verifier.schemaAt(17);
        final old = DatabaseAtV17(schema.newConnection());
        await old.customStatement(
          'INSERT INTO app_settings (id, balancer_strategy) VALUES (0, ?)',
          ['random'],
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);

        final settings = await db.select(db.appSettings).getSingle();
        expect(settings.xrayBalancerStrategy, 'random');
        expect(settings.mihomoBalancerStrategy, isNull);
      },
    );

    test('opens a database a killed run left with the column added', () async {
      final schema = await verifier.schemaAt(17);
      final old = DatabaseAtV17(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings (id, balancer_strategy) VALUES (0, ?)',
        ['roundrobin'],
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN mihomo_balancer_strategy TEXT NULL',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.xrayBalancerStrategy, 'roundrobin');
      expect(settings.mihomoBalancerStrategy, isNull);
    });
  });

  group('v19 gives a subscription a refresh interval of its own', () {
    test('starts every stored subscription on Auto', () async {
      final schema = await verifier.schemaAt(18);
      final old = DatabaseAtV18(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
      );
      await old.customStatement(
        'INSERT INTO subscriptions (provider_id, url, update_interval_hours) '
        "VALUES (1, 'https://p.test/sub', 6)",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final row = await db.select(db.subscriptions).getSingle();
      expect(row.refreshIntervalHours, isNull);
      expect(row.updateIntervalHours, 6);
    });

    test('opens a database a killed run left with the column added', () async {
      final schema = await verifier.schemaAt(18);
      final old = DatabaseAtV18(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE subscriptions ADD COLUMN refresh_interval_hours '
        'INTEGER NULL',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      expect(await db.select(db.subscriptions).get(), isEmpty);
    });
  });

  group('v20 marks the rules an app list makes', () {
    test('keeps every stored rule unmarked', () async {
      final schema = await verifier.schemaAt(19);
      final old = DatabaseAtV19(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
      );
      await old.customStatement(
        'INSERT INTO rule_groups (id, provider_id) VALUES (1, 1)',
      );
      await old.customStatement(
        'INSERT INTO rules (group_id, kind, value, outcome, sort_index) VALUES '
        "(1, 'app', 'com.first.app', 'direct', 0), "
        "(1, 'domain', 'example.com', 'proxy', 1)",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final rules = await db.select(db.rules).get();
      expect(rules, hasLength(2));
      expect(rules.every((rule) => !rule.fromAppList), isTrue);
      expect(rules.map((rule) => rule.value), ['com.first.app', 'example.com']);
    });

    test('opens a database a killed run left with the column added', () async {
      final schema = await verifier.schemaAt(19);
      final old = DatabaseAtV19(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
      );
      await old.customStatement(
        'INSERT INTO rule_groups (id, provider_id) VALUES (1, 1)',
      );
      await old.customStatement(
        'INSERT INTO rules (group_id, kind, value, outcome) VALUES '
        "(1, 'app', 'com.first.app', 'direct')",
      );
      await old.customStatement(
        'ALTER TABLE rules ADD COLUMN from_app_list INTEGER NOT NULL '
        'DEFAULT 0 CHECK (from_app_list IN (0, 1))',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final rule = await db.select(db.rules).getSingle();
      expect(rule.value, 'com.first.app');
      expect(rule.fromAppList, isFalse);
    });
  });

  group('v21 drops the rejection mark', () {
    test('keeps every stored subscription and its state', () async {
      final schema = await verifier.schemaAt(20);
      final old = DatabaseAtV20(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
      );
      await old.customStatement(
        'INSERT INTO subscriptions (provider_id, url, state, rejected_since) '
        "VALUES (1, 'https://p.test/sub', 'rejected', 1785000000)",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final row = await db.select(db.subscriptions).getSingle();
      expect(row.url, 'https://p.test/sub');
      expect(row.state, SubscriptionState.rejected);
      final columns =
          await db
              .customSelect(
                "SELECT name FROM pragma_table_info('subscriptions')",
              )
              .get();
      expect(
        columns.map((column) => column.read<String>('name')),
        isNot(contains('rejected_since')),
      );
    });

    test(
      'opens a database a killed run left with the column dropped',
      () async {
        final schema = await verifier.schemaAt(20);
        final old = DatabaseAtV20(schema.newConnection());
        await old.customStatement(
          'ALTER TABLE subscriptions DROP COLUMN rejected_since',
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);

        expect(await db.select(db.subscriptions).get(), isEmpty);
      },
    );
  });

  group('v22 counts the entries a profile left out', () {
    test('gives every stored group a count of zero', () async {
      final schema = await verifier.schemaAt(21);
      final old = DatabaseAtV21(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
      );
      await old.customStatement(
        "INSERT INTO rule_groups (id, provider_id, name) VALUES (1, 1, 'rules')",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final group = await db.select(db.ruleGroups).getSingle();
      expect(group.name, 'rules');
      expect(group.droppedEntryCount, 0);
    });

    test('opens a database a killed run left with the column added', () async {
      final schema = await verifier.schemaAt(21);
      final old = DatabaseAtV21(schema.newConnection());
      await old.customStatement(
        "INSERT INTO rule_groups (id, name) VALUES (1, 'rules')",
      );
      await old.customStatement(
        'ALTER TABLE rule_groups ADD COLUMN dropped_entry_count INTEGER NOT NULL '
        'DEFAULT 0',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      expect((await db.select(db.ruleGroups).getSingle()).droppedEntryCount, 0);
    });
  });

  group('v23 retires the awg engine pin', () {
    Future<String> engineModeAfterUpgrade(String stored) async {
      final schema = await verifier.schemaAt(22);
      final old = DatabaseAtV22(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings (id, engine_mode) VALUES (1, ?)',
        [stored],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      return (await db.select(db.appSettings).getSingle()).engineMode.name;
    }

    test('reads a stored awg pin as auto', () async {
      expect(await engineModeAfterUpgrade('awg'), 'auto');
    });

    test('keeps a pin to an engine that remains', () async {
      expect(await engineModeAfterUpgrade('mihomo'), 'mihomo');
    });
  });

  group('v24 keeps the file a geo source held as its own upstream', () {
    GeneratedDatabase oldAt(int version, QueryExecutor connection) =>
        version == 22 ? DatabaseAtV22(connection) : DatabaseAtV23(connection);

    Future<void> seed(GeneratedDatabase old) async {
      await old.customStatement(
        "INSERT INTO geo_sources (id, url, sha256, bytes, fetched_at) "
        "VALUES (1, 'https://geo.example/a.dat', 'abc', 42, 1790951622)",
      );
      await old.customStatement(
        "INSERT INTO geo_sources (id, url, bytes, refused_too_large) "
        "VALUES (2, 'https://geo.example/b.dat', 50000000, 1)",
      );
      await old.customStatement(
        "INSERT INTO geo_tags (source_id, kind, tag, entries, bytes) "
        "VALUES (1, 'ip', 'RU', 3, 30)",
      );
    }

    for (final from in [22, 23]) {
      test(
        'from v$from copies the digest and size and holds every tag',
        () async {
          final schema = await verifier.schemaAt(from);
          final old = oldAt(from, schema.newConnection());
          await seed(old);
          await old.close();

          final db = AppDatabase(schema.newConnection());
          addTearDown(db.close);

          final sources = await db.select(db.geoSources).get();
          final stored = sources.firstWhere((source) => source.id == 1);
          expect(stored.sha256, 'abc');
          expect(stored.upstreamSha256, 'abc');
          expect(stored.upstreamBytes, 42);
          expect(stored.heldAt, isNotNull);
          expect(stored.heldAt, stored.fetchedAt);
          final refused = sources.firstWhere((source) => source.id == 2);
          expect(refused.upstreamSha256, isNull);
          expect(refused.upstreamBytes, 50000000);
          expect(refused.bytes, isNull);
          expect(refused.heldAt, isNull);
          expect((await db.select(db.geoTags).getSingle()).held, isTrue);
        },
      );

      test(
        'from v$from opens a database a killed run left with the columns added',
        () async {
          final schema = await verifier.schemaAt(from);
          final old = oldAt(from, schema.newConnection());
          await seed(old);
          await old.customStatement(
            'ALTER TABLE geo_sources ADD COLUMN upstream_sha256 TEXT NULL',
          );
          await old.customStatement(
            'ALTER TABLE geo_sources ADD COLUMN upstream_bytes INTEGER NULL',
          );
          await old.customStatement(
            'ALTER TABLE geo_sources ADD COLUMN held_at INTEGER NULL',
          );
          await old.customStatement(
            'ALTER TABLE geo_tags ADD COLUMN held INTEGER NOT NULL DEFAULT 1 '
            'CHECK (held IN (0, 1))',
          );
          await old.close();

          final db = AppDatabase(schema.newConnection());
          addTearDown(db.close);

          final stored =
              await (db.select(db.geoSources)
                ..where((source) => source.id.equals(1))).getSingle();
          expect(stored.upstreamSha256, 'abc');
          expect((await db.select(db.geoTags).getSingle()).held, isTrue);
        },
      );
    }
  });

  group('v25 puts the groups in one ordered list with their own DNS', () {
    Future<AppDatabase> upgraded({
      bool overrideProviderRules = false,
      bool allowProviderDnsSettings = false,
      String? dnsServers,
      String? dnsDirectServers,
      String? dnsHosts,
      String? domainStrategy,
      bool killedAfterAddingColumns = false,
      Future<void> Function(GeneratedDatabase old)? seedMore,
    }) async {
      final schema = await verifier.schemaAt(24);
      final old = DatabaseAtV24(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings (id, override_provider_rules, '
        'allow_provider_dns_settings, dns_servers, dns_direct_servers, '
        'dns_hosts, domain_strategy) VALUES (0, ?, ?, ?, ?, ?, ?)',
        [
          overrideProviderRules ? 1 : 0,
          allowProviderDnsSettings ? 1 : 0,
          dnsServers,
          dnsDirectServers,
          dnsHosts,
          domainStrategy,
        ],
      );
      await old.customStatement(
        "INSERT INTO providers (id, name, kind, sort_index) VALUES "
        "(1, 'One', 'subscription', 5), (2, 'Two', 'subscription', 3)",
      );
      await old.customStatement(
        'INSERT INTO rule_groups (id, provider_id, is_default) VALUES '
        '(1, NULL, 1), (2, NULL, 0), (3, 2, 0), (4, 1, 0)',
      );
      if (killedAfterAddingColumns) {
        for (final column in [
          'applies_to_all_servers INTEGER NOT NULL DEFAULT 0 '
              'CHECK (applies_to_all_servers IN (0, 1))',
          'position INTEGER NOT NULL DEFAULT 0',
          'pending_profile TEXT NULL',
          'profile_sha256 TEXT NULL',
        ]) {
          await old.customStatement(
            'ALTER TABLE rule_groups ADD COLUMN $column',
          );
        }
        await old.customStatement(
          "ALTER TABLE app_settings ADD COLUMN standard_dns TEXT NOT NULL "
          "DEFAULT 'automatic'",
        );
      }
      await seedMore?.call(old);
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      return db;
    }

    Future<List<int>> idsByPosition(AppDatabase db) async => [
      for (final group
          in await (db.select(db.ruleGroups)
            ..orderBy([(g) => OrderingTerm.asc(g.position)])).get())
        group.id,
    ];

    group('keeps the rule order of either precedence', () {
      test('with the user\'s groups first', () async {
        final db = await upgraded(overrideProviderRules: true);

        expect(await idsByPosition(db), [1, 2, 3, 4]);
      });

      test('with the providers\' groups first', () async {
        final db = await upgraded();

        expect(await idsByPosition(db), [3, 4, 1, 2]);
      });
    });

    test('moves the default group\'s DNS', () async {
      final db = await upgraded(
        dnsServers: '["1.1.1.1","9.9.9.9"]',
        dnsDirectServers: '["77.88.8.8"]',
        dnsHosts: 'example.com 10.0.0.1',
        domainStrategy: 'ipifnonmatch',
      );

      final groups = await db.select(db.ruleGroups).get();
      final defaultGroup = groups.firstWhere((group) => group.isDefault);
      expect(defaultGroup.dnsServers, '["1.1.1.1","9.9.9.9"]');
      expect(defaultGroup.dnsDirectServers, '["77.88.8.8"]');
      expect(defaultGroup.dnsHosts, 'example.com 10.0.0.1');
      expect(defaultGroup.domainStrategy, 'ipifnonmatch');
      for (final group in groups.where((group) => !group.isDefault)) {
        expect(group.dnsServers, isNull);
        expect(group.dnsDirectServers, isNull);
        expect(group.dnsHosts, isNull);
        expect(group.domainStrategy, isNull);
      }
    });

    group('sets standard_dns', () {
      Future<StandardDns> choiceFor({
        bool consent = false,
        String? servers,
      }) async {
        final db = await upgraded(
          allowProviderDnsSettings: consent,
          dnsServers: servers,
        );
        return (await db.select(db.appSettings).getSingle()).standardDns;
      }

      test('to the provider\'s where the consent was given', () async {
        expect(
          await choiceFor(consent: true, servers: '["1.1.1.1"]'),
          StandardDns.provider,
        );
      });

      test('to the preset the one stored address is', () async {
        expect(await choiceFor(servers: '["1.1.1.1"]'), StandardDns.cloudflare);
        expect(await choiceFor(servers: '["9.9.9.9"]'), StandardDns.quad9);
        expect(
          await choiceFor(servers: '["94.140.14.14"]'),
          StandardDns.adguard,
        );
        expect(await choiceFor(servers: '["8.8.8.8"]'), StandardDns.google);
      });

      test('to custom for any other resolvers', () async {
        expect(
          await choiceFor(servers: '["1.1.1.1","8.8.8.8"]'),
          StandardDns.custom,
        );
        expect(
          await choiceFor(servers: '["tls://dns.example"]'),
          StandardDns.custom,
        );
      });

      test('to automatic where there are none', () async {
        expect(await choiceFor(), StandardDns.automatic);
      });
    });

    test('leaves an http provider\'s group as it was', () async {
      final db = await upgraded(
        seedMore: (old) async {
          await old.customStatement(
            'INSERT INTO subscriptions (provider_id, url) VALUES '
            "(1, 'http://panel.example/sub'), (2, 'https://panel.example/sub')",
          );
          await old.customStatement(
            'UPDATE rule_groups SET name = ?, dns_servers = ?, '
            'dropped_entry_count = 2, enabled = 0 WHERE id IN (3, 4)',
            ['Provider', '["1.1.1.1"]'],
          );
          await old.customStatement(
            'INSERT INTO rules (group_id, kind, value, outcome, from_app_list) '
            "VALUES (3, 'domain', 'secure.example', 'proxy', 0), "
            "(4, 'domain', 'plain.example', 'direct', 0), "
            "(4, 'app', 'com.kept.app', 'direct', 1)",
          );
        },
      );

      final plain =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(4))).getSingle();
      expect(plain.name, 'Provider');
      expect(plain.dnsServers, '["1.1.1.1"]');
      expect(plain.droppedEntryCount, 2);
      expect(plain.enabled, isFalse);
      expect(
        [
          for (final rule
              in await (db.select(db.rules)
                    ..where((r) => r.groupId.equals(4))
                    ..orderBy([(r) => OrderingTerm.asc(r.id)]))
                  .get())
            rule.value,
        ],
        ['plain.example', 'com.kept.app'],
      );
    });

    test('a database that already has the columns', () async {
      final db = await upgraded(
        overrideProviderRules: true,
        dnsServers: '["9.9.9.9"]',
        killedAfterAddingColumns: true,
      );

      expect(await idsByPosition(db), [1, 2, 3, 4]);
      expect(
        (await db.select(db.appSettings).getSingle()).standardDns,
        StandardDns.quad9,
      );
      final groups = await db.select(db.ruleGroups).get();
      expect(
        groups.firstWhere((group) => group.isDefault).dnsServers,
        '["9.9.9.9"]',
      );
    });

    test('a database a killed run left without the direct resolvers', () async {
      final db = await upgraded(
        overrideProviderRules: true,
        dnsServers: '["9.9.9.9"]',
        killedAfterAddingColumns: true,
        seedMore: (old) async {
          await old.customStatement(
            'UPDATE rule_groups SET dns_servers = \'["9.9.9.9"]\', '
            'position = id WHERE is_default = 1',
          );
          await old.customStatement(
            "UPDATE app_settings SET standard_dns = 'quad9'",
          );
          for (final column in [
            'override_provider_rules',
            'allow_provider_dns_settings',
            'dns_direct_servers',
          ]) {
            await old.customStatement(
              'ALTER TABLE app_settings DROP COLUMN $column',
            );
          }
        },
      );

      final defaultGroup =
          await (db.select(db.ruleGroups)
            ..where((g) => g.isDefault.equals(true))).getSingle();
      expect(defaultGroup.dnsServers, '["9.9.9.9"]');
    });

    test('a database a killed run left with some columns dropped', () async {
      final db = await upgraded(
        overrideProviderRules: true,
        dnsServers: '["9.9.9.9"]',
        killedAfterAddingColumns: true,
        seedMore: (old) async {
          await old.customStatement(
            'UPDATE rule_groups SET dns_servers = \'["9.9.9.9"]\', '
            'position = id WHERE is_default = 1',
          );
          await old.customStatement(
            "UPDATE app_settings SET standard_dns = 'quad9'",
          );
          await old.customStatement(
            'ALTER TABLE app_settings DROP COLUMN override_provider_rules',
          );
          await old.customStatement(
            'ALTER TABLE app_settings DROP COLUMN allow_provider_dns_settings',
          );
        },
      );

      expect(
        (await db.select(db.appSettings).getSingle()).standardDns,
        StandardDns.quad9,
      );
    });
  });

  group('v28', () {
    test(
      'dates a kept announcement by the response that carried it, unread',
      () async {
        final schema = await verifier.schemaAt(27);
        final old = DatabaseAtV27(schema.newConnection());
        await old.customStatement(
          'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?)',
          ['Remote', ProviderKind.subscription.name],
        );
        await old.customStatement(
          'INSERT INTO subscriptions (provider_id, url, announce, '
          'last_success_at) VALUES (1, ?, ?, 1790951622)',
          ['https://panel.example.com/sub', 'Maintenance at 02:00'],
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);

        final row = await db.select(db.subscriptions).getSingle();
        final notice = await db.select(db.notices).getSingle();
        expect(notice.arrivedAt, row.lastSuccessAt);
        expect(notice.readAt, isNull);
      },
    );
  });

  group('v29', () {
    test('creates the tables a route rule keeps its target in', () async {
      final schema = await verifier.schemaAt(28);
      final old = DatabaseAtV28(schema.newConnection());
      await old.customStatement(
        'INSERT INTO rule_groups (id, is_default, position) VALUES (1, 1, 0)',
      );
      await old.customStatement(
        'INSERT INTO rules (id, group_id, kind, value, outcome, sort_index) '
        "VALUES (1, 1, 'domain', 'a.example', 'proxy', 0)",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect(await db.select(db.ruleTargets).get(), isEmpty);
      expect(await db.select(db.ruleTargetHops).get(), isEmpty);
      expect(await db.select(db.rules).get(), hasLength(1));
    });
  });

  group('v30 stores the server a download goes through', () {
    Future<InitializedSchema> proxiedAtV29() async {
      final schema = await verifier.schemaAt(29);
      final old = DatabaseAtV29(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings (id, update_route, update_proxy, '
        'tls_fingerprint) VALUES (0, ?, ?, ?)',
        [UpdateRouteChoice.proxy.name, 'socks5://127.0.0.1:1080', 'chrome'],
      );
      await old.close();
      return schema;
    }

    test('chooses no server and keeps every other setting', () async {
      final schema = await proxiedAtV29();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.updateRoute, UpdateRouteChoice.proxy);
      expect(settings.updateProxy, 'socks5://127.0.0.1:1080');
      expect(settings.tlsFingerprint, 'chrome');
      expect(settings.updateServerId, isNull);
      expect(settings.updateBalancerProviderId, isNull);
      expect(settings.updateAllProviders, isFalse);
      expect(settings.updateServerProviderId, isNull);
    });

    test('refuses a row that names a server and a provider', () async {
      final schema = await proxiedAtV29();
      final old = DatabaseAtV29(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?)',
        ['Remote', ProviderKind.subscription.name],
      );
      await old.customStatement(
        'INSERT INTO servers (id, provider_id, raw_link, protocol, name, '
        'host, port, added_at) VALUES (1, 1, ?, ?, ?, ?, 443, 1790951622)',
        [
          'vless://uuid@a.example.com:443',
          ServerProtocol.vless.name,
          'A',
          'a.example.com',
        ],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      await expectLater(
        db.customStatement(
          'UPDATE app_settings SET update_server_id = 1, '
          'update_balancer_provider_id = 1',
        ),
        throwsA(isA<Object>()),
      );
    });

    test(
      'keeps what a choice stored when the database is opened again',
      () async {
        final schema = await proxiedAtV29();
        final migrated = AppDatabase(schema.newConnection());
        await verifier.migrateAndValidate(
          migrated,
          AppDatabase.latestSchemaVersion,
        );
        await migrated.customStatement(
          'UPDATE app_settings SET update_route = ?, update_all_providers = 1',
          [UpdateRouteChoice.server.name],
        );
        await migrated.close();

        final reopened = AppDatabase(schema.newConnection());
        addTearDown(reopened.close);
        await verifier.migrateAndValidate(
          reopened,
          AppDatabase.latestSchemaVersion,
        );

        final settings =
            await reopened.select(reopened.appSettings).getSingle();
        expect(settings.updateRoute, UpdateRouteChoice.server);
        expect(settings.updateAllProviders, isTrue);
        expect(settings.updateProxy, 'socks5://127.0.0.1:1080');
      },
    );
  });

  group('v31 applies the profiles an http subscription had parked', () {
    Future<InitializedSchema> parkedAtV30() async {
      final schema = await verifier.schemaAt(30);
      final old = DatabaseAtV30(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?), (2, ?, ?)',
        [
          'Plain',
          ProviderKind.subscription.name,
          'Secure',
          ProviderKind.subscription.name,
        ],
      );
      await old.customStatement(
        'INSERT INTO rule_groups (id, provider_id, is_default, position, '
        'name, dropped_entry_count, enabled, pending_profile, profile_sha256) '
        "VALUES (1, NULL, 1, 0, NULL, 0, 1, NULL, NULL), "
        "(2, 1, 0, 1, 'Applied', 0, 0, ?, 'digest'), "
        "(3, 2, 0, 2, 'Secure', 0, 1, NULL, 'other')",
        [
          jsonEncode({
            'name': 'Parked',
            'geoipUrl': null,
            'geositeUrl': 'https://geo.example/geosite.dat',
            'domainStrategy': 'AsIs',
            'dnsServers': '["1.1.1.1"]',
            'dnsDirectServers': null,
            'droppedEntryCount': 2,
            'rules': [
              {'kind': 'domain', 'value': 'first.example', 'outcome': 'direct'},
              {'kind': 'domain', 'value': 'second.example', 'outcome': 'proxy'},
            ],
            'appRules': [
              {'kind': 'app', 'value': 'com.parked.app', 'outcome': 'direct'},
            ],
          }),
        ],
      );
      await old.customStatement(
        'INSERT INTO rules (group_id, kind, value, outcome, sort_index, '
        'from_app_list) VALUES '
        "(2, 'domain', 'applied.example', 'proxy', 0, 0), "
        "(2, 'app', 'com.applied.app', 'proxy', 1000000, 1), "
        "(3, 'domain', 'secure.example', 'proxy', 0, 0)",
      );
      await old.close();
      return schema;
    }

    Future<List<(String, bool)>> rulesOf(AppDatabase db, int groupId) async => [
      for (final rule
          in await (db.select(db.rules)
                ..where((r) => r.groupId.equals(groupId))
                ..orderBy([(r) => OrderingTerm.asc(r.sortIndex)]))
              .get())
        (rule.value, rule.fromAppList),
    ];

    test('writes the parked content exactly and drops the columns', () async {
      final schema = await parkedAtV30();
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(2))).getSingle();
      expect(group.name, 'Parked');
      expect(group.geoipUrl, isNull);
      expect(group.geositeUrl, 'https://geo.example/geosite.dat');
      expect(group.domainStrategy, 'AsIs');
      expect(group.dnsServers, '["1.1.1.1"]');
      expect(group.dnsDirectServers, isNull);
      expect(group.droppedEntryCount, 2);
      expect(group.enabled, isFalse);
      expect(group.position, 1);
      expect(await rulesOf(db, 2), [
        ('first.example', false),
        ('second.example', false),
        ('com.parked.app', true),
      ]);
    });

    test('keeps the applied app list when the parked text has none', () async {
      final schema = await parkedAtV30();
      final old = DatabaseAtV30(schema.newConnection());
      await old.customStatement(
        'UPDATE rule_groups SET pending_profile = ? WHERE id = 2',
        [
          jsonEncode({
            'name': 'Parked',
            'geoipUrl': null,
            'geositeUrl': null,
            'domainStrategy': null,
            'dnsServers': null,
            'dnsDirectServers': null,
            'droppedEntryCount': 0,
            'rules': [
              {'kind': 'domain', 'value': 'first.example', 'outcome': 'direct'},
            ],
          }),
        ],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect(await rulesOf(db, 2), [
        ('first.example', false),
        ('com.applied.app', true),
      ]);
    });

    test('removes the applied app list when the parked one is empty', () async {
      final schema = await parkedAtV30();
      final old = DatabaseAtV30(schema.newConnection());
      await old.customStatement(
        'UPDATE rule_groups SET pending_profile = ? WHERE id = 2',
        [
          jsonEncode({
            'name': null,
            'geoipUrl': null,
            'geositeUrl': null,
            'domainStrategy': null,
            'dnsServers': null,
            'dnsDirectServers': null,
            'droppedEntryCount': 0,
            'rules': [],
            'appRules': [],
          }),
        ],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect(await rulesOf(db, 2), isEmpty);
    });

    test('leaves a group with nothing parked as it was', () async {
      final schema = await parkedAtV30();
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final group =
          await (db.select(db.ruleGroups)
            ..where((g) => g.id.equals(3))).getSingle();
      expect(group.name, 'Secure');
      expect(await rulesOf(db, 3), [('secure.example', false)]);
    });

    test(
      'drops text that is not a parked profile and keeps the group',
      () async {
        final schema = await parkedAtV30();
        final old = DatabaseAtV30(schema.newConnection());
        await old.customStatement(
          "UPDATE rule_groups SET pending_profile = '{\"rules\": 1}' "
          'WHERE id = 2',
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

        final group =
            await (db.select(db.ruleGroups)
              ..where((g) => g.id.equals(2))).getSingle();
        expect(group.name, 'Applied');
        expect(await rulesOf(db, 2), [
          ('applied.example', false),
          ('com.applied.app', true),
        ]);
      },
    );
  });

  test('a step that sqlite refuses reports which step it was', () async {
    final schema = await verifier.schemaAt(8);
    final old = DatabaseAtV8(schema.newConnection());
    // The v9 step reads `pragma_table_info` before it writes; a `providers`
    // that is not a table at all is the one thing it cannot recover from.
    await old.customStatement('DROP TABLE providers');
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    await expectLater(
      db.select(db.providers).get(),
      throwsA(
        isA<DatabaseStepFailed>().having(
          (failure) => failure.step,
          'step',
          'upgrade-to-9',
        ),
      ),
    );
  });

  test('a database created from scratch seeds the same one group', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    final groups = await db.select(db.ruleGroups).get();

    expect(groups, hasLength(1));
    expect(groups.single.providerId, isNull);
    expect(groups.single.isDefault, isTrue);
    expect(groups.single.geoipUrl, isNull);
    expect(groups.single.geositeUrl, isNull);
  });

  group('v26 stores the TLS fingerprint choice', () {
    Future<Settings> upgradedSettings({required bool killedAfterAdding}) async {
      final schema = await verifier.schemaAt(25);
      final old = DatabaseAtV25(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      if (killedAfterAdding) {
        await old.customStatement(
          'ALTER TABLE app_settings ADD COLUMN tls_fingerprint TEXT NULL',
        );
      }
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      return db.select(db.appSettings).getSingle();
    }

    test('leaves each server’s own fingerprint standing', () async {
      expect(
        (await upgradedSettings(killedAfterAdding: false)).tlsFingerprint,
        isNull,
      );
    });

    test(
      'is safe to run again after a run killed once the column was added',
      () async {
        expect(
          (await upgradedSettings(killedAfterAdding: true)).tlsFingerprint,
          isNull,
        );
      },
    );
  });

  group('v27 stores how updates download and the background network', () {
    Future<Settings> upgradedSettings({required bool killedAfterAdding}) async {
      final schema = await verifier.schemaAt(26);
      final old = DatabaseAtV26(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      if (killedAfterAdding) {
        await old.customStatement(
          "ALTER TABLE app_settings ADD COLUMN update_route TEXT NOT NULL DEFAULT 'directly'",
        );
      }
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      return db.select(db.appSettings).getSingle();
    }

    test('leaves updates direct, with no proxy, on any network', () async {
      final settings = await upgradedSettings(killedAfterAdding: false);

      expect(settings.updateRoute, UpdateRouteChoice.directly);
      expect(settings.updateProxy, isNull);
      expect(settings.backgroundWifiOnly, isFalse);
    });

    test(
      'is safe to run again after a run killed once a column was added',
      () async {
        final settings = await upgradedSettings(killedAfterAdding: true);

        expect(settings.updateRoute, UpdateRouteChoice.directly);
        expect(settings.backgroundWifiOnly, isFalse);
      },
    );
  });

  group('v32 stores the addresses a diagnostics run checks', () {
    test(
      'leaves them unset, so the defaults stand, and keeps the rest',
      () async {
        final schema = await verifier.schemaAt(31);
        final old = DatabaseAtV31(schema.newConnection());
        await old.customStatement(
          'INSERT INTO app_settings (id, tls_fingerprint) VALUES (0, ?)',
          ['chrome'],
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

        final settings = await db.select(db.appSettings).getSingle();
        expect(settings.checkAddresses, isNull);
        expect(settings.tlsFingerprint, 'chrome');
      },
    );
  });

  group('v33 stores the address the core probes through a server', () {
    test(
      'leaves it unset, so the default stands, and keeps the rest',
      () async {
        final schema = await verifier.schemaAt(32);
        final old = DatabaseAtV32(schema.newConnection());
        await old.customStatement(
          'INSERT INTO app_settings (id, tls_fingerprint) VALUES (0, ?)',
          ['chrome'],
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

        final settings = await db.select(db.appSettings).getSingle();
        expect(settings.probeAddress, isNull);
        expect(settings.tlsFingerprint, 'chrome');
      },
    );
  });

  group("v34 chooses a user group's servers and drops the provider switch", () {
    Future<AppDatabase> upgraded({
      Future<void> Function(GeneratedDatabase old)? beforeUpgrade,
    }) async {
      final schema = await verifier.schemaAt(33);
      final old = DatabaseAtV33(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES "
        "(1, 'One', 'subscription'), (2, 'Two', 'subscription')",
      );
      await old.customStatement(
        'INSERT INTO rule_groups (id, provider_id, is_default, '
        'applies_to_all_servers) VALUES '
        '(1, NULL, 1, 0), (2, NULL, 0, 0), (3, 1, 0, 1), (4, 2, 0, 0)',
      );
      await old.customStatement(
        "INSERT INTO rules (group_id, kind, value, outcome) VALUES "
        "(2, 'domain', 'kept.example', 'direct')",
      );
      await beforeUpgrade?.call(old);
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      return db;
    }

    test("drops the all-servers flag, and a provider's group that had it "
        'set applies to its own provider again', () async {
      final db = await upgraded();

      final columns =
          await db
              .customSelect("SELECT name FROM pragma_table_info('rule_groups')")
              .get();
      expect([
        for (final row in columns) row.read<String>('name'),
      ], isNot(contains('applies_to_all_servers')));
      final groups = await db.select(db.ruleGroups).get();
      expect(groups, hasLength(4));
      expect(groups.every((group) => !group.scopedToServerGroups), isTrue);
      expect(groups.firstWhere((group) => group.id == 3).providerId, 1);
    });

    test(
      "puts every existing group of the user's own on All servers",
      () async {
        final db = await upgraded();

        final entries = await RuleRepository(db).loadGroups();
        for (final entry in entries) {
          expect(
            entry.serverGroupIds,
            isNull,
            reason: 'group ${entry.group.id}',
          );
        }
        expect(await db.select(db.ruleGroupScopes).get(), isEmpty);
      },
    );

    test('keeps the rules', () async {
      final db = await upgraded();

      expect((await db.select(db.rules).getSingle()).value, 'kept.example');
    });

    test('takes a set after the upgrade', () async {
      final db = await upgraded();

      await RuleRepository(db).setGroupAppliesToServerGroups(2, {1});

      final entries = await RuleRepository(db).loadGroups();
      expect(
        entries.firstWhere((entry) => entry.group.id == 2).serverGroupIds,
        {1},
      );
    });

    test('finishes after a run killed once the column was gone', () async {
      await upgraded(
        beforeUpgrade:
            (old) => old.customStatement(
              'ALTER TABLE rule_groups DROP COLUMN applies_to_all_servers',
            ),
      );
    });

    test(
      'finishes after a run killed once the new column and table were made',
      () async {
        await upgraded(
          beforeUpgrade: (old) async {
            await old.customStatement(
              'ALTER TABLE rule_groups ADD COLUMN scoped_to_server_groups '
              'INTEGER NOT NULL DEFAULT 0 '
              'CHECK (scoped_to_server_groups IN (0, 1))',
            );
            await old.customStatement(
              'CREATE TABLE IF NOT EXISTS "rule_group_scopes" ("group_id" '
              'INTEGER NOT NULL REFERENCES rule_groups (id) ON DELETE CASCADE, '
              '"provider_id" INTEGER NOT NULL REFERENCES providers (id) ON '
              'DELETE CASCADE, PRIMARY KEY (group_id, provider_id))',
            );
          },
        );
      },
    );
  });

  group('v35 keeps the widths the user gave the servers table', () {
    test('leaves every column at its default, and keeps the rest', () async {
      final schema = await verifier.schemaAt(34);
      final old = DatabaseAtV34(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings (id, tls_fingerprint) VALUES (0, ?)',
        ['chrome'],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.serversTableColumnWidths, isNull);
      expect(settings.tlsFingerprint, 'chrome');
    });

    test('finishes after a run killed once the column was added', () async {
      final schema = await verifier.schemaAt(34);
      final old = DatabaseAtV34(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN servers_table_column_widths '
        'TEXT NULL',
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, servers_table_column_widths) '
        'VALUES (0, ?)',
        ['{"ping":60.0}'],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.serversTableColumnWidths, '{"ping":60.0}');
    });
  });

  group('v36 lets a server be a favourite', () {
    test('no existing server is one, and the rest is kept', () async {
      final schema = await verifier.schemaAt(35);
      final old = DatabaseAtV35(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'manual')",
      );
      await old.customStatement(
        'INSERT INTO servers (id, provider_id, raw_link, protocol, name, '
        "host, port, added_at) VALUES (7, 1, 'vless://a', 'vless', 'A', "
        "'a.test', 443, 0)",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final server = await db.select(db.servers).getSingle();
      expect(server.id, 7);
      expect(server.rawLink, 'vless://a');
      expect(server.favourite, isFalse);
    });

    test('finishes after a run killed once the column was added', () async {
      final schema = await verifier.schemaAt(35);
      final old = DatabaseAtV35(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE servers ADD COLUMN favourite INTEGER NOT NULL '
        'DEFAULT 0 CHECK ("favourite" IN (0, 1))',
      );
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'manual')",
      );
      await old.customStatement(
        'INSERT INTO servers (id, provider_id, raw_link, protocol, name, '
        "host, port, added_at, favourite) VALUES (7, 1, 'vless://a', "
        "'vless', 'A', 'a.test', 443, 0, 1)",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect((await db.select(db.servers).getSingle()).favourite, isTrue);
    });
  });

  group('v37 lets Favourites be where a choice was made', () {
    Future<InitializedSchema> chosenAtV36(String column, String value) async {
      final schema = await verifier.schemaAt(36);
      final old = DatabaseAtV36(schema.newConnection());
      await old.customStatement(
        "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'manual')",
      );
      await old.customStatement(
        'INSERT INTO servers (id, provider_id, raw_link, protocol, name, '
        "host, port, added_at) VALUES (7, 1, 'vless://a', 'vless', 'A', "
        "'a.test', 443, 0)",
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, $column) VALUES (0, $value)',
      );
      await old.close();
      return schema;
    }

    Future<ServerSelection?> restoredFrom(String column, String value) async {
      final schema = await chosenAtV36(column, value);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      return SettingsRepository(db).readSelection();
    }

    test("a provider's Auto is restored as it was stored", () async {
      expect(
        await restoredFrom('selected_balancer_provider_id', '1'),
        SelectedBalancer.ofProvider(1),
      );
    });

    test('a server is restored as picked from its own group', () async {
      final restored = await restoredFrom('selected_server_id', '7');

      expect(restored, const SelectedServer(7));
      expect((restored as SelectedServer).pickedFromFavourites, isFalse);
    });

    test('Auto across all is restored as it was stored', () async {
      expect(
        await restoredFrom('selected_all_providers', '1'),
        const SelectedAllProviders(),
      );
    });

    test('finishes after a run killed once one column was added', () async {
      final schema = await chosenAtV36('selected_balancer_provider_id', '1');
      final old = DatabaseAtV36(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN selected_favourites INTEGER NOT '
        'NULL DEFAULT 0 CHECK ("selected_favourites" IN (0, 1))',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect(
        (await db.select(db.appSettings).getSingle())
            .selectedBalancerProviderId,
        1,
      );
    });
  });

  group('v38 stores the hotspot', () {
    Future<InitializedSchema> storedAtV37() async {
      final schema = await verifier.schemaAt(37);
      final old = DatabaseAtV37(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.close();
      return schema;
    }

    test(
      'starts off, blocking while the VPN is off, with no network',
      () async {
        final schema = await storedAtV37();
        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

        final settings = await HotspotRepository(db).read();
        expect(settings.enabled, isFalse);
        expect(settings.blockWhileVpnOff, isTrue);
        expect(settings.name, isNull);
        expect(settings.passphrase, isNull);
        expect(settings.band, HotspotBandChoice.auto);
        expect(settings.blockedDevices, isEmpty);
      },
    );

    test('keeps what was there and takes a blocked device', () async {
      final schema = await storedAtV37();
      final old = DatabaseAtV37(schema.newConnection());
      await old.customStatement(
        "UPDATE app_settings SET engine_mode = 'xray' WHERE id = 0",
      );
      await old.close();
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      await HotspotRepository(db).block('AA:BB:CC:DD:EE:FF', lastName: 'TV');

      expect(
        (await db.select(db.appSettings).getSingle()).engineMode,
        EngineMode.xray,
      );
      expect((await HotspotRepository(db).read()).blockedDevices, [
        const BlockedDevice(mac: 'AA:BB:CC:DD:EE:FF', lastName: 'TV'),
      ]);
    });

    test('finishes after a run killed once a column was added', () async {
      final schema = await storedAtV37();
      final old = DatabaseAtV37(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN hotspot_enabled INTEGER NOT '
        'NULL DEFAULT 0 CHECK ("hotspot_enabled" IN (0, 1))',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect((await HotspotRepository(db).read()).enabled, isFalse);
    });
  });

  group('v39 stores the choice of Reduce motion', () {
    test('leaves it unset and keeps what was there', () async {
      final schema = await verifier.schemaAt(38);
      final old = DatabaseAtV38(schema.newConnection());
      await old.customStatement(
        "INSERT INTO app_settings (id, engine_mode) VALUES (0, 'xray')",
      );
      await old.close();
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final row = await db.select(db.appSettings).getSingle();
      expect(row.reduceMotion, isNull);
      expect(row.engineMode, EngineMode.xray);
    });

    test('finishes after a run killed once the column was added', () async {
      final schema = await verifier.schemaAt(38);
      final old = DatabaseAtV38(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN reduce_motion INTEGER NULL '
        'CHECK ("reduce_motion" IN (0, 1))',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect(
        (await db.select(db.appSettings).getSingle()).reduceMotion,
        isNull,
      );
    });
  });

  group('v41 stores the Home style and the connect look', () {
    test('keeps what a v39 database held and ends without play_home', () async {
      final schema = await verifier.schemaAt(39);
      final old = DatabaseAtV39(schema.newConnection());
      await old.customStatement(
        "INSERT INTO app_settings (id, engine_mode, reduce_motion) "
        "VALUES (0, 'xray', 1)",
      );
      await old.close();
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final row = await db.select(db.appSettings).getSingle();
      expect(row.engineMode, EngineMode.xray);
      expect(row.reduceMotion, isTrue);
      expect(row.homeStyle, HomeStyle.button);
      expect(row.connectLook, isNull);
      final columns =
          await db
              .customSelect(
                "SELECT name FROM pragma_table_info('app_settings')",
              )
              .get();
      expect(
        columns.map((column) => column.read<String>('name')),
        isNot(contains('play_home')),
      );
    });

    test(
      'finishes a v39 database killed once step 40 added play_home',
      () async {
        final schema = await verifier.schemaAt(39);
        final old = DatabaseAtV39(schema.newConnection());
        await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
        await old.customStatement(
          'ALTER TABLE app_settings ADD COLUMN play_home INTEGER NOT NULL '
          'DEFAULT 0 CHECK ("play_home" IN (0, 1))',
        );
        await old.close();
        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

        expect(
          (await db.select(db.appSettings).getSingle()).homeStyle,
          HomeStyle.button,
        );
      },
    );

    test(
      'starts on Button, leaves the look unset and drops play_home',
      () async {
        final schema = await verifier.schemaAt(40);
        final old = DatabaseAtV40(schema.newConnection());
        await old.customStatement(
          "INSERT INTO app_settings (id, engine_mode, play_home) "
          "VALUES (0, 'xray', 1)",
        );
        await old.close();
        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

        final row = await db.select(db.appSettings).getSingle();
        expect(row.homeStyle, HomeStyle.button);
        expect(row.connectLook, isNull);
        expect(row.engineMode, EngineMode.xray);
      },
    );

    test('finishes after a run killed once the columns were added', () async {
      final schema = await verifier.schemaAt(40);
      final old = DatabaseAtV40(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.customStatement(
        "ALTER TABLE app_settings ADD COLUMN home_style TEXT NOT NULL "
        "DEFAULT 'button'",
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN connect_look TEXT NULL',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect(
        (await db.select(db.appSettings).getSingle()).homeStyle,
        HomeStyle.button,
      );
    });

    test('finishes after a run killed once play_home was dropped', () async {
      final schema = await verifier.schemaAt(40);
      final old = DatabaseAtV40(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.customStatement(
        "ALTER TABLE app_settings ADD COLUMN home_style TEXT NOT NULL "
        "DEFAULT 'button'",
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN connect_look TEXT NULL',
      );
      await old.customStatement(
        'ALTER TABLE app_settings DROP COLUMN play_home',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect((await db.select(db.appSettings).getSingle()).connectLook, isNull);
    });
  });

  group('v42 stores the Inspector column widths', () {
    test('leaves every column at its default, and keeps the rest', () async {
      final schema = await verifier.schemaAt(41);
      final old = DatabaseAtV41(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings (id, servers_table_column_widths) '
        'VALUES (0, ?)',
        ['{"ping":60.0}'],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.inspectorColumnWidths, isNull);
      expect(settings.serversTableColumnWidths, '{"ping":60.0}');
    });

    test('finishes after a run killed once the column was added', () async {
      final schema = await verifier.schemaAt(41);
      final old = DatabaseAtV41(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN inspector_column_widths TEXT NULL',
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, inspector_column_widths) VALUES (0, ?)',
        ['{"host":200.0}'],
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.inspectorColumnWidths, '{"host":200.0}');
    });
  });

  group('v43 stores the first run and the permission screens', () {
    Future<Settings> migrateFrom42(
      Future<void> Function(DatabaseAtV42 old) seed,
    ) async {
      final schema = await verifier.schemaAt(42);
      final old = DatabaseAtV42(schema.newConnection());
      await seed(old);
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      return db.select(db.appSettings).getSingle();
    }

    test(
      'leaves the first run open on a database with nothing in it',
      () async {
        final settings = await migrateFrom42(
          (old) =>
              old.customStatement('INSERT INTO app_settings (id) VALUES (0)'),
        );

        expect(settings.firstRunDone, isFalse);
        expect(settings.notificationRationaleShownCount, 0);
        expect(settings.notificationRationaleDeclined, isFalse);
      },
    );

    test('closes the first run for a database that holds a server', () async {
      final settings = await migrateFrom42((old) async {
        await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
        await old.customStatement(
          "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'manual')",
        );
        await old.customStatement(
          'INSERT INTO servers (id, provider_id, raw_link, protocol, name, '
          "host, port, added_at) VALUES (7, 1, 'vless://a', 'vless', 'A', "
          "'a.test', 443, 0)",
        );
      });

      expect(settings.firstRunDone, isTrue);
    });

    test(
      'closes the first run for a database that holds a subscription',
      () async {
        final settings = await migrateFrom42((old) async {
          await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
          await old.customStatement(
            "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
          );
          await old.customStatement(
            'INSERT INTO subscriptions (provider_id, url) '
            "VALUES (1, 'https://sub.example/a')",
          );
        });

        expect(settings.firstRunDone, isTrue);
      },
    );
  });

  group('v44 keeps announcements as notices', () {
    const link = 'https://panel.example.com/sub';

    Future<void> seed(DatabaseAtV43 old) async {
      for (final id in [1, 2, 3, 4]) {
        await old.customStatement(
          'INSERT INTO providers (id, name, kind) VALUES (?, ?, ?)',
          [id, 'Provider $id', ProviderKind.subscription.name],
        );
      }
      await old.customStatement(
        'INSERT INTO subscriptions (provider_id, url, announce, '
        'announce_received_at, announce_reading, announce_enabled, '
        'last_success_at) VALUES '
        "(1, '$link/1', 'Unread text', 1790000000, 'unread', 1, 1790100000), "
        "(2, '$link/2', 'Read text', 1790000100, 'read', 1, 1790100000), "
        "(3, '$link/3', 'Dismissed text', 1790000200, 'dismissed', 0, 1790100000), "
        "(4, '$link/4', NULL, NULL, 'unread', 1, 1790100000)",
      );
    }

    Future<AppDatabase> migrated(InitializedSchema schema) async {
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      return db;
    }

    test('carries each subscription\'s announcement with what the user did '
        'with it, already pushed', () async {
      final schema = await verifier.schemaAt(43);
      final old = DatabaseAtV43(schema.newConnection());
      await seed(old);
      await old.close();

      final db = await migrated(schema);

      final notices =
          await (db.select(db.notices)
            ..orderBy([(n) => OrderingTerm.asc(n.providerId)])).get();
      expect(notices.map((n) => n.providerId), [1, 2, 3]);
      expect(notices.map((n) => n.kind).toSet(), {NoticeKind.announcement});
      expect(notices.map((n) => n.body), [
        'Unread text',
        'Read text',
        'Dismissed text',
      ]);
      expect(notices.map((n) => n.dedupeKey), [
        'Unread text',
        'Read text',
        'Dismissed text',
      ]);
      expect(notices.map((n) => n.arrivedAt), [
        DateTime.fromMillisecondsSinceEpoch(1790000000 * 1000),
        DateTime.fromMillisecondsSinceEpoch(1790000100 * 1000),
        DateTime.fromMillisecondsSinceEpoch(1790000200 * 1000),
      ]);
      expect(notices.map((n) => n.pushedAt), notices.map((n) => n.arrivedAt));
      expect(notices.map((n) => n.readAt != null), [false, true, true]);
      expect(notices.map((n) => n.dismissedAt != null), [false, false, true]);
      expect(notices.every((n) => n.withdrawnAt == null), isTrue);
    });

    test('judges every expiry from the upgrade on, keeps the switch and '
        'drops the old columns', () async {
      final schema = await verifier.schemaAt(43);
      final old = DatabaseAtV43(schema.newConnection());
      await seed(old);
      await old.close();

      final before = DateTime.now().subtract(const Duration(seconds: 2));
      final db = await migrated(schema);

      final subscriptions = await db.select(db.subscriptions).get();
      expect(subscriptions, hasLength(4));
      for (final row in subscriptions) {
        expect(row.expiresAtSeenAt!.isAfter(before), isTrue);
      }
      expect(subscriptions.map((row) => row.announceEnabled), [
        true,
        true,
        false,
        true,
      ]);

      final columns =
          await db
              .customSelect(
                "SELECT name FROM pragma_table_info('subscriptions')",
              )
              .get();
      expect(
        columns.map((row) => row.read<String>('name')),
        isNot(
          anyOf(
            contains('announce'),
            contains('announce_received_at'),
            contains('announce_reading'),
          ),
        ),
      );
    });

    test('a notice has one standing row per kind, provider and key', () async {
      final schema = await verifier.schemaAt(43);
      final old = DatabaseAtV43(schema.newConnection());
      await seed(old);
      await old.close();

      final db = await migrated(schema);

      Future<void> add(String key) => db.customStatement(
        'INSERT OR IGNORE INTO notices (kind, provider_id, dedupe_key, '
        "arrived_at) VALUES ('announcement', 1, ?, 1790000000)",
        [key],
      );
      await add('Unread text');
      await add('Another');
      await add('Another');
      await db.customStatement(
        'INSERT OR IGNORE INTO notices (kind, provider_id, dedupe_key, '
        "arrived_at) VALUES ('newVersion', NULL, '1.2.0', 1790000000)",
      );
      await db.customStatement(
        'INSERT OR IGNORE INTO notices (kind, provider_id, dedupe_key, '
        "arrived_at) VALUES ('newVersion', NULL, '1.2.0', 1790000000)",
      );

      final stored = await db.select(db.notices).get();
      expect(stored.where((n) => n.providerId == 1), hasLength(2));
      expect(
        stored.where((n) => n.kind == NoticeKind.newVersion),
        hasLength(1),
      );
    });

    test('finishes after a run killed once the table, the column and the '
        'carry were done', () async {
      final schema = await verifier.schemaAt(43);
      final old = DatabaseAtV43(schema.newConnection());
      await seed(old);
      await old.close();

      final latest = await verifier.schemaAt(44);
      final template = DatabaseAtV44(latest.newConnection());
      final created =
          await template
              .customSelect(
                "SELECT sql FROM sqlite_master WHERE sql IS NOT NULL AND "
                "(name = 'notices' OR tbl_name = 'notices')",
              )
              .get();
      await template.close();

      final killed = DatabaseAtV43(schema.newConnection());
      for (final statement in created) {
        await killed.customStatement(statement.read<String>('sql'));
      }
      await killed.customStatement(
        'ALTER TABLE subscriptions ADD COLUMN expires_at_seen_at '
        'INTEGER NULL',
      );
      await killed.customStatement(
        'INSERT INTO notices (kind, provider_id, body, dedupe_key, '
        "arrived_at, pushed_at) VALUES ('announcement', 1, 'Unread text', "
        "'Unread text', 1790000000, 1790000000)",
      );
      await killed.close();

      final db = await migrated(schema);

      final notices = await db.select(db.notices).get();
      expect(notices.where((n) => n.providerId == 1), hasLength(1));
      expect(notices, hasLength(3));
    });

    test(
      'finishes after a run killed once the old columns were dropped',
      () async {
        final schema = await verifier.schemaAt(43);
        final old = DatabaseAtV43(schema.newConnection());
        await seed(old);
        await old.close();

        final latest = await verifier.schemaAt(44);
        final template = DatabaseAtV44(latest.newConnection());
        final created =
            await template
                .customSelect(
                  "SELECT sql FROM sqlite_master WHERE sql IS NOT NULL AND "
                  "(name = 'notices' OR tbl_name = 'notices')",
                )
                .get();
        await template.close();

        final killed = DatabaseAtV43(schema.newConnection());
        for (final statement in created) {
          await killed.customStatement(statement.read<String>('sql'));
        }
        await killed.customStatement(
          'ALTER TABLE subscriptions ADD COLUMN expires_at_seen_at '
          'INTEGER NULL',
        );
        for (final column in [
          'announce',
          'announce_received_at',
          'announce_reading',
        ]) {
          await killed.customStatement(
            'ALTER TABLE subscriptions DROP COLUMN $column',
          );
        }
        await killed.close();

        final db = await migrated(schema);

        expect(await db.select(db.notices).get(), isEmpty);
        expect(await db.select(db.subscriptions).get(), hasLength(4));
      },
    );
  });

  group('v45 adds the app update settings', () {
    test('turns the daily check on and records nothing yet', () async {
      final schema = await verifier.schemaAt(44);
      final old = DatabaseAtV44(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.appUpdateChecks, isTrue);
      expect(settings.lastAppUpdateCheckAt, isNull);
      expect(settings.appUpdateShownVersion, isNull);
    });

    test('goes on over a database that already has the columns', () async {
      final schema = await verifier.schemaAt(44);
      final old = DatabaseAtV44(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN app_update_checks '
        'INTEGER NOT NULL DEFAULT 1 '
        'CHECK (app_update_checks IN (0, 1))',
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN last_app_update_check_at '
        'INTEGER NULL',
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN app_update_shown_version '
        'TEXT NULL',
      );
      await old.customStatement(
        "UPDATE app_settings SET app_update_shown_version = '1.4.0'",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.appUpdateShownVersion, '1.4.0');
    });
  });

  group('v46 adds the notification switches', () {
    test('leaves ending notices and every provider on', () async {
      final schema = await verifier.schemaAt(45);
      final old = DatabaseAtV45(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.endingNotices, isTrue);
      expect(settings.announcementsEnabled, isTrue);
    });

    test('opens a database a killed run left with the columns added', () async {
      final schema = await verifier.schemaAt(45);
      final old = DatabaseAtV45(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN ending_notices INTEGER NOT NULL '
        'DEFAULT 1 CHECK (ending_notices IN (0, 1))',
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN announcements_enabled INTEGER NOT NULL '
        'DEFAULT 1 CHECK (announcements_enabled IN (0, 1))',
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, ending_notices, announcements_enabled) '
        'VALUES (0, 0, 0)',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.endingNotices, isFalse);
      expect(settings.announcementsEnabled, isFalse);
    });
  });

  group('v47 adds the start switches', () {
    test('leaves both switches off', () async {
      final schema = await verifier.schemaAt(46);
      final old = DatabaseAtV46(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.startWithSystem, isFalse);
      expect(settings.connectOnLaunch, isFalse);
    });

    test('opens a database a killed run left with the columns added', () async {
      final schema = await verifier.schemaAt(46);
      final old = DatabaseAtV46(schema.newConnection());
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN start_with_system INTEGER NOT NULL '
        'DEFAULT 0 CHECK (start_with_system IN (0, 1))',
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN connect_on_launch INTEGER NOT NULL '
        'DEFAULT 0 CHECK (connect_on_launch IN (0, 1))',
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN tunnel_left_up INTEGER NOT NULL '
        'DEFAULT 0 CHECK (tunnel_left_up IN (0, 1))',
      );
      await old.customStatement(
        'INSERT INTO app_settings '
        '(id, start_with_system, connect_on_launch, tunnel_left_up) '
        'VALUES (0, 1, 0, 1)',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.startWithSystem, isTrue);
      expect(settings.connectOnLaunch, isFalse);
    });
  });

  group('v48 drops the record of a tunnel left up', () {
    Future<List<String>> columnNames(AppDatabase db) async {
      final columns =
          await db
              .customSelect(
                "SELECT name FROM pragma_table_info('app_settings')",
              )
              .get();
      return [for (final column in columns) column.read<String>('name')];
    }

    test('drops the column and keeps the switches', () async {
      final schema = await verifier.schemaAt(47);
      final old = DatabaseAtV47(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings '
        '(id, start_with_system, connect_on_launch, tunnel_left_up) '
        'VALUES (0, 1, 0, 1)',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.startWithSystem, isTrue);
      expect(settings.connectOnLaunch, isFalse);
      expect(await columnNames(db), isNot(contains('tunnel_left_up')));
    });

    test(
      'opens a database a killed run already dropped the column from',
      () async {
        final schema = await verifier.schemaAt(47);
        final old = DatabaseAtV47(schema.newConnection());
        await old.customStatement(
          'INSERT INTO app_settings '
          '(id, start_with_system, connect_on_launch, tunnel_left_up) '
          'VALUES (0, 0, 1, 1)',
        );
        await old.customStatement(
          'ALTER TABLE app_settings DROP COLUMN tunnel_left_up',
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
        final settings = await db.select(db.appSettings).getSingle();

        expect(settings.startWithSystem, isFalse);
        expect(settings.connectOnLaunch, isTrue);
        expect(await columnNames(db), isNot(contains('tunnel_left_up')));
      },
    );
  });

  group('v49 keeps automatic starts', () {
    test('adds an empty table', () async {
      final schema = await verifier.schemaAt(48);
      final old = DatabaseAtV48(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      expect(await db.select(db.automaticStarts).get(), isEmpty);
    });

    test('opens a database a killed run left with the table added', () async {
      final schema = await verifier.schemaAt(48);
      final old = DatabaseAtV48(schema.newConnection());
      await old.customStatement(
        'CREATE TABLE IF NOT EXISTS "automatic_starts" ("id" INTEGER NOT '
        'NULL PRIMARY KEY AUTOINCREMENT, "at" INTEGER NOT NULL, "trigger" '
        'TEXT NOT NULL, "connected" INTEGER NOT NULL CHECK ("connected" IN '
        '(0, 1)), "reason" TEXT NULL)',
      );
      await old.customStatement(
        'INSERT INTO automatic_starts (id, at, trigger, connected, reason) '
        "VALUES (1, 1765234560000, 'boot', 0, 'no server')",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final starts = await db.select(db.automaticStarts).get();
      expect(starts, hasLength(1));
      expect(starts.single.trigger, AutomaticStartTrigger.boot);
      expect(starts.single.connected, isFalse);
      expect(starts.single.reason, 'no server');
      expect(starts.single.at, 1765234560000);
    });
  });

  group('v50 drops the stored VPN consent', () {
    Future<List<String>> columnNames(AppDatabase db) async {
      final columns =
          await db
              .customSelect(
                "SELECT name FROM pragma_table_info('app_settings')",
              )
              .get();
      return [for (final column in columns) column.read<String>('name')];
    }

    test('drops the column and keeps the rationale count', () async {
      final schema = await verifier.schemaAt(49);
      final old = DatabaseAtV49(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings '
        '(id, vpn_consent_granted, notification_rationale_shown_count) '
        'VALUES (0, 1, 2)',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.notificationRationaleShownCount, 2);
      expect(await columnNames(db), isNot(contains('vpn_consent_granted')));
    });

    test(
      'opens a database a killed run already dropped the column from',
      () async {
        final schema = await verifier.schemaAt(49);
        final old = DatabaseAtV49(schema.newConnection());
        await old.customStatement(
          'INSERT INTO app_settings '
          '(id, vpn_consent_granted, notification_rationale_declined) '
          'VALUES (0, 1, 1)',
        );
        await old.customStatement(
          'ALTER TABLE app_settings DROP COLUMN vpn_consent_granted',
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
        final settings = await db.select(db.appSettings).getSingle();

        expect(settings.notificationRationaleDeclined, isTrue);
        expect(await columnNames(db), isNot(contains('vpn_consent_granted')));
      },
    );
  });

  group('v51 stores the proxy modes', () {
    test(
      'gives a settings row the tunnel, the default port and no login',
      () async {
        final schema = await verifier.schemaAt(50);
        final old = DatabaseAtV50(schema.newConnection());
        await old.customStatement(
          'INSERT INTO app_settings (id, connected_server_ids) '
          "VALUES (0, '[3]')",
        );
        await old.close();

        final db = AppDatabase(schema.newConnection());
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
        final settings = await db.select(db.appSettings).getSingle();

        expect(settings.connectionMode, ConnectionMode.vpn);
        expect(settings.proxyPort, 10808);
        expect(settings.proxyAuth, isTrue);
        expect(settings.proxyLogin, isNull);
        expect(settings.proxyPassword, isNull);
        expect(settings.connectedProxy, isNull);
        expect(settings.connectedServerIds, '[3]');
      },
    );

    test('opens a database a killed run left with some columns added', () async {
      final schema = await verifier.schemaAt(50);
      final old = DatabaseAtV50(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
      await old.customStatement(
        "ALTER TABLE app_settings ADD COLUMN proxy_port INTEGER NOT NULL DEFAULT 10808",
      );
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN connected_proxy TEXT NULL',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.proxyPort, 10808);
      expect(settings.connectionMode, ConnectionMode.vpn);
    });
  });

  test('opening drops the stored notices of a subscription\'s end', () async {
    final schema = await verifier.schemaAt(51);
    final old = DatabaseAtV51(schema.newConnection());
    await old.customStatement('INSERT INTO app_settings (id) VALUES (0)');
    for (final kind in const [
      'subscriptionEnding',
      'subscriptionEnded',
      'newVersion',
    ]) {
      await old.customStatement(
        'INSERT INTO notices (kind, dedupe_key, arrived_at) VALUES (?, ?, 0)',
        [kind, kind],
      );
    }
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final stored = await db.select(db.notices).get();
    expect(stored.map((notice) => notice.kind), [NoticeKind.newVersion]);
  });

  test('v56 leaves the test versions unchosen, over a database that already '
      'has the column', () async {
    for (final alreadyThere in [false, true]) {
      final schema = await verifier.schemaAt(55);
      final old = DatabaseAtV55(schema.newConnection());
      await old.customStatement(
        'INSERT INTO app_settings (id, app_update_checks) VALUES (1, 0)',
      );
      if (alreadyThere) {
        await old.customStatement(
          'ALTER TABLE app_settings ADD COLUMN test_versions INTEGER NULL '
          'CHECK (test_versions IN (0, 1))',
        );
      }
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);

      final row = await db.select(db.appSettings).getSingle();
      expect(row.testVersions, isNull);
      expect(row.appUpdateChecks, isFalse);
    }
  });

  test('v55 leaves the origin of existing routing changes unknown', () async {
    final schema = await verifier.schemaAt(54);
    final old = DatabaseAtV54(schema.newConnection());
    await old.customStatement(
      "INSERT INTO providers (name, kind) VALUES ('A', 'subscription')",
    );
    await old.customStatement(
      "INSERT INTO rule_groups (provider_id, position) VALUES (1, 7)",
    );
    await old.close();
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
    final group = await db.select(db.ruleGroups).getSingle();
    expect(
      (
        group.deliveredByCurrentAddress,
        group.providerContentEdited,
        group.position,
      ),
      (false, true, 7),
    );
  });

  test('v55 keeps a rejected subscription without inventing a reason', () async {
    final schema = await verifier.schemaAt(54);
    final old = DatabaseAtV54(schema.newConnection());
    await old.customStatement(
      "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
    );
    await old.customStatement(
      'INSERT INTO subscriptions (provider_id, url, state) '
      "VALUES (1, 'https://p.test/sub', 'rejected')",
    );
    await old.customStatement(
      'INSERT INTO notices '
      '(provider_id, kind, status_code, dedupe_key, arrived_at) '
      "VALUES (1, 'updateRefused', 403, 'refused', 0)",
    );
    await old.close();
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    expect((await db.select(db.notices).getSingle()).refusalReason, isNull);
    final row = await db.select(db.subscriptions).getSingle();
    expect(row.state.name, 'rejected');
    expect(row.revision, 0);
    expect(row.moveUrl, isNull);
    expect(row.keptListReason, isNull);
    expect(row.refusalExpiresAt, isNull);
    expect(row.refusalRefillAt, isNull);
  });

  test('v55 opens a database with a pending move column', () async {
    final schema = await verifier.schemaAt(54);
    final old = DatabaseAtV54(schema.newConnection());
    await old.customStatement(
      'ALTER TABLE subscriptions ADD COLUMN move_url TEXT',
    );
    await old.close();
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    expect(await db.select(db.subscriptions).get(), isEmpty);
  });

  test('v53 asks every subscription for a full answer once', () async {
    final schema = await verifier.schemaAt(52);
    final old = DatabaseAtV52(schema.newConnection());
    await old.customStatement(
      "INSERT INTO providers (id, name, kind) VALUES (1, 'P', 'subscription')",
    );
    await old.customStatement(
      'INSERT INTO subscriptions (provider_id, url, etag, last_modified) '
      "VALUES (1, 'https://p.test/sub', 'tag', 'Mon')",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final row = await db.select(db.subscriptions).getSingle();
    expect(row.etag, isNull);
    expect(row.lastModified, isNull);
    expect(row.url, 'https://p.test/sub');
  });

  test(
    'v54 opens Favourites, over a database that already has the column',
    () async {
      final schema = await verifier.schemaAt(53);
      final old = DatabaseAtV53(schema.newConnection());
      await old.customStatement('INSERT INTO app_settings (id) VALUES (1)');
      await old.customStatement(
        'ALTER TABLE app_settings ADD COLUMN favourites_folded '
        'INTEGER NOT NULL DEFAULT 0',
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final row = await db.select(db.appSettings).getSingle();
      expect(row.favouritesFolded, isFalse);
    },
  );
}
