// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';

const _timeout = Duration(seconds: 15);

void main() {
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('glitch_open_test');
  });

  tearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  });

  File dbFile(String name) =>
      File('${dir.path}${Platform.pathSeparator}$name.db');

  test('opening in the same isolate reaches the seeded row', () async {
    final db = AppDatabase(
      NativeDatabase(dbFile('same'), setup: encryptedDatabaseSetup('test-key')),
    );
    addTearDown(db.close);

    final providers = await db.select(db.providers).get().timeout(_timeout);
    expect(providers, hasLength(1));
  });

  test('a watch on a lazily opened background database emits', () async {
    final db = AppDatabase(
      LazyDatabase(
        () async => NativeDatabase.createInBackground(
          dbFile('lazy'),
          setup: encryptedDatabaseSetup('test-key'),
        ),
      ),
    );
    addTearDown(db.close);

    final first = await db.select(db.providers).watch().first.timeout(_timeout);
    expect(first, hasLength(1));
  });

  test('a join watch emits for a provider with no servers', () async {
    final db = AppDatabase(
      LazyDatabase(
        () async => NativeDatabase.createInBackground(
          dbFile('join'),
          setup: encryptedDatabaseSetup('test-key'),
        ),
      ),
    );
    addTearDown(db.close);

    final query = db.select(db.providers).join([
      leftOuterJoin(
        db.servers,
        db.servers.providerId.equalsExp(db.providers.id),
      ),
    ]);

    final rows = await query.watch().first.timeout(_timeout);
    expect(rows, hasLength(1));
  });

  test('opening in a background isolate reaches the seeded row', () async {
    final db = AppDatabase(
      NativeDatabase.createInBackground(
        dbFile('background'),
        setup: encryptedDatabaseSetup('test-key'),
      ),
    );
    addTearDown(db.close);

    final providers = await db.select(db.providers).get().timeout(_timeout);
    expect(providers, hasLength(1));
  });
}
