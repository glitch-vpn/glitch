// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../data/live_session.dart' show ConnectionPhase;
import '../../theme/glitch_colors.dart';
import '../../theme/glitch_motion.dart';
import '../../theme/glitch_tokens.dart';
import '../connect_look.dart';
import 'power_comet_motion.dart';

/// K40's two sizes of Power Comet. Large stands where the mascot is the phone's D
/// 217 (phone, desktop simple, tablet), medium where it is smaller (desktop
/// advanced, television); [fromSlotWidth] picks the one a slot of that width
/// gives.
enum PowerCometSize {
  large(disc: 160, glyph: 72, contourWidth: 4, track: 2, padding: 8),
  medium(disc: 112, glyph: 48, contourWidth: 3, track: 2, padding: 16);

  const PowerCometSize({
    required this.disc,
    required this.glyph,
    required this.contourWidth,
    required this.track,
    required this.padding,
  });

  /// The slot width from which the large Power Comet stands: K40 gives the large
  /// size to a slot of 200 or more (K40-reduce-motion.jsx:128, HomeConnect).
  static const largeFrom = 200.0;

  /// The orbit's outer diameter.
  final double disc;

  /// The power sign, outside the icon scale like the mascot's own size.
  final double glyph;

  /// The contour's width.
  final double contourWidth;

  /// The empty orbit's line, at the middle of the contourWidth.
  final double track;

  /// The room over and under the disc, enough for the focus ring.
  final double padding;

  static PowerCometSize fromSlotWidth(double slotWidth) =>
      slotWidth >= largeFrom ? large : medium;

  /// The size whose [disc] is nearest [unscaledDisc], the disc `layout` drew
  /// divided by the stage's scale.
  static PowerCometSize fromDisc(double unscaledDisc) => values.reduce(
    (nearest, size) =>
        (size.disc - unscaledDisc).abs() < (nearest.disc - unscaledDisc).abs()
            ? size
            : nearest,
  );
}

/// Connect on Home as a flat contour round the bare power sign in the
/// mascot's place (K40), both in the state's colour with only the backdrop
/// inside. A dim track when idle, a closed warning contour while connecting or
/// disconnecting, a closed green one when connected, a danger contour with one
/// break on an error.
///
/// Outside Reduce motion the contour moves (K40-power-comet-motion.jsx):
/// connecting and reconnecting run a comet round the track; Connected lets it
/// close its lap to twelve and plays Импульс, one ring moving out; connected
/// at rest a slow green comet orbits under the brand glitch between glitch gaps; an
/// error or a disconnect fades the comet where it stands. Under Reduce motion,
/// and where `animate` is off, every state stands still in the state's colour
/// and nothing ticks. The pointer's hover and press ease the track and the
/// contour wider. The focus mark is F1's round ring, which `ConnectButton`
/// draws.
class PowerCometLook extends ConnectLook {
  const PowerCometLook();

  /// The error's one break: its middle and its arc, degrees clockwise from
  /// twelve.
  static const breakAt = 42.0;
  static const breakWidth = 32.0;

  /// How much a pointer's hover or press widens the empty orbit's line and the
  /// contour.
  static const hoverTrackGrowth = 1.0;
  static const hoverContourGrowth = 2.0;

  @override
  ConnectLookLayout layout({required double slotWidth, required double scale}) {
    final size = PowerCometSize.fromSlotWidth(slotWidth);
    final disc = size.disc * scale;
    return ConnectLookLayout(
      art: Size.square(disc),
      verticalPadding: size.padding * scale,
      focusRingRadius: disc / 2,
    );
  }

  @override
  ShapeBorder? get hitShape => const CircleBorder();

  @override
  Widget build(BuildContext context, ConnectLookState state) =>
      _PowerComet(state: state);

