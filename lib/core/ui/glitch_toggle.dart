// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_interaction.dart';
import 'keyboard_focus.dart';

/// The two edges of the toggle's knob, measured from the track's left edge.
@immutable
class _KnobEdges {
  const _KnobEdges(this.left, this.right);

  /// The knob at rest: a circle against the off or the on end.
  factory _KnobEdges.rest({required bool on}) =>
      on
          ? const _KnobEdges(
            GlitchToggle.restOn,
            GlitchToggle.trackWidth - GlitchToggle.inset,
          )
          : const _KnobEdges(
            GlitchToggle.restOff,
            GlitchToggle.restOff + GlitchToggle.knobSize,
          );

  /// The knob part-way to [on], [progress] along the spring from [origin].
  ///
  /// The trailing edge makes the whole travel. The leading edge makes it too
  /// but stops at the track's end, so a spring that overshoots squeezes the
  /// knob there and lets it back out. Off is the same motion mirrored.
  factory _KnobEdges.travel({
    required _KnobEdges origin,
    required bool on,
    required double progress,
  }) {
    if (!on) {
      return _KnobEdges.travel(
        origin: origin._mirrored,
        on: true,
        progress: progress,
      )._mirrored;
    }

    final target = _KnobEdges.rest(on: true);
    final distance = target.left - origin.left;
    final leadingDistance = math.max(target.right - origin.right, distance);

    return _KnobEdges(
      origin.left + distance * progress,
      math.min(target.right, origin.right + leadingDistance * progress),
    );
  }

  final double left;
  final double right;

  double get width => right - left;

  _KnobEdges get _mirrored => _KnobEdges(
    GlitchToggle.trackWidth - right,
    GlitchToggle.trackWidth - left,
  );

  /// The knob pressed: the edge nearer the end it would travel to, pulled out
  /// by [stretch] of the press's full reach.
  _KnobEdges pressed({required bool towardOn, required double stretch}) {
    final reach = GlitchToggle.pressReach * stretch;
    return towardOn
        ? _KnobEdges(left, right + reach)
        : _KnobEdges(left - reach, right);
  }
}

/// The settings toggle (F3), moved as F16 draws it. No hue: off is a muted ring
/// and a muted knob, on an fg track and a bg knob.
///
/// Presentational, like the checkbox: it draws a value and carries no gesture.
/// The row it sits in owns the tap and passes [pressed], [hovered] and
/// [focused], since the press is the row's too.
///
/// A press widens the knob toward the end it would travel to; a change of
/// [value] runs the knob over on a spring, its leading edge stopping at the
/// track's end; the colours crossfade. Under reduced motion only the colours
/// move, and the knob crossfades between its two ends.
class GlitchToggle extends StatefulWidget {
  const GlitchToggle({
    required this.value,
    this.hovered = false,
    this.pressed = false,
    this.focused = false,
    this.enabled = true,
    super.key,
  });

  static const trackWidth = 36.0;
  static const trackHeight = 20.0;
  static const knobSize = 16.0;
  static const inset = 2.0;

  /// The knob's left edge at rest off, and at rest on.
  static const restOff = inset;
  static const restOn = trackWidth - inset - knobSize;

  /// How far a press widens the knob.
  static const pressReach = 5.0;

  static const pressDuration = Duration(milliseconds: 150);

  final bool value;
  final bool hovered;
  final bool pressed;
  final bool focused;
  final bool enabled;

  @override
  State<GlitchToggle> createState() => _GlitchToggleState();
}

