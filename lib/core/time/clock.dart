// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// The app's clock: the one place the wall clock is read. Whatever counts a
/// time reads this, directly or through [CurrentMoment], and a test overrides
/// this provider alone.
@Riverpod(keepAlive: true)
DateTime Function() clock(Ref ref) => DateTime.now;

/// How a span is measured. A provider so that a test sets how long it took.
@Riverpod(keepAlive: true)
Stopwatch Function() newStopwatch(Ref ref) => Stopwatch.new;

/// The moment the widgets count their times from, read from [clock] afresh every
/// minute: a day turns, an hour comes, and the device's clock or its time zone
/// changes with no timer set for any of them. A tree nobody sees pauses its
/// widgets' reads, and the timer stops with them; seen again after a minute or
/// more, it reads at once.
///
/// A widget reads it through [watchDated]: a new moment then reaches only those
/// whose words it changes. It is set, not computed anew, since a provider that
/// computes itself anew asks for a frame whatever comes of it.
@riverpod
class CurrentMoment extends _$CurrentMoment {
  static const _minute = Duration(minutes: 1);

  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    var moment = clock();
    Timer? nextRead;
    void waitForNext() {
      nextRead?.cancel();
      final passed = clock().difference(moment).abs();
      nextRead = Timer(passed < _minute ? _minute - passed : Duration.zero, () {
        state = moment = clock();
        waitForNext();
      });
    }

    waitForNext();
    ref.onCancel(() => nextRead?.cancel());
    ref.onResume(waitForNext);
    ref.onDispose(() => nextRead?.cancel());
    return moment;
  }
}

/// What [said] gives of the current moment, which draws the widget again only
/// when it gives something else, so its answer compares by value. [dates] are
/// the moments it is said of: with none it is said once and no clock runs.
///
/// Another time zone says every date and hour afresh, those beside [said] too.
T watchDated<T>(
  WidgetRef ref,
  Iterable<DateTime?> dates,
  T Function(DateTime now) said,
) {
  if (dates.nonNulls.isEmpty) return said(ref.watch(clockProvider)());
  final (_, words) = ref.watch(
    currentMomentProvider.select((now) => (now.timeZoneOffset, said(now))),
  );
  return words;
}