  static _PowerCometPalette _palette(
    GlitchTokens tokens,
    ConnectionPhase phase,
  ) {
    final colors = tokens.colors;
    return switch (phase) {
      ConnectionPhase.connected ||
      ConnectionPhase.switching => _PowerCometPalette(
        ring: _PowerCometRing.closed,
        contour: colors.accentGreenFg,
        glyph: colors.accentGreenFg,
      ),
      ConnectionPhase.error => _PowerCometPalette(
        ring: _PowerCometRing.broken,
        contour: colors.danger,
        glyph: colors.dangerFg,
      ),
      ConnectionPhase.connecting ||
      ConnectionPhase.disconnecting => _PowerCometPalette(
        ring: _PowerCometRing.closed,
        contour: colors.warningMark,
        glyph: colors.warningMark,
      ),
      ConnectionPhase.disconnected => _PowerCometPalette(
        ring: _PowerCometRing.empty,
        contour: colors.border,
        glyph: colors.accentBlueFg,
      ),
    };
  }
}

/// The pose the painter draws; it repaints on a change without the tree
/// rebuilding.
class _PoseNotifier extends ChangeNotifier {
  CometPose _pose = CometPose.rest;

  CometPose get pose => _pose;

  set pose(CometPose value) {
    _pose = value;
    notifyListeners();
  }
}

enum _Scene { rest, lap, switching, arrival, fade, orbit }

/// The look's motion: a scene that follows the phase being drawn. A lap, the
/// arrival and the fade run on one ticker, a frame per vsync while they last
/// (a lap while connecting, then the arrival); the connected orbit
/// runs on a 30 Hz timer, which asks for a frame only when it ticks, and so
/// does the glitch's start. Standing still, nothing is scheduled.
class _PowerComet extends StatefulWidget {
  const _PowerComet({required this.state});

  final ConnectLookState state;

  @override
  State<_PowerComet> createState() => _PowerCometState();
}

