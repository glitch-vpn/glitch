// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/time/clock.dart';

const _minute = Duration(minutes: 1);
final _start = DateTime(2026, 8, 1, 14, 35);

/// A moment as a device [timeZoneOffset] from Greenwich tells it.
class _MomentInZone implements DateTime {
  const _MomentInZone(this.at, this.timeZoneOffset);

  final DateTime at;

  @override
  final Duration timeZoneOffset;

  @override
  Duration difference(DateTime other) =>
      at.difference((other as _MomentInZone).at);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late DateTime clock;
  late int looks;
  late int builds;
  late Object? said;

  setUp(() {
    clock = _start;
    looks = builds = 0;
  });

  Future<void> show(
    WidgetTester tester,
    DateTime? date,
    Object? Function(DateTime now) words,
  ) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() {
          looks++;
          return clock;
        }),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          builds++;
          said = watchDated(ref, [date], words);
          return const SizedBox.shrink();
        },
      ),
    ),
  );

  Future<void> showEnd(WidgetTester tester, DateTime? end) => show(
    tester,
    end,
    (now) => switch (expiryDeadline(expiresAt: end, now: now)) {
      DeadlineCountdown(:final unit, :final count) => '$count ${unit.name}',
      DeadlineLapsed() => 'expired',
      _ => null,
    },
  );

  Future<void> aMinuteAwake(WidgetTester tester, {Duration by = _minute}) {
    clock = clock.add(by);
    return tester.pump(_minute);
  }

  testWidgets('draws again when the words change and at no other minute', (
    tester,
  ) async {
    await showEnd(tester, _start.add(const Duration(hours: 1, minutes: 2)));
    expect(said, '1 hours');

    await aMinuteAwake(tester);
    await aMinuteAwake(tester);
    expect((said, builds), ('1 hours', 1));

    await aMinuteAwake(tester);
    expect((said, builds), ('59 minutes', 2));
  });

  testWidgets('follows a clock set back and one set forward', (tester) async {
    await showEnd(tester, DateTime(2026, 8, 1, 14, 30));
    expect(said, 'expired');

    await aMinuteAwake(tester, by: const Duration(minutes: -35));
    expect(said, '30 minutes');

    await aMinuteAwake(tester, by: const Duration(hours: 8));
    expect(said, 'expired');
  });

  testWidgets('follows an end that changes or goes while it is on screen', (
    tester,
  ) async {
    await showEnd(tester, _start.add(const Duration(minutes: 9)));
    await showEnd(tester, _start.add(const Duration(minutes: 3)));
    await aMinuteAwake(tester);
    expect(said, '2 minutes');

    await showEnd(tester, null);
    expect(said, isNull);
    looks = 0;
    await aMinuteAwake(tester);
    expect(looks, 0);
  });

  testWidgets('says every date afresh in another time zone', (tester) async {
    clock = _MomentInZone(_start, const Duration(hours: 3));
    await show(tester, _start, (_) => 'the same');
    clock = _MomentInZone(_start.add(_minute), const Duration(hours: 3));
    await tester.pump(_minute);
    expect(builds, 1);

    clock = _MomentInZone(_start.add(_minute * 2), const Duration(hours: 5));
    await tester.pump(_minute);
    expect(builds, 2);
  });
}
