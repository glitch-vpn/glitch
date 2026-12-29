// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/retry_holds.dart';
import 'package:path/path.dart' as p;

void main() {
  final now = DateTime.utc(2026, 12, 24, 12);
  final RetryHold hold = (
    until: now.add(const Duration(minutes: 20)),
    status: 429,
  );

  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('glitch_holds'));
  tearDown(() => folder.deleteSync(recursive: true));

  RetryHolds opened() => RetryHolds(directory: () async => folder);

  test('a hold outlives the process and ends at its moment', () async {
    await opened().replace(1, hold, now: now);

    final reopened = opened();
    expect(await reopened.standing(1, now: now), hold);
    expect(await reopened.standing(2, now: now), isNull);
    expect(await reopened.standing(1, now: hold.until), isNull);
  });

  test('a lifted hold is gone for the next process too', () async {
    final holds = opened();
    await holds.replace(1, hold, now: now);
    await holds.replace(1, null, now: now);

    expect(await opened().standing(1, now: now), isNull);
  });

  test('a hold that is over leaves the file with the next write', () async {
    final holds = opened();
    await holds.replace(1, hold, now: now);
    final later = hold.until;
    await holds.replace(2, (
      until: later.add(const Duration(minutes: 5)),
      status: 503,
    ), now: later);

    final stored =
        File(p.join(folder.path, RetryHolds.fileName)).readAsStringSync();
    expect(stored, isNot(contains('"1"')));
    expect(stored, contains('"2"'));
  });

  test(
    'a small clock correction preserves a full day across restarts',
    () async {
      final earlier = now.subtract(const Duration(minutes: 1));
      final until = now.add(const Duration(days: 1));
      for (final status in [null, 429]) {
        final fullDay = (until: until, status: status);
        await opened().replace(1, fullDay, now: now);
        final holds = opened();
        expect(await holds.standing(1, now: earlier), fullDay);
        await holds.replace(2, hold, now: earlier);
        expect(await opened().standing(1, now: now), fullDay);
        expect(await holds.standing(1, now: until), isNull);
      }
    },
  );

  test('a large clock correction clears a hold', () async {
    final holds = opened();
    await holds.replace(1, hold, now: now);

    expect(
      await holds.standing(1, now: now.subtract(const Duration(days: 2))),
      isNull,
    );
  });

  test('a file that does not read, or a folder that is not there, holds '
      'nothing and takes new holds', () async {
    File(p.join(folder.path, RetryHolds.fileName)).writeAsStringSync('{"1":');
    final missing = RetryHolds(
      directory: () async => throw const FileSystemException('no folder'),
    );
    for (final holds in [opened(), missing, RetryHolds()]) {
      expect(await holds.standing(1, now: now), isNull);
      await holds.replace(1, hold, now: now);
      expect(await holds.standing(1, now: now), hold);
    }
  });
}
