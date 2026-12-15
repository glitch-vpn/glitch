// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sqlite3/sqlite3.dart';

class _SupportDirectory extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _SupportDirectory(this.path);

  final String path;

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

/// A keystore that answers after [delay], as a first read on a slow device
/// does.
class _SlowStorage extends Fake implements FlutterSecureStorage {
  _SlowStorage(this.delay);

  final Duration delay;
  final values = <String, String>{};

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    await Future<void>.delayed(delay);
    return values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    values[key] = value!;
  }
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
  /// [keystoreDelay] and returns what it failed with, or null.
  Object? firstQueryFailure(Duration keystoreDelay) {
    Object? failure;
    var settled = false;
    fakeAsync((async) {
      final db = AppDatabase(
        openEncryptedDatabase(storage: _SlowStorage(keystoreDelay)),
      );
      db
          .select(db.providers)
          .get()
          .then<void>((_) {}, onError: (Object error) => failure = error)
          .whenComplete(() => settled = true);
      async.elapse(keystoreDelay + const Duration(seconds: 1));
      async.flushMicrotasks();
    });
    expect(settled, isTrue);
    return failure;
  }

  test('a keystore slower than 10 s still opens the store', () {
    expect(firstQueryFailure(const Duration(seconds: 15)), isNull);
  });

  test('a keystore that never answers ends in DatabaseKeyUnavailable', () {
    expect(
      firstQueryFailure(databaseKeyReadTimeout * 2),
      isA<DatabaseKeyUnavailable>(),
    );
  });

  test(
    'an installed copy opens its database with the key from secure storage',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = FlutterSecureStorage();
      final database = AppDatabase(openEncryptedDatabase(storage: storage));
      try {
        await database.select(database.providers).getSingle();
      } finally {
        await database.close();
      }

      final key = await storage.read(key: 'glitch_database_key');
      expect(base64.decode(key!), hasLength(32));
      final databaseFile = File(p.join(dir.path, 'glitch.db'));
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
    },
  );
}
