// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../theme/glitch_metrics.dart';
import '../../theme/glitch_tokens.dart';
import '../glitch_surface.dart';
import '../selectable_button_semantics.dart';

/// K43's tile of a thumbnail picker, which Mimic to app (K14) shares: the
/// picture over its name, bare at rest, `surface2` under the pointer, and the
/// chosen one alone carries a cue, the picked ring. A tile with no [onTap] is
/// disabled and dims. A [ThumbnailTile.captioned] tile takes the width its
/// parent gives it and reads a line under the name, as the first run's picker
/// does (K44).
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

    return SizedBox(
      width: grow ? null : width * metrics.scale,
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
              padding: EdgeInsets.all(metrics.spacingXs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: metrics.spacingXs,
                children: [
                  thumbnail,
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.labelS.copyWith(color: colors.fg),
                  ),
                  if (caption case final caption?)
                    Text(
                      caption,
                      textAlign: TextAlign.center,
                      style: tokens.typography.bodyS.copyWith(
                        color: colors.mutedFg,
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
}

/// The tiles of one picker from the column's left edge, wrapping onto further
/// lines as the list of choices grows.
class ThumbnailTiles extends StatelessWidget {
  const ThumbnailTiles({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gap = context.tokens.metrics.spacingSm;
    return Wrap(spacing: gap, runSpacing: gap, children: children);
  }
}
