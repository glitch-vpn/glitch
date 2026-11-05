// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_metrics.dart';
import '../../../core/ui/choice_rows.dart';

/// K12's columns, which the head and every line share. Ping, protocol and
/// updated keep a fixed width, so a ping stays under «Ping» whatever the name;
/// the server column takes what the table's width leaves.
class TableColumns {
  static const ping = 56.0;
  static const protocol = 120.0;
  static const updated = 80.0;

  /// The ⋮ slot that ends every line, menu or not.
  static const menuSlot = ChoiceRow.trailingSlot;

  /// The least the server column keeps before the table gives up its width.
  static const serverMinimum = 80.0;

  /// A line's own padding.
  static EdgeInsets linePadding(GlitchMetrics metrics) =>
      EdgeInsets.only(left: metrics.spacingXs, right: metrics.spacingMd);

  /// The gap between two columns.
  static double gutter(GlitchMetrics metrics) => metrics.spacingLg;

  /// What a line holds after the updated column: the gutter and the ⋮ slot.
  static double menuCell(GlitchMetrics metrics) =>
      gutter(metrics) + menuSlot * metrics.scale;
}
