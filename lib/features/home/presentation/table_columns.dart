// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_metrics.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/table_column_layout.dart';

/// The advanced servers table's columns the user can resize, named as
/// [StoredTable.servers] stores them. The server column is not among them: it
/// takes what the others leave.
enum ServersTableColumn { ping, protocol, updated }

/// K12's columns, which the head and every line share. A line keeps each
/// column at the width the head gives it, so a ping stays under «Ping» whatever
/// the name; the server column takes what the table's width leaves. The widths
/// here are the defaults and the least a column keeps; the user's own are
/// stored under [StoredTable.servers].
class TableColumns {
  /// The id of the column that takes the rest.
  static const serverId = 'server';

  /// The least the server column keeps before the table gives up its width.
  static const serverMinimum = 80.0;

  /// The columns in drawing order.
  static final columns = [
    const TableColumn.rest(id: serverId, minimumWidth: serverMinimum),
    TableColumn(
      id: ServersTableColumn.ping.name,
      defaultWidth: ping,
      minimumWidth: pingMinimum,
    ),
    TableColumn(
      id: ServersTableColumn.protocol.name,
      defaultWidth: protocol,
      minimumWidth: protocolMinimum,
    ),
    TableColumn(
      id: ServersTableColumn.updated.name,
      defaultWidth: updated,
      minimumWidth: updatedMinimum,
    ),
  ];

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

  /// A line's own padding.
  static EdgeInsets linePadding(GlitchMetrics metrics) =>
      EdgeInsets.only(left: metrics.spacingXs, right: metrics.spacingMd);

  /// The gap between two columns.
  static double gutter(GlitchMetrics metrics) => metrics.spacingLg;

  /// Everything in the table's width but the server column and the three
  /// resizable ones: the outer padding, a line's own padding, the actions cell and
  /// the gutters between the four columns.
  static double reservedWidth(GlitchMetrics metrics) =>
      2 * metrics.spacingSm +
      metrics.spacingXs +
      actionsCell(metrics) +
      metrics.spacingMd +
      3 * gutter(metrics);

  /// What a line holds after the updated column: the gutter and the actions.
  static double actionsCell(GlitchMetrics metrics) =>
      gutter(metrics) + actionsWidth(metrics);
}
