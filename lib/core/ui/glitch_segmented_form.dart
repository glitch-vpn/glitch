// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/glitch_tokens.dart';
import 'measure_line_width.dart';

/// What a segmented switch is drawn as (K14, «Segments that do not fit»).
enum SegmentedForm {
  /// Every choice in one row, at its natural width or more.
  row,

  /// Two even rows: the first holds half the choices rounded up.
  rows,

  /// One choice a row, the chosen one with a check.
  column,
}

/// The form a switch takes in [room], from the natural widths of its choices
/// (a label and its padding, without the least width of a segment).
///
/// One row while the widths add up to the room; from four choices on, two even
/// rows while the widest choice fits its cell, between [separator] wide lines;
/// otherwise a column. Two or three choices go from one row to the column. An
/// unbounded room leaves the row.
SegmentedForm chooseSegmentedForm({
  required List<double> naturalWidths,
  required double room,
  double separator = 1,
}) {
  if (!room.isFinite) return SegmentedForm.row;
  final total = naturalWidths.fold(0.0, (sum, width) => sum + width);
  if (total <= room) return SegmentedForm.row;
  final count = naturalWidths.length;
  if (count >= 4) {
    final cells = rowsFirstCount(count);
    final cell = (room - (cells - 1) * separator) / cells;
    if (naturalWidths.reduce(math.max) <= cell) return SegmentedForm.rows;
  }
  return SegmentedForm.column;
}

/// How many choices the first of two even rows holds: half, rounded up.
int rowsFirstCount(int count) => (count + 1) ~/ 2;

/// The widths of a row that fills [room]: equal while each choice holds its
/// label, a longer label taking its natural width and the others sharing the
/// rest equally.
List<double> sharedWidths(List<double> naturalWidths, double room) {
  final widths = List<double>.filled(naturalWidths.length, 0);
  final fixed = <int>{};
  while (true) {
    final remaining =
        room - fixed.fold(0.0, (sum, index) => sum + naturalWidths[index]);
    final share = remaining / (naturalWidths.length - fixed.length);
    final wider = [
      for (var index = 0; index < naturalWidths.length; index++)
        if (!fixed.contains(index) && naturalWidths[index] > share) index,
    ];
    if (wider.isEmpty) {
      for (var index = 0; index < widths.length; index++) {
        widths[index] = fixed.contains(index) ? naturalWidths[index] : share;
      }
      return widths;
    }
    fixed.addAll(wider);
    if (fixed.length == naturalWidths.length) return [...naturalWidths];
  }
}

/// The switches that choose a form: a label beside them is measured against
/// their natural width.
abstract class SegmentedSwitch extends StatelessWidget {
  const SegmentedSwitch({super.key});

  /// Whether the switch stretches over the room it is given in its one row.
  bool get fills;

  /// The widths its choices take at rest, without the least width of a segment.
  List<double> naturalWidths(BuildContext context);

  /// The width of its one row at rest.
  double rowWidth(BuildContext context) =>
      naturalWidths(context).fold(0.0, (sum, width) => sum + width);
}

/// A switch and the label it stands beside: on one line while the label and
/// the switch's one row fit the room, otherwise the label above it, at the
/// left, with the switch taking the whole width in whatever form it needs.
class GlitchLabelledSegmented extends StatelessWidget {
  const GlitchLabelledSegmented({
    required this.label,
    required this.labelStyle,
    required this.segmented,
    super.key,
  });

  final String label;
  final TextStyle labelStyle;
  final SegmentedSwitch segmented;

  /// The width of the label and the switch's one row on a line.
  double besideWidth(BuildContext context) =>
      measureLineWidth(context, label, labelStyle) +
      context.tokens.metrics.spacingSm +
      segmented.rowWidth(context);

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final text = Text(label, style: labelStyle);
    final besideWidth = this.besideWidth(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (besideWidth <= constraints.maxWidth) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.spacingSm,
            children: [
              text,
              // A line with no end gives the switch its natural width.
              if (!constraints.hasBoundedWidth)
                segmented
              else if (segmented.fills)
                Expanded(child: segmented)
              else
                Flexible(child: segmented),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: metrics.spacingXs,
          children: [text, segmented],
        );
      },
    );
  }
}

/// The track of a switch in one of its forms. The cells are the caller's
/// ([cell] builds each from its index, the form it stands in and the least
/// width a row gives it); this lays them out in the form the room asks for.
class SegmentedTrack extends StatelessWidget {
  const SegmentedTrack({
    required this.naturalWidths,
    required this.fill,
    required this.minCellWidth,
    required this.line,
    required this.cell,
    super.key,
  });

  final List<double> naturalWidths;

  /// The one row stretches over its room.
  final bool fill;

  /// The least width of a cell in the one row, in pixels.
  final double minCellWidth;

  /// The colour of the 1 px line between rows and between cells, or null for a
  /// gap of the same width that shows what is behind.
  final Color? line;

  final Widget Function(int index, SegmentedForm form, double minWidth) cell;

  @override
  Widget build(BuildContext context) {
    final separator = context.tokens.metrics.scale;
    final count = naturalWidths.length;

    Widget betweenCells() =>
        line == null
            ? SizedBox(width: separator)
            : SizedBox(width: separator, child: ColoredBox(color: line!));
    Widget betweenRows() =>
        line == null
            ? SizedBox(height: separator)
            : SizedBox(height: separator, child: ColoredBox(color: line!));

    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth;
        final form = chooseSegmentedForm(
          naturalWidths: naturalWidths,
          room: room,
          separator: separator,
        );
        switch (form) {
          case SegmentedForm.row:
            final minimum = naturalWidths.fold(
              0.0,
              (sum, width) => sum + math.max(width, minCellWidth),
            );
            final minWidth = minimum <= room ? minCellWidth : 0.0;
            if (!fill || !room.isFinite) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < count; i++) cell(i, form, minWidth),
                ],
              );
            }
            final equal = room / count;
            final allHold = naturalWidths.every((width) => width <= equal);
            final widths = allHold ? null : sharedWidths(naturalWidths, room);
            return Row(
              children: [
                for (var i = 0; i < count; i++)
                  if (widths == null)
                    Expanded(child: cell(i, form, 0))
                  else
                    SizedBox(width: widths[i], child: cell(i, form, 0)),
              ],
            );
          case SegmentedForm.rows:
            final first = rowsFirstCount(count);
            // The cells stretch to the row's height, so a line between two
            // of them runs as tall as they do.
            Widget rowOf(int from, int to) => IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = from; i < to; i++) ...[
                    if (i > from) betweenCells(),
                    Expanded(child: cell(i, form, 0)),
                  ],
                ],
              ),
            );
            return SizedBox(
              width: room,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [rowOf(0, first), betweenRows(), rowOf(first, count)],
              ),
            );
          case SegmentedForm.column:
            return SizedBox(
              width: room,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < count; i++) ...[
                    if (i > 0) betweenRows(),
                    cell(i, form, 0),
                  ],
                ],
              ),
            );
        }
      },
    );
  }
}
