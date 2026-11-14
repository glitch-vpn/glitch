// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glyph_slot.dart';
import 'keyboard_focus.dart';

/// The settings checkbox (F3), no fill. Off is an fg ring; on the ring and the
/// check are accent green.
///
/// Presentational only, like [GlitchToggle]: it draws a value and carries no
/// gesture. The row it sits in owns the tap, so the whole row flips rather than
/// just the box, and passes [focused].
///
/// The green is the accent triad's — it shifts per theme for legibility — not
/// the theme-invariant brand green the aberration elsewhere carries.
class GlitchCheckbox extends StatelessWidget {
  const GlitchCheckbox({
    required this.value,
    this.focused = false,
    this.enabled = true,
    super.key,
  });

  static const boxSize = 16.0;
  static const tickSize = 12.0;

  final bool value;
  final bool focused;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final box = boxSize * scale;
    final radius = tokens.metrics.roundXs;

    return Material(
      type: MaterialType.transparency,
      child: Opacity(
        opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
        child: GlitchFocusRing.around(
          visible: focused,
          radius: radius,
          scale: scale,
          child: Container(
            width: box,
            height: box,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: value ? colors.accentGreenFg : colors.fg,
                width: scale,
              ),
            ),
            child:
                value
                    ? GlyphSlot(
                      icon: tokens.icons.check,
                      size: tickSize,
                      color: colors.accentGreenFg,
                    )
                    : null,
          ),
        ),
      ),
    );
  }
}
