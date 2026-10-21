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
    this.fill,
    this.bordered = true,
    this.busy = false,
    super.key,
  });

  static const defaultSize = 44.0;
  static const defaultIconSize = 24.0;
  static const disabledOpacity = 0.5;

  /// One full turn per this while [busy]: the glyph spins for the length of the
  /// work behind the tap, which — a geo refresh, for one — reports no progress.
  static const spinDuration = Duration(milliseconds: 900);

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? color;

  /// A fill off the surface ladder, such as a theme swatch: it holds in every
  /// state, and the stroke carries the press.
  final Color? fill;

  final bool bordered;

  /// The control has started work it cannot cancel: it stops answering and its
  /// glyph turns until the work lands.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final interactive = onPressed != null && !busy;
    final glyphColor = color ?? colors.fg;
    final glyphSize = tokens.metrics.icon(iconSize);

    final Widget glyph =
        busy
            ? _SpinningGlyph(icon: icon, size: glyphSize, color: glyphColor)
            : Icon(icon, size: glyphSize, color: glyphColor);

    final child = SizedBox(
      width: size * scale,
      height: size * scale,
      child:
          bordered
              ? GlitchSurface(
                calm: fill ?? colors.surface2,
                hovered: fill,
                pressed: fill,
                onTap: interactive ? onPressed : null,
                decoration:
                    (fillColor, state) => BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.circular(
                        tokens.metrics.roundControl,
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
                child: InkWell(
                  onTap: interactive ? onPressed : null,
                  child: glyph,
                ),
              ),
    );

    return interactive
        ? child
        : Opacity(opacity: GlitchIconButton.disabledOpacity, child: child);
  }
}

class _SpinningGlyph extends StatefulWidget {
  const _SpinningGlyph({
    required this.icon,
    required this.size,
    required this.color,
  });

  final IconData icon;
  final double size;
  final Color color;

  @override
  State<_SpinningGlyph> createState() => _SpinningGlyphState();
}

class _SpinningGlyphState extends State<_SpinningGlyph>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: GlitchIconButton.spinDuration,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _controller,
    child: Icon(widget.icon, size: widget.size, color: widget.color),
  );
}
