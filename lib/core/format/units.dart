// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../i18n/translations.g.dart';

const _step = 1024;

/// Binary steps with decimal names, which is what every VPN client shows and
/// what the design's `4.2 MB` was measured against. The unit names are the
/// locale's `notification.units`, the words the tunnel notification uses.
String formatBytes(int bytes, Translations$notification$units$en units) {
  final names = _unitNames(units);
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= _step && unit < names.length - 1) {
    value /= _step;
    unit++;
  }
  return '${_amount(value, unit)} ${names[unit]}';
}

/// An allowance against its cap, both written in the cap's unit: `2.3` of
/// `30 GB`, the shape K10's provider line draws.
({String used, String limit, String unit}) formatBytesAgainst(
  int used,
  int limit,
  Translations$notification$units$en units,
) {
  final names = _unitNames(units);
  var value = limit.toDouble();
  var divisor = 1.0;
  var unit = 0;
  while (value >= _step && unit < names.length - 1) {
    value /= _step;
    divisor *= _step;
    unit++;
  }
  return (
    used: _amount(used / divisor, unit),
    limit: _amount(value, unit),
    unit: names[unit],
  );
}

List<String> _unitNames(Translations$notification$units$en units) => [
  units.bytes,
  units.kilobytes,
  units.megabytes,
  units.gigabytes,
  units.terabytes,
];

String _amount(double value, int unit) {
  final digits = unit == 0 || value >= 100 ? 0 : 1;
  // The design writes a whole number without its decimal: `20 GB / 20 GB`
  // beside `7.2 GB`.
  return value.toStringAsFixed(digits).replaceFirst(RegExp(r'\.0$'), '');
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
