// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/glitch_tokens.dart';
import '../../theme/glitch_metrics.dart';
import '../glitch_tap_target.dart';
import '../../../i18n/translations.g.dart';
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

/// The width of the gutter's column for numbers of up to [digits] digits.
double lineNumberWidth(int digits, TextStyle style, TextScaler scaler) {
  final painter = TextPainter(
    text: TextSpan(text: '0' * digits, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// A number, or the rows of numbers, of the gutter: right-aligned and held to
/// the editor's [lineHeight] so each stands on the first row of its line.
Widget lineNumberText(
  String numbers, {
  required TextStyle style,
  required TextScaler textScaler,
  required double lineHeight,
}) => Text(
  numbers,
  textAlign: TextAlign.right,
  softWrap: false,
  style: style,
  textScaler: textScaler,
  strutStyle: StrutStyle(
    fontSize: style.fontSize,
    fontFamily: style.fontFamily,
    height: lineHeight / style.fontSize!,
    forceStrutHeight: true,
  ),
);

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
/// value.
class ConfigEditorBody extends StatefulWidget {
  const ConfigEditorBody({
    required this.controller,
    required this.editor,
    required this.focusNode,
    required this.editable,
    required this.textStyle,
    required this.padding,
    this.followsCaret = false,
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

  /// Whether a value entered whole shows its end, where the caret stands,
  /// rather than its first line.
  final bool followsCaret;

  /// The editor's vertical scrollbar over [child]: the thumb drawn at all
  /// times, `spacing-2xs` from the ring.
  static Widget scrollbar(
    BuildContext context, {
    required ScrollController controller,
    required Widget child,
  }) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    return RawScrollbar(
      controller: controller,
      thumbVisibility: true,
      // The thumb is drawn, not faded in, so a renderer that holds its
      // animations still shows it.
      fadeDuration: Duration.zero,
      timeToFade: Duration.zero,
      thickness: thumbThickness * metrics.scale,
      thumbColor: tokens.colors.divider,
      radius: Radius.circular(metrics.roundPill),
      crossAxisMargin: metrics.spacing2xs,
      mainAxisMargin: metrics.spacing2xs,
      child: child,
    );
  }

  @override
  State<ConfigEditorBody> createState() => _ConfigEditorBodyState();
}

class _ConfigEditorBodyState extends State<ConfigEditorBody> {
  final _scroll = ScrollController();

  /// The editor keeps its state, and with it the keyboard's connection, as a
  /// line break gives it a gutter to stand beside and takes it away.
  final _editorKey = GlobalKey();

  late TextEditingValue _lastValue;

  /// The lines drawn folded, by index; empty while the value is edited.
  final _folded = <int>{};

  String? _analyzedText;
  Map<int, int> _ranges = const {};
  List<(int, int)> _bounds = const [];
  List<ConfigSyntaxSpan> _spans = const [];

  String? _wrappedText;
  double? _wrappedWidth;
  TextStyle? _wrappedStyle;
  TextScaler? _wrappedScaler;
  List<int> _wrappedCounts = const [];

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
    _lastValue = widget.controller.value;
    widget.controller.addListener(_onValueChange);
  }

  @override
  void didUpdateWidget(ConfigEditorBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChange);
      widget.focusNode.addListener(_onFocusChange);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onValueChange);
      _lastValue = widget.controller.value;
      widget.controller.addListener(_onValueChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    widget.controller.removeListener(_onValueChange);
    _scroll.dispose();
    super.dispose();
  }

  /// Focus swaps the fold view for the field, and editing starts unfolded: a
  /// fold is a line number, and typing moves the lines under it.
  void _onFocusChange() {
    if (widget.focusNode.hasFocus) _folded.clear();
    setState(() {});
  }

  /// A value that takes the place of the whole text shows from its first line,
  /// except under [ConfigEditorBody.followsCaret]; an edit within the text
  /// leaves the scroll to the caret. A value set by the app rather than entered
  /// arrives without a selection.
  void _onValueChange() {
    final previous = _lastValue;
    final value = _lastValue = widget.controller.value;
    if (widget.followsCaret || value.text == previous.text) return;
    final replacesAll =
        previous.text.isEmpty ||
        !value.selection.isValid ||
        (previous.selection.start == 0 &&
            previous.selection.end == previous.text.length);
    if (replacesAll) unawaited(_showFirstLine());
  }

  /// The field scrolls to its caret in a callback after the frame, which the
  /// end of the frame follows.
  Future<void> _showFirstLine() async {
    await WidgetsBinding.instance.endOfFrame;
    if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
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

  void _clearAnalysis() {
    if (_analyzedText == null && _wrappedText == null) return;
    _analyzedText = null;
    _folded.clear();
    _ranges = const {};
    _bounds = const [];
    _spans = const [];
    _wrappedText = null;
    _wrappedCounts = const [];
  }

  List<int> _countsFor({
    required String text,
    required TextStyle style,
    required double width,
    required TextScaler textScaler,
  }) {
    if (_wrappedText == text &&
        _wrappedWidth == width &&
        _wrappedStyle == style &&
        _wrappedScaler == textScaler) {
      return _wrappedCounts;
    }
    _wrappedText = text;
    _wrappedWidth = width;
    _wrappedStyle = style;
    _wrappedScaler = textScaler;
    return _wrappedCounts = wrappedLineCounts(
      text: text,
      style: style,
      width: width,
      textScaler: textScaler,
    );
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
    final editor = KeyedSubtree(key: _editorKey, child: widget.editor);

    return LayoutBuilder(
      builder: (context, constraints) {
        final scrolls = constraints.hasBoundedHeight;

        Widget content = ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final text = widget.controller.text;
            if (!text.contains('\n') || !isHighlightable(text)) {
              _clearAnalysis();
              return editor;
            }
            _analyze(text);

            final foldable = _ranges.isNotEmpty;
            final showFolded =
                _folded.isNotEmpty &&
                !(widget.editable && widget.focusNode.hasFocus);
            final lineCount =
                _bounds.isEmpty ? countLines(text) : _bounds.length;

            // The widest number is the last.
            final digits = '$lineCount'.length;
            final numberWidth = lineNumberWidth(
              digits,
              numberStyle,
              textScaler,
            );
            final chevronWidth = foldable ? _Gutter.chevronWidth(metrics) : 0.0;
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

            final counts = _countsFor(
              text: folded?.plainText ?? text,
              style: widget.textStyle,
              // The editable keeps the caret's width and one logical pixel
              // beside it free (`RenderEditable._caretMargin`); the caret is
              // drawn `metrics.scale` wide (`GlitchField`'s `cursorWidth`).
              // The fold view is a plain `Text` and wraps at the full width.
              width: folded == null ? textWidth - 1 - metrics.scale : textWidth,
              textScaler: textScaler,
            );
            final lines =
                folded?.visibleLines ??
                List.generate(counts.length, (index) => index);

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

            final body =
                folded == null
                    ? editor
                    : _FoldedView(
                      folded: folded,
                      counts: counts,
                      textStyle: widget.textStyle,
                      textScaler: textScaler,
                      lineHeight: lineHeight,
                      onStartEditing: widget.editable ? _startEditing : null,
                    );

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Gutter(
                  numberWidth: numberWidth,
                  foldable: foldable,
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
        // The editor keeps its scrolling to itself: a sheet reads the
        // notifications that reach it as its own body's.
        return NotificationListener<ViewportNotificationMixin>(
          onNotification: (_) => true,
          child: ConfigEditorBody.scrollbar(
            context,
            controller: _scroll,
            child: SingleChildScrollView(
              controller: _scroll,
              padding: widget.padding,
              child: content,
            ),
          ),
        );
      },
    );
  }
}

/// The folded value as text. With [onStartEditing], a tap names the line it
/// hit; without, the text is only selectable.
class _FoldedView extends StatelessWidget {
  const _FoldedView({
    required this.folded,
    required this.counts,
    required this.textStyle,
    required this.textScaler,
    required this.lineHeight,
    required this.onStartEditing,
  });

  final FoldedConfigText folded;
  final List<int> counts;
  final TextStyle textStyle;
  final TextScaler textScaler;
  final double lineHeight;
  final ValueChanged<int>? onStartEditing;

  @override
  Widget build(BuildContext context) {
    final view = Text.rich(
      folded.span,
      style: textStyle,
      textScaler: textScaler,
    );
    final onStartEditing = this.onStartEditing;
    if (onStartEditing == null) return SelectionArea(child: view);
    return MouseRegion(
      cursor: SystemMouseCursors.text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) {
          var row = (details.localPosition.dy / lineHeight).floor();
          for (var at = 0; at < counts.length; at++) {
            row -= counts[at];
            if (row < 0) {
              onStartEditing(folded.visibleLines[at]);
              return;
            }
          }
          onStartEditing(folded.visibleLines.last);
        },
        child: view,
      ),
    );
  }
}

class _Chevron {
  const _Chevron({required this.line, required this.row, required this.closed});

  final int line;
  final int row;
  final bool closed;
}

/// The numbers column and, beside a value that folds, the chevron of each fold
/// (F2, *Config editor*).
class _Gutter extends StatelessWidget {
  const _Gutter({
    required this.numberWidth,
    required this.foldable,
    required this.numbers,
    required this.numberStyle,
    required this.textScaler,
    required this.lineHeight,
    required this.chevrons,
    required this.onToggle,
  });

  final double numberWidth;
  final bool foldable;
  final String numbers;
  final TextStyle numberStyle;
  final TextScaler textScaler;
  final double lineHeight;
  final List<_Chevron> chevrons;
  final ValueChanged<int> onToggle;

  static const _chevronSize = 12.0;

  /// The chevron's slot and its gap from the number.
  static double chevronWidth(GlitchMetrics metrics) =>
      metrics.spacing2xs + _chevronSize * metrics.scale;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final chevronWidth = foldable ? _Gutter.chevronWidth(metrics) : 0.0;
    final t = context.t;
    return SizedBox(
      width: numberWidth + chevronWidth,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: numberWidth,
              child: lineNumberText(
                numbers,
                style: numberStyle,
                textScaler: textScaler,
                lineHeight: lineHeight,
              ),
            ),
          ),
          for (final chevron in chevrons)
            Positioned(
              top: chevron.row * lineHeight,
              left: numberWidth,
              right: 0,
              height: lineHeight,
              child: Builder(
                builder: (context) {
                  final label =
                      chevron.closed ? t.common.unfold : t.common.fold;
                  return Tooltip(
                    message: label,
                    excludeFromSemantics: true,
                    child: GlitchTapTarget(
                      semanticLabel: label,
                      onTap: () => onToggle(chevron.line),
                      child: Padding(
                        padding: EdgeInsets.only(left: metrics.spacing2xs),
                        child: Center(
                          child: GlyphSlot(
                            icon:
                                chevron.closed
                                    ? tokens.icons.expand
                                    : tokens.icons.chevronDown,
                            size: _chevronSize,
                            color: tokens.colors.mutedFg,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
