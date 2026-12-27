// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/glitch_metrics.dart';
import '../../theme/glitch_tokens.dart';
import '../glitch_surface.dart';
import '../leading_texts_line.dart';
import '../measure_line_width.dart';
import '../selectable_button_semantics.dart';

/// K43's tile of a thumbnail picker, which Mimic to app (K14) shares: the
/// picture over its name, bare at rest, `surface2` under the pointer, and the
/// chosen one alone carries a cue, the picked ring. A tile with no [onTap] is
/// disabled and dims. A [ThumbnailTile.captioned] tile takes the width its
/// parent gives it and reads a line under the name, as the first run's picker
/// does (K44). [ThumbnailTiles] holds the set and says whether its tiles stand
/// as rows.
class ThumbnailTile extends StatelessWidget {
  const ThumbnailTile({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.thumbnail,
    super.key,
  }) : grow = false,
       caption = null;

  const ThumbnailTile.captioned({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.thumbnail,
    required String this.caption,
    super.key,
  }) : grow = true;

  static const width = 96.0;

  /// The tile's own room round its picture and name.
  static double insetIn(GlitchMetrics metrics) => metrics.spacingXs;

  static TextStyle labelStyle(GlitchTokens tokens) => tokens.typography.labelS;

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget thumbnail;
  final bool grow;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    final enabled = onTap != null;
    final colors = tokens.colors;
    final asRow = _TilesAsRows.contains(context);

    final name = Text(
      label,
      maxLines: asRow ? null : 1,
      overflow: asRow ? null : TextOverflow.ellipsis,
      style: labelStyle(tokens).copyWith(color: colors.fg),
    );
    final line = switch (caption) {
      null => null,
      final caption => Text(
        caption,
        textAlign: asRow ? TextAlign.start : TextAlign.center,
        style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
      ),
    };

    return SizedBox(
      width: grow || asRow ? null : width * metrics.scale,
      child: SelectableButtonSemantics(
        label: label,
        selected: selected,
        onTap: onTap,
        child: Opacity(
          opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
          child: GlitchSurface(
            calm: Colors.transparent,
            // The chosen tile keeps its look under the pointer.
            hovered: selected ? Colors.transparent : colors.surface2,
            pressed: selected ? Colors.transparent : colors.surface3,
            enabled: enabled,
            onTap: onTap,
            ring: selected ? colors.accentGreenFg : null,
            decoration:
                (fill, _) => BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(metrics.roundControl),
                ),
            child: Padding(
              padding: EdgeInsets.all(insetIn(metrics)),
              child:
                  asRow
                      ? LeadingTextsLine(
                        // A word the picture leaves no room for takes the
                        // whole row under it.
                        minimumTextsWidth: switch (caption) {
                          null => 0,
                          final caption => measureUnbrokenWidth(
                            context,
                            caption,
                            tokens.typography.bodyS,
                          ),
                        },
                        gap: metrics.spacingSm,
                        textDirection: Directionality.of(context),
                        children: [
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: metrics.spacingSm,
                            ),
                            child: thumbnail,
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: metrics.spacing2xs,
                            children: [name, if (line != null) line],
                          ),
                          const SizedBox.shrink(),
                          const SizedBox.shrink(),
                        ],
                      )
                      : Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: metrics.spacingXs,
                        children: [thumbnail, name, if (line != null) line],
                      ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tiles of one picker from the column's left edge, wrapping onto further
/// lines as the list of choices grows; [ThumbnailTiles.filling] shares the
/// column's width between them on one line. Where a name does not fit its tile on
/// one line, or a word of its caption does not fit it, the whole set stands as a
/// column, one choice a row (K14, «Tiles whose names do not fit»).
class ThumbnailTiles extends StatelessWidget {
  const ThumbnailTiles({required this.children, super.key}) : fills = false;

  const ThumbnailTiles.filling({required this.children, super.key})
    : fills = true;

  final List<ThumbnailTile> children;
  final bool fills;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final gap = metrics.spacingSm;
    final widest = children
        .map(
          (tile) => math.max(
            measureLineWidth(
              context,
              tile.label,
              ThumbnailTile.labelStyle(tokens),
            ),
            switch (tile.caption) {
              null => 0.0,
              final caption => measureUnbrokenWidth(
                context,
                caption,
                tokens.typography.bodyS,
              ),
            },
          ),
        )
        .fold(0.0, math.max);

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth =
            fills
                ? (constraints.maxWidth - gap * (children.length - 1)) /
                    children.length
                : ThumbnailTile.width * metrics.scale;
        final nameRoom = tileWidth - 2 * ThumbnailTile.insetIn(metrics);
        if (widest > nameRoom + precisionErrorTolerance) {
          return _TilesAsRows(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spacingXs,
              children: children,
            ),
          );
        }
        if (!fills) {
          // Narrowed as far as the tiles' own inset to keep three in a line.
          final between = ((constraints.maxWidth - 3 * tileWidth) / 2).clamp(
            metrics.spacingXs,
            gap,
          );
          return Wrap(spacing: between, runSpacing: gap, children: children);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [for (final tile in children) Expanded(child: tile)],
        );
      },
    );
  }
}

/// Stands above the tiles of a set drawn as a column.
class _TilesAsRows extends InheritedWidget {
  const _TilesAsRows({required super.child});

  static bool contains(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TilesAsRows>() != null;

  @override
  bool updateShouldNotify(_TilesAsRows oldWidget) => false;
}
