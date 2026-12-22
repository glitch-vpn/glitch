// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import 'control_semantics.dart';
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
    this.semanticLabel,
    this.semanticHint,
    this.checked,
    this.toggled,
    super.key,
  });

  final VoidCallback? onTap;
  final Widget child;

  /// What a screen reader calls the target, read alone ([ControlSemantics]), so
  /// a checkbox or a switch inside is not a second press.
  final String? semanticLabel;

  /// The second line drawn in the target, read after its name.
  final String? semanticHint;

  /// Set when the target is a checkbox.
  final bool? checked;

  /// Set when the target is a switch.
  final bool? toggled;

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
    final focus = widget.focus;
    final label = widget.semanticLabel;

    final target = GlitchKeyboardFocus(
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
            child: target,
          ),
          GlitchSurfaceFocus.inside || GlitchSurfaceFocus.none => target,
        };
      },
    );
    if (label == null) return target;
    return ControlSemantics(
      button: widget.checked == null && widget.toggled == null,
      label: label,
      hint: widget.semanticHint,
      checked: widget.checked,
      toggled: widget.toggled,
      onTap: widget.onTap,
      child: target,
    );
  }
}
