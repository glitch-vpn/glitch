// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show kDebugMode;

import '../db/app_database.dart';

int _readDebugMinutes() => const int.fromEnvironment('GLITCH_REFRESH_MINUTES');

Duration? debugRefreshInterval({
  bool isDebugMode = kDebugMode,
  int Function() readMinutes = _readDebugMinutes,
}) {
  if (!isDebugMode) return null;
  final minutes = readMinutes();
  if (minutes <= 0) return null;
  final interval = Duration(minutes: minutes);
  return interval.inMinutes == minutes ? interval : null;
}

/// A retry without a [row] has no subscription preferences to override
/// [fallback].
Duration refreshIntervalOf(
  Subscription? row, {
  required Duration fallback,
  Duration? minimum,
  Duration? Function() debugInterval = debugRefreshInterval,
}) {
  final override = debugInterval();
  if (override != null) return override;
  final hours = row?.refreshIntervalHours ?? row?.updateIntervalHours;
  final interval = hours == null ? fallback : Duration(hours: hours);
  return minimum != null && interval < minimum ? minimum : interval;
}
