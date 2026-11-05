// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' show Database, SqliteException;

import '../../core/theme/theme_variant.dart';
import '../geo/geo_defaults.dart';
import '../geo/geo_rule_validation.dart';
import '../sources/parsed_server.dart';
import '../vpn/engine_support.dart';
import 'database_key.dart';
import 'schema_versions.dart'
    show Schema14, Schema2, Schema20, Schema3, Schema5;
import 'tables.dart';

part 'app_database.g.dart';

const manualProviderDefaultName = 'My configs';
const settingsRowId = 0;

@DriftDatabase(
  tables: [
    Providers,
    Servers,
    AppSettings,
    Subscriptions,
    RuleGroups,
    Rules,
    GeoSources,
    GeoTags,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.inMemory() : super(NativeDatabase.memory());

  static const latestSchemaVersion = 24;

  @override
  int get schemaVersion => latestSchemaVersion;

  Future<void> _step(String step, Future<void> Function() run) async {
    try {
      await run();
    } on SqliteException catch (error) {
      throw DatabaseStepFailed(step, error.extendedResultCode);
    }
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await _step('create', () async {
        await m.createAll();
        await into(providers).insert(
          ProvidersCompanion.insert(
            name: manualProviderDefaultName,
            kind: ProviderKind.manual,
            deletable: const Value(false),
          ),
        );
        await into(
          appSettings,
        ).insert(const AppSettingsCompanion(id: Value(settingsRowId)));
        await _seedUserRuleGroup();
        await customStatement('UPDATE rule_groups SET is_default = 1');
      });
    },
    // `alterTable` and `createTable` emit whatever shape they are handed, so a
    // step naming a live table silently starts writing a later version's
    // columns. Both name the schema they were written against; `addColumn` and
    // `createIndex` emit one fixed fragment and cannot drift.
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _step('upgrade-to-2', () async {
          await _addColumnOnce(
            m,
            Schema2(database: this).providers,
            Schema2(database: this).providers.balancerStrategy,
          );
        });
      }
      if (from < 3) {
        await _step('upgrade-to-3', () async {
          final settings = Schema3(database: this).appSettings;
          await m.alterTable(
            TableMigration(
              settings,
              newColumns: [settings.selectedBalancerProviderId],
            ),
          );
        });
      }
      if (from < 4) {
        await _step('upgrade-to-4', () async {
          // Moving the selection first: `selected_server_id` is ON DELETE SET
          // NULL, so a pick landing on a discarded copy would be cleared instead.
          await customStatement(
            'UPDATE app_settings SET selected_server_id = (SELECT MIN(kept.id) '
            'FROM servers picked JOIN servers kept '
            'ON kept.provider_id = picked.provider_id '
            'AND kept.raw_link = picked.raw_link '
            'WHERE picked.id = app_settings.selected_server_id) '
            'WHERE selected_server_id IS NOT NULL',
          );
          await customStatement(
            'DELETE FROM servers WHERE id NOT IN '
            '(SELECT MIN(id) FROM servers GROUP BY provider_id, raw_link)',
          );
          await m.createIndex(serversProviderLink);
        });
      }
      if (from < 5) {
        await _step('upgrade-to-5', () async {
          final schema = Schema5(database: this);
          await m.createTable(schema.subscriptions);
          await m.createTable(schema.ruleGroups);
          await m.createTable(schema.rules);
          await m.createTable(schema.geoSources);
          await m.createTable(schema.geoTags);
          await m.createIndex(geoTagsSourceKindTag);
          await m.addColumn(servers, servers.pendingRemoval);
          await m.addColumn(appSettings, appSettings.catchAll);
          await m.addColumn(appSettings, appSettings.overrideProviderRules);
          await m.addColumn(appSettings, appSettings.shareHwid);
          await m.addColumn(appSettings, appSettings.hwid);
          await m.addColumn(appSettings, appSettings.disableIpv6);
          await m.addColumn(appSettings, appSettings.disableUdp);
          await _seedUserRuleGroup();
        });
      }
      if (from < 6) {
        await _step('upgrade-to-6', () async {
          await m.addColumn(appSettings, appSettings.dnsServers);
          await m.addColumn(appSettings, appSettings.dnsDirectServers);
          await m.addColumn(appSettings, appSettings.dnsHosts);
          await m.addColumn(appSettings, appSettings.fakeIp);
          await m.addColumn(appSettings, appSettings.domainStrategy);
          await m.addColumn(appSettings, appSettings.allowProviderDnsSettings);
        });
      }
      if (from < 7) {
        await _step('upgrade-to-7', () async {
          await m.addColumn(subscriptions, subscriptions.refillAt);
        });
      }
      if (from < 8) {
        await _step('upgrade-to-8', () async {
          await _addColumnOnce(m, appSettings, appSettings.desktopAdvanced);
        });
      }
      if (from < 9) {
        await _step('upgrade-to-9', () async {
          await _addColumnOnce(m, providers, providers.lastUsedAt);
        });
      }
      if (from < 10) {
        await _step('upgrade-to-10', () async {
          await _addColumnOnce(m, providers, providers.fingerprint);
          await _addColumnOnce(m, subscriptions, subscriptions.autoroutingUrl);
          await _addColumnOnce(m, appSettings, appSettings.connectedServerIds);
        });
      }
      if (from < 11) {
        await _step('upgrade-to-11', () async {
          await _addColumnOnce(m, subscriptions, subscriptions.announce);
          await _addColumnOnce(m, subscriptions, subscriptions.announceEnabled);
        });
      }
      if (from < 12) {
        await _step('upgrade-to-12', () async {
          await _addColumnOnce(m, rules, rules.geoTagPresent);
        });
      }
      if (from < 13) {
        await _step('upgrade-to-13', () async {
          await _addColumnOnce(m, providers, providers.folded);
        });
      }
      if (from < 14) {
        await _step('upgrade-to-14', () async {
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.selectedAllProviders,
          );
          final settings = Schema14(database: this).appSettings;
          await _addColumnOnce(
            m,
            settings,
            settings.allProvidersBalancerStrategy,
          );
        });
      }
      if (from < 15) {
        await _step('upgrade-to-15', () async {
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.xrayBalancerStrategy,
          );
          final settings = Schema14(database: this).appSettings;
          final providersAtV14 = Schema14(database: this).providers;
          // The update reads the column the drop below removes, so a run
          // killed between the two finds it gone and has nothing left to copy.
          if (await _hasColumn(
            settings.actualTableName,
            settings.allProvidersBalancerStrategy.name,
          )) {
            // Providers carrying equally many strategies tie to the lower name.
            await customStatement(
              'UPDATE app_settings SET balancer_strategy = COALESCE('
              'all_providers_balancer_strategy, '
              '(SELECT balancer_strategy FROM providers '
              'WHERE balancer_strategy IS NOT NULL '
              'GROUP BY balancer_strategy '
              'ORDER BY COUNT(*) DESC, balancer_strategy LIMIT 1))',
            );
          }
          await _dropColumnOnce(
            m,
            settings,
            settings.allProvidersBalancerStrategy,
          );
          await _dropColumnOnce(
            m,
            providersAtV14,
            providersAtV14.balancerStrategy,
          );
        });
      }
      if (from < 16) {
        await _step('upgrade-to-16', () async {
          await _addColumnOnce(m, ruleGroups, ruleGroups.isDefault);
          // A v15 database has one group with no provider: the user's own.
          await customStatement(
            'UPDATE rule_groups SET is_default = 1 WHERE provider_id IS NULL',
          );
        });
      }
      if (from < 17) {
        await _step('upgrade-to-17', () async {
          // A `304` leaves stored rows as they are; with no validators the next
          // refresh fetches and re-reads the whole body.
          await customStatement(
            'UPDATE subscriptions SET etag = NULL, last_modified = NULL',
          );
        });
      }
      if (from < 18) {
        await _step('upgrade-to-18', () async {
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.mihomoBalancerStrategy,
          );
        });
      }
      if (from < 19) {
        await _step('upgrade-to-19', () async {
          await _addColumnOnce(
            m,
            subscriptions,
            subscriptions.refreshIntervalHours,
          );
        });
      }
      if (from < 20) {
        await _step('upgrade-to-20', () async {
          await _addColumnOnce(m, rules, rules.fromAppList);
        });
      }
      if (from < 21) {
        await _step('upgrade-to-21', () async {
          final subscriptionsAtV20 = Schema20(database: this).subscriptions;
          await _dropColumnOnce(
            m,
            subscriptionsAtV20,
            subscriptionsAtV20.rejectedSince,
          );
        });
      }
      if (from < 22) {
        await _step('upgrade-to-22', () async {
          await _addColumnOnce(m, ruleGroups, ruleGroups.droppedEntryCount);
        });
      }
      if (from < 23) {
        await _step('upgrade-to-23', () async {
          // EnumNameConverter throws on a name EngineMode does not have.
          await customStatement(
            "UPDATE app_settings SET engine_mode = 'auto' "
            "WHERE engine_mode = 'awg'",
          );
        });
      }
      if (from < 24) {
        await _step('upgrade-to-24', () async {
          await _addColumnOnce(m, geoSources, geoSources.upstreamSha256);
          await _addColumnOnce(m, geoSources, geoSources.upstreamBytes);
          await _addColumnOnce(m, geoSources, geoSources.heldAt);
          await _addColumnOnce(m, geoTags, geoTags.held);
          // A file stored before the cut is whole, so it is its own upstream and
          // every one of its tags is held. A refusal wrote the size that
          // refused it where the held file's goes, so that size moves to the
          // upstream and the held size is left unknown.
          await customStatement(
            'UPDATE geo_sources SET upstream_sha256 = sha256, '
            'upstream_bytes = bytes WHERE refused_too_large = 0 '
            'AND sha256 IS NOT NULL AND upstream_sha256 IS NULL',
          );
          await customStatement(
            'UPDATE geo_sources SET held_at = fetched_at '
            'WHERE sha256 IS NOT NULL AND held_at IS NULL',
          );
          await customStatement(
            'UPDATE geo_sources SET upstream_sha256 = sha256, '
            'upstream_bytes = bytes, bytes = NULL '
            'WHERE refused_too_large = 1 AND upstream_bytes IS NULL',
          );
        });
      }
      if (from < 12) {
        // The marks a v11 database showed were worked out on every draw, so
        // they are recorded rather than left to the next edit. This reads the
        // tables as the latest schema has them, so it runs after the last step.
        await _step('record-geo-tag-checks', () => recordGeoTagChecks(this));
      }
    },
    beforeOpen:
        (details) =>
            _step('open', () => customStatement('PRAGMA foreign_keys = ON')),
  );

  Future<bool> _hasColumn(String table, String column) async {
    final rows =
        await customSelect(
          'SELECT 1 FROM pragma_table_info(?) WHERE name = ?',
          variables: [Variable<String>(table), Variable<String>(column)],
        ).get();
    return rows.isNotEmpty;
  }

  /// `ALTER TABLE ... ADD COLUMN` and the version bump after it are not one
  /// write on every build, so a run killed between them leaves the column in
  /// place at the older version — and sqlite refuses the second attempt. The
  /// end state is the same either way.
  Future<void> _addColumnOnce(
    Migrator migrator,
    TableInfo<Table, Object?> table,
    GeneratedColumn<Object> column,
  ) async {
    if (!await _hasColumn(table.actualTableName, column.name)) {
      await migrator.addColumn(table, column);
    }
  }

  /// [_addColumnOnce] for a drop: a run killed after it leaves the column gone
  /// at the older version, and sqlite refuses to drop it again.
  Future<void> _dropColumnOnce(
    Migrator migrator,
    TableInfo<Table, Object?> table,
    GeneratedColumn<Object> column,
  ) async {
    if (await _hasColumn(table.actualTableName, column.name)) {
      await migrator.dropColumn(table, column.name);
    }
  }

  /// Raw SQL rather than a companion, for the same reason the upgrade steps
  /// name a schema: a companion always spells the latest version's columns,
  /// which the v5 database being migrated does not have yet.
  Future<void> _seedUserRuleGroup() => customStatement(
    'INSERT INTO rule_groups (geoip_url, geosite_url) VALUES (?, ?)',
    [defaultGeoipUrl, defaultGeositeUrl],
  );
}

