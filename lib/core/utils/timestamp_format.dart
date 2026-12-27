// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// Formats [value] as `dd.MM.yyyy HH:mm` from its own fields, with no time-zone
/// conversion — the caller passes an already-local [DateTime] (a UTC instant
/// goes through `toLocal()` first), which keeps this pure and a golden that
/// seeds a local value independent of the machine's zone. Every formatter here
/// keeps the same contract.
String formatTimestamp(DateTime value) =>
    '${formatDate(value)} ${formatTime(value)}';

/// [moment] with the day and hour of the zone the device is in now. A local
/// [DateTime] works its fields out once, and one kept over a change of zone
/// goes on telling the zone before.
DateTime inDeviceZone(DateTime moment) =>
    DateTime.fromMicrosecondsSinceEpoch(moment.microsecondsSinceEpoch);

/// `dd.MM.yyyy`, for the dates the design draws without a time — a
/// subscription's expiry and its last update.
String formatDate(DateTime value) =>
    '${formatDayAndMonth(value)}.${_year(value)}';

/// `HH:mm`.
String formatTime(DateTime value) =>
    '${_pad(value.hour)}:${_pad(value.minute)}';

/// `HH:mm:ss.SSS`, the form a stream of records is timed in.
String formatTimeWithMilliseconds(DateTime value) =>
    '${formatTime(value)}:${_pad(value.second)}.'
    '${value.millisecond.toString().padLeft(3, '0')}';

/// `4:12` for 252 seconds: the time that is left, minutes unpadded and seconds
/// to two digits, rounded up to the next second so a clock does not read
/// `0:00` before it is over. A negative time reads as none.
String formatTimeLeft(Duration left) {
  final seconds = left.isNegative ? 0 : (left.inMilliseconds + 999) ~/ 1000;
  final remainder = (seconds % 60).toString().padLeft(2, '0');
  return '${seconds ~/ 60}:$remainder';
}

/// `dd.MM`.
String formatDayAndMonth(DateTime value) =>
    '${_pad(value.day)}.${_pad(value.month)}';

/// `MM.yyyy`.
String formatMonthAndYear(DateTime value) =>
    '${_pad(value.month)}.${_year(value)}';

String _year(DateTime value) => value.year.toString().padLeft(4, '0');

String _pad(int component) => component.toString().padLeft(2, '0');
