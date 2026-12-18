// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_table_head_label.dart';
import 'table_column_layout.dart';
import 'text_row_extent.dart';

/// K5's head: the columns' captions over a `border` rule, and K5's
/// [ColumnHandle] on the edge of every column the user can resize. The captions
/// and the columns' widths are the table's, from [TableColumnLayoutScope].
class GlitchTableHead extends StatelessWidget {
  const GlitchTableHead({
    required this.captions,
    required this.gap,
    this.padding = EdgeInsets.zero,
    this.resizable = true,
    super.key,
  });

  static const height = 24.0;

  /// The width of the handle's hit zone, which reaches into the columns on both
  /// sides of a gap narrower than it.
  static const edgeZone = 24.0;

  /// The caption of each column, by its id.
  final Map<String, Widget> captions;

  /// The gap between two columns, already scaled.
  final double gap;

  /// Where the head's captions begin and end, already scaled; a line's own
  /// padding, and the cell that ends it.
  final EdgeInsets padding;

  /// Whether the head draws K5's edges. A television's D-pad cannot drag one.
  final bool resizable;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final layout = TableColumnLayoutScope.of(context);
    final columns = layout.columns;
    final handleLabels = {
      if (resizable)
        for (var index = 0; index < columns.length - 1; index++)
          if (layout.edgeOwnerAfter(index) case final owner?)
            if (captions[owner.id] case GlitchTableHeadLabel(:final text))
              owner.id: text,
    };

    // An overline grows past [height] above text ×1.0, and a head that stays
    // [height] clips the caption.
    return SizedBox(
      height: textRowExtent(
        context: context,
        designHeight: height * scale,
        style: tokens.typography.overline,
        lines: 1,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: tokens.colors.border, width: scale),
          ),
        ),
        child: Padding(
          padding: padding,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final zone = edgeZone * scale;
              return Stack(
                children: [
                  Positioned.fill(
                    child: Row(
                      spacing: gap,
                      children: [
                        for (final column in columns)
                          layout.cell(
                            column.id,
                            ExcludeSemantics(
                              excluding: handleLabels.containsKey(column.id),
                              child: captions[column.id]!,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (resizable)
                    for (var i = 0; i < columns.length - 1; i++)
                      if (layout.edgeOwnerAfter(i) case final owner?)
                        Positioned(
                          left:
                              _gapCenter(layout, i, constraints.maxWidth, gap) -
                              zone / 2,
                          width: zone,
                          top: 0,
                          bottom: 0,
                          child: ColumnHandle(
                            layout: layout,
                            columnId: owner.id,
                            label: handleLabels[owner.id],
                          ),
                        ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// The middle of the gap after the column at [index]: counted from the left
  /// while the column that takes the rest lies right of it, from the right
  /// after.
  static double _gapCenter(
    TableColumnLayout layout,
    int index,
    double innerWidth,
    double gap,
  ) {
    final columns = layout.columns;
    if (layout.restIndex > index) {
      var before = index * gap;
      for (var i = 0; i <= index; i++) {
        before += layout.widthOf(columns[i].id);
      }
      return before + gap / 2;
    }
    var after = (columns.length - 2 - index) * gap;
    for (var i = index + 1; i < columns.length; i++) {
      after += layout.widthOf(columns[i].id);
    }
    return innerWidth - after - gap / 2;
  }
}

/// K5's edge of a resizable column: a hairline that the user drags to widen the
/// column, toward the column that takes the rest being narrower, or double
/// clicks to put the column's default width back. The pointer holds the
/// column's edge, which the column that takes the rest gives way to.
class ColumnHandle extends StatefulWidget {
  const ColumnHandle({
    required this.layout,
    required this.columnId,
    this.label,
    super.key,
  });

  final TableColumnLayout layout;

  /// The column the edge resizes.
  final String columnId;

  /// The column's caption, which is what a screen reader calls the edge.
  final String? label;

  /// K5's handle.
  static const hairlineHeight = 12.0;

  @override
  State<ColumnHandle> createState() => _ColumnHandleState();
}

class _ColumnHandleState extends State<ColumnHandle> {
  static const _accessibilityStep = 8.0;

  bool _hovered = false;
  bool _dragging = false;
  double _startWidth = 0;
  double _startX = 0;

  void _start(DragStartDetails details) {
    _startWidth = widget.layout.widthOf(widget.columnId);
    _startX = details.globalPosition.dx;
    setState(() => _dragging = true);
  }

  void _update(DragUpdateDetails details) {
    final scale = context.tokens.metrics.scale;
    final travel = details.globalPosition.dx - _startX;
    final scaledWidth =
        widget.layout.growsLeftward(widget.columnId)
            ? _startWidth - travel
            : _startWidth + travel;
    widget.layout.onResize?.call((
      widget.columnId,
      widget.layout.clamp(widget.columnId, scaledWidth / scale),
    ));
  }

  void _end() {
    setState(() => _dragging = false);
    widget.layout.onResizeEnd?.call(widget.columnId);
  }

  void _resizeTo(double width) {
    widget.layout.onResize?.call((widget.columnId, width));
    widget.layout.onResizeEnd?.call(widget.columnId);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final hairline = switch ((_dragging, _hovered)) {
      (true, _) => colors.fg,
      (_, true) => colors.mutedFg,
      _ => colors.border,
    };

    final handle = MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: _start,
        onHorizontalDragUpdate: _update,
        onHorizontalDragEnd: (_) => _end(),
        onHorizontalDragCancel: _end,
        onDoubleTap: () => widget.layout.onReset?.call(widget.columnId),
        child: Center(
          child: AnimatedContainer(
            duration: GlitchMotion.stateDuration,
            curve: GlitchMotion.stateCurve,
            color: hairline,
            width: metrics.scale,
            height: ColumnHandle.hairlineHeight * metrics.scale,
          ),
        ),
      ),
    );
    final name = widget.label;
    if (name == null) return handle;
    final layout = widget.layout;
    final column = widget.columnId;
    final width = layout.widthOf(column) / metrics.scale;
    final wider = layout.clamp(column, width + _accessibilityStep);
    final narrower = layout.clamp(column, width - _accessibilityStep);
    final resizable = layout.onResize != null;
    final reset = layout.onReset;
    return Semantics(
      container: true,
      slider: true,
      label: name,
      value: '${width.round()}',
      increasedValue: wider > width ? '${wider.round()}' : null,
      decreasedValue: narrower < width ? '${narrower.round()}' : null,
      onIncrease: resizable && wider > width ? () => _resizeTo(wider) : null,
      onDecrease:
          resizable && narrower < width ? () => _resizeTo(narrower) : null,
      onTap: reset == null ? null : () => reset(column),
      child: handle,
    );
  }
}
