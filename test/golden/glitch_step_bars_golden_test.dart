// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_step_bars.dart';

import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const frame = Size(390, 140);

  for (final variant in goldenVariants.entries) {
    testWidgets('step bars ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Builder(
            builder:
                (context) => Padding(
                  padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
                  child: Column(
                    spacing: context.tokens.metrics.spacingXs,
                    children: [
                      for (final (step, steps) in const [
                        (1, 2),
                        (2, 2),
                        (1, 3),
                        (2, 3),
                        (3, 3),
                      ])
                        GlitchStepBars(
                          step: step,
                          steps: steps,
                          semanticLabel: 'Step $step of $steps',
                        ),
                    ],
                  ),
                ),
          ),
        ),
        size: frame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_step_bars_${variant.key}.png'),
      );
    });
  }
}
