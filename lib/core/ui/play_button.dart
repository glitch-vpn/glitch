// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/live_session.dart' show ConnectionPhase;
import '../../i18n/translations.g.dart';
import '../theme/glitch_colors.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'connect_looks/power_comet_look.dart';
import 'glitch_interaction.dart';
import 'keyboard_focus.dart';

/// K42's Play/Stop button of Home with Play, in its «Lens» look: a round button
/// on the navigation pill's plate, its contour, glyph and lens one tone that
/// says the state. The glyph says what a tap does: Play connects or retries,
/// Stop ends the session or the attempt. A change of state morphs the glyph
/// between its triangle and its square over [GlitchMotion.stateDuration], the
/// colours following and the error's break fading in; under Reduce motion the
/// new state is drawn at once.
///
/// The screen reader reads the action, and the status line at the top of the
/// page the state (`docs/map/app-ui.md`, *Home with Play*).
class PlayButton extends StatefulWidget {
  const PlayButton({
    required this.phase,
    this.reconnecting = false,
    this.still = false,
    this.onPressed,
    super.key,
  });

  /// The plate's own ring, which a hover and a press widen.
  static const trackWidth = 1.0;

  /// The glyph's four points and corner radius, in design pixels from the
  /// disc's centre (K42's `PLAY_SHAPE`). The triangle's tip is doubled so that
  /// each point travels straight to its corner of the square, and the
  /// triangle's own 2 px shift to the right is in its points.
  static const playShape = (
    radius: 2.0,
    points: [
      Offset(-5.84, -10),
      Offset(9.84, 0),
      Offset(9.84, 0),
      Offset(-5.84, 10),
    ],
  );
  static const stopShape = (
    radius: 8 / 3,
    points: [
      Offset(-8 + 8 / 3, -8 + 8 / 3),
      Offset(8 - 8 / 3, -8 + 8 / 3),
      Offset(8 - 8 / 3, 8 - 8 / 3),
      Offset(-8 + 8 / 3, 8 - 8 / 3),
    ],
  );

  /// The state's contour, over the plate's own ring.
  static const contourWidth = 2.0;

  /// The error's one break, in degrees, centred where Power Comet's is.
  static const breakWidth = 56.0;

  /// How much a pointer's hover and a press widen the contour inward.
  static const hoverGrowth = 1.0;
  static const pressGrowth = 2.0;

  final ConnectionPhase phase;

  /// The session is connected and its link dropped: Stop in the connecting
  /// tone, which the status line tells apart.
  final bool reconnecting;

  /// Reduce motion is on: a change of state is drawn at once. The system's own
  /// animations switch counts too.
  final bool still;

  /// Null where a tap is not taken: no servers, before the core's first
  /// status. Disconnecting takes no tap whatever the handler.
  final VoidCallback? onPressed;

  @override
  State<PlayButton> createState() => _PlayButtonState();
}

enum _Tone { idle, moving, connected, error }

typedef _Look = ({Color lens, Color glyph, Color? contour, bool broken});

typedef _Contour = ({Color color, double opacity, bool broken});

class _PlayButtonState extends State<PlayButton> with TickerProviderStateMixin {
  bool _hovered = false;
  bool _pressed = false;

  /// 0 is the triangle and 1 the square; the controller's value is already on
  /// [GlitchMotion.stateCurve], and a change part-way carries on from it.
  late final AnimationController _morph = AnimationController(
    vsync: this,
    value: _stops ? 1 : 0,
  );

  /// How far the colours have gone from [_fromTone] to [_toTone], on the same
  /// curve.
  late final AnimationController _blend = AnimationController(
    vsync: this,
    value: 1,
  );

