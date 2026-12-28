// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// The time that code run by [of] spends, without spending it: a wait ends as
/// soon as nothing else is left to do. Unlike `fakeAsync` it takes futures that
/// began outside, which a store's are.
class SpentTime {
  var elapsed = Duration.zero;
  final _waits = <_Wait>[];

  Stopwatch newStopwatch() => _SpentStopwatch(this);

  /// How long [work] takes.
  Future<Duration> of(Future<void> Function() work) async {
    final began = elapsed;
    Duration? took;
    Object? failure;
    runZoned(
      () => work().then(
        (_) => took = elapsed - began,
        onError: (Object error) {
          failure = error;
        },
      ),
      zoneSpecification: ZoneSpecification(
        createTimer: (self, parent, zone, duration, callback) {
          if (duration <= Duration.zero) {
            return parent.createTimer(zone, duration, callback);
          }
          final wait = _Wait(elapsed + duration, zone.bindCallback(callback));
          _waits.add(wait);
          return wait;
        },
      ),
    ).ignore();
    while (true) {
      // Enough turns for the store to write what several downloads brought.
      await pumpEventQueue(times: 500);
      if (failure case final failure?) throw failure;
      if (took case final took?) return took;
      _waits.removeWhere((wait) => !wait.isActive);
      if (_waits.isEmpty) fail('it waits for something that is no time');
      final next = _waits.reduce((a, b) => b.end < a.end ? b : a);
      elapsed = next.end;
      next.fire();
    }
  }
}

class _Wait implements Timer {
  _Wait(this.end, this._callback);

  final Duration end;
  final void Function() _callback;

  @override
  bool isActive = true;

  @override
  int get tick => isActive ? 0 : 1;

  @override
  void cancel() => isActive = false;

  void fire() {
    isActive = false;
    _callback();
  }
}

class _SpentStopwatch implements Stopwatch {
  _SpentStopwatch(this._time);

  final SpentTime _time;
  Duration _counted = Duration.zero;
  Duration? _began;

  @override
  Duration get elapsed =>
      _counted + (_began == null ? Duration.zero : _time.elapsed - _began!);

  @override
  bool get isRunning => _began != null;

  @override
  void start() => _began ??= _time.elapsed;

  @override
  void stop() {
    _counted = elapsed;
    _began = null;
  }

  @override
  void reset() {
    _counted = Duration.zero;
    if (isRunning) _began = _time.elapsed;
  }

  @override
  int get elapsedTicks => elapsedMicroseconds;

  @override
  int get elapsedMicroseconds => elapsed.inMicroseconds;

  @override
  int get elapsedMilliseconds => elapsed.inMilliseconds;

  @override
  int get frequency => Duration.microsecondsPerSecond;
}
