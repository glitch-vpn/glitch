// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// The height of one line of [style] under [textScaler].
///
/// The text engine paints a line on whole device pixels, so a line whose
/// product is not a whole pixel is taller or shorter than that product by a
/// fraction. A row sized from the product alone is short by that fraction.
double textLineExtent({
  required TextScaler textScaler,
  required TextStyle style,
  required double devicePixelRatio,
}) {
  final line = textScaler.scale(style.fontSize!) * style.height!;
  if (devicePixelRatio == 0) return line;
  return (line * devicePixelRatio).round() / devicePixelRatio;
}

/// The fixed extent of a list row under [textScaler].
///
/// [designHeight] is the row at text ×1.0, in the same pixels as [style] (the
/// interface scale is already in both). [lines] of [style] are what grow;
/// padding and glyphs stay at the size the frame gives them. At ×1.0 the
/// extent is [designHeight], so the row keeps the frame it was drawn at. The
/// list still hands every row one extent and builds only the rows in view.
double listRowExtent({
  required double designHeight,
  required TextScaler textScaler,
  required TextStyle style,
  required int lines,
  required double devicePixelRatio,
}) {
  final designLine = textLineExtent(
    textScaler: TextScaler.noScaling,
    style: style,
    devicePixelRatio: devicePixelRatio,
  );
  final scaledLine = textLineExtent(
    textScaler: textScaler,
    style: style,
    devicePixelRatio: devicePixelRatio,
  );
  return designHeight + lines * (scaledLine - designLine);
}