class _PowerCometState extends State<_PowerComet>
    with SingleTickerProviderStateMixin {
  final _pose = _PoseNotifier();
  late final Ticker _ticker;
  late final math.Random _random = math.Random(widget.state.seed);

  late ConnectionPhase _phase = widget.state.drawnPhase;
  _Scene _scene = _Scene.rest;
  double _sceneMilliseconds = 0;
  CometPlace _from = const CometPlace(head: 0, tail: 0);

  /// The phase whose contour the running lap replaces, if one stood.
  ConnectionPhase? _leaving;

  Timer? _orbitTimer;
  bool _tickersEnabled = true;
  double _orbitMilliseconds = 0;
  double _nextGlitchAt = 0;

  static bool _moves(ConnectLookState state) => !state.still && state.animate;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    if (_moves(widget.state)) _begin(previous: _phase, previousScene: _scene);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled == _tickersEnabled) return;
    _tickersEnabled = enabled;
    if (_scene != _Scene.orbit) return;
    if (enabled) {
      _startOrbitTimer();
    } else {
      _orbitTimer?.cancel();
    }
  }

  @override
  void didUpdateWidget(_PowerComet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final state = widget.state;
    final moves = _moves(state);
    final wasMoving = _moves(oldWidget.state);
    if (state.drawnPhase == _phase && moves == wasMoving) return;

    final previous = _phase;
    final previousScene = _scene;
    final lapPlace =
        previousScene == _Scene.lap
            ? PowerCometMotion.lapPlace(_sceneMilliseconds)
            : null;
    _phase = state.drawnPhase;
    _stopMotion();
    if (!moves) return;
    _begin(
      previous: previous,
      previousScene: previousScene,
      lapPlace: lapPlace,
    );
  }

  /// Starts the scene the phase now drawn opens, [previous] being the phase
  /// before and [previousScene] the scene it was in, with the comet at
  /// [lapPlace] if a lap was running.
  void _begin({
    required ConnectionPhase previous,
    required _Scene previousScene,
    CometPlace? lapPlace,
  }) {
    switch (_phase) {
      case ConnectionPhase.connecting:
        final stoodContour =
            previous == ConnectionPhase.connected ||
            previous == ConnectionPhase.error;
        _leaving = stoodContour ? previous : null;
        _startScene(_Scene.lap);
      case ConnectionPhase.switching:
        _leaving = null;
        _startScene(_Scene.switching);
      case ConnectionPhase.connected:
        if (lapPlace == null) {
          _startOrbit();
        } else {
          _from = lapPlace;
          _startScene(_Scene.arrival);
        }
      case ConnectionPhase.error ||
          ConnectionPhase.disconnecting ||
          ConnectionPhase.disconnected:
        if (lapPlace != null) {
          _from = lapPlace;
          _startScene(_Scene.fade);
        }
    }
  }

  void _startScene(_Scene scene) {
    _scene = scene;
    _sceneMilliseconds = 0;
    _pose.pose = _poseAt(0);
    _ticker.start();
  }

  CometPose _poseAt(double milliseconds) => switch (_scene) {
    _Scene.lap => PowerCometMotion.lap(milliseconds, leaving: _leaving != null),
    _Scene.switching => PowerCometMotion.switchingLap(milliseconds),
    _Scene.arrival => PowerCometMotion.arrival(_from, milliseconds),
    _Scene.fade => PowerCometMotion.fade(_from, milliseconds),
    _Scene.orbit || _Scene.rest => CometPose.rest,
  };

  void _onTick(Duration elapsed) {
    _sceneMilliseconds = elapsed.inMicroseconds / 1000;
    switch (_scene) {
      case _Scene.arrival
          when _sceneMilliseconds >=
              PowerCometMotion.arrivalMilliseconds(_from):
        _ticker.stop();
        _startOrbit();
      case _Scene.fade
          when _sceneMilliseconds >= PowerCometMotion.fadeMilliseconds:
        _ticker.stop();
        _scene = _Scene.rest;
        _pose.pose = CometPose.rest;
      default:
        _pose.pose = _poseAt(_sceneMilliseconds);
    }
  }

  void _startOrbit() {
    _scene = _Scene.orbit;
    _orbitMilliseconds = 0;
    _nextGlitchAt = PowerCometMotion.glitchGapMilliseconds(_random);
    _pose.pose = PowerCometMotion.orbit(0);
    if (_tickersEnabled) _startOrbitTimer();
  }

  void _startOrbitTimer() {
    _orbitTimer = Timer.periodic(GlitchMotion.orbitTick, (_) {
      _orbitMilliseconds += GlitchMotion.orbitTick.inMicroseconds / 1000;
      while (_orbitMilliseconds >=
          _nextGlitchAt + PowerCometMotion.glitchBurstMilliseconds) {
        _nextGlitchAt += PowerCometMotion.glitchGapMilliseconds(_random);
      }
      _pose.pose = PowerCometMotion.orbit(
        _orbitMilliseconds,
        glitchStep: PowerCometMotion.glitchStepAt(
          _orbitMilliseconds,
          _nextGlitchAt,
        ),
      );
    });
  }

  void _stopMotion() {
    _ticker.stop();
    _orbitTimer?.cancel();
    _scene = _Scene.rest;
    _leaving = null;
    _pose.pose = CometPose.rest;
  }

  @override
  void dispose() {
    _orbitTimer?.cancel();
    _ticker.dispose();
    _pose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final state = widget.state;
    final size = PowerCometSize.fromDisc(
      state.layout.art.width / tokens.metrics.scale,
    );
    final leaving = _leaving;
    final palette = PowerCometLook._palette(tokens, state.drawnPhase);
    // The sign's colour a scene starts from: the lap's own warning mark after
    // a lap, the previous state's after a contour that stood.
    final glyphBefore =
        leaving == null
            ? tokens.colors.warningMark
            : PowerCometLook._palette(tokens, leaving).glyph;
    return TweenAnimationBuilder<double>(
      // Hover and press are one look: K40 says a press is drawn the same as a
      // hover (K40-reduce-motion.rules.md, «Кнопка питания «Орбита»: состояния»).
      tween: Tween(end: state.hovered || state.pressed ? 1 : 0),
      duration: GlitchMotion.stateDuration,
      curve: GlitchMotion.stateCurve,
      builder:
          (context, lift, _) => SizedBox.expand(
            child: CustomPaint(
              willChange: _moves(state),
              painter: _PowerCometPainter(
                pose: _pose,
                palette: palette,
                leaving:
                    leaving == null
                        ? null
                        : PowerCometLook._palette(tokens, leaving),
                glyphBefore: glyphBefore,
                cometColor: tokens.colors.warningMark,
                glyph: tokens.icons.power,
                glyphSize: tokens.metrics.icon(size.glyph),
                size: size,
                scale: tokens.metrics.scale,
                lift: lift,
                trackColor:
                    Color.lerp(
                      tokens.colors.border,
                      tokens.colors.divider,
                      lift,
                    )!,
              ),
            ),
          ),
    );
  }
}

