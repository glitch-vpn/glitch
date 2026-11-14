// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_interaction.dart';
import 'glitch_surface.dart';
import 'keyboard_focus.dart';

/// A bare tap target that Tab reaches: a row's text and its toggle, a rule
/// the user opens for editing. It paints no state of its own, so the keyboard's
/// focus is the one thing it adds: F1's ring, only after keyboard navigation.
/// It publishes its [GlitchInteraction] to the control inside it.
class GlitchTapTarget extends StatefulWidget {
  const GlitchTapTarget({
    required this.onTap,
    required this.child,
    this.focus = GlitchSurfaceFocus.inside,
    this.radius = 0,
    super.key,
  });

  final VoidCallback? onTap;
  final Widget child;

  /// Where the ring goes; [GlitchSurfaceFocus.none] draws none.
  final GlitchSurfaceFocus focus;

  /// The corner radius of an outside ring, which follows the child's own.
  final double radius;

  @override
  State<GlitchTapTarget> createState() => _GlitchTapTargetState();
}

class _GlitchTapTargetState extends State<GlitchTapTarget> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final focus = widget.focus;

    return GlitchKeyboardFocus(
      ownFocusOnly: true,
      builder: (context, focused) {
        final scoped = GlitchInteractionScope(
          interaction: GlitchInteraction(
            hovered: _hovered,
            pressed: _pressed,
            focused: focused,
          ),
          child: widget.child,
        );
        final target = Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            mouseCursor: glitchClickCursor,
            onHover: (value) => setState(() => _hovered = value),
            onHighlightChanged: (value) => setState(() => _pressed = value),
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            child: switch (focus) {
              GlitchSurfaceFocus.inside => GlitchFocusRing.inside(
                visible: focused,
                colors: tokens.colors,
                scale: tokens.metrics.scale,
                child: scoped,
              ),
              GlitchSurfaceFocus.outside || GlitchSurfaceFocus.none => scoped,
            },
          ),
        );

        return switch (focus) {
          GlitchSurfaceFocus.outside => GlitchFocusRing.around(
            visible: focused,
            radius: widget.radius,
            scale: tokens.metrics.scale,
            child: target,
          ),
          GlitchSurfaceFocus.inside || GlitchSurfaceFocus.none => target,
        };
      },
    );
  }
}
