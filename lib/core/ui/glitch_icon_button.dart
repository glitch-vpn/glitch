import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

/// Unbordered is the top bar's treatment: a bare icon whose feedback is a round
/// ripple and which has no box of its own, so the overlay stays live there and
/// is suppressed only for the bordered variant that paints its own fills.
class GlitchIconButton extends StatefulWidget {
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
  static const stateDuration = Duration(milliseconds: 140);

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? color;
  final bool bordered;

  @override
  State<GlitchIconButton> createState() => _GlitchIconButtonState();
}

class _GlitchIconButtonState extends State<GlitchIconButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final enabled = widget.onPressed != null;
    final bordered = widget.bordered;
    final radius = BorderRadius.circular(tokens.metrics.roundXs);

    final (fill, stroke) = switch ((_pressed, _hovered)) {
      (true, _) => (colors.border, colors.mutedFg),
      (_, true) => (colors.surface3, colors.border),
      _ => (colors.surface2, colors.border),
    };

    final icon = Icon(
      widget.icon,
      size: tokens.metrics.icon(widget.iconSize),
      color: widget.color ?? colors.fg,
    );

    final child = SizedBox(
      width: widget.size * scale,
      height: widget.size * scale,
      child: AnimatedContainer(
        duration: GlitchIconButton.stateDuration,
        curve: Curves.easeOut,
        decoration:
            bordered
                ? BoxDecoration(
                  color: fill,
                  borderRadius: radius,
                  border: Border.all(color: stroke, width: scale),
                )
                : null,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: bordered ? radius : null,
          shape: bordered ? null : const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onPressed,
            overlayColor:
                bordered
                    ? const WidgetStatePropertyAll(Colors.transparent)
                    : null,
            onHighlightChanged:
                bordered ? (value) => setState(() => _pressed = value) : null,
            onHover:
                bordered ? (value) => setState(() => _hovered = value) : null,
            child: icon,
          ),
        ),
      ),
    );

    return enabled
        ? child
        : Opacity(opacity: GlitchIconButton.disabledOpacity, child: child);
  }
}