enum _PowerCometRing { empty, closed, broken }

class _PowerCometPalette {
  const _PowerCometPalette({
    required this.ring,
    required this.contour,
    required this.glyph,
  });

  final _PowerCometRing ring;

  /// The contour's colour, unused by an empty orbit.
  final Color contour;

  final Color glyph;
}

double _radians(double degrees) => degrees * math.pi / 180;

extension on Color {
  Color scaledAlpha(double factor) => withValues(alpha: a * factor);
}

/// The track under everything and, over it, the state's contour, the sign and
/// the comet; a glitch cuts that face into bands and doubles it in the brand's
/// channels. Angles in the design are clockwise from twelve; a canvas counts
/// from three.
class _PowerCometPainter extends CustomPainter {
  _PowerCometPainter({
    required this.pose,
    required this.palette,
    required this.leaving,
    required this.glyphBefore,
    required this.cometColor,
    required this.glyph,
    required this.glyphSize,
    required this.size,
    required this.scale,
    required this.lift,
    required this.trackColor,
  }) : super(repaint: pose);

  final _PoseNotifier pose;
  final _PowerCometPalette palette;

  /// The palette of the contour a running lap replaces; null when none stood.
  final _PowerCometPalette? leaving;
  final Color glyphBefore;
  final Color cometColor;
  final IconData glyph;
  final double glyphSize;
  final PowerCometSize size;
  final double scale;
  final double lift;
  final Color trackColor;

  static final _fromTwelve = _radians(-90);

  /// How far a band of a glitch's slice reaches past the face's sides, in
  /// design pixels, so a shifted band is not cut.
  static const _bandReach = 8.0;

  /// The contour's width at the disc's edge, widened inward by a hover.
  double get _ringWidth =>
      size.contourWidth * scale +
      lift * PowerCometLook.hoverContourGrowth * scale;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final current = pose.pose;
    _paintUnder(canvas, canvasSize, current);

