// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/layout/tv_layout.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch/glitch_animator.dart';
import '../../core/ui/glitch/glitch_effect_state.dart';
import 'glitch_top_bar.dart';

/// The head of the lead column (K32): the logo and under it the navigation,
/// both centred on the column's axis, which is the mascot's.
class TvLeadHead extends StatelessWidget {
  const TvLeadHead({required this.navigation, super.key});

  final Widget navigation;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: TvLayout.logoLine * scale,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(tokens.metrics.spacing2xs),
              // The same wordmark and seed as the top bar's, so the still
              // frame is the one every shell draws. It stands still: on the
              // TV only what holds the focus moves at rest (the mascot's frame
              // cycle, a running name), and a running wordmark costs a full
              // redraw of the page every frame on a stick's GPU.
              child: GlitchAnimator(
                assetPath: GlitchTopBar.logoAsset,
                height: GlitchTopBar.logoHeight * scale,
                config: GlitchEffectConfig.logo,
                seed: GlitchTopBar.logoSeed,
                animate: false,
                onDarkSurface: tokens.variant.isDark,
                baseColor: tokens.colors.fg,
              ),
            ),
          ),
        ),
        SizedBox(height: TvLayout.leadLogoGap * scale),
        navigation,
      ],
    );
  }
}
