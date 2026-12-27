// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/time/clock.dart';

final _start = DateTime(2026, 8, 1, 10, 30);

/// Watches the words of an end [left] from the start, on [async]'s clock, and
/// returns the moments they were read at.
List<DateTime> _read(FakeAsync async, Duration left) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => _start.add(async.elapsed)),
    ],
  );
  addTearDown(container.dispose);
  final reads = <DateTime>[];
  container.listen(
    expiryMomentProvider(_start.add(left)),
    (_, moment) => reads.add(moment),
    fireImmediately: true,
  );
  return reads;
}

void main() {
  test('reads the clock at each turn of the words and no oftener', () {
    fakeAsync((async) {
      final reads = _read(async, const Duration(hours: 2, minutes: 30));

      async.elapse(const Duration(minutes: 30));
      expect(reads, hasLength(1), reason: 'still two hours');

      async.elapse(const Duration(milliseconds: 2));
      expect(reads, hasLength(2), reason: 'one hour');

      async.elapse(const Duration(hours: 3));
      // Then each of the 59 minutes and the end.
      expect(reads, hasLength(2 + 59 + 1));
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('sets no timer for an end gone by', () {
    fakeAsync((async) {
      _read(async, const Duration(minutes: -1));
      async.elapse(Duration.zero);

      expect(async.pendingTimers, isEmpty);
    });
  });

  test('waits out a dated end in one timer', () {
    fakeAsync((async) {
      final reads = _read(async, const Duration(days: 40));

      async.elapse(const Duration(days: 33));
      expect(reads, hasLength(1));
      expect(async.pendingTimers, hasLength(1));
    });
  });
}
