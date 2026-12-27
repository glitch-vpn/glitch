// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../format/deadline.dart';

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
  _readAfreshAfter(ref, () {
    final passed = clock().difference(moment).abs();
    return passed < minute ? minute - passed : Duration.zero;
  });
  return moment;
}

/// Reads [ref]'s provider afresh once [wait] is over. A provider nobody watches
/// holds no timer, and [wait] is asked again when it is watched again.
void _readAfreshAfter(Ref ref, Duration Function() wait) {
  Timer? nextRead;
  void arm() {
    nextRead?.cancel();
    nextRead = Timer(wait(), () {
      if (ref.mounted) ref.invalidateSelf();
    });
  }

  arm();
  ref.onCancel(() => nextRead?.cancel());
  ref.onResume(arm);
  ref.onDispose(() => nextRead?.cancel());
}

/// The moment the words of a plan's end at [expiresAt] were last read: again at
/// each moment they turn over ([nextExpiryTurn]) and at no other, so an end
/// gone by sets no timer. A tree nobody sees cancels it, and reads afresh at
/// once when a turn went by meanwhile.
@riverpod
DateTime expiryMoment(Ref ref, DateTime expiresAt) {
  final clock = ref.watch(clockProvider);
  final moment = clock();
  final turn = nextExpiryTurn(expiresAt, moment);
  if (turn != null) {
    _readAfreshAfter(ref, () {
      final now = clock();
      // A clock set back leaves the words ahead of it.
      return now.isBefore(moment) || !now.isBefore(turn)
          ? Duration.zero
          : turn.difference(now);
    });
  }
  return moment;
}

/// [now], or the later moment the words of an end among [expiresAt] last turned
/// over: whoever draws such words counts them from this.
DateTime watchExpiryMoment(
  WidgetRef ref,
  DateTime now,
  Iterable<DateTime?> expiresAt,
) {
  var latest = now;
  for (final end in expiresAt.nonNulls) {
    final turned = ref.watch(expiryMomentProvider(end));
    if (turned.isAfter(latest)) latest = turned;
  }
  return latest;
}
