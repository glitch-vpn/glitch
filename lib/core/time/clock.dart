// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// The app's clock: the one place the wall clock is read. Whatever counts a
/// time reads this, directly or through [currentMoment], and a test overrides
/// this provider alone.
@Riverpod(keepAlive: true)
DateTime Function() clock(Ref ref) => DateTime.now;

/// The moment the widgets count their times from, read from [clock] afresh every
/// minute: a day turns, an hour comes and a time zone changes with no timer set
/// for any of them. A tree nobody sees pauses its widgets' reads, and the timer
/// stops with them. A resume reads afresh only where the minute has passed: a
/// provider that watches this one resumes it by its own recomputation, and would
/// otherwise set off the next without end.
@riverpod
DateTime currentMoment(Ref ref) {
  const minute = Duration(minutes: 1);
  final clock = ref.watch(clockProvider);
  final moment = clock();
  void readAfresh() {
    if (ref.mounted) ref.invalidateSelf();
  }

  var nextRead = Timer(minute, readAfresh);
  ref.onCancel(() => nextRead.cancel());
  ref.onResume(() {
    nextRead.cancel();
    final passed = clock().difference(moment).abs();
    nextRead = Timer(
      passed < minute ? minute - passed : Duration.zero,
      readAfresh,
    );
  });
  ref.onDispose(() => nextRead.cancel());
  return moment;
}
