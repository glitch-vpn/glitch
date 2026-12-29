// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:database_key/database_key.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/utils/platform_channels.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/key_protection.dart';
import 'package:glitch/data/net/retry_holds.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:path/path.dart' as p;

import 'fake_key_protection.dart';

class _Folders extends AppFolders {
  const _Folders(this.directory);
  final Directory directory;

  @override
  Future<Directory> supportDirectory() async => directory;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory folder;
  late File database;
  late File sealed;
  late FakeKeyProtection protection;

  File file(String name) => File(p.join(folder.path, name));
  AppDatabase open([KeyProtection? using]) => AppDatabase(
    openEncryptedDatabase(
      folders: _Folders(folder),
      keyProtection: using ?? protection,
    ),
  );

  Future<StoreKeyUnavailable> failure([KeyProtection? using]) async {
    final store = open(using);
    try {
      await guardedRead(() => store.select(store.providers).get());
      fail('Expected the store to stay closed');
    } on StoreKeyUnavailable catch (error) {
      return error;
    } finally {
      await store.close().catchError((_) {});
    }
  }

  setUp(() {
    folder = Directory.systemTemp.createTempSync('glitch_locked_store');
    database = file('glitch.db')..writeAsStringSync('saved');
    sealed = file(p.join('database_key', 'sealed'));
    protection = FakeKeyProtection();
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(databaseKeyChannel, null);
    messenger.setMockMethodCallHandler(noticesChannel, null);
    folder.deleteSync(recursive: true);
  });

  test(
    'a missing key keeps every file until Delete data, then opens a fresh store',
    () async {
      final sides = [
        'glitch.db-wal',
        'glitch.db-shm',
        'glitch.db-journal',
        RetryHolds.fileName,
      ];
      for (final name in sides) {
        file(name).createSync();
      }
      final part = file(p.join('database_key.partABC123', 'sealed'))
        ..createSync(recursive: true);
      final unrelated = file('glitch.db.backup')..createSync();
      final lost = await failure();
      expect(lost.reset, isNotNull);
      expect(lost.windowsPassword, isFalse);
      expect(database.readAsStringSync(), 'saved');
      expect(await lost.reset!(), isTrue);
      expect(database.existsSync(), isFalse);
      expect(part.existsSync(), isFalse);
      expect(sides.where((name) => file(name).existsSync()), isEmpty);
      expect(unrelated.existsSync(), isTrue);
      final fresh = open();
      addTearDown(fresh.close);
      expect(
        (await fresh.select(fresh.providers).getSingle()).name,
        manualProviderDefaultName,
      );
    },
  );

  test('an unavailable lock file does not prevent a working open', () async {
    database.deleteSync();
    Directory(file('glitch.db.lock').path).createSync();
    final store = open();
    addTearDown(store.close);
    expect(await store.select(store.providers).get(), isNotEmpty);
  });

  test(
    'a refused Windows account offers recovery and allows confirmed deletion',
    () async {
      sealed.createSync(recursive: true);
      protection.openFailure = const KeyProtectionFailure(
        'CryptUnprotectData 2148073483',
      );
      final lost = await failure();
      expect(lost.windowsPassword, isTrue);
      expect(lost.reset, isNotNull);
      protection.openFailure = const KeyProtectionFailure(
        'CryptUnprotectData 13',
      );
      expect(await lost.reset!(), isFalse);
      expect(database.existsSync(), isTrue);
      protection.openFailure = const KeyProtectionFailure(
        'CryptUnprotectData 2148073483',
      );
      await lost.reset!();
      expect(database.existsSync(), isFalse);
    },
  );

  test(
    'a Windows refusal of the data offers reset, a temporary failure does not',
    () async {
      sealed.createSync(recursive: true);
      protection.openFailure = const KeyProtectionFailure(
        'CryptUnprotectData 13',
      );
      final lost = await failure();
      expect(lost.windowsPassword, isFalse);
      expect(lost.reset, isNotNull);
      for (final failureCode in ['CryptUnprotectData 5', 'unknown']) {
        protection.openFailure = KeyProtectionFailure(failureCode);
        expect((await failure()).reset, isNull);
      }
      expect(sealed.existsSync(), isTrue);
    },
  );

  test(
    'an interrupted side file delete leaves a locked store for another press',
    () async {
      sealed.createSync(recursive: true);
      protection.openFailure = const KeyProtectionFailure(
        'CryptUnprotectData 13',
      );
      final obstruction = Directory(file('glitch.db-shm').path)..createSync();
      final lost = await failure();
      expect(lost.reset, isNotNull);
      await lost.reset!();
      expect(sealed.existsSync(), isFalse);
      expect(database.existsSync(), isTrue);
      obstruction.deleteSync();
      await (await failure()).reset!();
      expect(database.existsSync(), isFalse);
    },
  );

  test('restoring access before confirmation saves the data', () async {
    sealed.createSync(recursive: true);
    sealed.writeAsBytesSync(
      await protection.seal(Uint8List.fromList('QUJD'.codeUnits)),
    );
    protection.openFailure = const KeyProtectionFailure(
      'CryptUnprotectData 2148073483',
    );
    final lost = await failure();
    expect(lost.reset, isNotNull);
    protection.openFailure = null;
    expect(await lost.reset!(), isFalse);
    expect(database.readAsStringSync(), 'saved');
    expect(sealed.existsSync(), isTrue);
  });

  test(
    'a confirmation cannot follow a different locked database to the same path',
    () async {
      database.setLastModifiedSync(DateTime.utc(2020));
      final lost = await failure();
      expect(lost.reset, isNotNull);
      database.writeAsStringSync('other');
      expect(await lost.reset!(), isFalse);
      expect(database.readAsStringSync(), 'other');
    },
  );

  test('a second engine holding the store prevents deletion', () async {
    database.deleteSync();
    final first = open();
    await first.select(first.providers).get();
    sealed.deleteSync();
    try {
      final lost = await failure();
      expect(lost.reset, isNotNull);
      expect(await lost.reset!(), isFalse);
      expect(database.existsSync(), isTrue);
    } finally {
      await first.close();
    }
  });

  for (final interrupted in ['aliases', 'forget', 'forgetStore']) {
    test('Android deletes the store even when $interrupted fails', () async {
      sealed.createSync(recursive: true);
      var reason = 'MissingSealingKey';
      final calls = <String>[];
      messenger.setMockMethodCallHandler(databaseKeyChannel, (call) async {
        if (call.method == 'open') throw PlatformException(code: reason);
        calls.add(call.method);
        if (call.method == interrupted) throw PlatformException(code: 'busy');
        if (call.method == 'aliases') return ['made-up'];
        return null;
      });
      messenger.setMockMethodCallHandler(noticesChannel, (call) async {
        calls.add(call.method);
        if (call.method == interrupted) throw PlatformException(code: 'busy');
        return null;
      });
      const android = AndroidKeyProtection();
      final lost = await failure(android);
      expect(lost.reset, isNotNull);
      expect(lost.windowsPassword, isFalse);
      reason = 'UnrecoverableKeyException';
      expect((await failure(android)).reset, isNull);
      reason = 'MissingSealingKey';
      expect(await lost.reset!(), isTrue);
      expect(
        calls,
        containsAll([
          'forgetStore',
          'aliases',
          if (interrupted != 'aliases') 'forget',
        ]),
      );
      expect(database.existsSync(), isFalse);
      expect(sealed.existsSync(), isFalse);
    });
  }
}
