// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/automatic_start_repository.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late AutomaticStartRepository repository;

  setUp(() {
    db = AppDatabase.inMemory();
    now = DateTime.utc(2026, 12, 8, 21, 36);
    repository = AutomaticStartRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  Future<List<AutomaticStart>> starts() => repository.watch().first;

  test('keeps a connected start and a declined one, oldest first', () async {
    await repository.recordConnected(AutomaticStartTrigger.connectOnLaunch);
    now = now.add(const Duration(seconds: 1));
    await repository.recordDeclined(AutomaticStartTrigger.boot, 'no server');

    final rows = await starts();
    expect(rows.map((row) => row.message), [
      'connected by itself: connect on launch',
      'did not connect by itself (boot): no server',
    ]);
    expect(
      rows[0].at.isAtSameMomentAs(DateTime.utc(2026, 12, 8, 21, 36)),
      isTrue,
    );
    expect(
      rows[1].at.isAtSameMomentAs(DateTime.utc(2026, 12, 8, 21, 36, 1)),
      isTrue,
    );
  });

  test(
    'keeps a start of the tile or the shortcut under its own trigger',
    () async {
      await repository.recordConnected(AutomaticStartTrigger.quickAction);
      await repository.recordDeclined(
        AutomaticStartTrigger.quickAction,
        'no server',
      );

      final rows = await db.select(db.automaticStarts).get();
      expect(rows.map((row) => row.trigger), [
        AutomaticStartTrigger.quickAction,
        AutomaticStartTrigger.quickAction,
      ]);
      expect(rows.first.trigger, isNot(AutomaticStartTrigger.alwaysOn));
      expect((await starts()).map((row) => row.message), [
        'connected by itself: tile or shortcut',
        'did not connect by itself (tile or shortcut): no server',
      ]);
    },
  );

  test('keeps the millisecond a start happened at', () async {
    now = DateTime.utc(2026, 12, 8, 21, 36, 5, 900);
    await repository.recordConnected(AutomaticStartTrigger.boot);

    expect(
      (await starts()).single.at,
      DateTime.utc(2026, 12, 8, 21, 36, 5, 900),
    );
  });

  test('a decline stored without a reason does not say null', () async {
    await db
        .into(db.automaticStarts)
        .insert(
          AutomaticStartsCompanion.insert(
            at: now.millisecondsSinceEpoch,
            trigger: AutomaticStartTrigger.boot,
            connected: false,
          ),
        );

    final row = (await starts()).single;
    expect(row.connected, isFalse);
    expect(row.message, 'did not connect by itself (boot)');
  });

  test('keeps the newest 20', () async {
    for (var index = 0; index < AutomaticStarts.kept + 1; index++) {
      now = DateTime.utc(2026, 12, 8, 21, 36, index);
      await repository.recordDeclined(
        AutomaticStartTrigger.serviceRestart,
        'no server $index',
      );
    }

    final rows = await starts();
    expect(rows, hasLength(20));
    expect(rows.first.reason, 'no server 1');
    expect(rows.last.reason, 'no server 20');
  });
}
