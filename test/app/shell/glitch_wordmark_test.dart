// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/reduce_motion.dart';
import 'package:glitch/app/shell/glitch_wordmark.dart';
import 'package:glitch/core/ui/glitch/glitch_animator.dart';

import '../../support/pump_screen.dart';

/// A golden captures one motion setting and cannot see it change at runtime.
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
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GlitchWordmark)),
    );
    GlitchAnimator animator() =>
        tester.widget<GlitchAnimator>(find.byType(GlitchAnimator));
    expect(animator().heldFrame, isNull);

    container.read(look.notifier).state = true;
    await tester.pump();
    expect(animator().heldFrame, isNotNull);

    container.read(look.notifier).state = false;
    await tester.pump();
    expect(animator().heldFrame, isNull);
  });
}
