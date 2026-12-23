// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:sqlite3/sqlite3.dart';

/// A plain SQLite build makes `PRAGMA key` a silent no-op, so losing the
/// sqlite3mc setting in pubspec.yaml would disable encryption undetectably.
void main() {
  group('the linked sqlite3', () {
    test('carries the multiple-ciphers extension', () {
      final db = sqlite3.openInMemory();
      addTearDown(db.close);

      final version = db.select('SELECT sqlite3mc_version() AS v').single['v'];
      expect(version, isA<String>());
      expect(version as String, isNotEmpty);
    });

    test('names its cipher scheme through the pragma the setup reads', () {
      final db = sqlite3.openInMemory();
      addTearDown(db.close);

      expect(() => requireCipher(db), returnsNormally);
      expect(db.select('PRAGMA cipher').rows.single.single, isNotEmpty);
    });

    // With it the cipher layer cannot roll back a large transaction on F2FS,
    // the file system of most phones, and half of it stays in the file.
    test('is built without batch atomic writes', () {
      final db = sqlite3.openInMemory();
      addTearDown(db.close);

      final options = db
          .select('PRAGMA compile_options')
          .rows
          .map((row) => row.single);
      expect(options, contains('THREADSAFE=1'));
      expect(options, isNot(contains('ENABLE_BATCH_ATOMIC_WRITE')));
    });

    test('answers a pragma it does not know with no rows at all', () {
      final db = sqlite3.openInMemory();
      addTearDown(db.close);

      expect(db.select('PRAGMA glitch_absent_pragma').rows, isEmpty);
    });
  });

  test('a keyed database cannot be read without the key', () {
    final dir = Directory.systemTemp.createTempSync('glitch_db_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}${Platform.pathSeparator}encrypted.db';

    final written =
        sqlite3.open(path)
          ..execute("PRAGMA key = 'correct-horse-battery-staple'")
          ..execute('CREATE TABLE secrets (link TEXT NOT NULL) STRICT')
          ..execute('INSERT INTO secrets (link) VALUES (?)', [
            'vless://secret',
          ]);
    written.close();

    // Windows keeps the temp dir locked until every handle is closed, so this
    // one has to be closed even though the query throws.
    final unkeyed = sqlite3.open(path);
    try {
      expect(
        () => unkeyed.select('SELECT link FROM secrets'),
        throwsA(isA<SqliteException>()),
      );
    } finally {
      unkeyed.close();
    }

    final bytes = File(path).readAsBytesSync();
    expect(_containsSublist(bytes, 'vless://secret'.codeUnits), isFalse);
    expect(_containsSublist(bytes, 'SQLite format 3'.codeUnits), isFalse);

    final reopened = sqlite3.open(path)
      ..execute("PRAGMA key = 'correct-horse-battery-staple'");
    addTearDown(reopened.close);
    expect(
      reopened.select('SELECT link FROM secrets').single['link'],
      'vless://secret',
    );
  });

  for (final (name, fixture, setup) in [
    (
      'an installed copy',
      'keyed_by_2_3_6.db',
      encryptedDatabaseSetup('test-key'),
    ),
    ('a portable copy', 'portable_by_2_3_6.db', requireCipher),
  ]) {
    test('a database $name made with ciphers 2.3.6 opens and is written', () {
      final dir = Directory.systemTemp.createTempSync('glitch_db_fixture');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}${Platform.pathSeparator}glitch.db';
      File('test/data/db/fixtures/$fixture').copySync(path);

      final first = sqlite3.open(path);
      addTearDown(first.close);
      setup(first);
      final second = sqlite3.open(path);
      addTearDown(second.close);
      setup(second);

      expect(
        first.select('SELECT value FROM kept').single['value'],
        'made by 2.3.6',
      );
      first.execute("UPDATE kept SET value = 'written since'");
      expect(
        second.select('SELECT value FROM kept').single['value'],
        'written since',
      );
      expect(second.select('PRAGMA integrity_check').rows.single.single, 'ok');
    });
  }

  test('the setup the app opens with leaves no link in the file', () async {
    final dir = Directory.systemTemp.createTempSync('glitch_db_setup');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}${Platform.pathSeparator}glitch.db');
    const link = 'vless://11111111-2222-3333-4444-555555555555@example.com:443';

    final db = AppDatabase(
      NativeDatabase(file, setup: encryptedDatabaseSetup('test-key')),
    );
    final provider = await db.select(db.providers).getSingle();
    await db
        .into(db.servers)
        .insert(
          ServersCompanion.insert(
            providerId: provider.id,
            rawLink: link,
            protocol: ServerProtocol.vless,
            name: 'Node',
            host: 'example.com',
            port: 443,
            addedAt: DateTime.utc(2026, 8, 2),
          ),
        );
    await db.close();

    final bytes = file.readAsBytesSync();
    expect(_containsSublist(bytes, link.codeUnits), isFalse);
    expect(_containsSublist(bytes, 'SQLite format 3'.codeUnits), isFalse);
  });
}

bool _containsSublist(List<int> haystack, List<int> needle) {
  if (needle.isEmpty || needle.length > haystack.length) return false;
  outer:
  for (var i = 0; i <= haystack.length - needle.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) continue outer;
    }
    return true;
  }
  return false;
}
