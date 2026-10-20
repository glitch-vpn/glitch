// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// Formats [value] as `dd.MM.yyyy HH:mm` from its own fields, with no time-zone
/// conversion — the caller passes an already-local [DateTime] (a UTC instant
/// goes through `toLocal()` first), which keeps this pure and a golden that
/// seeds a local value independent of the machine's zone.
String formatTimestamp(DateTime value) =>
    '${formatDate(value)} '
    '${_pad(value.hour)}:${_pad(value.minute)}';

/// Formats [value] as `dd.MM.yyyy`, for the dates the design draws without a
/// time — a subscription's expiry and its last update. Same purity contract as
/// [formatTimestamp]: the caller has already converted to local time.
String formatDate(DateTime value) {
  final year = value.year.toString().padLeft(4, '0');
  return '${_pad(value.day)}.${_pad(value.month)}.$year';
}

String _pad(int component) => component.toString().padLeft(2, '0');
