// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../data/live_session.dart' show ConnectionPhase;
import '../../theme/glitch_colors.dart';
import '../../theme/glitch_motion.dart';
import '../../theme/glitch_tokens.dart';
import '../connect_look.dart';
import '../glyph_slot.dart';

/// K40's two sizes of the Orbit. Large stands where the mascot is the phone's D
/// 217 (phone, desktop simple, tablet), medium where it is smaller (desktop
/// advanced, television); [fromSlotWidth] picks the one a slot of that width
/// gives.
enum OrbitSize {
  large(disc: 160, glyph: 72, band: 8, track: 2, gap: 8, padding: 8),
  medium(disc: 112, glyph: 48, band: 6, track: 2, gap: 6, padding: 16);

  const OrbitSize({
    required this.disc,
    required this.glyph,
    required this.band,
    required this.track,
    required this.gap,
    required this.padding,
  });

  /// The slot width from which the large Orbit stands: K40 gives the large
  /// size to a slot of 200 or more (K40-reduce-motion.jsx:128, HomeConnect).
  static const largeFrom = 200.0;

  /// The orbit's outer diameter.
  final double disc;

  /// The power sign, outside the icon scale like the mascot's own size.
  final double glyph;

  /// The ring's width.
  final double band;

  /// The empty orbit's line, at the middle of the band.
  final double track;

  /// The room between the ring and the glowing centre.
  final double gap;

  /// The room over and under the disc, enough for the focus ring.
  final double padding;

  static OrbitSize fromSlotWidth(double slotWidth) =>
      slotWidth >= largeFrom ? large : medium;

  /// The size whose [disc] is nearest [unscaledDisc], the disc `layout` drew
  /// divided by the stage's scale.
  static OrbitSize fromDisc(double unscaledDisc) => values.reduce(
    (nearest, size) =>
        (size.disc - unscaledDisc).abs() < (nearest.disc - unscaledDisc).abs()
            ? size
            : nearest,
  );
}

/// Connect on Home in Reduce motion: an orbit round the bare power sign in the
/// mascot's place (K40). The orbit's shape says the state: an empty dim track
/// when idle, a comet turning on it while connecting, a closed ring in the
/// four brand colours when connected, a broken danger ring on an error.
///
/// Nothing moves at rest and nothing moves under focus; the comet is the only
/// motion, and it turns as a layer whose picture never repaints. The pointer's
/// hover and press ease the track and the ring. The focus mark is F1's round
/// ring, which `ConnectButton` draws.
class OrbitLook extends ConnectLook {
  const OrbitLook();

  static const cometTurn = Duration(milliseconds: 1600);

  /// Where in its turn the comet stands when it starts, the design's -0.4 s.
  static const cometStart = 0.25;

  /// The ring's closed colours, clockwise from twelve.
  static const spectrum = [
    GlitchColors.brandBlue,
    GlitchColors.brandGreen,
    GlitchColors.brandGold,
    GlitchColors.brandPink,
    GlitchColors.brandBlue,
  ];

  /// The spectrum's stops, evenly round the ring.
  static final spectrumStops = [
    for (var index = 0; index < spectrum.length; index++)
      index / (spectrum.length - 1),
  ];

  /// The comet's tail starts [cometFrom] degrees clockwise from twelve and its
  /// head stands [cometSweep] degrees on.
  static const cometFrom = 200.0;
  static const cometSweep = 180.0;

  /// The tail's middle: this opaque, this far along the sweep.
  static const cometTailAlpha = 0.3;
  static const cometTailStop = 0.35;

  /// How much wider than the band the head's dot stands, and the backdrop's
  /// outline round it.
  static const cometDotExtra = 6.0;
  static const cometDotOutline = 3.0;

  /// The error's one break: its middle and its arc, degrees clockwise from
  /// twelve.
  static const breakAt = 42.0;
  static const breakWidth = 32.0;

  /// How much a pointer's hover or press widens the empty orbit's line and the
  /// ring.
  static const hoverTrackGrowth = 1.0;
  static const hoverBandGrowth = 2.0;