  late _Tone _fromTone = _tone;
  late _Tone _toTone = _tone;
  bool get _reduced => widget.still || MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _settleIfReduced();
  }

  void _settleIfReduced() {
    if (_reduced) {
      _morph.value = _stops ? 1 : 0;
      _blend.value = 1;
      _fromTone = _toTone;
    }
  }

  @override
  void didUpdateWidget(PlayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _moveMorph();
    if (_tone == _toTone) return;

    _fromTone = _blend.value >= 0.5 ? _toTone : _fromTone;
    _toTone = _tone;
    if (_reduced) {
      _fromTone = _toTone;
      _blend.value = 1;
      return;
    }
    _blend.value = 0;
    _blend.animateTo(
      1,
      duration: GlitchMotion.stateDuration,
      curve: GlitchMotion.stateCurve,
    );
  }

  void _moveMorph() {
    final target = _stops ? 1.0 : 0.0;
    if (_reduced) {
      _morph.value = target;
      return;
    }
    _morph.animateTo(
      target,
      duration: GlitchMotion.stateDuration,
      curve: GlitchMotion.stateCurve,
    );
  }

  @override
  void dispose() {
    _morph.dispose();
    _blend.dispose();
    super.dispose();
  }

  ConnectionPhase get _phase => widget.phase;

  bool get _blocked => _phase == ConnectionPhase.disconnecting;

  bool get _stops =>
      widget.reconnecting ||
      _phase == ConnectionPhase.connecting ||
      _phase == ConnectionPhase.connected ||
      _phase == ConnectionPhase.switching;

  _Tone get _tone =>
      widget.reconnecting
          ? _Tone.moving
          : switch (_phase) {
            ConnectionPhase.disconnected => _Tone.idle,
            ConnectionPhase.connecting ||
            ConnectionPhase.disconnecting => _Tone.moving,
            ConnectionPhase.connected ||
            ConnectionPhase.switching => _Tone.connected,
            ConnectionPhase.error => _Tone.error,
          };

  String _label(Translations translations) =>
      _blocked
          ? translations.accessibility.disconnecting
          : switch (_phase) {
            ConnectionPhase.switching =>
              translations.accessibility.cancelSwitching,
            ConnectionPhase.connecting when !widget.reconnecting =>
              translations.accessibility.cancelConnection,
            _ when _stops => translations.accessibility.disconnect,
            ConnectionPhase.error => translations.accessibility.retry,
            _ => translations.accessibility.connect,
          };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final tapped = widget.onPressed != null && !_blocked;
    final disabled = widget.onPressed == null && !_blocked;
    final lift =
        !tapped
            ? 0.0
            : switch ((_pressed, _hovered)) {
              (true, _) => PlayButton.pressGrowth,
              (_, true) => PlayButton.hoverGrowth,
              _ => 0.0,
            };
    final disc = tokens.metrics.pillHeight;
    final from = _look(colors, _fromTone);
    final to = _look(colors, _toTone);

    return Opacity(
      opacity: disabled ? GlitchMetrics.disabledOpacity : 1,
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          button: true,
          enabled: tapped,
          label: _label(context.t),
          child: GlitchKeyboardFocus(
            includeSemantics: false,
            builder:
                (context, keyboardFocused) => GlitchFocusRing.around(
                  visible: keyboardFocused,
                  radius: disc / 2,
                  round: true,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: tapped ? widget.onPressed : null,
                    mouseCursor: glitchClickCursor,
                    overlayColor: const WidgetStatePropertyAll(
                      Colors.transparent,
                    ),
                    onHighlightChanged:
                        (value) => setState(() => _pressed = value),
                    onHover: (value) => setState(() => _hovered = value),
                    child: ExcludeSemantics(
                      child: SizedBox.square(
                        dimension: disc,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [tokens.effects.navigationPill],
                          ),
                          child: CustomPaint(
                            painter: _PlayRingPainter(
                              track: (PlayButton.trackWidth + lift) * scale,
                              trackColor:
                                  lift > 0 ? colors.divider : colors.border,
                              contourWidth:
                                  (PlayButton.contourWidth + lift) * scale,
                              from: from,
                              to: to,
                              blend: _blend,
                            ),
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: PlayGlyphPainter(
                                morph: _morph,
                                blend: _blend,
                                fromColor: from.glyph,
                                toColor: to.glyph,
                                scale: scale,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }

  static _Look _look(GlitchColors colors, _Tone tone) => switch (tone) {
    _Tone.idle => (
      lens: colors.accentBgBlue,
      glyph: colors.accentBlueFg,
      contour: null,
      broken: false,
    ),
    _Tone.moving => (
      lens: colors.accentBgYellow,
      glyph: colors.warningMark,
      contour: colors.warningMark,
      broken: false,
    ),
    _Tone.connected => (
      lens: colors.accentBgGreen,
      glyph: colors.accentGreenFg,
      contour: colors.accentGreenFg,
      broken: false,
    ),
    _Tone.error => (
      lens: colors.accentBgPink,
      glyph: colors.dangerFg,
      contour: colors.danger,
      broken: true,
    ),
  };
}

/// The lens, the plate's ring and, over it, the state's contours, each at the
/// disc's edge, repainted with [blend] without a rebuild. Angles are clockwise
/// from twelve; a canvas counts from three.
class _PlayRingPainter extends CustomPainter {
  _PlayRingPainter({
    required this.track,
    required this.trackColor,
    required this.contourWidth,
    required this.from,
    required this.to,
    required this.blend,
  }) : super(repaint: blend);

  final double track;
  final Color trackColor;
  final double contourWidth;
  final _Look from;
  final _Look to;
  final Animation<double> blend;

  static double _radians(double degrees) => degrees * math.pi / 180;

  /// Two contours of one kind and no break blend their colour; otherwise the
  /// old contour fades out as the new one fades in, so the error's break comes
  /// in rather than morphing.
  List<_Contour> get _contours {
    final fromContour = from.contour;
    final toContour = to.contour;
    final progress = blend.value;
    if (fromContour != null &&
        toContour != null &&
        !from.broken &&
        !to.broken) {
      return [
        (
          color: Color.lerp(fromContour, toContour, progress)!,
          opacity: 1,
          broken: false,
        ),
      ];
    }
    return [
      if (fromContour != null && progress < 1)
        (color: fromContour, opacity: 1 - progress, broken: from.broken),
      if (toContour != null && progress > 0)
        (color: toContour, opacity: progress, broken: to.broken),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      outer,
      Paint()..color = Color.lerp(from.lens, to.lens, blend.value)!,
    );
    canvas.drawCircle(
      center,
      outer - track / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = track
        ..color = trackColor,
    );
    final radius = outer - contourWidth / 2;
    for (final contour in _contours) {
      final paint =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = contourWidth
            ..color = contour.color.withValues(
              alpha: contour.color.a * contour.opacity,
            );
      if (!contour.broken) {
        canvas.drawCircle(center, radius, paint);
        continue;
      }
      final breakEnd = PowerCometLook.breakAt + PlayButton.breakWidth / 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        _radians(-90 + breakEnd),
        _radians(360 - PlayButton.breakWidth),
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PlayRingPainter old) =>
      old.track != track ||
      old.trackColor != trackColor ||
      old.contourWidth != contourWidth ||
      old.from != from ||
      old.to != to;
}

/// The glyph: a rounded polygon of four points, [morph] 0 the triangle and 1
/// the square, in a colour moving from [fromColor] to [toColor] with [blend].
/// It repaints with either animation, without a rebuild.
@visibleForTesting
class PlayGlyphPainter extends CustomPainter {
  PlayGlyphPainter({
    required this.morph,
    required this.blend,
    required this.fromColor,
    required this.toColor,
    required this.scale,
  }) : super(repaint: Listenable.merge([morph, blend]));

  final Animation<double> morph;
  final Animation<double> blend;
  final Color fromColor;
  final Color toColor;
  final double scale;

  Color get color => Color.lerp(fromColor, toColor, blend.value)!;

  @override
  void paint(Canvas canvas, Size size) {
    const play = PlayButton.playShape;
    const stop = PlayButton.stopShape;
    final center = size.center(Offset.zero);
    final path = Path();
    for (var i = 0; i < play.points.length; i++) {
      final point =
          center +
          Offset.lerp(play.points[i], stop.points[i], morph.value)! * scale;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    final radius = play.radius + (stop.radius - play.radius) * morph.value;
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * radius * scale
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(PlayGlyphPainter old) =>
      old.fromColor != fromColor ||
      old.toColor != toColor ||
      old.scale != scale;
}
