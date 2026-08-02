import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// A plain SQLite build makes `PRAGMA key` a silent no-op, so losing the
/// sqlite3mc setting in pubspec.yaml would disable encryption undetectably.
void main() {
  test('sqlite3 is built with encryption support', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);

    final version = db.select('SELECT sqlite3mc_version() AS v').single['v'];
    expect(version, isA<String>());
    expect(version as String, isNotEmpty);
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
