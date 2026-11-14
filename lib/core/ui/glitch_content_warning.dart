// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glyph_slot.dart';

/// F5's warning in the content: `accent-bg-yellow` with a ring and a
/// `warning` icon in `accent-yellow`, before a few words of `body-s` in
/// `warning-fg`.
class GlitchContentWarning extends StatelessWidget {
  const GlitchContentWarning({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final yellow = tokens.colors.accentYellow;

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.colors.accentBgYellow,
          borderRadius: BorderRadius.circular(metrics.roundCard),
          border: Border.all(color: yellow, width: metrics.scale),
        ),
        child: Padding(
          padding: EdgeInsets.all(metrics.spacingSm),
          child: Row(
            spacing: metrics.spacingXs,
            children: [
              GlyphSlot(icon: tokens.icons.warning, size: 16, color: yellow),
              Expanded(
                child: Text(
                  text,
                  style: tokens.typography.bodyS.copyWith(
                    color: tokens.colors.warningFg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
