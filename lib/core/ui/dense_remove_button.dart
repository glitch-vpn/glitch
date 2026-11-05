// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';

/// F1's dense ghost icon-btn with the `close` glyph at 12 in `muted-fg`: a 24
/// control that only dismisses or removes — the toast's ×, a phone list's Edit
/// mode ×. It is centred in the layout slot of a regular icon-btn so a row
/// that holds one keeps the width the design reserves for it.
class DenseRemoveButton extends StatelessWidget {
  const DenseRemoveButton({
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });

  static const glyphSize = 12.0;

  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return SizedBox.square(
      dimension: metrics.iconButton,
      child: Center(
        child: Semantics(
          button: true,
          label: semanticLabel,
          excludeSemantics: true,
          child: GlitchSurface(
            calm: Colors.transparent,
            hovered: colors.surface2,
            pressed: colors.surface3,
            focus: GlitchSurfaceFocus.outside,
            onTap: onPressed,
            decoration:
                (fill, _) => BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(metrics.roundControl),
                ),
            child: SizedBox.square(
              dimension: metrics.iconButtonDense,
              child: GlyphSlot(
                icon: tokens.icons.close,
                size: glyphSize,
                box: metrics.iconButtonDense / metrics.scale,
                color: colors.mutedFg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
