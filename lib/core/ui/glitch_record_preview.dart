// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'config_editor/config_editor_body.dart';
import 'glitch_field.dart';
import 'glitch_field_box.dart';

/// K31's preview: the lines of a log or of the Routing Inspector, numbered in
/// the config editor's read-only field (F2) and drawn without colour. It
/// shares the editor's look but not its single paragraph, since laying out one
/// paragraph over a whole document grows with the square of its text-direction
/// changes: each line is laid out on its own, and only the lines in view.
///
/// A selection stays inside one line. A long line wraps without taking another
/// number. The field grows with its lines and then scrolls inside; lay it out
/// under a `BudgetedColumn` to have it give way to what stands beside it.
/// Under an unbounded height every line is laid out.
class GlitchRecordPreview extends StatefulWidget {
  const GlitchRecordPreview({required this.lines, super.key});

  /// One entry per line, oldest first. Empty draws one blank line, as splitting
  /// an empty string does, so the field keeps its height.
  final List<String> lines;

  /// The lines joined. The preview itself never joins them to lay out.
  String get text => lines.join('\n');

  @override
  State<GlitchRecordPreview> createState() => _GlitchRecordPreviewState();
}

class _GlitchRecordPreviewState extends State<GlitchRecordPreview> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.lines.isEmpty ? const [''] : widget.lines;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final textStyle = tokens.typography.code.copyWith(color: colors.fg);
    final numberStyle = tokens.typography.codeS.copyWith(color: colors.mutedFg);
    final textScaler = MediaQuery.textScalerOf(context);
    final numbered = lines.length > 1;
    final numberWidth =
        numbered
            ? lineNumberWidth('${lines.length}'.length, numberStyle, textScaler)
            : 0.0;

    return GlitchFieldBox(
      minHeight: GlitchField.regularHeight * metrics.scale,
      look:
          (hovered) => (
            fill: colors.bg,
            ring: hovered ? colors.fg : colors.strongMuted,
          ),
      child: ConfigEditorBody.scrollbar(
        context,
        controller: _scroll,
        child: ListView.builder(
          controller: _scroll,
          shrinkWrap: true,
          padding: EdgeInsets.symmetric(
            horizontal: metrics.spacingSm,
            vertical: GlitchField.textVerticalPadding * metrics.scale,
          ),
          itemCount: lines.length,
          itemBuilder:
              (context, index) => _RecordLine(
                text: lines[index],
                number: numbered ? index + 1 : null,
                numberWidth: numberWidth,
                textStyle: textStyle,
                numberStyle: numberStyle,
                textScaler: textScaler,
              ),
        ),
      ),
    );
  }
}

/// One line: its number, when the preview has more than one, and its text,
/// wrapped under the number's column.
class _RecordLine extends StatelessWidget {
  const _RecordLine({
    required this.text,
    required this.number,
    required this.numberWidth,
    required this.textStyle,
    required this.numberStyle,
    required this.textScaler,
  });

  final String text;
  final int? number;
  final double numberWidth;
  final TextStyle textStyle;
  final TextStyle numberStyle;
  final TextScaler textScaler;

  @override
  Widget build(BuildContext context) {
    final number = this.number;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (number != null) ...[
          ExcludeSemantics(
            child: SizedBox(
              width: numberWidth,
              child: lineNumberText(
                '$number',
                style: numberStyle,
                textScaler: textScaler,
                lineHeight: textStyle.fontSize! * textStyle.height!,
              ),
            ),
          ),
          SizedBox(width: context.tokens.metrics.spacingSm),
        ],
        Expanded(
          child: SelectionArea(
            child: Text(text, style: textStyle, textScaler: textScaler),
          ),
        ),
      ],
    );
  }
}
