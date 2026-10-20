// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

const _byteUnits = ['B', 'KB', 'MB', 'GB', 'TB'];

/// Binary steps with decimal names, which is what every VPN client shows and
/// what the design's `4.2 MB` was measured against.
String formatBytes(int bytes) {
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < _byteUnits.length - 1) {
    value /= 1024;
    unit++;
  }
  final digits = unit == 0 || value >= 100 ? 0 : 1;
  // The design writes a whole number without its decimal: `20 GB / 20 GB`
  // beside `7.2 GB`.
  final amount = value
      .toStringAsFixed(digits)
      .replaceFirst(RegExp(r'\.0$'), '');
  return '$amount ${_byteUnits[unit]}';
}

String formatDuration(int milliseconds) {
  final total = Duration(milliseconds: milliseconds);
  final hours = total.inHours;
  final minutes = total.inMinutes % 60;
  final seconds = total.inSeconds % 60;
  if (hours > 0) return '${hours}h ${minutes}m';
  if (minutes > 0) return '${minutes}m ${seconds}s';
  return '${seconds}s';
}
