// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';

/// K4's text control ending in a 12 chevron: the bar's Details and the
/// footer's Manage all. [calm] is the surface it stands on; [expanded] is set
/// only by a control that opens something in place.
class ChevronTextButton extends StatelessWidget {
  const ChevronTextButton({
    required this.label,
    required this.icon,
    required this.calm,
    required this.onTap,
    this.expanded,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color calm;
  final VoidCallback? onTap;
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final color = tokens.colors.strongMuted;

    return Semantics(
      button: true,
      expanded: expanded,
      child: GlitchSurface(
        calm: calm,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(metrics.roundControl),
            ),
        child: Padding(
          padding: EdgeInsets.all(metrics.spacingXs),
          child: Row(
            spacing: metrics.spacing2xs,
            children: [
              Text(
                label,
                style: tokens.typography.bodyS.copyWith(color: color),
              ),
              GlyphSlot(
                icon: icon,
                size: GlitchMetrics.chevronGlyphSize,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
