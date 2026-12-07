// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import 'measure_line_width.dart';

/// The lines of [style] a row paints. The row's extent grows by what those
/// lines grow under the text scale.
typedef RowText = ({int lines, TextStyle style});

/// The height of a row that paints [lines] of [style], under the context's
/// text scale.
///
/// [designHeight] is the row at text ×1.0, in the same pixels as [style] (the
/// interface scale is already in both). The lines grow by what the text engine
/// paints and the padding stays at the size the frame gives it, so at ×1.0 the
/// row is [designHeight]. A list still hands every row one extent and builds
/// only the rows in view.
double textRowExtent({
  required BuildContext context,
  required double designHeight,
  required TextStyle style,
  required int lines,
}) {
  if (lines <= 0) return designHeight;
  final scaled = lineHeightOf(context, style);
  final design = lineHeightOf(context, style, textScaler: TextScaler.noScaling);
  return designHeight + lines * (scaled - design);
}