class _GlitchToggleState extends State<GlitchToggle>
    with TickerProviderStateMixin {
  /// 0 at rest, 1 fully pressed; the spring that lets go may dip below 0.
  late final AnimationController _stretch = AnimationController.unbounded(
    vsync: this,
  );

  /// 0 to 1 along the spring of a change of value, which overshoots 1.
  late final AnimationController _travel = AnimationController.unbounded(
    vsync: this,
  )..addStatusListener(_onTravelStatus);

  /// 0 off to 1 on: the colours, and under reduced motion the knob too.
  late final AnimationController _colour = AnimationController(
    vsync: this,
    // Reduced motion shortens this crossfade to 150ms, not to nothing, which is
    // all the default behaviour would leave of it.
    animationBehavior: AnimationBehavior.preserve,
    value: widget.value ? 1 : 0,
  );

  _KnobEdges? _travelOrigin;
  bool _reduced = false;
  bool _motionScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced) _stopMotion();
  }

  @override
  void didUpdateWidget(GlitchToggle oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.value != oldWidget.value) {
      _changeValue(oldWidget.value);
    } else if (widget.pressed != oldWidget.pressed) {
      _movePress();
    }
  }

  void _changeValue(bool previousValue) {
    if (!_reduced) {
      // The press's widening is folded into the origin, so the knob carries on
      // from the shape it has.
      _travelOrigin = _edges(value: previousValue);
      _stretch.value = 0;
      _travel.value = 0;
    }

    // The animations start once the frame that drew the change is out: a
    // controller started during a build takes that frame's time as its zero,
    // and a frame that runs long would spend the spring before it was seen.
    if (_motionScheduled) return;
    _motionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _motionScheduled = false;
      if (!mounted) return;
      _runChange();
    });
  }

  void _runChange() {
    _colour.animateTo(
      widget.value ? 1 : 0,
      duration:
          _reduced ? GlitchMotion.reducedDuration : GlitchMotion.stateDuration,
      curve: _reduced ? Curves.easeOut : GlitchMotion.sharedCurve,
    );
    if (_reduced) return;

    _travel.animateWith(
      SpringSimulation(GlitchMotion.spring, 0, 1, 0, snapToEnd: true),
    );
  }

  void _movePress() {
    if (_reduced) return;

    if (widget.pressed) {
      _stretch.animateTo(
        1,
        duration: GlitchToggle.pressDuration,
        curve: GlitchMotion.sharedCurve,
      );
    } else {
      _stretch.animateWith(
        SpringSimulation(
          GlitchMotion.spring,
          _stretch.value,
          0,
          0,
          snapToEnd: true,
        ),
      );
    }
  }

  void _onTravelStatus(AnimationStatus status) {
    if (status.isCompleted) _travelOrigin = null;
  }

  void _stopMotion() {
    _travel.stop();
    _stretch.stop();
    _stretch.value = 0;
    _travelOrigin = null;
  }

  /// The knob's edges now: at rest, or part-way along a change of value, with
  /// the press's widening over either toward the end a tap would send it to.
  _KnobEdges _edges({required bool value}) {
    final origin = _travelOrigin;
    final base =
        origin == null
            ? _KnobEdges.rest(on: value)
            : _KnobEdges.travel(
              origin: origin,
              on: value,
              progress: _travel.value,
            );

    return base.pressed(towardOn: !value, stretch: _stretch.value);
  }

  @override
  void dispose() {
    _stretch.dispose();
    _travel.dispose();
    _colour.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final width = GlitchToggle.trackWidth * scale;
    final height = GlitchToggle.trackHeight * scale;
    final inset = GlitchToggle.inset * scale;
    final offInk = widget.hovered ? colors.strongMuted : colors.mutedFg;
    final onInk = widget.hovered ? colors.strongMuted : colors.fg;

    Widget inks(Widget Function(Color ringInk, Color trackInk) builder) =>
        TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: offInk),
          duration: GlitchMotion.stateDuration,
          curve: GlitchMotion.stateCurve,
          builder:
              (context, ringInk, _) => TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: onInk),
                duration: GlitchMotion.stateDuration,
                curve: GlitchMotion.stateCurve,
                builder: (context, trackInk, _) => builder(ringInk!, trackInk!),
              ),
        );

    final toggle = inks(
      (ringInk, trackInk) => AnimatedBuilder(
        animation: Listenable.merge([_stretch, _travel, _colour]),
        builder: (context, _) {
          final on = _colour.value.clamp(0.0, 1.0);
          final knobColor = Color.lerp(ringInk, colors.bg, on)!;

          Widget knobAt(_KnobEdges edges, double opacity) => Positioned(
            left: edges.left * scale,
            top: inset,
            width: edges.width * scale,
            height: GlitchToggle.knobSize * scale,
            child: Opacity(
              opacity: opacity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: knobColor,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          );

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(height),
                    border: Border.all(color: ringInk, width: scale),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: trackInk.withValues(alpha: on),
                    borderRadius: BorderRadius.circular(height),
                  ),
                ),
              ),
              if (_reduced) ...[
                knobAt(_KnobEdges.rest(on: false), 1 - on),
                knobAt(_KnobEdges.rest(on: true), on),
              ] else
                knobAt(_edges(value: widget.value), 1),
            ],
          );
        },
      ),
    );

    final track = Material(
      type: MaterialType.transparency,
      child: Opacity(
        opacity: widget.enabled ? 1 : GlitchMetrics.disabledOpacity,
        child: GlitchFocusRing.around(
          visible: widget.focused,
          radius: height / 2,
          child: SizedBox(width: width, height: height, child: toggle),
        ),
      ),
    );
    return Semantics(
      toggled: widget.value,
      enabled: widget.enabled,
      child: track,
    );
  }
}

/// Whether the switch a row draws as its [control] is on; null where the
/// control is none.
bool? switchValueOf(Widget? control) => switch (control) {
  GlitchRowToggle(:final value) || GlitchToggle(:final value) => value,
  _ => null,
};

/// A [GlitchToggle] drawn with the hover, press and focus of the surface or
/// tap target around it.
class GlitchRowToggle extends StatelessWidget {
  const GlitchRowToggle({required this.value, super.key});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final interaction = GlitchInteraction.of(context);

    return GlitchToggle(
      value: value,
      hovered: interaction.hovered,
      pressed: interaction.pressed,
      focused: interaction.focused,
    );
  }
}
