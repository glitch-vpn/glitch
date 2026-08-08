// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch/gradient_ring.dart';
import '../../core/ui/glitch_loader.dart';
import '../../core/ui/glitch_surface.dart';

/// What the button draws. [connecting] and [disconnecting] are not actions —
/// the button takes no tap while either is showing — but the shell has one slot
/// for what this control looks like, so they travel with the two that are.
enum ConnectAction { connect, disconnect, connecting, disconnecting }

class ConnectActionButton extends StatelessWidget {
  const ConnectActionButton({required this.action, this.onPressed, super.key});

  static const diameter = 56.0;
  static const iconSize = 24.0;

  /// The full four-bar mark does not fit across the circle at the size the icon
  /// it stands in for is drawn at.
  static const loaderBars = 3;

  /// A triangle centred on its bounding box reads as sitting left of centre, so
  /// the design insets `play_arrow` by 4 inside its 24 box while `pause`, being
  /// symmetric, keeps none. Centring already accounts for 2.15 of that.
  static const playOpticalShift = 4.0 - (iconSize - 19.7) / 2;

  static const _loader = GlitchLoader(
    height: iconSize,
    anchor: GlitchLoaderAnchor.center,
    bars: loaderBars,
  );

  final ConnectAction action;
  final VoidCallback? onPressed;

  bool get _busy => switch (action) {
    ConnectAction.connecting || ConnectAction.disconnecting => true,
    ConnectAction.connect || ConnectAction.disconnect => false,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final diameter = ConnectActionButton.diameter * scale;

    return GradientRing(
      active: _busy,
      strokeWidth: GradientRing.designStroke * scale,
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: GlitchSurface(
          calm: colors.bg,
          enabled: !_busy,
          onTap: onPressed,
          decoration:
              (fill, _) => BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: Border.all(color: colors.border, width: scale),
                boxShadow: [tokens.effects.bottomBar],
              ),
          child: Center(child: _busy ? _loader : _ConnectGlyph(action: action)),
        ),
      ),
    );
  }
}

class _ConnectGlyph extends StatelessWidget {
  const _ConnectGlyph({required this.action});

  final ConnectAction action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final starts = action == ConnectAction.connect;

    return Transform.translate(
      offset: Offset(
        starts ? ConnectActionButton.playOpticalShift * scale : 0,
        0,
      ),
      child: Icon(
        starts ? tokens.icons.connect : tokens.icons.disconnect,
        size: tokens.metrics.icon(ConnectActionButton.iconSize),
        color: starts ? tokens.colors.accentGreen : tokens.colors.accentYellow,
      ),
    );
  }
}