  @override
  ConnectLookLayout layout({required double slotWidth, required double scale}) {
    final size = OrbitSize.fromSlotWidth(slotWidth);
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
      _OrbitArt(state: state);
}

class _OrbitArt extends StatefulWidget {
  const _OrbitArt({required this.state});

  final ConnectLookState state;

  @override
  State<_OrbitArt> createState() => _OrbitArtState();
}

class _OrbitArtState extends State<_OrbitArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn;

  @override
  void initState() {
    super.initState();
    _turn = AnimationController(vsync: this, duration: OrbitLook.cometTurn)
      ..value = OrbitLook.cometStart;
    _syncTurn();
  }

  @override
  void didUpdateWidget(_OrbitArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTurn();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _syncTurn() {
    final turning = widget.state.phase.busy && widget.state.animate;
    if (turning == _turn.isAnimating) return;
    if (turning) {
      _turn.repeat();
    } else {
      _turn.stop();
      _turn.value = OrbitLook.cometStart;
    }
  }

  _OrbitPalette _palette(GlitchTokens tokens) {
    final colors = tokens.colors;
    return switch (widget.state.phase) {
      ConnectionPhase.connected => _OrbitPalette(
        ring: _OrbitRing.closed,
        glow: colors.accentBgGreen,
        glyph: colors.accentGreenFg,
      ),
      ConnectionPhase.error => _OrbitPalette(
        ring: _OrbitRing.broken,
        brand: colors.danger,
        glow: colors.accentBgPink,
        glyph: colors.dangerFg,
      ),
      ConnectionPhase.connecting ||
      ConnectionPhase.disconnecting => _OrbitPalette(
        ring: _OrbitRing.comet,
        brand: GlitchColors.brandGold,
        glow: colors.accentBgYellow,
        glyph: colors.warningMark,
      ),
      ConnectionPhase.disconnected => _OrbitPalette(
        ring: _OrbitRing.empty,
        glow: colors.accentBgBlue,
        glyph: colors.accentBlueFg,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final tokens = context.tokens;
    return _Orbit(
      palette: _palette(tokens),
      size: OrbitSize.fromDisc(state.layout.art.width / tokens.metrics.scale),
      // Hover and press are one look: K40 says a press is drawn the same as a
      // hover (K40-reduce-motion.rules.md:69).
      lifted: state.hovered || state.pressed,
      turn: _turn,
    );
  }
}

/// The disc, eased wider while [lifted], a pointer's hover or press. The
/// connection's own change of state is instant: K40 draws no transition
/// between states (K40-reduce-motion.rules.md:96).
class _Orbit extends StatelessWidget {
  const _Orbit({
    required this.palette,
    required this.size,
    required this.lifted,
    required this.turn,
  });

  final _OrbitPalette palette;
  final OrbitSize size;
  final bool lifted;
  final Animation<double> turn;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: lifted ? 1 : 0),
    duration: GlitchMotion.stateDuration,
    curve: GlitchMotion.stateCurve,
    builder:
        (context, lift, _) =>
            _Disc(palette: palette, size: size, lift: lift, turn: turn),
  );
}

/// The orbit, the comet over it while connecting, the glowing centre and the
/// sign, with the track and the ring widened by [lift].
class _Disc extends StatelessWidget {
  const _Disc({
    required this.palette,
    required this.size,
    required this.lift,
    required this.turn,
  });

  /// The glow's stops: solid to 40 %, then out to the backdrop.
  static const glowStops = [0.0, 0.4, 1.0];

  final _OrbitPalette palette;
  final OrbitSize size;
  final double lift;
  final Animation<double> turn;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final baseBand = size.band * scale;

    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _OrbitPainter(
            ring: palette.ring,
            brand: palette.brand,
            baseBand: baseBand,
            band: baseBand + lift * OrbitLook.hoverBandGrowth * scale,
            track: (size.track + lift * OrbitLook.hoverTrackGrowth) * scale,
            trackColor:
                Color.lerp(tokens.colors.border, tokens.colors.divider, lift)!,
          ),
        ),
        if (palette.ring == _OrbitRing.comet)
          // The outer boundary keeps the turn's own frame from repainting
          // anything but its transform; the inner one holds the comet's
          // picture, drawn once.
          RepaintBoundary(
            child: RotationTransition(
              turns: turn,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _CometPainter(
                    brand: palette.brand!,
                    backdrop: tokens.colors.bg,
                    band: baseBand,
                    scale: scale,
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.all(baseBand + size.gap * scale),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                // CSS's circle reaches the box's corner, so the disc's
                // edge stands at 71 % of the gradient and never quite
                // fades to the backdrop.
                radius: math.sqrt1_2,
                colors: [palette.glow, palette.glow, tokens.colors.bg],
                stops: glowStops,
              ),
            ),
          ),
        ),
        Center(
          child: GlyphSlot(
            icon: tokens.icons.power,
            size: size.glyph,
            color: palette.glyph,
          ),
        ),
      ],
    );
  }
}

