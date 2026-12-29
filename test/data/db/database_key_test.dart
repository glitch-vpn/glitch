// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:glitch/data/db/key_protection.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import 'fake_key_protection.dart';

class _ProtectionNotAsked extends Fake implements KeyProtection {}

class _FolderAt extends AppFolders {
  const _FolderAt(this.directory);

  final Directory directory;

  @override
  Future<Directory> supportDirectory() async => directory;
}

/// One engine's start, in an isolate of its own: the key, then the database.
Future<String> _startEngineIn(String folder) => Isolate.run(() async {
  final database = File(p.join(folder, 'glitch.db'));
  final key = await DatabaseKey(FakeKeyProtection()).obtain(database: database);
  database.createSync();
  return key;
});

final _keystoreFailure = PlatformException(code: 'UnrecoverableKeyException');

/// What each platform's protection throws when the system refuses.
final _platformFailures = <String, Object>{
  'Windows': const KeyProtectionFailure('CryptUnprotectData 2148073483'),
  'Android': _keystoreFailure,
};

/// Seals as [FakeKeyProtection] does, but opens to another key.
class _OpensToAnotherKey extends FakeKeyProtection {
  @override
  Future<Uint8List> open(Uint8List sealed) async => utf8.encode('QUJD');
}

/// The first sealing never answers.
class _HangsOnce extends FakeKeyProtection {
  final hung = Completer<void>();

  @override
  Future<Uint8List> seal(Uint8List plain) {
    if (hung.isCompleted) return super.seal(plain);
    hung.complete();
    return Completer<Uint8List>().future;
  }
}

/// Refuses with an error that quotes the key it was given to seal.
class _QuotesWhatItSeals extends FakeKeyProtection {
  String? quoted;

  @override
  Future<Uint8List> seal(Uint8List plain) async =>
      throw FormatException('cannot seal ${quoted = utf8.decode(plain)}');
}

/// A file that does not read back as it was written.
class _TornFile extends Fake implements File {
  _TornFile(this.file);

  final File file;

  @override
  String get path => file.path;

  @override
  Future<File> writeAsBytes(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    await file.writeAsBytes(bytes, mode: mode, flush: flush);
    return this;
  }

  @override
  Future<Uint8List> readAsBytes() async =>
      Uint8List.sublistView(await file.readAsBytes(), 1);
}

/// A database that another engine makes, key first, just as it is looked for.
class _ArrivingDatabase extends Fake implements File {
  _ArrivingDatabase(this.file, this.arrive);

  final File file;
  final Future<void> Function() arrive;

  @override
  Directory get parent => file.parent;

  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) async {
    await arrive();
    return file.open(mode: mode);
  }
}

String _unusedDrive() => 'QRSTUVWXYZ'
    .split('')
    .firstWhere((letter) => !Directory('$letter:\\').existsSync());

final _isUnavailable = throwsA(isA<DatabaseKeyUnavailable>());

