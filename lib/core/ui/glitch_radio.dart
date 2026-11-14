// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_checkbox.dart';
import 'keyboard_focus.dart';

/// The radio (F3): the checkbox's sibling for one choice of a set. A circle
/// with no fill; off is an fg ring, on the ring and a dot in accent green. It leads every choice row, so a choice nobody has picked still reads
/// as one to tap.
///
/// Presentational only: the row owns the tap, the selection and the semantics.
class GlitchRadio extends StatelessWidget {
  const GlitchRadio({
    required this.value,
    this.focused = false,
    this.enabled = true,
    super.key,
  });

  static const size = GlitchCheckbox.boxSize;
  static const dotSize = 8.0;

  final bool value;
  final bool focused;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final box = size * scale;

    return Material(
      type: MaterialType.transparency,
      child: Opacity(
        opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
        child: GlitchFocusRing.around(
          visible: focused,
          radius: box / 2,
          scale: scale,
          child: Container(
            width: box,
            height: box,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: value ? colors.accentGreenFg : colors.fg,
                width: scale,
              ),
            ),
            child:
                value
                    ? Container(
                      width: dotSize * scale,
                      height: dotSize * scale,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.accentGreenFg,
                      ),
                    )
                    : null,
          ),
        ),
      ),
    );
  }
}
