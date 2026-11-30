// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/layout/tv_layout.dart';
import '../../core/theme/glitch_tokens.dart';
import 'glitch_wordmark.dart';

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
              child: const GlitchWordmark(),
            ),
          ),
        ),
        SizedBox(height: TvLayout.leadLogoGap * scale),
        navigation,
      ],
    );
  }
}