void main() {
  late Directory folder;
  late File database;
  late File keyFile;
  late FakeKeyProtection protection;
  late DatabaseKey key;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('glitch_database_key');
    database = File(p.join(folder.path, 'glitch.db'));
    keyFile = File(p.join(folder.path, 'database_key', 'sealed'));
    protection = FakeKeyProtection();
    key = DatabaseKey(protection);
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Set<String> fileNames() => {
    for (final entry in folder.listSync()) p.basename(entry.path),
  };

  test('an installed copy makes the key once, sealed beside it', () async {
    final made = await key.obtain(database: database);

    expect(base64.decode(made), hasLength(32));
    expect(latin1.decode(keyFile.readAsBytesSync()), isNot(contains(made)));
    expect(fileNames(), {'database_key'});
    database.createSync();
    expect(await key.obtain(database: database), made);
    expect(protection.seals, 1);
  });

  Matcher unavailable(String reason) => throwsA(
    isA<DatabaseKeyUnavailable>().having(
      (failure) => failure.reason,
      'reason',
      reason,
    ),
  );

  test('a database that comes while a key is sealed stops it', () async {
    protection.whileSealing = database.createSync;

    await expectLater(key.obtain(database: database), unavailable('missing'));

    expect(fileNames(), {'glitch.db'});
  });

  test('a database another engine makes during the sealing opens', () async {
    String? theirs;
    protection.whileSealing = () {
      theirs = base64.encode(List.filled(32, 1));
      keyFile
        ..createSync(recursive: true)
        ..writeAsBytesSync([for (final byte in theirs!.codeUnits) byte ^ 0xff]);
      database.createSync();
    };

    expect(await key.obtain(database: database), theirs);
  });

  test('a key and database that come during the first looks open', () async {
    late String theirs;
    final arriving = _ArrivingDatabase(database, () async {
      theirs = await key.obtain(database: database);
      database.createSync();
    });

    final found = await key.obtain(database: arriving);

    expect(found, theirs);
  });

  test('a sealed key that opens to another one is not written', () async {
    await expectLater(
      DatabaseKey(_OpensToAnotherKey()).obtain(database: database),
      unavailable('read back'),
    );

    expect(fileNames(), isEmpty);
  });

  test('a key file that reads back differently is not published', () async {
    await IOOverrides.runZoned(
      () =>
          expectLater(key.obtain(database: database), unavailable('read back')),
      createFile: (path) {
        final file = Zone.root.run(() => File(path));
        return path.contains('database_key.part') ? _TornFile(file) : file;
      },
    );

    expect(fileNames(), isEmpty);
  });

  test('a Retry gets its key while the first call still hangs', () async {
    final protection = _HangsOnce();
    final hanging = DatabaseKey(protection);
    unawaited(hanging.obtain(database: database));
    await protection.hung.future;

    final made = await hanging.obtain(database: database);

    expect(base64.decode(made), hasLength(32));
  });

  test("a refusal's own text is quoted nowhere", () async {
    final printed = <String>[];
    final originalPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add('$message');
    addTearDown(() => debugPrint = originalPrint);
    Future<Object> failureOf(DatabaseKey asked) async {
      try {
        await asked.obtain(database: database);
      } on Object catch (error, stackTrace) {
        reportReadFailure(error, stackTrace);
        return error;
      }
      fail('the key was not refused');
    }

    final quoting = _QuotesWhatItSeals();
    final sealing = await failureOf(DatabaseKey(quoting));
    final made = await key.obtain(database: database);
    final content = latin1.decode(keyFile.readAsBytesSync());
    protection.openFailure = FormatException('cannot open $made $content');
    final opening = await failureOf(key);

    for (final text in ['$sealing', '$opening', printed.join()]) {
      for (final secret in [quoting.quoted!, made, content]) {
        expect(text, isNot(contains(secret)));
      }
    }
    expect(printed, hasLength(2));
  });

  test('a missing key is not replaced while a database is there', () async {
    database.writeAsBytesSync([1, 2, 3]);

    await expectLater(key.obtain(database: database), _isUnavailable);

    expect(fileNames(), {'glitch.db'});
    expect(database.readAsBytesSync(), [1, 2, 3]);
  });

  for (final MapEntry(key: platform, value: failure)
      in _platformFailures.entries) {
    group('on $platform', () {
      test('a key that fails to open once opens the next time', () async {
        final made = await key.obtain(database: database);
        final sealed = keyFile.readAsBytesSync();
        // Without a database too: the key file alone forbids a new key.
        protection.openFailure = failure;

        await expectLater(key.obtain(database: database), _isUnavailable);
        await expectLater(key.obtain(database: database), _isUnavailable);
        expect(keyFile.readAsBytesSync(), sealed);
        expect(fileNames(), {'database_key'});
        expect(protection.seals, 1);

        protection.openFailure = null;
        expect(await key.obtain(database: database), made);
      });

      test('a new key that cannot be sealed is not used', () async {
        protection.sealFailure = failure;

        await expectLater(key.obtain(database: database), _isUnavailable);

        expect(fileNames(), isEmpty);
      });
    });
  }

  test('engines that start at once agree on one key', () async {
    for (var round = 0; round < 5; round++) {
      final start = Directory(p.join(folder.path, '$round'))..createSync();

      final keys = await Future.wait([
        for (var engine = 0; engine < 4; engine++) _startEngineIn(start.path),
      ]);

      expect(keys.toSet(), hasLength(1));
      expect(
        start.listSync().map((entry) => p.basename(entry.path)),
        unorderedEquals(['database_key', 'glitch.db']),
      );
    }
  });

  for (final (what, content) in [
    ('text that is no key', utf8.encode("made up'; not a key")),
    ('bytes that are no text', [...ascii.encode('made up'), 0xff]),
  ]) {
    test('a sealed file with $what is quoted nowhere', () async {
      final sealed = await protection.seal(Uint8List.fromList(content));
      keyFile
        ..createSync(recursive: true)
        ..writeAsBytesSync(sealed);
      final printed = <String>[];
      final originalPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add('$message');
      addTearDown(() => debugPrint = originalPrint);

      Object? failure;
      try {
        await key.obtain(database: database);
      } on Object catch (error, stackTrace) {
        failure = error;
        reportReadFailure(error, stackTrace);
      }

      expect(failure, isA<DatabaseKeyUnavailable>());
      expect('$failure', isNot(contains('made up')));
      expect(printed, isNotEmpty);
      expect(printed.join(), isNot(contains('made up')));
      expect(keyFile.readAsBytesSync(), sealed);
    });
  }

  test('an empty folder does not stop the first writing', () async {
    keyFile.parent.createSync();

    final made = await key.obtain(database: database);

    expect(keyFile.existsSync(), isTrue);
    expect(fileNames(), {'database_key'});
    expect(await key.obtain(database: database), made);
  });

  test(
    'a folder that cannot be reached is never taken for a new copy',
    () async {
      final unreachable = [
        p.join(folder.path, 'not there'),
        if (Platform.isWindows) ...[
          r'\\localhost\glitch_no_such_share',
          '${_unusedDrive()}:\\Glitch',
        ],
      ];
      for (final path in unreachable) {
        await expectLater(
          key.obtain(database: File(p.join(path, 'glitch.db'))),
          throwsA(
            isA<DatabaseKeyUnavailable>().having(
              (failure) => failure.reason,
              'reason',
              startsWith('file '),
            ),
          ),
          reason: path,
        );
      }
      expect(protection.seals, 0);
    },
  );

  test(
    'a key file that cannot be read is not taken for a missing one',
    () async {
      Directory(keyFile.path).createSync(recursive: true);

      await expectLater(key.obtain(database: database), _isUnavailable);

      expect(protection.seals, 0);
    },
  );

  test('Retry opens the database a failed read left locked', () async {
    AppDatabase open() => AppDatabase(
      openEncryptedDatabase(
        folders: _FolderAt(folder),
        keyProtection: protection,
      ),
    );
    Future<String> firstProvider(AppDatabase opened) async =>
        (await opened.select(opened.providers).getSingle()).name;
    final first = open();
    await firstProvider(first);
    await first.close();
    final content = database.readAsBytesSync();

    protection.openFailure = _keystoreFailure;
    final locked = open();
    await expectLater(firstProvider(locked), _isUnavailable);
    await locked.close().catchError((_) {});
    expect(database.readAsBytesSync(), content);

    protection.openFailure = null;
    final retried = open();
    expect(await firstProvider(retried), manualProviderDefaultName);
    await retried.close();
  });

  test(
    'a portable copy creates and reopens its database with no key',
    () async {
      final created = AppDatabase(
        openEncryptedDatabase(
          folders: AppFolders(portableDataDirectory: folder),
          keyProtection: _ProtectionNotAsked(),
        ),
      );
      try {
        await created.select(created.providers).getSingle();
        expect(
          (await created.customSelect('PRAGMA secure_delete').getSingle())
              .read<int>('secure_delete'),
          1,
        );
      } finally {
        await created.close();
      }

      expect(database.existsSync(), isTrue);
      expect(keyFile.existsSync(), isFalse);
      expect(
        database.readAsBytesSync().sublist(0, 15),
        'SQLite format 3'.codeUnits,
      );

      final plain = sqlite3.open(database.path);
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
          keyProtection: _ProtectionNotAsked(),
        ),
      );
      try {
        expect(
          (await reopened.customSelect('PRAGMA secure_delete').getSingle())
              .read<int>('secure_delete'),
          1,
        );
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
