// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_interaction.dart';
import 'keyboard_focus.dart';

enum GlitchSurfaceState { calm, hovered, pressed }

/// Where a surface the keyboard reached draws F1's ring.
enum GlitchSurfaceFocus {
  /// Inside the box's own edge, F19's offset of -2: for a row or a card that a
  /// neighbour or a clip would cut an outer ring from.
  inside,

  /// F1's ring standing off the box, for a control with room around it.
  outside,

  /// The caller draws a ring of its own, around or above the surface.
  none,
}

/// The box of a ring: a 1 px stroke along [borderRadius], for a foreground
/// decoration so it lies over the content and adds no width.
BoxDecoration surfaceRing(
  Color color,
  BorderRadiusGeometry? borderRadius,
  double scale,
) => BoxDecoration(
  borderRadius: borderRadius,
  border: Border.all(color: color, width: scale),
);

typedef GlitchSurfaceDecoration =
    BoxDecoration Function(Color fill, GlitchSurfaceState state);

/// A control that paints its own hover and pressed states, rather than letting
/// Material's ink overlay express them.
///
/// Every such control is the same four lines of state, one switch, a suppressed
/// overlay and the state transition. Owning that here is what makes the rules in
/// `docs/code-style.md` §1 unrepresentable to break rather than merely
/// discouraged.
class GlitchSurface extends StatefulWidget {
  const GlitchSurface({
    required this.calm,
    required this.decoration,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.onSecondaryTap,
    this.onLongPress,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.hovered,
    this.pressed,
    this.selected = false,
    this.held = false,
    this.ring,
    this.focus = GlitchSurfaceFocus.inside,
    super.key,
  });

  /// Where this control sits when nothing is happening to it. The other two
  /// rungs are derived from it unless [hovered] and [pressed] say otherwise.
  final Color calm;

  /// Read the resolved fill and state into the control's own box — its radius,
  /// its stroke, whatever else the state moves.
  final GlitchSurfaceDecoration decoration;

  final Widget child;

  final VoidCallback? onTap;

  /// The button name for a surface that can contain other controls.
  final String? semanticLabel;

  /// A parent supplies the semantic action for this surface.
  final bool excludeFromSemantics;

  /// A right click, and [onLongPress] a touch held: the two ways a row opens
  /// its menu. A press that becomes either does not also tap. Both need
  /// [onTap], since a surface with no tap of its own has no gesture.
  final VoidCallback? onSecondaryTap;
  final VoidCallback? onLongPress;

  /// A disabled control holds [calm]: it still draws, it just stops answering.
  final bool enabled;

  final bool autofocus;

  final FocusNode? focusNode;

  /// Both are required where the design names the rungs, and where [calm] sits
  /// off the ladder — the bottom bar's accent blue — because there is then
  /// nothing to count from.
  final Color? hovered;
  final Color? pressed;

  /// The row is the chosen one: a `surface3` fill, no ring and no hue, which the
  /// pointer leaves as it is (F5, `SELECTED_ROW`). Green belongs to a control
  /// the row holds, never to the row.
  final bool selected;

  /// The surface stays on its pressed rung while something it opened, its
  /// context menu, is open.
  final bool held;

  /// A 1 px ring drawn inside the box, over its [child], so it takes no width
  /// from the layout and no neighbour's fill or clip reaches it. For a box that
  /// has no border of its own, to keep its columns where they stand.
  final Color? ring;

  /// How the keyboard's focus shows on a surface that answers a tap.
  final GlitchSurfaceFocus focus;

  @override
  State<GlitchSurface> createState() => _GlitchSurfaceState();
}

/// Hands the gesture to a descendant while the fill stays on the surface above.
/// A card whose header is the tap target but whose whole body lightens is two
/// different boxes, and wrapping the ink around the painted one would collapse
/// the card whenever a row inside it was tapped.
class GlitchSurfaceTarget extends StatelessWidget {
  const GlitchSurfaceTarget({required this.child, this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_SurfaceScope>();
    assert(scope != null, 'a surface target needs a GlitchSurface above it');

    return Material(
      type: MaterialType.transparency,
      child: GlitchKeyboardFocus(
        ownFocusOnly: true,
        builder:
            (context, focused) => InkWell(
              onTap: onTap,
              mouseCursor: glitchClickCursor,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              onHover: scope!.onHover,
              onHighlightChanged: scope.onHighlight,
              child: GlitchFocusRing.inside(
                visible: focused,
                borderRadius: scope.borderRadius,
                child: child,
              ),
            ),
      ),
    );
  }
}

class _SurfaceScope extends InheritedWidget {
  const _SurfaceScope({
    required this.onHover,
    required this.onHighlight,
    required this.borderRadius,
    required super.child,
  });

  final ValueChanged<bool> onHover;
  final ValueChanged<bool> onHighlight;

  /// The surface's corners, which a ring inside a target follows.
  final BorderRadiusGeometry? borderRadius;

  @override
  bool updateShouldNotify(_SurfaceScope oldWidget) => false;
}

class _GlitchSurfaceState extends State<GlitchSurface> {
  bool _hovered = false;
  bool _pressed = false;

  GlitchSurfaceState get _state {
    if (!widget.enabled) return GlitchSurfaceState.calm;
    if (_pressed || widget.held) return GlitchSurfaceState.pressed;
    if (_hovered) return GlitchSurfaceState.hovered;
    return GlitchSurfaceState.calm;
  }

