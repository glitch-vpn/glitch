// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/gallery/fake_screens.dart';

import '../support/pump_screen.dart';

/// Rendered at the Figma frame sizes so a golden can be laid over the design
/// frame directly. The same screens are reachable in the web gallery through
/// `?screen=<slug>`.
void main() {
  setUpAll(loadAppFonts);

  for (final screen in FakeScreen.values) {
    for (final entry in goldenVariants.entries) {
      testWidgets('${screen.slug} ${entry.key}', (tester) async {
        await pumpScreen(
          tester,
          FakeScreenFrame(screen: screen),
          size: screen.size,
          variant: entry.value,
        );

        await expectLater(
          find.byType(FakeScreenFrame),
          matchesGoldenFile('goldens/screen_${screen.slug}_${entry.key}.png'),
        );
      });
    }
  }
}
