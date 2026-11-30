// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/reduce_motion.dart';
import 'package:glitch_vpn/app/shell/glitch_wordmark.dart';

import '../../support/pump_screen.dart';
import '../../support/settle_raster.dart';

/// Guards the wiring: the wordmark watches `reduceMotionProvider`. The animator's
/// own test guards the ticker; a running one is invisible to a picture, so this
/// reads whether the tree still has one.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('switches between running and held as Reduce motion flips', (
    tester,
  ) async {
    final look = StateProvider<bool>((ref) => false);
    await pumpScreen(
      tester,
      const GlitchWordmark(),
      overrides: [reduceMotionProvider.overrideWith((ref) => ref.watch(look))],
      reduceMotion: null,
      settle: false,
      tickersEnabled: true,
    );
    await settleRaster(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GlitchWordmark)),
    );
    expect(tester.hasRunningAnimations, isTrue);

    container.read(look.notifier).state = true;
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);

    container.read(look.notifier).state = false;
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
  });
}
