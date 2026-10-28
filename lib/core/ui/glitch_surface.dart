// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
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
    this.enabled = true,
    this.autofocus = false,
    this.hovered,
    this.pressed,
    this.picked = false,
    this.ring,
    this.focus = GlitchSurfaceFocus.inside,
    super.key,
  });

  /// How much of the pointer's tint a picked row takes, over its green.
  static const pickedTintMix = 0.5;

  /// Where this control sits when nothing is happening to it. The other two
  /// rungs are derived from it unless [hovered] and [pressed] say otherwise.
  final Color calm;

  /// Read the resolved fill and state into the control's own box — its radius,
  /// its stroke, whatever else the state moves.
  final GlitchSurfaceDecoration decoration;

  final Widget child;

  final VoidCallback? onTap;

  /// A disabled control holds [calm]: it still draws, it just stops answering.
  final bool enabled;

  final bool autofocus;

  /// Both are required where the design names the rungs, and where [calm] sits
  /// off the ladder — the bottom bar's accent blue — because there is then
  /// nothing to count from.
  final Color? hovered;
  final Color? pressed;

  /// The row is the chosen one (PICKED, K10–K12): it rests on `accent-bg-green`
  /// and the pointer's tint — the rung [calm] would step to — mixes into the
  /// green by half, so it stays green under the pointer. The caller draws the
  /// `accent-green` [ring] in every state.
  final bool picked;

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

    final tokens = context.tokens;

    return Material(
      type: MaterialType.transparency,
      child: GlitchKeyboardFocus(
        ownFocusOnly: true,
        builder:
            (context, focused) => InkWell(
              onTap: onTap,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              onHover: scope!.onHover,
              onHighlightChanged: scope.onHighlight,
              child: GlitchFocusRing.inside(
                visible: focused,
                colors: tokens.colors,
                scale: tokens.metrics.scale,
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
    if (_pressed) return GlitchSurfaceState.pressed;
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

    final calm = widget.picked ? colors.accentBgGreen : widget.calm;
    final hovered = widget.hovered ?? _step(ladder, rung, 1) ?? widget.calm;
    final pressed = widget.pressed ?? _step(ladder, rung, 2) ?? widget.calm;

    return switch (_state) {
      GlitchSurfaceState.calm => calm,
      GlitchSurfaceState.hovered =>
        widget.picked ? _mixed(calm, hovered) : hovered,
      GlitchSurfaceState.pressed =>
        widget.picked ? _mixed(calm, pressed) : pressed,
    };
  }

  static Color _mixed(Color picked, Color tint) =>
      Color.lerp(picked, tint, GlitchSurface.pickedTintMix)!;

  static Color? _step(List<Color> ladder, int rung, int by) =>
      rung < 0 || rung + by >= ladder.length ? null : ladder[rung + by];

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final state = _state;
    final decoration = widget.decoration(_fill(tokens.colors), state);

    final painted = AnimatedContainer(
      duration: GlitchMotion.stateDuration,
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
        child: widget.child,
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
              ? painted
              : GlitchKeyboardFocus(
                ownFocusOnly: true,
                builder: (context, focused) {
                  final visible = focused && widget.enabled;
                  final scale = tokens.metrics.scale;
                  final ringed = switch (widget.focus) {
                    GlitchSurfaceFocus.inside => GlitchFocusRing.inside(
                      visible: visible,
                      colors: tokens.colors,
                      scale: scale,
                      borderRadius: decoration.borderRadius,
                      child: painted,
                    ),
                    GlitchSurfaceFocus.outside || GlitchSurfaceFocus.none =>
                      painted,
                  };
                  final tappable = ClipPath(
                    clipper: ShapeBorderClipper(shape: _hitShape(decoration)),
                    clipBehavior: Clip.none,
                    child: InkWell(
                      onTap: widget.enabled ? widget.onTap : null,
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

                  return switch (widget.focus) {
                    GlitchSurfaceFocus.outside => GlitchFocusRing.around(
                      visible: visible,
                      radius: _ringRadius(decoration),
                      scale: scale,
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
