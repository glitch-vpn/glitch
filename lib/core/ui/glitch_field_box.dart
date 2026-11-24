// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'keyboard_focus.dart';

/// What a field box is filled with and ringed in.
typedef GlitchFieldLook = ({Color fill, Color ring});

/// F2's field box: a fill and a ring of `roundControl`, no shorter than
/// [minHeight], whose [look] follows the pointer and which draws the keyboard
/// focus ring around itself. The ring animates on the state motion.
///
/// A [enabled] false box is dimmed.
class GlitchFieldBox extends StatefulWidget {
  const GlitchFieldBox({
    required this.look,
    required this.minHeight,
    required this.child,
    this.enabled = true,
    super.key,
  });

  /// Called with whether the pointer is over the box (never true while the box
  /// is not [enabled]).
  final GlitchFieldLook Function(bool hovered) look;
  final double minHeight;
  final bool enabled;
  final Widget child;

  @override
  State<GlitchFieldBox> createState() => _GlitchFieldBoxState();
}

class _GlitchFieldBoxState extends State<GlitchFieldBox> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final radius = BorderRadius.circular(metrics.roundControl);
    final look = widget.look(_hovered && widget.enabled);

    final box = AnimatedContainer(
      duration: GlitchMotion.stateDuration,
      curve: GlitchMotion.stateCurve,
      decoration: BoxDecoration(color: look.fill, borderRadius: radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: look.ring, width: metrics.scale),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.minHeight),
        child: widget.child,
      ),
    );
    final ringReach = GlitchFocusRing.reach(metrics);
    return GlitchKeyboardFocus(
      builder:
          (context, keyboardFocused) => MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            cursor:
                widget.enabled
                    ? SystemMouseCursors.text
                    : SystemMouseCursors.basic,
            child: Opacity(
              opacity: widget.enabled ? 1 : GlitchMetrics.disabledOpacity,
              child: Stack(
                fit: StackFit.passthrough,
                clipBehavior: Clip.none,
                children: [
                  box,
                  Positioned(
                    top: -ringReach,
                    left: -ringReach,
                    right: -ringReach,
                    bottom: -ringReach,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: GlitchMotion.stateDuration,
                        curve: GlitchMotion.stateCurve,
                        opacity: keyboardFocused && widget.enabled ? 1 : 0,
                        child: GlitchFocusRing(radius: radius.topLeft.x),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
