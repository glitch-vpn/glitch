// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';

import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  Widget buttons() => framed(
    Builder(
      builder: (context) {
        final tokens = context.tokens;

        return Padding(
          padding: EdgeInsets.all(tokens.metrics.spacingLg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GlitchButton(label: 'Add configuration', onPressed: () {}),
              SizedBox(height: tokens.metrics.spacingLg),
              GlitchButton(
                label: 'Add configuration',
                icon: tokens.icons.add,
                onPressed: () {},
              ),
              SizedBox(height: tokens.metrics.spacingLg),
              GlitchButton(
                label: 'Add configuration',
                icon: tokens.icons.add,
                enabled: false,
                onPressed: () {},
              ),
              SizedBox(height: tokens.metrics.spacingLg),
              GlitchButton(
                label: 'Add configuration',
                busy: true,
                onPressed: () {},
              ),
            ],
          ),
        );
      },
    ),
  );

  for (final variant in goldenVariants.entries) {
    testWidgets('glitch buttons ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        buttons(),
        size: const Size(393, 500),
        variant: variant.value,
        // The busy button holds an indefinite `GlitchLoader`, which
        // `pumpAndSettle` would wait on forever.
        settle: false,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_button_${variant.key}.png'),
      );
    });
  }
}
