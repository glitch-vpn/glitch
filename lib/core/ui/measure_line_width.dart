// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// The width, rounded up to a whole pixel, that [text] takes on one line in
/// [style] laid over the inherited text style, at the context's text scale.
///
/// A layout that picks between two forms by whether a label fits measures it
/// here, so the choice agrees with what the label's own `Text` then paints.
double measureLineWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}

/// The height of one line of [style] at the context's text scale. The style
/// carries its size and its line height, as every token style does.
double lineHeightOf(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
