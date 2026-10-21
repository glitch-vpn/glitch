// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_loader.dart';
import 'glitch_surface.dart';

class GlitchButton extends StatefulWidget {
  const GlitchButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.background,
    this.padding,
    this.enabled = true,
    this.busy = false,
    super.key,
  });

  static const iconSize = 24.0;
  static const height = 48.0;
  static const disabledOpacity = 0.5;

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color? background;
  final EdgeInsetsGeometry? padding;
  final bool enabled;
  final bool busy;

  @override
  State<GlitchButton> createState() => _GlitchButtonState();
}

class _GlitchButtonState extends State<GlitchButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final interactive = widget.enabled && !widget.busy;
    final radius = BorderRadius.circular(metrics.roundDialog);

    final fill = switch ((_pressed, _hovered)) {
      (true, _) when interactive => colors.surface2,
      (_, true) when interactive => colors.surface,
      _ => widget.background ?? colors.bg,
    };

    final shadows = switch ((_pressed, _hovered)) {
      (true, _) when interactive => tokens.effects.buttonPrimaryPressed,
      (_, true) when interactive => tokens.effects.buttonPrimaryHovered,
      _ => tokens.effects.buttonPrimary,
    };

    // The slot is the design's content size, which the em correction would
    // otherwise inflate: a font is sized by its em box, so only the glyph goes
    // through it and the box the glyph sits in stays as drawn.
    final slot = GlitchButton.iconSize * scale;

    final labelStyle = tokens.typography.header4;

    final children =
        widget.busy
            ? <Widget>[const GlitchLoader(height: GlitchButton.iconSize)]
            : <Widget>[
              if (widget.icon case final icon?) ...[
                SizedBox(
                  width: slot,
                  height: slot,
                  child: Icon(
                    icon,
                    size: metrics.icon(GlitchButton.iconSize),
                    color: colors.fg,
                  ),
                ),
                SizedBox(width: metrics.spacingSm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  overflow: TextOverflow.ellipsis,
                  // Tektur's own line box is 1.5em, taller than the content slot
                  // the design hugs, which would push the button past
                  // [GlitchButton.height]; boxing the label to that slot
                  // restores the drawn height.
                  style: labelStyle.copyWith(
                    color: colors.fg,
                    height: slot / labelStyle.fontSize!,
                    leadingDistribution: TextLeadingDistribution.even,
                  ),
                ),
              ),
            ];

    return Opacity(
      opacity: widget.enabled ? 1 : GlitchButton.disabledOpacity,
      child: AnimatedContainer(
        duration: GlitchSurface.stateDuration,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: radius,
          boxShadow: shadows,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: interactive ? widget.onPressed : null,
            // Each state has its own container fill in the design, so Material's
            // overlay would tint an already-correct colour a second time.
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            onHighlightChanged: (value) => setState(() => _pressed = value),
            onHover: (value) => setState(() => _hovered = value),
            child: Padding(
              padding:
                  widget.padding ??
                  EdgeInsets.symmetric(
                    horizontal: metrics.spacingXs,
                    vertical: metrics.spacingSm,
                  ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
