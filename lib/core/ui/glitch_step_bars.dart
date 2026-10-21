// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

/// The step indicator of a stepper: one 4 high bar per step, 8 apart, sharing
/// the width. The steps reached are `accent-green`, the rest `surface3`.
class GlitchStepBars extends StatelessWidget {
  const GlitchStepBars({
    required this.step,
    required this.steps,
    required this.semanticLabel,
    super.key,
  }) : assert(steps > 0 && step >= 0 && step <= steps);

  static const barHeight = 4.0;

  /// The step the person is on, counted from 1; the bars up to it are lit.
  final int step;
  final int steps;

  /// The localized «Step 2 of 3», which only the caller can word.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        children: [
          for (var index = 0; index < steps; index++) ...[
            if (index > 0) SizedBox(width: tokens.metrics.spacingXs),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: index < step ? colors.accentGreen : colors.surface3,
                  borderRadius: BorderRadius.circular(tokens.metrics.roundPill),
                ),
                child: SizedBox(height: barHeight * tokens.metrics.scale),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
