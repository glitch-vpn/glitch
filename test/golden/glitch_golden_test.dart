// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch/glitch_animator.dart';
import 'package:glitch_vpn/core/ui/glitch/glitch_effect_state.dart';

import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('mascot renders a settled frame', (tester) async {
    await pumpScreen(
      tester,
      framed(
        const Center(
          child: GlitchAnimator(
            assetPath: 'assets/images/dog.svg',
            height: 300,
            config: GlitchEffectConfig.mascot,
            seed: 7,
            animate: false,
          ),
        ),
      ),
      size: const Size(400, 400),
    );

    await expectLater(
      find.byKey(frameKey),
      matchesGoldenFile('goldens/glitch_mascot.png'),
    );
  });

  testWidgets('logo keeps its own colours', (tester) async {
    await pumpScreen(
      tester,
      framed(
        const Center(
          child: GlitchAnimator(
            assetPath: 'assets/images/logo_static.svg',
            width: 240,
            enableChromaticAberration: false,
            seed: 3,
            animate: false,
          ),
        ),
      ),
      size: const Size(400, 200),
    );

    await expectLater(
      find.byKey(frameKey),
      matchesGoldenFile('goldens/glitch_logo.png'),
    );
  });

  testWidgets('the same seed produces the same frame twice', (tester) async {
    for (var run = 0; run < 2; run++) {
      await pumpScreen(
        tester,
        framed(
          const Center(
            child: GlitchAnimator(
              assetPath: 'assets/images/dog.svg',
              height: 300,
              seed: 7,
              animate: false,
            ),
          ),
        ),
        size: const Size(400, 400),
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_mascot.png'),
      );
    }
  });
}
