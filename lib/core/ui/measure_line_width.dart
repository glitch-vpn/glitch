// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The width, rounded up to a whole pixel, that [text] takes on one line in
/// [style] laid over the inherited text style, at the context's text scale.
///
/// A layout that picks between two forms by whether a label fits measures it
/// here, so the choice agrees with what the label's own `Text` then paints. A
/// line measured before is not shaped again.
double measureLineWidth(BuildContext context, String text, TextStyle style) {
  final line = (
    text: text,
    style: _paintedStyle(context, style),
    direction: Directionality.of(context),
    scaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    unbroken: false,
  );
  return _lineWidths.widthOf(line);
}

/// The end of the last line when [text] wraps within [width].
double measureLastLineWidth(
  BuildContext context,
  String text,
  TextStyle style,
  double width,
) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: _paintedStyle(context, style)),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
  )..layout(maxWidth: width);
  final last = painter.computeLineMetrics().last.width;
  painter.dispose();
  return last.ceilToDouble();
}

typedef _Line =
    ({
      String text,
      TextStyle style,
      TextDirection direction,
      TextScaler scaler,
      Locale? locale,

      /// The width of the longest unbreakable part instead of the whole line.
      bool unbroken,
    });

final _lineWidths = _LineWidths();

/// The widths of the lines measured last, forgotten when the system's fonts
/// change.
class _LineWidths {
  _LineWidths() {
    PaintingBinding.instance.systemFonts.addListener(_widths.clear);
  }

  /// More than one screen measures at once, and a settings page holds up to
  /// three texts a row.
  static const _capacity = 256;

  /// From the line asked for longest ago to the latest.
  final _widths = <_Line, double>{};

  double widthOf(_Line line) {
    final width = _widths.remove(line) ?? _measure(line);
    _widths[line] = width;
    if (_widths.length > _capacity) _widths.remove(_widths.keys.first);
    return width;
  }

  static double _measure(_Line line) {
    final painter = TextPainter(
      text: TextSpan(text: line.text, style: line.style),
      textDirection: line.direction,
      textScaler: line.scaler,
      locale: line.locale,
      maxLines: line.unbroken ? null : 1,
    )..layout();
    final width =
        line.unbroken
            ? painter.minIntrinsicWidth
            : painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }
}

/// Whether the system draws text of [style] larger than the design does, which
/// is where a line written to a budget may take more room.
bool isTextEnlarged(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize!) > style.fontSize!;

/// The least width that keeps the text's longest unbreakable part whole, kept
/// as [measureLineWidth] keeps its own.
double measureUnbrokenWidth(
  BuildContext context,
  String text,
  TextStyle style,
) => _lineWidths.widthOf((
  text: text,
  style: _paintedStyle(context, style),
  direction: Directionality.of(context),
  scaler: MediaQuery.textScalerOf(context),
  locale: Localizations.maybeLocaleOf(context),
  unbroken: true,
));

/// [style] as a `Text` in [context] paints it, bold under the system's bold
/// text.
TextStyle _paintedStyle(BuildContext context, TextStyle style) =>
    DefaultTextStyle.of(context).style
        .merge(style)
        .merge(
          MediaQuery.boldTextOf(context)
              ? const TextStyle(fontWeight: FontWeight.bold)
              : null,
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
