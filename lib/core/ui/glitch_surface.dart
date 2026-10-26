// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';

enum GlitchSurfaceState { calm, hovered, pressed }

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
      child: InkWell(
        onTap: onTap,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        onHover: scope!.onHover,
        onHighlightChanged: scope.onHighlight,
        child: child,
      ),
    );
  }
}

class _SurfaceScope extends InheritedWidget {
  const _SurfaceScope({
    required this.onHover,
    required this.onHighlight,
    required super.child,
  });

  final ValueChanged<bool> onHover;
  final ValueChanged<bool> onHighlight;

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
              : ClipPath(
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
                  child: painted,
                ),
              ),
    );
  }

  static ShapeBorder _hitShape(BoxDecoration decoration) =>
      decoration.shape == BoxShape.circle
          ? const CircleBorder()
          : RoundedRectangleBorder(
            borderRadius: decoration.borderRadius ?? BorderRadius.zero,
          );

  void _setHovered(bool value) => setState(() => _hovered = value);

  void _setPressed(bool value) => setState(() => _pressed = value);
}
