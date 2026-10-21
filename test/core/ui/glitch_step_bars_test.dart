// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_step_bars.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  testWidgets('the steps reached are green and the rest surface3', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          child: GlitchStepBars(step: 2, steps: 3, semanticLabel: 'Step 2'),
        ),
      ),
    );

    final fills = [
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(GlitchStepBars),
          matching: find.byType(DecoratedBox),
        ),
      ))
        (box.decoration as BoxDecoration).color,
    ];

    expect(fills, [colors.accentGreen, colors.accentGreen, colors.surface3]);
    expect(
      tester.getSize(find.byType(DecoratedBox).first).height,
      GlitchStepBars.barHeight,
    );
  });
}
