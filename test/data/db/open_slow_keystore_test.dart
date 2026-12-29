// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sqlite3/sqlite3.dart';

import 'fake_key_protection.dart';

class _SupportDirectory extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _SupportDirectory(this.path);

  final String path;

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

void main() {
  late Directory dir;
  late PathProviderPlatform originalPlatform;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('glitch_slow_keystore');
    originalPlatform = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _SupportDirectory(dir.path);
  });

  tearDown(() {
    PathProviderPlatform.instance = originalPlatform;
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  });

  /// Runs the first query against a store whose keystore answers after
  /// [keystoreDelay] and returns what it failed with, or null. The files are
  /// real, so real time passes while they are read and the fake clock moves
  /// only to the timers the keystore's calls leave.
  Future<Object?> firstQueryFailure(Duration keystoreDelay) async {
    Object? failure;
    var settled = false;
    final clock = FakeAsync();
    clock.run((_) {
      final db = AppDatabase(
        openEncryptedDatabase(
          keyProtection: FakeKeyProtection(delay: keystoreDelay),
        ),
      );
      db
          .select(db.providers)
          .get()
          .then<void>((_) {}, onError: (Object error) => failure = error)
          .whenComplete(() => settled = true);
    });
    while (!settled) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
      clock.flushMicrotasks();
      final waits = [
        for (final timer in clock.pendingTimers)
          if (timer.duration != databaseKeyReadTimeout) timer.duration,
      ];
      if (waits.isNotEmpty) clock.elapse(waits.first);
    }
    return failure;
  }

  test('a keystore slower than 10 s still opens the store', () async {
    expect(await firstQueryFailure(const Duration(seconds: 15)), isNull);
  });

  test('sealing and checking a new key share one timeout', () async {
    expect(
      await firstQueryFailure(const Duration(seconds: 35)),
      isA<DatabaseKeyUnavailable>().having(
        (error) => error.reason,
        'reason',
        'timeout',
      ),
    );
    expect(
      File(p.join(dir.path, 'database_key', 'sealed')).existsSync(),
      isFalse,
    );
  });

  test('a keystore that never answers names the timeout', () async {
    expect(
      await firstQueryFailure(databaseKeyReadTimeout * 2),
      isA<DatabaseKeyUnavailable>().having(
        (failure) => failure.reason,
        'reason',
        'timeout',
      ),
    );
  });

  test('an installed copy opens its database with the sealed key', () async {
    final protection = FakeKeyProtection();
    final database = AppDatabase(
      openEncryptedDatabase(keyProtection: protection),
    );
    try {
      await database.select(database.providers).getSingle();
    } finally {
      await database.close();
    }

    final databaseFile = File(p.join(dir.path, 'glitch.db'));
    final key = await DatabaseKey(protection).obtain(database: databaseFile);
    expect(base64.decode(key), hasLength(32));
    expect(
      databaseFile.readAsBytesSync().sublist(0, 15),
      isNot('SQLite format 3'.codeUnits),
    );

    final locked = sqlite3.open(databaseFile.path);
    try {
      expect(
        () => locked.select('SELECT name FROM providers'),
        throwsA(isA<SqliteException>()),
      );
    } finally {
      locked.close();
    }

    final opened = sqlite3.open(databaseFile.path)
      ..execute("PRAGMA key = '$key'");
    try {
      expect(
        opened.select('SELECT name FROM providers').single['name'],
        manualProviderDefaultName,
      );
    } finally {
      opened.close();
    }
  });
}
