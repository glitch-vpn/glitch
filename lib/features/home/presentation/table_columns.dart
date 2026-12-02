// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_metrics.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../data/repositories/table_column_widths.dart';

/// The advanced servers table's columns the user can resize, named as
/// [StoredTable.servers] stores them. The server column is not among them: it
/// takes what the others leave.
enum ServersTableColumn { ping, protocol, updated }

/// K12's columns, which the head and every line share. A line keeps each
/// column at the width the head gives it, so a ping stays under «Ping» whatever
/// the name; the server column takes what the table's width leaves. The widths
/// here are the defaults and the least a column keeps; the user's own are in
/// [ServersTableColumns].
class TableColumns {
  static const ping = 56.0;
  static const protocol = 120.0;
  static const updated = 80.0;

  /// The least each column keeps so that its head label and its lines' content
  /// stay whole.
  static const pingMinimum = 48.0;
  static const protocolMinimum = 96.0;
  static const updatedMinimum = 76.0;

  /// The ⋮ slot that ends every line's actions, menu or not.
  static const menuSlot = ChoiceRow.trailingSlot;

  /// The actions cell that ends every line, so no column moves: the star, 8
  /// and the ⋮ slot. Auto's is empty.
  static double actionsWidth(GlitchMetrics metrics) =>
      metrics.iconButtonDense + metrics.spacingXs + menuSlot * metrics.scale;

  /// The least the server column keeps before the table gives up its width.
  static const serverMinimum = 80.0;

  /// A line's own padding.
  static EdgeInsets linePadding(GlitchMetrics metrics) =>
      EdgeInsets.only(left: metrics.spacingXs, right: metrics.spacingMd);

  /// The gap between two columns.
  static double gutter(GlitchMetrics metrics) => metrics.spacingLg;

  /// Everything in the table's width but the server column and the three
  /// resizable ones: the outer padding, a line's own padding, the actions cell and
  /// the gutters between the four columns.
  static double fixedWidth(GlitchMetrics metrics) =>
      2 * metrics.spacingSm +
      metrics.spacingXs +
      actionsCell(metrics) +
      metrics.spacingMd +
      3 * gutter(metrics);

  /// What a line holds after the updated column: the gutter and the actions.
  static double actionsCell(GlitchMetrics metrics) =>
      gutter(metrics) + actionsWidth(metrics);

  static double defaultWidth(ServersTableColumn column) => switch (column) {
    ServersTableColumn.ping => ping,
    ServersTableColumn.protocol => protocol,
    ServersTableColumn.updated => updated,
  };

  static double minimum(ServersTableColumn column) => switch (column) {
    ServersTableColumn.ping => pingMinimum,
    ServersTableColumn.protocol => protocolMinimum,
    ServersTableColumn.updated => updatedMinimum,
  };
}

/// The widths the head and every line draw the resizable columns at, resolved
/// against the table's width, and what the head does when a user drags or
/// double clicks an edge. Widths in design pixels are what the user sets and
/// what is stored; the widths a widget draws are scaled.
class ServersTableColumns {
  /// The columns as the table lays them out in [tableWidth], with the user's
  /// [widths] held between each column's minimum and what the server column
  /// can give: past that, the columns on the right give up width first.
  factory ServersTableColumns.resolve({
    required TableColumnWidths widths,
    required double tableWidth,
    required GlitchMetrics metrics,
    ValueChanged<(ServersTableColumn, double)>? onResize,
    ValueChanged<ServersTableColumn>? onResizeEnd,
    ValueChanged<ServersTableColumn>? onReset,
  }) {
    final scale = metrics.scale;
    final roomDesign =
        (tableWidth -
            TableColumns.fixedWidth(metrics) -
            TableColumns.serverMinimum * scale) /
        scale;

    final wanted = <ServersTableColumn, double>{
      for (final column in ServersTableColumn.values)
        column: max(
          widths.of(column.name) ?? TableColumns.defaultWidth(column),
          TableColumns.minimum(column),
        ),
    };
    var excess = wanted.values.fold<double>(0, (sum, width) => sum + width);
    excess -= roomDesign;
    for (final column in ServersTableColumn.values.reversed) {
      if (excess <= 0) break;
      final give = min(wanted[column]! - TableColumns.minimum(column), excess);
      wanted[column] = wanted[column]! - give;
      excess -= give;
    }

    final total = wanted.values.fold<double>(0, (sum, width) => sum + width);
    return ServersTableColumns._(
      scale: scale,
      designWidths: wanted,
      slack: roomDesign - total,
      onResize: onResize,
      onResizeEnd: onResizeEnd,
      onReset: onReset,
    );
  }

  const ServersTableColumns._({
    required double scale,
    required Map<ServersTableColumn, double> designWidths,
    required double slack,
    this.onResize,
    this.onResizeEnd,
    this.onReset,
  }) : _scale = scale,
       _designWidths = designWidths,
       _slack = slack;

  final double _scale;
  final Map<ServersTableColumn, double> _designWidths;

  /// What the server column can still give, in design pixels.
  final double _slack;

  final ValueChanged<(ServersTableColumn, double)>? onResize;
  final ValueChanged<ServersTableColumn>? onResizeEnd;
  final ValueChanged<ServersTableColumn>? onReset;

  /// The width [column] is drawn at, already scaled.
  double widthOf(ServersTableColumn column) => _designWidths[column]! * _scale;

  /// [designWidth] held to what [column] may be: not under its minimum, and no
  /// wider than the server column's room allows.
  double clamp(ServersTableColumn column, double designWidth) {
    final maximum = _designWidths[column]! + max(_slack, 0);
    return min(max(designWidth, TableColumns.minimum(column)), maximum);
  }
}

class ServersTableColumnsScope extends InheritedWidget {
  const ServersTableColumnsScope({
    required this.columns,
    required super.child,
    super.key,
  });

  final ServersTableColumns columns;

  static ServersTableColumns of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<ServersTableColumnsScope>();
    assert(scope != null, 'No ServersTableColumnsScope above this widget');
    return scope!.columns;
  }

  @override
  bool updateShouldNotify(ServersTableColumnsScope oldWidget) => true;
}
