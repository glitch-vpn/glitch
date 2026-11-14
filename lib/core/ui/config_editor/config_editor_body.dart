// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../theme/glitch_tokens.dart';
import 'config_syntax.dart';

/// How many lines each numbered line of [text] takes when it wraps at
/// [width]: the gutter puts one number on the first and leaves the rest empty.
List<int> wrappedLineCounts({
  required String text,
  required TextStyle style,
  required double width,
  required TextScaler textScaler,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout(maxWidth: width);
  final counts = [0];
  for (final line in painter.computeLineMetrics()) {
    counts.last++;
    if (line.hardBreak) counts.add(0);
  }
  painter.dispose();
  // The painter may list the empty line after a final newline or not, and
  // ends the last line with a break either way: the lines are the text's own.
  if (counts.last == 0) counts.removeLast();
  while (counts.length < countLines(text)) {
    counts.add(1);
  }
  return counts;
}

/// The text of the gutter: a number on the first line of each numbered line,
/// an empty row under each wrapped continuation.
String gutterText(List<int> counts) {
  final rows = <String>[];
  for (var line = 0; line < counts.length; line++) {
    rows.add('${line + 1}');
    for (var extra = 1; extra < counts[line]; extra++) {
      rows.add('');
    }
  }
  return rows.join('\n');
}

/// The inside of the config editor's box: the text, with a column of line
/// numbers beside it once there is more than one line, scrolling vertically
/// when the box has a height to keep (F2, *Config editor*).
///
/// [editor] is the text field; its text and [textStyle] are the ones the gutter
/// is measured with, so a number stands on the first row of its line.
class ConfigEditorBody extends StatefulWidget {
  const ConfigEditorBody({
    required this.controller,
    required this.editor,
    required this.textStyle,
    required this.padding,
    super.key,
  });

  /// The 4-wide thumb sits `spacing-2xs` from the ring.
  static const thumbThickness = 4.0;

  final TextEditingController controller;
  final Widget editor;
  final TextStyle textStyle;
  final EdgeInsets padding;

  @override
  State<ConfigEditorBody> createState() => _ConfigEditorBodyState();
}

class _ConfigEditorBodyState extends State<ConfigEditorBody> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final textScaler = MediaQuery.textScalerOf(context);
    final numberStyle = tokens.typography.codeS.copyWith(color: colors.mutedFg);
    final lineHeight = widget.textStyle.fontSize! * widget.textStyle.height!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final scrolls = constraints.hasBoundedHeight;

        Widget content = ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final text = widget.controller.text;
            if (!text.contains('\n')) return widget.editor;

            // The widest number is the last.
            final digits = '${countLines(text)}'.length;
            final numberWidth = _numberWidth(digits, numberStyle, textScaler);
            final gap = metrics.spacingSm;
            final textWidth =
                constraints.maxWidth -
                widget.padding.horizontal -
                numberWidth -
                gap;
            final counts = wrappedLineCounts(
              text: text,
              style: widget.textStyle,
              // The editable keeps one logical pixel of its width for the caret.
              width: textWidth - 1,
              textScaler: textScaler,
            );

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    width: numberWidth,
                    child: Text(
                      gutterText(counts),
                      textAlign: TextAlign.right,
                      softWrap: false,
                      style: numberStyle,
                      textScaler: textScaler,
                      strutStyle: StrutStyle(
                        fontSize: numberStyle.fontSize,
                        fontFamily: numberStyle.fontFamily,
                        height: lineHeight / numberStyle.fontSize!,
                        forceStrutHeight: true,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: gap),
                Expanded(child: widget.editor),
              ],
            );
          },
        );

        if (!scrolls) {
          return Padding(padding: widget.padding, child: content);
        }
        return RawScrollbar(
          controller: _scroll,
          thumbVisibility: true,
          // The thumb is drawn, not faded in, so a renderer that holds its
          // animations still shows it.
          fadeDuration: Duration.zero,
          timeToFade: Duration.zero,
          thickness: ConfigEditorBody.thumbThickness * metrics.scale,
          thumbColor: colors.divider,
          radius: Radius.circular(metrics.roundPill),
          crossAxisMargin: metrics.spacing2xs,
          mainAxisMargin: metrics.spacing2xs,
          child: SingleChildScrollView(
            controller: _scroll,
            padding: widget.padding,
            child: content,
          ),
        );
      },
    );
  }

  static double _numberWidth(int digits, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: '0' * digits, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
