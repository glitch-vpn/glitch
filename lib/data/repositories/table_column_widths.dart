// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/foundation.dart';

/// A table whose column widths the user sets and the app keeps, each in a
/// setting of its own. [columnIds] are the columns the user can resize; the
/// column that takes the rest has none.
enum StoredTable {
  servers(['ping', 'protocol', 'updated']),
  inspector(['host', 'source', 'inbound', 'outbound', 'rule']);

  const StoredTable(this.columnIds);

  final List<String> columnIds;
}

/// The widths the user set on one [StoredTable]'s columns, in the design's
/// pixels, before the interface scale. A column the user never set, or set back
/// to its default, has no entry.
@immutable
class TableColumnWidths {
  const TableColumnWidths([this._byColumn = const {}]);

  /// The widths of [table] as stored. Anything that is not a JSON object is no
  /// widths at all; an entry naming no column of [table] or holding no positive
  /// finite number is dropped.
  factory TableColumnWidths.decode(String? stored, StoredTable table) {
    if (stored == null) return const TableColumnWidths();
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! Map<String, Object?>) return const TableColumnWidths();
      return TableColumnWidths({
        for (final id in table.columnIds)
          if (decoded[id] case final num width)
            if (width.isFinite && width > 0) id: width.toDouble(),
      });
    } on FormatException {
      return const TableColumnWidths();
    }
  }

  final Map<String, double> _byColumn;

  bool get isEmpty => _byColumn.isEmpty;

  /// The width the user set on the column [id], or null for its default.
  double? of(String id) => _byColumn[id];

  /// These widths with the column [id] at [width], or back at its default when
  /// [width] is null.
  TableColumnWidths withWidth(String id, double? width) {
    final next = {..._byColumn};
    if (width == null) {
      next.remove(id);
    } else {
      next[id] = width;
    }
    return TableColumnWidths(next);
  }

  /// The stored form; null when no column is set.
  String? encode() => isEmpty ? null : jsonEncode(_byColumn);

  @override
  bool operator ==(Object other) =>
      other is TableColumnWidths && mapEquals(_byColumn, other._byColumn);

  @override
  int get hashCode => Object.hashAllUnordered(
    _byColumn.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}
