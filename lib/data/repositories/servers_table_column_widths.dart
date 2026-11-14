// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/foundation.dart';

/// The advanced servers table's columns the user can resize. The server column
/// is not among them: it takes what the others leave.
enum ServersTableColumn { ping, protocol, updated }

/// The widths the user set on [ServersTableColumn]s, in the design's pixels,
/// before the interface scale. A column the user never set, or set back to its
/// default, has no entry.
@immutable
class ServersTableColumnWidths {
  const ServersTableColumnWidths([this._byColumn = const {}]);

  /// The widths as stored. Anything that is not a JSON object is no widths at
  /// all; an entry naming no column or holding no positive finite number is
  /// dropped.
  factory ServersTableColumnWidths.decode(String? stored) {
    if (stored == null) return const ServersTableColumnWidths();
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! Map<String, Object?>) {
        return const ServersTableColumnWidths();
      }
      return ServersTableColumnWidths({
        for (final column in ServersTableColumn.values)
          if (decoded[column.name] case final num width)
            if (width.isFinite && width > 0) column: width.toDouble(),
      });
    } on FormatException {
      return const ServersTableColumnWidths();
    }
  }

  final Map<ServersTableColumn, double> _byColumn;

  bool get isEmpty => _byColumn.isEmpty;

  /// The width the user set on [column], or null for its default.
  double? of(ServersTableColumn column) => _byColumn[column];

  /// These widths with [column] at [width], or back at its default when
  /// [width] is null.
  ServersTableColumnWidths withWidth(ServersTableColumn column, double? width) {
    final next = {..._byColumn};
    if (width == null) {
      next.remove(column);
    } else {
      next[column] = width;
    }
    return ServersTableColumnWidths(next);
  }

  /// The stored form; null when no column is set.
  String? encode() =>
      isEmpty
          ? null
          : jsonEncode({
            for (final entry in _byColumn.entries) entry.key.name: entry.value,
          });

  @override
  bool operator ==(Object other) =>
      other is ServersTableColumnWidths &&
      mapEquals(_byColumn, other._byColumn);

  @override
  int get hashCode => Object.hashAllUnordered(
    _byColumn.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}
