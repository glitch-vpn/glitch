// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'surface_stroke.dart';

/// Unbordered is the top bar's treatment: a bare icon whose feedback is a round
/// ripple and which has no box of its own, so the overlay stays live there and
/// is suppressed only for the bordered variant that paints its own fills.
class GlitchIconButton extends StatelessWidget {
  const GlitchIconButton({
    required this.icon,
    this.onPressed,
    this.size = defaultSize,
    this.iconSize = defaultIconSize,
    this.color,
    this.bordered = true,
    super.key,
  });

  static const defaultSize = 44.0;
  static const defaultIconSize = 24.0;
  static const disabledOpacity = 0.5;

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? color;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    final glyph = Icon(
      icon,
      size: tokens.metrics.icon(iconSize),
      color: color ?? colors.fg,
    );

    final child = SizedBox(
      width: size * scale,
      height: size * scale,
      child:
          bordered
              ? GlitchSurface(
                calm: colors.surface2,
                onTap: onPressed,
                decoration:
                    (fill, state) => BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(
                        tokens.metrics.roundXs,
                      ),
                      border: Border.all(
                        color: surfaceStroke(colors, state),
                        width: scale,
                      ),
                    ),
                child: glyph,
              )
              : Material(
                type: MaterialType.transparency,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(onTap: onPressed, child: glyph),
              ),
    );

    return onPressed != null
        ? child
        : Opacity(opacity: GlitchIconButton.disabledOpacity, child: child);
  }
}