enum _OrbitRing { empty, comet, closed, broken }

class _OrbitPalette {
  const _OrbitPalette({
    required this.ring,
    required this.glow,
    required this.glyph,
    this.brand,
  });

  final _OrbitRing ring;

  /// The visor-frame colour of the state, the comet's and the break's.
  final Color? brand;

  /// The lens's accent-bg, the centre's glow.
  final Color glow;

  final Color glyph;
}

double _radians(double degrees) => degrees * math.pi / 180;

/// The track and, once connected or failed, the ring over it. Angles in the
/// design are clockwise from twelve; a canvas counts from three.
class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.ring,
    required this.brand,
    required this.band,
    required this.baseBand,
    required this.track,
    required this.trackColor,
  });

  final _OrbitRing ring;
  final Color? brand;
  final double band;
  final double baseBand;
  final double track;
  final Color trackColor;

  static final _fromTwelve = _radians(-90);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      outer - baseBand / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = track
        ..color = trackColor,
    );

    final bandPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = band;
    final bandRect = Rect.fromCircle(center: center, radius: outer - band / 2);
    switch (ring) {
      case _OrbitRing.closed:
        canvas.drawCircle(
          center,
          outer - band / 2,
          bandPaint
            ..shader = SweepGradient(
              colors: OrbitLook.spectrum,
              stops: OrbitLook.spectrumStops,
              transform: GradientRotation(_fromTwelve),
            ).createShader(bandRect),
        );
      case _OrbitRing.broken:
        final start = OrbitLook.breakAt - OrbitLook.breakWidth / 2;
        canvas.drawArc(
          bandRect,
          _fromTwelve + _radians(start + OrbitLook.breakWidth),
          _radians(360 - OrbitLook.breakWidth),
          false,
          bandPaint..color = brand!,
        );
      case _OrbitRing.empty:
      case _OrbitRing.comet:
        break;
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.ring != ring ||
      old.brand != brand ||
      old.band != band ||
      old.baseBand != baseBand ||
      old.track != track ||
      old.trackColor != trackColor;
}

/// The comet at rest: a tail fading in towards a head that is a dot ringed in
/// the backdrop, drawn once and turned by the transition above it.
class _CometPainter extends CustomPainter {
  const _CometPainter({
    required this.brand,
    required this.backdrop,
    required this.band,
    required this.scale,
  });

  final Color brand;
  final Color backdrop;
  final double band;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - band / 2;
    final start = _radians(OrbitLook.cometFrom - 90);
    final sweep = _radians(OrbitLook.cometSweep);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = band
        ..shader = SweepGradient(
          startAngle: start,
          endAngle: start + sweep,
          colors: [
            brand.withValues(alpha: 0),
            brand.withValues(alpha: OrbitLook.cometTailAlpha),
            brand,
          ],
          stops: const [0, OrbitLook.cometTailStop, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    final head = start + sweep;
    final dot = center + Offset(math.cos(head), math.sin(head)) * radius;
    final dotRadius = (band + OrbitLook.cometDotExtra * scale) / 2;
    canvas.drawCircle(
      dot,
      dotRadius + OrbitLook.cometDotOutline * scale,
      Paint()..color = backdrop,
    );
    canvas.drawCircle(dot, dotRadius, Paint()..color = brand);
  }

  @override
  bool shouldRepaint(_CometPainter old) =>
      old.brand != brand ||
      old.backdrop != backdrop ||
      old.band != band ||
      old.scale != scale;
}
