// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../theme/glitch_tokens.dart';
import '../glitch_surface.dart';
import '../selectable_button_semantics.dart';

/// K43's tile of a thumbnail picker, as Mimic to app's: the picture over its
/// name, bare at rest, one rung up under the pointer, and the chosen one alone
/// carries a cue, the picked ring.
class ThumbnailTile extends StatelessWidget {
  const ThumbnailTile({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.thumbnail,
    super.key,
  });

  static const width = 96.0;

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget thumbnail;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return SizedBox(
      width: width * metrics.scale,
      child: SelectableButtonSemantics(
        label: label,
        selected: selected,
        onTap: onTap,
        child: GlitchSurface(
          calm: tokens.colors.surface,
          onTap: onTap,
          ring: selected ? tokens.colors.accentGreenFg : null,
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
                  style: tokens.typography.labelS.copyWith(
                    color: tokens.colors.fg,
                  ),
                ),
              ],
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
