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