  Color _fill(GlitchColors colors) {
    final ladder = [
      colors.bg,
      colors.surface,
      colors.surface2,
      colors.surface3,
      colors.border,
    ];
    final rung = ladder.indexOf(widget.calm);
    assert(
      rung >= 0 || (widget.hovered != null && widget.pressed != null),
      'a calm off the surface ladder has no rungs to derive, so both must be '
      'given — otherwise the control paints one colour in every state',
    );

    if (widget.selected) return colors.surface3;

    final hovered = widget.hovered ?? _step(ladder, rung, 1) ?? widget.calm;
    final pressed = widget.pressed ?? _step(ladder, rung, 2) ?? widget.calm;

    // A transparent calm fades to its target through black, which shows as grey
    // on the light palettes: it rests as the hovered fill's own hue at alpha 0
    // instead, so every caller fades from its own ground.
    final calm =
        widget.calm.a == 0 ? hovered.withValues(alpha: 0) : widget.calm;

    return switch (_state) {
      GlitchSurfaceState.calm => calm,
      GlitchSurfaceState.hovered => hovered,
      GlitchSurfaceState.pressed => pressed,
    };
  }

  static Color? _step(List<Color> ladder, int rung, int by) =>
      rung < 0 || rung + by >= ladder.length ? null : ladder[rung + by];

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final state = _state;
    final decoration = widget.decoration(_fill(tokens.colors), state);

    // A remote steps faster than the fade runs, so on the television the fill
    // would trail the focus: it changes at once, as Home's tiles do.
    final onTelevision = tokens.metrics.density == GlitchDensity.television;

    Widget painted({required bool focused}) => AnimatedContainer(
      duration: onTelevision ? Duration.zero : GlitchMotion.stateDuration,
      curve: GlitchMotion.stateCurve,
      decoration: decoration,
      foregroundDecoration: switch (widget.ring) {
        final color? => surfaceRing(
          color,
          decoration.borderRadius,
          tokens.metrics.scale,
        ),
        null => null,
      },
      child: _SurfaceScope(
        onHover: _setHovered,
        onHighlight: _setPressed,
        borderRadius: decoration.borderRadius,
        child: GlitchInteractionScope(
          interaction: GlitchInteraction(
            hovered: _hovered,
            pressed: _pressed,
            focused: focused,
          ),
          child: widget.child,
        ),
      ),
    );

    // `Clip.none` clips nothing but still hit-tests against the path, which is
    // the whole point: a rounded or circular control must not answer a tap in
    // the corners its shape does not cover, and painting must stay unclipped or
    // the chromatic aberration — zero-blur shadows drawn outside the box — is
    // cut away.
    //
    // The `Material` is unconditional: without one the text inside renders with
    // the debug underline, which is what a surface with no gesture of its own —
    // an unsupported row — would otherwise draw.
    return Material(
      type: MaterialType.transparency,
      child:
          widget.onTap == null
              // A [GlitchSurfaceTarget] below carries the gesture, or there is
              // none and the surface is decorative.
              ? painted(focused: false)
              : GlitchKeyboardFocus(
                ownFocusOnly: true,
                builder: (context, focused) {
                  final visible = focused && widget.enabled;
                  final ringed = switch (widget.focus) {
                    GlitchSurfaceFocus.inside => GlitchFocusRing.inside(
                      visible: visible,
                      borderRadius: decoration.borderRadius,
                      child: painted(focused: visible),
                    ),
                    GlitchSurfaceFocus.outside ||
                    GlitchSurfaceFocus.none => painted(focused: visible),
                  };
                  final label = widget.semanticLabel;
                  final ink = ClipPath(
                    clipper: ShapeBorderClipper(shape: _hitShape(decoration)),
                    clipBehavior: Clip.none,
                    child: InkWell(
                      excludeFromSemantics:
                          label != null || widget.excludeFromSemantics,
                      focusNode: widget.focusNode,
                      onTap: widget.enabled ? widget.onTap : null,
                      onSecondaryTap:
                          widget.enabled ? widget.onSecondaryTap : null,
                      onLongPress: widget.enabled ? widget.onLongPress : null,
                      mouseCursor: glitchClickCursor,
                      autofocus: widget.autofocus,
                      // The fills are the whole of the feedback, so Material's
                      // translucent overlay would only wash them out.
                      overlayColor: const WidgetStatePropertyAll(
                        Colors.transparent,
                      ),
                      onHover: _setHovered,
                      onHighlightChanged: _setPressed,
                      child: ringed,
                    ),
                  );
                  final tappable =
                      label == null
                          ? ink
                          : Semantics(
                            button: true,
                            label: label,
                            enabled: widget.enabled,
                            selected: widget.selected ? true : null,
                            onTap: widget.enabled ? widget.onTap : null,
                            onLongPress:
                                widget.enabled ? widget.onLongPress : null,
                            explicitChildNodes: true,
                            child: ink,
                          );

                  return switch (widget.focus) {
                    GlitchSurfaceFocus.outside => GlitchFocusRing.around(
                      visible: visible,
                      radius: _ringRadius(decoration),
                      child: tappable,
                    ),
                    GlitchSurfaceFocus.inside ||
                    GlitchSurfaceFocus.none => tappable,
                  };
                },
              ),
    );
  }

  static double _ringRadius(BoxDecoration decoration) => switch (decoration
      .borderRadius) {
    final BorderRadius radius => radius.topLeft.x,
    _ => 0,
  };

  static ShapeBorder _hitShape(BoxDecoration decoration) =>
      decoration.shape == BoxShape.circle
          ? const CircleBorder()
          : RoundedRectangleBorder(
            borderRadius: decoration.borderRadius ?? BorderRadius.zero,
          );

  void _setHovered(bool value) => setState(() => _hovered = value);

  void _setPressed(bool value) => setState(() => _pressed = value);
}
