// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glyph_slot.dart';

/// The settings checkbox. A square outlined in [GlitchColors.fg] with a small
/// rounded corner; checked, an accent-green tick fills it, unchecked the box is
/// empty.
///
/// Presentational only, like [GlitchToggle]: it draws a value and carries no
/// gesture. The row it sits in owns the tap, so the whole row flips rather than
/// just the box.
///
/// The tick is the accent triad's green — it shifts per theme for legibility —
/// not the theme-invariant brand green the aberration elsewhere carries.
class GlitchCheckbox extends StatelessWidget {
  const GlitchCheckbox({required this.value, super.key});

  static const boxSize = 24.0;

  /// The box corner is a raw 6 in the design, below `round-xs` (8), so no token
  /// names it.
  static const _cornerRadius = 6.0;

  /// A 4 padding inside the [boxSize] box leaves a 16 tick, the size the design
  /// draws the check glyph at.
  static const _tickSize = 16.0;

  final bool value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final box = boxSize * scale;

    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: box,
        height: box,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_cornerRadius * scale),
          border: Border.all(color: colors.fg, width: scale),
        ),
        child:
            value
                ? GlyphSlot(
                  icon: tokens.icons.check,
                  size: _tickSize,
                  color: colors.accentGreen,
                )
                : null,
      ),
    );
  }
}
