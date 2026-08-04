import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

import '../../core/theme/theme_variant.dart';
import '../sources/parsed_server.dart';
import '../vpn/engine_support.dart';
import 'database_key.dart';
import 'tables.dart';

part 'app_database.g.dart';

const manualProviderDefaultName = 'My configs';
const settingsRowId = 0;

@DriftDatabase(tables: [Providers, Servers, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.inMemory() : super(NativeDatabase.memory());

  static const latestSchemaVersion = 4;

  @override
  int get schemaVersion => latestSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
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
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(providers, providers.balancerStrategy);
      }
      if (from < 3) {
        await m.alterTable(
          TableMigration(
            appSettings,
            newColumns: [appSettings.selectedBalancerProviderId],
          ),
        );
      }
      if (from < 4) {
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
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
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
