// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch/glitch_animator.dart';
import '../../core/ui/glitch/glitch_effect_state.dart';
import '../../core/ui/glitch_icon_button.dart';

class GlitchTopBar extends StatelessWidget {
  const GlitchTopBar({
    this.onAdd,
    this.onScanQr,
    this.onNotifications,
    super.key,
  });

  static const height = 76.0;
  static const logoAsset = 'assets/images/logo_static.svg';
  static const logoWidth = 116.0;
  static const logoSeed = 3;

  final VoidCallback? onAdd;
  final VoidCallback? onScanQr;
  final VoidCallback? onNotifications;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return Container(
      height: height * scale,
      padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingMd),
      decoration: BoxDecoration(
        color: tokens.colors.surface,
        border: Border(
          bottom: BorderSide(color: tokens.colors.border, width: scale),
        ),
      ),
      child: Row(
        children: [
          // The wordmark ships as a single white shape, so on a light surface it
          // needs the foreground colour and a subtractive aberration to exist at
          // all. The seed only fixes where the loop starts, so a still frame
          // taken under a disabled TickerMode is the same one every time.
          GlitchAnimator(
            assetPath: logoAsset,
            width: logoWidth * scale,
            config: GlitchEffectConfig.logo,
            seed: logoSeed,
            onDarkSurface: tokens.variant.isDark,
            baseColor: tokens.colors.fg,
          ),
          const Spacer(),
          GlitchIconButton(
            icon: tokens.icons.add,
            bordered: false,
            onPressed: onAdd,
          ),
          SizedBox(width: tokens.metrics.spacingSm),
          GlitchIconButton(
            icon: tokens.icons.scanQr,
            bordered: false,
            onPressed: onScanQr,
          ),
          SizedBox(width: tokens.metrics.spacingSm),
          GlitchIconButton(
            icon: tokens.icons.notifications,
            bordered: false,
            onPressed: onNotifications,
          ),
        ],
      ),
    );
  }
}
