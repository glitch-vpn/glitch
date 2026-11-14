// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../theme/glitch_tokens.dart';
import '../glyph_slot.dart';
import 'config_editing_controller.dart';
import 'config_folds.dart';
import 'config_syntax.dart';
import 'folded_config_text.dart';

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
/// an empty row under each wrapped continuation. [numbers] are the lines' own
/// numbers when some are folded away; by default they run from 1.
String gutterText(List<int> counts, {List<int>? numbers}) {
  final rows = <String>[];
  for (var line = 0; line < counts.length; line++) {
    rows.add('${numbers == null ? line + 1 : numbers[line]}');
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
///
/// A JSON or YAML value that is highlighted also folds. A `TextField` cannot
/// hide lines, so a folded value is drawn by a view of its own, a projection of
/// the controller's text: the field is only ever shown with every line, and it
/// takes the place of the view the moment it is focused, which unfolds the
/// value. The text is never edited through a fold, and the fold view is a
/// reading of it that holds no copy.
class ConfigEditorBody extends StatefulWidget {
  const ConfigEditorBody({
    required this.controller,
    required this.editor,
    required this.focusNode,
    required this.editable,
    required this.textStyle,
    required this.padding,
    super.key,
  });

  /// The 4-wide thumb sits `spacing-2xs` from the ring.
  static const thumbThickness = 4.0;

  final TextEditingController controller;
  final Widget editor;
  final FocusNode focusNode;

  /// Whether a tap on a folded value starts editing it. A read-only value
  /// stays a selectable view.
  final bool editable;
  final TextStyle textStyle;
  final EdgeInsets padding;

  @override
  State<ConfigEditorBody> createState() => _ConfigEditorBodyState();
}

class _ConfigEditorBodyState extends State<ConfigEditorBody> {
  static const _chevronSize = 12.0;

  final _scroll = ScrollController();

  /// The lines drawn folded, by index; empty while the value is edited.
  final _folded = <int>{};

  String? _analyzedText;
  Map<int, int> _ranges = const {};
  List<(int, int)> _bounds = const [];
  List<ConfigSyntaxSpan> _spans = const [];

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(ConfigEditorBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChange);
      widget.focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    _scroll.dispose();
    super.dispose();
  }

  /// Focus swaps the fold view for the field, and editing starts unfolded: a
  /// fold is a line number, and typing moves the lines under it.
  void _onFocusChange() {
    if (widget.focusNode.hasFocus) _folded.clear();
    setState(() {});
  }

  void _analyze(String text) {
    if (_analyzedText == text) return;
    _analyzedText = text;
    _folded.clear();
    _bounds = const [];
    _spans = const [];
    _ranges = configFoldRanges(text);
    if (_ranges.isEmpty) return;
    _bounds = configLineBounds(text);
    _spans =
        widget.controller is ConfigEditingController
            ? (widget.controller as ConfigEditingController).spans
            : highlightConfig(text);
  }

  void _toggle(int line) {
    if (widget.focusNode.hasFocus) widget.focusNode.unfocus();
    setState(() {
      if (!_folded.remove(line)) _folded.add(line);
    });
  }

  /// A tap on a folded value puts the caret at the start of the line it hit
  /// and gives the field the focus. The field is not in the tree while the
  /// value is folded, so the value unfolds first and the focus follows.
  void _startEditing(int line) {
    final offset = _bounds[line].$1;
    setState(_folded.clear);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.controller.selection = TextSelection.collapsed(offset: offset);
      widget.focusNode.requestFocus();
    });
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
            _analyze(text);

            final foldable = _ranges.isNotEmpty;
            final showFolded =
                _folded.isNotEmpty &&
                !(widget.editable && widget.focusNode.hasFocus);
            final lineCount =
                _bounds.isEmpty ? countLines(text) : _bounds.length;

            // The widest number is the last.
            final digits = '$lineCount'.length;
            final numberWidth = _numberWidth(digits, numberStyle, textScaler);
            final chevronWidth =
                foldable
                    ? metrics.spacing2xs + _chevronSize * metrics.scale
                    : 0.0;
            final gap = metrics.spacingSm;
            final textWidth =
                constraints.maxWidth -
                widget.padding.horizontal -
                numberWidth -
                chevronWidth -
                gap;

            final FoldedConfigText? folded =
                showFolded
                    ? FoldedConfigText(
                      text: text,
                      bounds: _bounds,
                      spans: _spans,
                      visibleLines: visibleConfigLines(
                        lineCount: _bounds.length,
                        ranges: _ranges,
                        folded: _folded,
                      ),
                      ranges: _ranges,
                      folded: _folded,
                      json: detectConfigFormat(text) == ConfigFormat.json,
                      style: widget.textStyle,
                      colors: colors,
                    )
                    : null;

            final counts = wrappedLineCounts(
              text: folded?.plainText ?? text,
              style: widget.textStyle,
              // The editable keeps one logical pixel of its width for the caret.
              width: textWidth - 1,
              textScaler: textScaler,
            );
            final lines =
                folded?.visibleLines ??
                List.generate(counts.length, (index) => index);

            // The row each foldable line stands on in the gutter.
            final chevrons = <_Chevron>[];
            if (foldable) {
              var row = 0;
              for (var at = 0; at < lines.length; at++) {
                if (_ranges.containsKey(lines[at])) {
                  chevrons.add(
                    _Chevron(
                      line: lines[at],
                      row: row,
                      closed: _folded.contains(lines[at]),
                    ),
                  );
                }
                row += counts[at];
              }
            }

            Widget body =
                folded == null
                    ? widget.editor
                    : _foldedView(folded, counts, textScaler);

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Gutter(
                  numberWidth: numberWidth,
                  chevronWidth: chevronWidth,
                  numbers: gutterText(
                    counts,
                    numbers: [for (final line in lines) line + 1],
                  ),
                  numberStyle: numberStyle,
                  textScaler: textScaler,
                  lineHeight: lineHeight,
                  chevrons: chevrons,
                  onToggle: _toggle,
                ),
                SizedBox(width: gap),
                Expanded(child: body),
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

  Widget _foldedView(
    FoldedConfigText folded,
    List<int> counts,
    TextScaler textScaler,
  ) {
    final lineHeight = widget.textStyle.fontSize! * widget.textStyle.height!;
    final view = Text.rich(
      folded.span,
      style: widget.textStyle,
      textScaler: textScaler,
    );
    if (!widget.editable) return SelectionArea(child: view);
    return MouseRegion(
      cursor: SystemMouseCursors.text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) {
          var row = (details.localPosition.dy / lineHeight).floor();
          for (var at = 0; at < counts.length; at++) {
            row -= counts[at];
            if (row < 0) {
              _startEditing(folded.visibleLines[at]);
              return;
            }
          }
          _startEditing(folded.visibleLines.last);
        },
        child: view,
      ),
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

class _Chevron {
  const _Chevron({required this.line, required this.row, required this.closed});

  final int line;
  final int row;
  final bool closed;
}

/// The numbers column and, beside a value that folds, a slot for each fold's
/// chevron, 4 from its number: `keyboard_arrow_down` open, `arrow_forward_ios`
/// folded. A line that opens no block leaves its slot empty.
class _Gutter extends StatelessWidget {
  const _Gutter({
    required this.numberWidth,
    required this.chevronWidth,
    required this.numbers,
    required this.numberStyle,
    required this.textScaler,
    required this.lineHeight,
    required this.chevrons,
    required this.onToggle,
  });

  final double numberWidth;
  final double chevronWidth;
  final String numbers;
  final TextStyle numberStyle;
  final TextScaler textScaler;
  final double lineHeight;
  final List<_Chevron> chevrons;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final gap = metrics.spacing2xs;
    return ExcludeSemantics(
      child: SizedBox(
        width: numberWidth + chevronWidth,
        child: Stack(
          children: [
            SizedBox(
              width: numberWidth,
              child: Text(
                numbers,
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
            for (final chevron in chevrons)
              Positioned(
                top: chevron.row * lineHeight,
                left: 0,
                right: 0,
                height: lineHeight,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onToggle(chevron.line),
                    child: Padding(
                      padding: EdgeInsets.only(left: numberWidth + gap),
                      child: Center(
                        child: GlyphSlot(
                          icon:
                              chevron.closed
                                  ? tokens.icons.expand
                                  : tokens.icons.chevronDown,
                          size: _ConfigEditorBodyState._chevronSize,
                          color: tokens.colors.mutedFg,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
