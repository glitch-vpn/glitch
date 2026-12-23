// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:database_key/database_key.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:glitch/data/db/key_protection.dart';
import 'package:path/path.dart' as p;

const _madeUpKey = 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=';

void main() {
  late Directory directory;
  late File database;
  late File keyFile;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('glitch_key_protection');
    database = File(p.join(directory.path, 'glitch.db'));
    keyFile = File(p.join(directory.path, 'database_key', 'sealed'));
  });
  tearDown(() => directory.deleteSync(recursive: true));

  group('Windows', () {
    const protection = WindowsKeyProtection();
    test('opens what it sealed', () async {
      final sealed = await protection.seal(utf8.encode(_madeUpKey));

      expect(latin1.decode(sealed), isNot(contains(_madeUpKey)));
      expect(utf8.decode(await protection.open(sealed)), _madeUpKey);
    });

    test('keeps the key an installed copy made', () async {
      const key = DatabaseKey(protection);

      final made = await key.obtain(database: database);
      database.createSync();

      expect(await key.obtain(database: database), made);
    });

    test('leaves a sealed key DPAPI refuses as it is', () async {
      keyFile
        ..createSync(recursive: true)
        ..writeAsBytesSync([1, 2, 3]);

      await expectLater(
        const DatabaseKey(protection).obtain(database: database),
        throwsA(
          isA<DatabaseKeyUnavailable>().having(
            (failure) => failure.reason,
            'reason',
            startsWith('CryptUnprotectData '),
          ),
        ),
      );

      expect(keyFile.readAsBytesSync(), [1, 2, 3]);
    });
  }, skip: Platform.isWindows ? false : 'DPAPI is Windows only');

  group('Android', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(
      () => messenger.setMockMethodCallHandler(databaseKeyChannel, null),
    );

    test('a keystore error names its exception and writes nothing', () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(databaseKeyChannel, (call) async {
        calls.add(call.method);
        throw PlatformException(code: 'UnrecoverableKeyException');
      });
      keyFile
        ..createSync(recursive: true)
        ..writeAsBytesSync([1, 2, 3]);

      await expectLater(
        const DatabaseKey(AndroidKeyProtection()).obtain(database: database),
        throwsA(
          isA<DatabaseKeyUnavailable>().having(
            (failure) => failure.reason,
            'reason',
            'UnrecoverableKeyException',
          ),
        ),
      );

      expect(calls, ['open']);
      expect(keyFile.readAsBytesSync(), [1, 2, 3]);
    });
  });
}
