// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch/glitch_animator.dart';
import '../../core/ui/glitch/glitch_effect_state.dart';
import '../reduce_motion.dart';

/// K1's Logo Text: the GLITCH wordmark every shell's header draws, running, or
/// held on one frame of its glitch while Reduce motion is on (K40).
class GlitchWordmark extends ConsumerWidget {
  const GlitchWordmark({super.key});

  static const asset = 'assets/images/logo_static.svg';

  /// K1's Logo Text.
  static const height = 16.4;

  static const seed = 3;

  /// The frame Reduce motion holds, never advanced, so every wordmark shares
  /// it. A second copy of `LOGO_STILL` (step 2201) in
  /// `design/cross-platform/cards/K40-reduce-motion.jsx`: the numbers are that
  /// file's. A slice's y and height are parts of the artwork's height; its
  /// shift, the aberration and the dance are logical px at [height], which the
  /// painter grows with the interface scale.
  static final _heldFrame =
      GlitchEffectState(config: GlitchEffectConfig.logo, seed: seed)
        ..activeSlices = [
          SliceData(y: 0.016, height: 0.1, offsetX: 1.1, shouldFlicker: false),
          SliceData(
            y: 0.286,
            height: 0.115,
            offsetX: 0.38,
            shouldFlicker: false,
          ),
          SliceData(
            y: 0.458,
            height: 0.125,
            offsetX: 0.11,
            shouldFlicker: false,
          ),
          SliceData(
            y: 0.782,
            height: 0.138,
            offsetX: -2.68,
            shouldFlicker: false,
          ),
        ]
        ..aberrationX = -0.32
        ..aberrationY = 1.19
        ..danceX = -0.45
        ..danceY = -0.06;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;

    // The wordmark ships as a single white shape, so on a light surface it
    // needs the foreground colour and a subtractive aberration to exist at
    // all. The seed only fixes where the loop starts, so a frame settled under a
    // disabled TickerMode is the same one every time.
    return GlitchAnimator(
      assetPath: asset,
      height: height * tokens.metrics.scale,
      config: GlitchEffectConfig.logo,
      seed: seed,
      onDarkSurface: tokens.variant.isDark,
      baseColor: tokens.colors.fg,
      heldFrame: ref.watch(reduceMotionProvider) ? _heldFrame : null,
    );
  }
}