QueryExecutor openEncryptedDatabase({
  FlutterSecureStorage storage = const FlutterSecureStorage(),
}) {
  return LazyDatabase(() async {
    final directory = await getApplicationSupportDirectory();
    final file = File(p.join(directory.path, 'glitch.db'));
    // A platform channel that never answers would otherwise leave every query
    // pending forever, which reads as a spinner that never resolves.
    final key = await DatabaseKey(storage).obtain().timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw const DatabaseKeyUnavailable(),
    );

    // Opened on this isolate rather than a background one: the sqlite3mc build
    // arrives as a native asset, and resolving it from a spawned isolate races
    // with the embedder's own initialisation, so the open succeeds only some of
    // the time. The workload here is a few hundred rows.
    return NativeDatabase(file, setup: encryptedDatabaseSetup(key));
  });
}

DatabaseSetup encryptedDatabaseSetup(String key) => (database) {
  requireCipher(database);
  try {
    database.execute("PRAGMA key = '$key'");
  } on SqliteException catch (error) {
    throw DatabaseKeyRejected(error.extendedResultCode);
  }
};

/// A sqlite3 without the cipher layer accepts `PRAGMA key` and ignores it, so
/// the key alone proves nothing. `PRAGMA cipher` exists only in
/// SQLite3MultipleCiphers, and sqlite answers an unrecognised pragma with no
/// rows — an empty answer is exactly what a plaintext build looks like. The
/// scheme name arrives as the only column of the only row, under itself as the
/// column name, so it is read by position.
void requireCipher(Database database) {
  final rows = database.select('PRAGMA cipher').rows;
  final scheme = rows.isEmpty || rows.first.isEmpty ? null : rows.first.first;
  if (scheme is! String || scheme.isEmpty) throw const DatabaseCipherMissing();
}