    final stepIndex = current.glitchStep;
    if (stepIndex == null) {
      _paintFace(canvas, canvasSize, current, null);
      return;
    }
    final step = GlitchMotion.glitchBurst[stepIndex];
    final split = step.channelSplit * scale;
    for (final (tint, shift) in [
      (GlitchColors.brandPink, -split),
      (GlitchColors.brandBlue, split),
    ]) {
      canvas
        ..save()
        ..translate(shift, 0);
      _paintFace(canvas, canvasSize, current, tint);
      canvas.restore();
    }
    for (final band in step.bands) {
      canvas
        ..save()
        ..translate(band.shift * scale, 0)
        ..clipRect(
          Rect.fromLTRB(
            -_bandReach * scale,
            canvasSize.height * band.top / 100,
            canvasSize.width + _bandReach * scale,
            canvasSize.height * band.bottom / 100,
          ),
        );
      _paintFace(canvas, canvasSize, current, null);
      canvas.restore();
    }
  }

  /// The track, and Импульс's ring moving out of the contour.
  void _paintUnder(Canvas canvas, Size canvasSize, CometPose current) {
    final center = canvasSize.center(Offset.zero);
    final outer = canvasSize.shortestSide / 2;

    canvas.drawCircle(
      center,
      outer - size.contourWidth * scale / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth =
            (size.track + lift * PowerCometLook.hoverTrackGrowth) * scale
        ..color = trackColor,
    );

    final grow = current.pulseGrow;
    if (grow == null) return;
    final ringWidth = GlitchMotion.arrivalRingWidth * scale;
    canvas.drawCircle(
      center,
      outer + grow * scale - ringWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringWidth
        ..color = palette.contour.scaledAlpha(current.pulseAlpha),
    );
  }

  /// The contour, the sign and the comet, in the state's colours or all in
  /// [tint], a glitch's channel copy.
  void _paintFace(
    Canvas canvas,
    Size canvasSize,
    CometPose current,
    Color? tint,
  ) {
    final center = canvasSize.center(Offset.zero);
    final outer = canvasSize.shortestSide / 2;

    final leavingPalette = leaving;
    if (leavingPalette != null && current.leavingAlpha > 0) {
      _paintContour(
        canvas,
        center,
        outer,
        leavingPalette,
        leavingPalette.contour.scaledAlpha(current.leavingAlpha),
        _ringWidth,
      );
    }
    if (current.contourAlpha > 0) {
      final narrowed =
          _ringWidth - (_ringWidth - size.track * scale) * current.narrow;
      _paintContour(
        canvas,
        center,
        outer,
        palette,
        (tint ?? palette.contour).scaledAlpha(current.contourAlpha),
        narrowed,
      );
    }

    _paintGlyph(
      canvas,
      center,
      tint ?? Color.lerp(glyphBefore, palette.glyph, current.glyphMix)!,
    );

    final comet = current.comet;
    if (comet != null && current.cometAlpha > 0) {
      _paintComet(
        canvas,
        center,
        outer,
        comet,
        (tint ?? (current.cometInStateColour ? palette.contour : cometColor))
            .scaledAlpha(current.cometAlpha),
      );
    }
  }

  /// A contour [width] wide, its band's middle where the full contour's is.
  void _paintContour(
    Canvas canvas,
    Offset center,
    double outer,
    _PowerCometPalette palette,
    Color color,
    double width,
  ) {
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = color;
    final radius = outer - _ringWidth / 2;
    switch (palette.ring) {
      case _PowerCometRing.closed:
        canvas.drawCircle(center, radius, paint);
      case _PowerCometRing.broken:
        final start = PowerCometLook.breakAt - PowerCometLook.breakWidth / 2;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          _fromTwelve + _radians(start + PowerCometLook.breakWidth),
          _radians(360 - PowerCometLook.breakWidth),
          false,
          paint,
        );
      case _PowerCometRing.empty:
        break;
    }
  }

  /// The power sign, centred the way an `Icon` centres its glyph.
  void _paintGlyph(Canvas canvas, Offset center, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(glyph.codePoint),
        style: TextStyle(
          inherit: false,
          color: color,
          fontSize: glyphSize,
          fontFamily: glyph.fontFamily,
          package: glyph.fontPackage,
          height: 1,
          leadingDistribution: TextLeadingDistribution.even,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, center - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  /// The comet: its tail as one arc under a sweep gradient fading out as
  /// `t^cometTailFade` towards the head, which is round. The contour's width,
  /// not a hover's. The gradient starts at zero and is turned to the tail's
  /// start: a sweep that starts below zero clamps the part of it behind the
  /// canvas's three o'clock to a solid arc.
  void _paintComet(
    Canvas canvas,
    Offset center,
    double outer,
    CometPlace place,
    Color color,
  ) {
    final width = size.contourWidth * scale;
    final radius = outer - width / 2;
    final head = _fromTwelve + _radians(place.head);

    if (place.tail > 0) {
      final tail = _radians(place.tail);
      const stops = [0.0, 0.25, 0.5, 0.75, 1.0];
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(
        rect,
        head - tail,
        tail,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..shader = SweepGradient(
            center: Alignment.center,
            startAngle: 0,
            endAngle: tail,
            transform: GradientRotation(head - tail),
            colors: [
              for (final stop in stops)
                color.scaledAlpha(
                  math.pow(stop, GlitchMotion.cometTailFade).toDouble(),
                ),
            ],
            stops: stops,
          ).createShader(rect),
      );
    }
    canvas.drawCircle(
      center + Offset(math.cos(head), math.sin(head)) * radius,
      width / 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_PowerCometPainter old) =>
      old.pose != pose ||
      old.palette != palette ||
      old.leaving != leaving ||
      old.glyphBefore != glyphBefore ||
      old.cometColor != cometColor ||
      old.glyph != glyph ||
      old.glyphSize != glyphSize ||
      old.size != size ||
      old.scale != scale ||
      old.lift != lift ||
      old.trackColor != trackColor;
}
