// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

/// An icon inside a flow, given two boxes: [box] is the space the design draws
/// it in and what the gaps beside it are measured from, [size] is the artwork,
/// which the font renders from a larger em box. Squeezing that em box into the
/// slot drops the ink off centre instead of letting it overflow evenly.
///
/// A control with a box of its own — a 40 round action, a 24 toggle — needs none
/// of this: its own box is already the layout box.
class GlyphSlot extends StatelessWidget {
  const GlyphSlot({
    required this.icon,
    required this.size,
    this.box,
    this.color,
    super.key,
  });

  final IconData icon;
  final double size;
  final double? box;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final glyph = metrics.icon(size);
    final slot = (box ?? size) * metrics.scale;

    return SizedBox(
      width: slot,
      height: slot,
      child: OverflowBox(
        minWidth: glyph,
        maxWidth: glyph,
        minHeight: glyph,
        maxHeight: glyph,
        child: Icon(icon, size: glyph, color: color),
      ),
    );
  }
}
