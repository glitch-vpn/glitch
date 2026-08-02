import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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

  @override
  int get schemaVersion => 1;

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
    final key = await DatabaseKey(storage).obtain();

    return NativeDatabase.createInBackground(
      file,
      setup: (database) => database.execute("PRAGMA key = '$key'"),
    );
  });
}
