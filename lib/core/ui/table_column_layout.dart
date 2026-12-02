// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../data/repositories/table_column_widths.dart';

/// One column of a table, by the id its widths are stored under. Widths are in
/// the design's pixels, before the interface scale.
@immutable
class TableColumn {
  /// A column the user can resize, [defaultWidth] wide until they do, and never
  /// under [minimumWidth]. One whose default is its minimum can still be
  /// widened.
  const TableColumn({
    required this.id,
    required this.defaultWidth,
    required this.minimumWidth,
    this.giveWayRank = 0,
  }) : takesRest = false,
       resizable = true;

  /// The column that takes the width the others leave, down to [minimumWidth].
  /// It has no width to store; its edge is its neighbours'.
  const TableColumn.rest({required this.id, required this.minimumWidth})
    : defaultWidth = minimumWidth,
      takesRest = true,
      giveWayRank = 0,
      resizable = false;

  /// A column that holds one width: its content's.
  const TableColumn.fixed({required this.id, required double width})
    : defaultWidth = width,
      minimumWidth = width,
      takesRest = false,
      giveWayRank = 0,
      resizable = false;

  final String id;
  final double defaultWidth;
  final double minimumWidth;
  final bool takesRest;

  /// Where this column stands when the table is too narrow for the widths the
  /// user set: columns of a lower rank give up width first, down to their
  /// minimum, then the next rank. Equal ranks give up from the last drawn.
  final int giveWayRank;

  /// Whether the user can drag this column's edge.
  final bool resizable;
}

/// The widths a table's head and every line draw its columns at, resolved
/// against the table's width, and what the head does when a user drags or
/// double clicks an edge. A line keeps each column at the width the head gives
/// it. Widths in design pixels are what the user sets and what is stored; the
/// widths a widget draws are scaled.
///
/// The columns are listed in the order they are drawn; one takes the rest. The
/// edge between two neighbours is the resizable one's that lies away from the
/// column that takes the rest, so dragging it toward the rest column narrows
/// that one: with the rest at the left, an edge drags its column to the right
/// of it; with the rest at the right, to the left of it.
class TableColumnLayout {
  /// The columns as the table lays them out in [tableWidth]. [reservedWidth]
  /// is what the table's width holds besides the columns: its padding, the
  /// gaps between the columns and any cell that ends a line. The user's
  /// [widths] are held between each column's minimum and what the column that
  /// takes the rest can give; past that, the columns last in order give up
  /// width first.
  factory TableColumnLayout.resolve({
    required List<TableColumn> columns,
    required TableColumnWidths widths,
    required double tableWidth,
    required double reservedWidth,
    required double scale,
    ValueChanged<(String, double)>? onResize,
    ValueChanged<String>? onResizeEnd,
    ValueChanged<String>? onReset,
  }) {
    final rest = columns.singleWhere((column) => column.takesRest);
    final roomDesign =
        (tableWidth - reservedWidth - rest.minimumWidth * scale) / scale;

    final wanted = <String, double>{
      for (final column in columns)
        if (!column.takesRest)
          column.id: max(
            widths.of(column.id) ?? column.defaultWidth,
            column.minimumWidth,
          ),
    };
    var excess = wanted.values.fold<double>(0, (sum, width) => sum + width);
    excess -= roomDesign;
    // Lower give-way ranks give up width first; within a rank, the column
    // drawn last goes first.
    final byGiveWay = [
      for (final rank
          in {for (final c in columns) c.giveWayRank}.toList()..sort())
        ...columns.reversed.where((column) => column.giveWayRank == rank),
    ];
    for (final column in byGiveWay) {
      if (excess <= 0) break;
      if (column.takesRest) continue;
      final give = min(wanted[column.id]! - column.minimumWidth, excess);
      wanted[column.id] = wanted[column.id]! - give;
      excess -= give;
    }

    final total = wanted.values.fold<double>(0, (sum, width) => sum + width);
    return TableColumnLayout._(
      columns: columns,
      scale: scale,
      designWidths: {
        ...wanted,
        rest.id: max(roomDesign - total, 0) + rest.minimumWidth,
      },
      slack: roomDesign - total,
      onResize: onResize,
      onResizeEnd: onResizeEnd,
      onReset: onReset,
    );
  }

  const TableColumnLayout._({
    required this.columns,
    required double scale,
    required Map<String, double> designWidths,
    required double slack,
    this.onResize,
    this.onResizeEnd,
    this.onReset,
  }) : _scale = scale,
       _designWidths = designWidths,
       _slack = slack;

  /// The columns in drawing order.
  final List<TableColumn> columns;

  final double _scale;
  final Map<String, double> _designWidths;

  /// What the column that takes the rest can still give, in design pixels.
  final double _slack;

  final ValueChanged<(String, double)>? onResize;
  final ValueChanged<String>? onResizeEnd;
  final ValueChanged<String>? onReset;

  TableColumn column(String id) =>
      columns.singleWhere((column) => column.id == id);

  /// The width the column [id] is drawn at, already scaled.
  double widthOf(String id) => _designWidths[id]! * _scale;

  /// [designWidth] held to what the column [id] may be: not under its minimum,
  /// and no wider than the column that takes the rest allows.
  double clamp(String id, double designWidth) {
    final column = this.column(id);
    final maximum = _designWidths[id]! + max(_slack, 0);
    return min(max(designWidth, column.minimumWidth), maximum);
  }

  /// The column whose edge lies in the gap after the column at [index], or
  /// null when that column cannot be resized.
  TableColumn? edgeOwnerAfter(int index) {
    final owner = restIndex > index ? columns[index] : columns[index + 1];
    return owner.resizable ? owner : null;
  }

  /// The position of the column that takes the rest.
  int get restIndex => columns.indexWhere((column) => column.takesRest);

  /// Whether the column [id] is right of the one that takes the rest, so that
  /// its edge widens it when dragged to the left.
  bool growsLeftward(String id) =>
      columns.indexWhere((column) => column.id == id) > restIndex;

  /// [child] in the column [id]'s cell: the width the head gives it, or the
  /// rest of the line for the column that takes the rest.
  Widget cell(String id, Widget child) {
    final column = this.column(id);
    return column.takesRest
        ? Expanded(child: child)
        : SizedBox(width: widthOf(id), child: child);
  }
}

class TableColumnLayoutScope extends InheritedWidget {
  const TableColumnLayoutScope({
    required this.layout,
    required super.child,
    super.key,
  });

  final TableColumnLayout layout;

  static TableColumnLayout of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<TableColumnLayoutScope>();
    assert(scope != null, 'No TableColumnLayoutScope above this widget');
    return scope!.layout;
  }

  @override
  bool updateShouldNotify(TableColumnLayoutScope oldWidget) => true;
}
