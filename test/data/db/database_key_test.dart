// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

class _StorageThatFails extends Fake implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('secure storage');
}

void main() {
  test(
    'an installed copy writes and reuses the key in secure storage',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = FlutterSecureStorage();
      const key = DatabaseKey(storage);
      final folder = Directory.systemTemp.createTempSync('glitch_first_key');
      addTearDown(() => folder.deleteSync(recursive: true));
      final database = File(p.join(folder.path, 'glitch.db'));
      final generated = await key.obtain(database: database);

      expect(base64.decode(generated), hasLength(32));
      expect(await storage.read(key: 'glitch_database_key'), generated);
      database.createSync();
      expect(await key.obtain(database: database), generated);
    },
  );

  test('a missing key is not replaced while a database is there', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const storage = FlutterSecureStorage();
    final folder = Directory.systemTemp.createTempSync('glitch_missing_key');
    addTearDown(() => folder.deleteSync(recursive: true));
    final database = File(p.join(folder.path, 'glitch.db'))
      ..writeAsBytesSync([1, 2, 3]);

    await expectLater(
      const DatabaseKey(storage).obtain(database: database),
      throwsA(isA<DatabaseKeyUnavailable>()),
    );

    expect(await storage.readAll(), isEmpty);
    expect(database.readAsBytesSync(), [1, 2, 3]);
  });

  test(
    'a portable copy creates and reopens its database with no key',
    () async {
      final folder = Directory.systemTemp.createTempSync('glitch_portable_db');
      addTearDown(() => folder.deleteSync(recursive: true));
      final databaseFile = File(p.join(folder.path, 'glitch.db'));
      expect(databaseFile.existsSync(), isFalse);

      final created = AppDatabase(
        openEncryptedDatabase(
          folders: AppFolders(portableDataDirectory: folder),
          storage: _StorageThatFails(),
        ),
      );
      try {
        await created.select(created.providers).getSingle();
      } finally {
        await created.close();
      }

      expect(databaseFile.existsSync(), isTrue);
      expect(File(p.join(folder.path, 'database.key')).existsSync(), isFalse);
      expect(
        databaseFile.readAsBytesSync().sublist(0, 15),
        'SQLite format 3'.codeUnits,
      );

      final plain = sqlite3.open(databaseFile.path);
      try {
        expect(
          plain.select('SELECT name FROM providers').single['name'],
          manualProviderDefaultName,
        );
      } finally {
        plain.close();
      }

      final reopened = AppDatabase(
        openEncryptedDatabase(
          folders: AppFolders(portableDataDirectory: folder),
          storage: _StorageThatFails(),
        ),
      );
      try {
        expect(
          (await reopened.select(reopened.providers).getSingle()).name,
          manualProviderDefaultName,
        );
      } finally {
        await reopened.close();
      }
    },
  );
}
