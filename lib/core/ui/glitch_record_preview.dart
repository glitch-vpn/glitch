// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'config_editor/config_editor_body.dart';
import 'glitch_field.dart';

/// K31's preview: the lines of a log or of the Routing Inspector, numbered in
/// the config editor's read-only field (F2) and drawn without colour. It
/// shares the editor's look but not its single paragraph, since laying out one
/// paragraph over a whole document grows with the square of its text-direction
/// changes: each line is laid out on its own, and only the lines in view.
///
/// A selection stays inside one line. A long line wraps without taking another
/// number. The field grows with its lines and then scrolls inside; lay it out
/// under a `BudgetedColumn` to have it give way to what stands beside it.
class GlitchRecordPreview extends StatefulWidget {
  const GlitchRecordPreview({required this.text, super.key});

  final String text;

  @override
  State<GlitchRecordPreview> createState() => _GlitchRecordPreviewState();
}

class _GlitchRecordPreviewState extends State<GlitchRecordPreview> {
  final _scroll = ScrollController();
  late List<String> _lines = widget.text.split('\n');
  bool _hovered = false;

  @override
  void didUpdateWidget(GlitchRecordPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _lines = widget.text.split('\n');
  }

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
    final scale = metrics.scale;
    final textStyle = tokens.typography.code.copyWith(color: colors.fg);
    final numberStyle = tokens.typography.codeS.copyWith(color: colors.mutedFg);
    final lineHeight = textStyle.fontSize! * textStyle.height!;
    final textScaler = MediaQuery.textScalerOf(context);
    final radius = BorderRadius.circular(metrics.roundControl);
    final numbered = _lines.length > 1;
    final numberWidth =
        numbered
            ? _numberWidth('${_lines.length}', numberStyle, textScaler)
            : 0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.text,
      child: DecoratedBox(
        decoration: BoxDecoration(color: colors.bg, borderRadius: radius),
        position: DecorationPosition.background,
        child: Container(
          constraints: BoxConstraints(
            minHeight: GlitchField.regularHeight * scale,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: _hovered ? colors.fg : colors.strongMuted,
              width: scale,
            ),
          ),
          child: RawScrollbar(
            controller: _scroll,
            thumbVisibility: true,
            fadeDuration: Duration.zero,
            timeToFade: Duration.zero,
            thickness: ConfigEditorBody.thumbThickness * scale,
            thumbColor: colors.divider,
            radius: Radius.circular(metrics.roundPill),
            crossAxisMargin: metrics.spacing2xs,
            mainAxisMargin: metrics.spacing2xs,
            child: ListView.builder(
              controller: _scroll,
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(
                horizontal: metrics.spacingSm,
                vertical: GlitchField.textVerticalPadding * scale,
              ),
              itemCount: _lines.length,
              itemBuilder:
                  (context, index) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (numbered) ...[
                        ExcludeSemantics(
                          child: SizedBox(
                            width: numberWidth.toDouble(),
                            child: Text(
                              '${index + 1}',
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
                        SizedBox(width: metrics.spacingSm),
                      ],
                      Expanded(
                        child: SelectionArea(
                          child: Text(
                            _lines[index],
                            style: textStyle,
                            textScaler: textScaler,
                          ),
                        ),
                      ),
                    ],
                  ),
            ),
          ),
        ),
      ),
    );
  }

  static double _numberWidth(
    String digits,
    TextStyle style,
    TextScaler scaler,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: '0' * digits.length, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
