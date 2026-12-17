// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/diagnostics_time_left.dart';

const _silent = Duration(seconds: 10);

void main() {
  var elapsed = Duration.zero;
  final start = DateTime.utc(2026);
  DateTime now() => start.add(elapsed);
  void pass(Duration time) => elapsed += time;

  late DiagnosticsTimeLeft timeLeft;

  setUp(() {
    elapsed = Duration.zero;
    timeLeft = DiagnosticsTimeLeft(now: now, silentServer: _silent);
  });

  test('is nothing before the servers are known', () {
    expect(timeLeft.started, isFalse);
    expect(timeLeft.left(), isNull);
  });

  test('is the silent servers at their cost and the living at a second', () {
    timeLeft.start(silent: 3, living: 4);
    expect(timeLeft.left(), const Duration(seconds: 34));
  });

  test('counts down with the clock', () {
    timeLeft.start(silent: 2, living: 0);
    pass(const Duration(seconds: 7));
    expect(timeLeft.left(), const Duration(seconds: 13));
  });

  test('takes a living server at the average of the finished ones', () {
    timeLeft.start(silent: 0, living: 10);
    pass(const Duration(milliseconds: 500));
    timeLeft.finished(living: true, took: const Duration(milliseconds: 500));
    expect(timeLeft.left(), const Duration(milliseconds: 4500));
  });

  test('takes a shorter estimate at once', () {
    timeLeft.start(silent: 3, living: 0);
    timeLeft.finished(living: false, took: const Duration(seconds: 1));
    expect(timeLeft.left(), const Duration(seconds: 20));
  });

  test('holds where the run falls behind, then follows the estimate down', () {
    timeLeft.start(silent: 0, living: 3);
    pass(const Duration(seconds: 1));
    expect(timeLeft.left(), const Duration(seconds: 2));

    timeLeft.finished(living: true, took: const Duration(seconds: 30));
    expect(timeLeft.left(), const Duration(seconds: 2));
    pass(const Duration(seconds: 10));
    expect(timeLeft.left(), const Duration(seconds: 2));

    pass(const Duration(seconds: 50));
    expect(timeLeft.left(), const Duration(seconds: 1));
  });

  test('never reads less than a second while servers are left', () {
    timeLeft.start(silent: 1, living: 0);
    pass(const Duration(minutes: 5));
    expect(timeLeft.left(), const Duration(seconds: 1));
  });

  test('never rises over a run of uneven servers', () {
    timeLeft.start(silent: 4, living: 4);
    var previous = timeLeft.left()!;
    final took = [1, 14, 2, 9, 1, 30, 1, 3];
    for (final (index, seconds) in took.indexed) {
      for (var second = 0; second < seconds; second++) {
        pass(const Duration(seconds: 1));
        final left = timeLeft.left()!;
        expect(left, lessThanOrEqualTo(previous));
        previous = left;
      }
      timeLeft.finished(living: index.isEven, took: Duration(seconds: seconds));
      final left = timeLeft.left()!;
      expect(left, lessThanOrEqualTo(previous));
      previous = left;
    }
  });
}
