// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The width, rounded up to a whole pixel, that [text] takes on one line in
/// [style] laid over the inherited text style, at the context's text scale.
///
/// A layout that picks between two forms by whether a label fits measures it
/// here, so the choice agrees with what the label's own `Text` then paints.
double measureLineWidth(BuildContext context, String text, TextStyle style) {
  final painter = _textPainter(context, text, style, maxLines: 1)..layout();
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}

/// The least width that keeps the text's longest unbreakable part whole.
double measureUnbrokenWidth(
  BuildContext context,
  String text,
  TextStyle style,
) {
  final painter =
      _textPainter(context, text, style)
        ..locale = Localizations.maybeLocaleOf(context)
        ..layout();
  final width = painter.minIntrinsicWidth;
  painter.dispose();
  return width;
}

TextPainter _textPainter(
  BuildContext context,
  String text,
  TextStyle style, {
  int? maxLines,
}) => TextPainter(
  text: TextSpan(
    text: text,
    style: DefaultTextStyle.of(context).style
        .merge(style)
        .merge(
          // As `Text` does under the system's bold text.
          MediaQuery.boldTextOf(context)
              ? const TextStyle(fontWeight: FontWeight.bold)
              : null,
        ),
  ),
  textDirection: Directionality.of(context),
  textScaler: MediaQuery.textScalerOf(context),
  maxLines: maxLines,
);

/// The height of one line of [style] at the context's text scale.
///
/// The text engine paints that line on a whole logical pixel at any device
/// pixel ratio, which is the height a `Text` of [style] takes. [textScaler]
/// measures the line at another scale; a row's extent passes
/// [TextScaler.noScaling] for the line at text ×1.0. The style
/// carries its size and its line height, as every token style does.
double lineHeightOf(
  BuildContext context,
  TextStyle style, {
  TextScaler? textScaler,
}) {
  assert(
    style.fontSize != null && style.height != null,
    'A measured line needs the style\'s size and line height',
  );
  final painter = TextPainter(
    text: TextSpan(text: ' ', style: style),
    textDirection: Directionality.of(context),
    textScaler: textScaler ?? MediaQuery.textScalerOf(context),
    maxLines: 1,
  );
  final height = painter.preferredLineHeight;
  painter.dispose();
  return height;
}

/// [minimum], or one line of [style] at the context's text scale with
/// [clearance] above and below it where that is taller.
double heightHoldingLine(
  BuildContext context,
  TextStyle style, {
  required double minimum,
  required double clearance,
}) => math.max(minimum, lineHeightOf(context, style) + 2 * clearance);
