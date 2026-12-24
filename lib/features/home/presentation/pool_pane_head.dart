// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/geo_files_note.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/tv_running_text.dart';

/// A fact that shows whole or not at all: the head leaves it out where its
/// [widthOf] does not fit the column.
abstract interface class WholeFact implements Widget {
  double widthOf(BuildContext context);

  /// The same fact in less room, for where a [GeoFilesNote] leaves it less.
  WholeFact get shorter;
}

/// The heading gives the open pool's name the full column above its facts.
class PoolPaneHead extends StatelessWidget {
  const PoolPaneHead({
    required this.name,
    required this.facts,
    this.running = false,
    this.onPick,
    this.pickOpen = false,
    this.beside,
    super.key,
  });

  final String name;

  /// In the order they are left out from the end, but for a [GeoFilesNote]: it
  /// always shows, and the [WholeFact] before it gives way.
  final List<Widget> facts;

  /// A long provider name can run while either of the pool actions has focus.
  final bool running;

  /// The name is a button that picks another provider, with an arrow after it
  /// (Home with Play's phone, K42); null leaves it plain.
  final VoidCallback? onPick;

  /// The picking sheet is up: the arrow turns up.
  final bool pickOpen;

  /// What stands beside the name, such as the pool's buttons: the facts then
  /// run under it, the head's whole width. Null leaves the facts in the name's
  /// column.
  final Widget? beside;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final titleStyle = tokens.typography.title;
    final factLine = lineHeightOf(context, tokens.typography.bodyS);
    // The title is centred in the control slot. A line taller than that slot
    // takes no inset and keeps its own height.
    final titleInset =
        (metrics.control - lineHeightOf(context, titleStyle)) / 2;
    final nameLine = ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.control),
      child: Padding(
        padding: EdgeInsets.only(top: titleInset < 0 ? 0 : titleInset),
        child:
            onPick == null
                ? _HeadName(
                  name,
                  running: running,
                  style: titleStyle.copyWith(color: tokens.colors.fg),
                )
                : _PickName(
                  name,
                  open: pickOpen,
                  onTap: onPick!,
                  style: titleStyle.copyWith(color: tokens.colors.fg),
                ),
      ),
    );

    final note = facts.whereType<GeoFilesNote>().firstOrNull;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacing2xs,
      children: [
        if (beside == null)
          nameLine
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: nameLine), beside!],
          ),
        if (note != null)
          _FactsWithNote(
            traffic: facts.whereType<WholeFact>().firstOrNull,
            note: note,
            lineHeight: factLine,
          )
        else
          // A fact that does not fit wraps to a line the clip hides, so what is
          // left out is the end of the line, as K4's bar shortens. A whole fact
          // too wide for the column is dropped before it takes a slot: a slot
          // left empty would still take the spacing, and the next fact, the
          // first one shown, would start `spacing-lg` in.
          ClipRect(
            child: SizedBox(
              height: factLine,
              child: LayoutBuilder(
                builder:
                    (context, constraints) => Wrap(
                      spacing: metrics.spacingLg,
                      runSpacing: factLine,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final fact in facts)
                          if (fact is! WholeFact ||
                              fact.widthOf(context) <= constraints.maxWidth)
                            fact,
                      ],
                    ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The [traffic], or whatever whole fact stands there, and the [note] on the
/// head's one line of facts: the traffic is drawn shorter, then not at all, and
/// only a note longer than the line itself takes a second one. The note's
/// control may stand past the line, over and under, and is not cut.
class _FactsWithNote extends StatelessWidget {
  const _FactsWithNote({
    required this.traffic,
    required this.note,
    required this.lineHeight,
  });

  final WholeFact? traffic;
  final GeoFilesNote note;
  final double lineHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gap = context.tokens.metrics.spacingLg;
      final room = constraints.maxWidth - gap - note.widthOf(context);
      final shown =
          [
            traffic,
            traffic?.shorter,
          ].nonNulls.where((fact) => fact.widthOf(context) <= room).firstOrNull;
      if (shown == null) {
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: lineHeight),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: note,
          ),
        );
      }
      return SizedBox(
        height: lineHeight,
        child: OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          maxHeight: double.infinity,
          child: Row(spacing: gap, children: [shown, note]),
        ),
      );
    },
  );
}

/// The head's name: two lines, and past them the second line is a running text
/// under a fixed first line, so it runs while [running] and is cut with an
/// ellipsis otherwise.
class _HeadName extends StatelessWidget {
  const _HeadName(this.name, {required this.running, required this.style});

  final String name;
  final bool running;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: name,
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          locale: locale,
          textDirection: direction,
          textScaler: textScaler,
        )..layout(maxWidth: constraints.maxWidth);
        final lines = painter.computeLineMetrics();
        final firstLineEnd =
            painter
                .getLineBoundary(
                  painter.getPositionForOffset(
                    Offset(0, lines.first.height / 2),
                  ),
                )
                .end;
        painter.dispose();
        if (lines.length <= 2) {
          return Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name.substring(0, firstLineEnd).trimRight(),
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: style,
            ),
            TvRunningText(
              name.substring(firstLineEnd).trimLeft(),
              running: running,
              style: style,
            ),
          ],
        );
      },
    );
  }
}

/// The head's name as one button with its arrow: up to two lines, the arrow
/// after the last word.
class _PickName extends StatelessWidget {
  const _PickName(
    this.name, {
    required this.open,
    required this.onTap,
    required this.style,
  });

  final String name;
  final bool open;
  final VoidCallback onTap;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return GlitchTapTarget(
      onTap: onTap,
      semanticLabel: name,
      radius: metrics.roundControl,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: name),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: EdgeInsets.only(left: metrics.spacingXs),
                child: GlyphSlot(
                  icon:
                      open ? tokens.icons.chevronUp : tokens.icons.chevronDown,
                  size: GlitchMetrics.chevronGlyphSize,
                  color: tokens.colors.fg,
                ),
              ),
            ),
          ],
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}
