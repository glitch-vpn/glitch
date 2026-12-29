// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/key_protection.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import 'fake_key_protection.dart';

const _pageBytes = 4096;

class _InstalledFolders extends AppFolders {
  const _InstalledFolders(this.directory);
  final Directory directory;

  @override
  Future<Directory> supportDirectory() async => directory;
}

void main() {
  late Directory folder;
  late File database;
  late File sealed;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('glitch_damaged_store');
    database = File(p.join(folder.path, 'glitch.db'));
    sealed = File(p.join(folder.path, 'database_key', 'sealed'));
  });
  tearDown(() => folder.deleteSync(recursive: true));

  AppDatabase open({bool portable = false, KeyProtection? protection}) =>
      AppDatabase(
        openEncryptedDatabase(
          folders:
              portable
                  ? AppFolders(portableDataDirectory: folder)
                  : _InstalledFolders(folder),
          keyProtection: protection ?? FakeKeyProtection(),
        ),
      );

  Future<void> readSettingsAndServers(AppDatabase store) =>
      guardedRead(() async {
        await store.select(store.appSettings).get();
        await store.select(store.servers).get();
      });

  /// Makes a store and gives the first page of [table].
  Future<int> makeStore({bool portable = false, String? table}) async {
    final store = open(portable: portable);
    await readSettingsAndServers(store);
    var page = 1;
    if (table != null) {
      final row =
          await store
              .customSelect(
                "SELECT rootpage FROM sqlite_master WHERE name = '$table'",
              )
              .getSingle();
      page = row.read<int>('rootpage');
    }
    await store.close();
    return page;
  }

  void overwrite(int offset, int length) {
    final file = database.openSync(mode: FileMode.append);
    try {
      file
        ..setPositionSync(offset)
        ..writeFromSync(List.filled(length, 0x5a));
    } finally {
      file.closeSync();
    }
  }

  /// The store stays open, as it does under the app, until the test ends.
  Future<StoreFailure> failureOf(AppDatabase store) async {
    addTearDown(() => store.close().catchError((_) {}));
    try {
      await readSettingsAndServers(store);
    } on StoreFailure catch (failure) {
      return failure;
    }
    fail('Expected a read to fail');
  }

  Map<String, List<int>> bytes() => {
    for (final file in folder.listSync(recursive: true).whereType<File>())
      if (!file.path.endsWith('.lock')) file.path: file.readAsBytesSync(),
  };

  Matcher offersStartOver() =>
      isA<StoreUnreadable>().having((it) => it.reset, 'reset', isNotNull);
  Matcher offersTryAgainAlone() =>
      isA<StoreUnreadable>().having((it) => it.reset, 'reset', isNull);

  for (final portable in [false, true]) {
    final copy = portable ? 'a portable copy' : 'an installed copy';
    for (final (damage, table) in [
      ('the header', null),
      ('the settings', 'app_settings'),
      ('the servers', 'servers'),
    ]) {
      test('$copy with $damage damaged can start over', () async {
        final page = await makeStore(portable: portable, table: table);
        overwrite((page - 1) * _pageBytes, table == null ? 100 : _pageBytes);
        final journal = File('${database.path}-shm')..createSync();
        final unrelated = File(p.join(folder.path, 'glitch.db.backup'))
          ..createSync();
        final before = bytes();

        final failure = await failureOf(open(portable: portable));
        expect(failure, offersStartOver());
        expect(bytes(), before);

        expect(await (failure as StoreUnreadable).reset!(), isTrue);
        expect(database.existsSync(), isFalse);
        expect(sealed.existsSync(), isFalse);
        expect(journal.existsSync(), isFalse);
        expect(unrelated.existsSync(), isTrue);

        final fresh = open(portable: portable);
        addTearDown(fresh.close);
        await readSettingsAndServers(fresh);
      });
    }

    test('$copy with the notices damaged opens with its servers', () async {
      final page = await makeStore(portable: portable, table: 'notices');
      overwrite((page - 1) * _pageBytes, _pageBytes);
      final store = open(portable: portable);
      addTearDown(store.close);
      await readSettingsAndServers(store);
      expect(
        (await store.select(store.providers).getSingle()).name,
        manualProviderDefaultName,
      );
    });

    test('$copy that reads again under the question is kept', () async {
      final page = await makeStore(portable: portable, table: 'servers');
      final whole = database.readAsBytesSync();
      overwrite((page - 1) * _pageBytes, _pageBytes);
      final modified = DateTime.utc(2020);
      database.setLastModifiedSync(modified);
      final failure = await failureOf(open(portable: portable));

      database
        ..writeAsBytesSync(whole)
        ..setLastModifiedSync(modified);
      final before = bytes();
      expect(await (failure as StoreUnreadable).reset!(), isFalse);
      expect(bytes(), before);
    });

    test('$copy put back under the question is kept', () async {
      final page = await makeStore(portable: portable, table: 'servers');
      final backup = open(portable: portable);
      await backup.customStatement("UPDATE providers SET name = 'Put back'");
      await backup.close();
      final whole = database.readAsBytesSync();
      overwrite((page - 1) * _pageBytes, _pageBytes);
      database.setLastModifiedSync(DateTime.utc(2020));
      final failure = await failureOf(open(portable: portable));

      database.writeAsBytesSync(whole);
      final before = bytes();
      expect(await (failure as StoreUnreadable).reset!(), isFalse);
      expect(bytes(), before);
    });

    test(
      '$copy the app still writes to starts over at the first press',
      () async {
        final page = await makeStore(portable: portable, table: 'servers');
        overwrite((page - 1) * _pageBytes, _pageBytes);
        database.setLastModifiedSync(DateTime.utc(2020));
        final store = open(portable: portable);
        final failure = await failureOf(store);

        await store.customStatement(
          'UPDATE app_settings SET first_run_done = 1',
        );
        expect(await (failure as StoreUnreadable).reset!(), isTrue);
        expect(database.existsSync(), isFalse);
      },
    );

    test('$copy taken away under the question is not made anew', () async {
      final page = await makeStore(portable: portable, table: 'servers');
      overwrite((page - 1) * _pageBytes, _pageBytes);
      final store = open(portable: portable);
      final failure = await failureOf(store);
      await store.close();
      database.deleteSync();
      final before = bytes();
      expect(await (failure as StoreUnreadable).reset!(), isFalse);
      expect(bytes(), before);
    });

    test('$copy that another process holds is kept', () async {
      final page = await makeStore(portable: portable, table: 'servers');
      overwrite((page - 1) * _pageBytes, _pageBytes);
      final other = open(portable: portable);
      addTearDown(other.close);
      await other.select(other.appSettings).get();
      final failure = await failureOf(open(portable: portable));
      final before = bytes();
      expect(await (failure as StoreUnreadable).reset!(), isFalse);
      expect(bytes(), before);
    });

    test('$copy that is busy offers Try again alone', () async {
      await makeStore(portable: portable);
      final other = sqlite3.open(database.path);
      addTearDown(other.close);
      if (!portable) {
        final key = await FakeKeyProtection().open(sealed.readAsBytesSync());
        other.execute("PRAGMA key = '${String.fromCharCodes(key)}'");
      }
      other.execute('BEGIN EXCLUSIVE');
      expect(await failureOf(open(portable: portable)), offersTryAgainAlone());
    });

    test('$copy that cannot be written offers Try again alone', () async {
      await makeStore(portable: portable);
      void allowWrites(bool allowed) =>
          Platform.isWindows
              ? Process.runSync('attrib', [
                allowed ? '-R' : '+R',
                database.path,
              ])
              : Process.runSync('chmod', [
                allowed ? '644' : '444',
                database.path,
              ]);
      allowWrites(false);
      addTearDown(() => allowWrites(true));
      expect(await failureOf(open(portable: portable)), offersTryAgainAlone());
    });
  }

  test('a file that cannot be opened offers Try again alone', () async {
    database.createSync();
    database.deleteSync();
    Directory(database.path).createSync();
    expect(await failureOf(open(portable: true)), offersTryAgainAlone());
  });

  test('a key that is not the store\'s can start over', () async {
    await makeStore();
    final other = await FakeKeyProtection().seal(
      Uint8List.fromList('QUJD'.codeUnits),
    );
    final own = sealed.readAsBytesSync();
    sealed.writeAsBytesSync(other);
    final failure = await failureOf(open());
    expect(failure, offersStartOver());

    sealed.writeAsBytesSync(own);
    final before = bytes();
    expect(await (failure as StoreUnreadable).reset!(), isFalse);
    expect(bytes(), before);
  });

  for (final kept in [0, 20, 120]) {
    test(
      'a key file cut to $kept bytes offers Try again and Start over',
      () async {
        const protection = WindowsKeyProtection();
        final store = open(protection: protection);
        await readSettingsAndServers(store);
        await store.close();
        final whole = sealed.readAsBytesSync();
        sealed.writeAsBytesSync(whole.sublist(0, kept));

        final failure = await failureOf(open(protection: protection));
        expect(
          failure,
          isA<StoreKeyUnavailable>()
              .having((it) => it.reset, 'reset', isNotNull)
              .having((it) => it.canReturn, 'canReturn', isTrue)
              .having((it) => it.windowsPassword, 'windowsPassword', isFalse),
        );
        final reset = (failure as StoreKeyUnavailable).reset!;

        sealed.writeAsBytesSync(whole);
        final before = bytes();
        expect(await reset(), isFalse);
        expect(bytes(), before);

        sealed.writeAsBytesSync(whole.sublist(0, kept));
        expect(await reset(), isTrue);
        expect(database.existsSync(), isFalse);
      },
      skip: Platform.isWindows ? false : 'DPAPI is Windows only',
    );
  }
}
