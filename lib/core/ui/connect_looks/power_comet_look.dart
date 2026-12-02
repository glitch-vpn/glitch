// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../data/live_session.dart' show ConnectionPhase;
import '../../theme/glitch_motion.dart';
import '../../theme/glitch_tokens.dart';
import '../connect_look.dart';
import '../glyph_slot.dart';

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

/// Connect on Home in Reduce motion: a flat contour round the bare power sign
/// in the mascot's place (K40), both in the state's colour with only the
/// backdrop inside. A dim track when idle, a closed warning contour while
/// connecting or disconnecting, a closed green one when connected, a danger
/// contour with one break on an error.
///
/// Nothing moves in any state. The pointer's hover and press ease the track
/// and the contour wider. The focus mark is F1's round ring, which
/// `ConnectButton` draws.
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
  Widget build(BuildContext context, ConnectLookState state) {
    final tokens = context.tokens;
    return _PowerComet(
      palette: _palette(tokens, state.drawnPhase),
      size: PowerCometSize.fromDisc(
        state.layout.art.width / tokens.metrics.scale,
      ),
      // Hover and press are one look: K40 says a press is drawn the same as a
      // hover (K40-reduce-motion.rules.md, «Кнопка питания «Орбита»: состояния»).
      lifted: state.hovered || state.pressed,
    );
  }

  static _PowerCometPalette _palette(
    GlitchTokens tokens,
    ConnectionPhase phase,
  ) {
    final colors = tokens.colors;
    return switch (phase) {
      ConnectionPhase.connected => _PowerCometPalette(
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

/// The disc, eased wider while [lifted], a pointer's hover or press. The
/// connection's own change of state is instant: K40 draws no transition
/// between states (K40-reduce-motion.rules.md, «Движение и цена кадра»).
class _PowerComet extends StatelessWidget {
  const _PowerComet({
    required this.palette,
    required this.size,
    required this.lifted,
  });

  final _PowerCometPalette palette;
  final PowerCometSize size;
  final bool lifted;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: lifted ? 1 : 0),
    duration: GlitchMotion.stateDuration,
    curve: GlitchMotion.stateCurve,
    builder:
        (context, lift, _) => _Disc(palette: palette, size: size, lift: lift),
  );
}

/// The orbit and the sign, with the track and the contour widened by [lift].
class _Disc extends StatelessWidget {
  const _Disc({required this.palette, required this.size, required this.lift});

  final _PowerCometPalette palette;
  final PowerCometSize size;
  final double lift;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final baseContourWidth = size.contourWidth * scale;

    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _PowerCometPainter(
            ring: palette.ring,
            contour: palette.contour,
            baseContourWidth: baseContourWidth,
            contourWidth:
                baseContourWidth +
                lift * PowerCometLook.hoverContourGrowth * scale,
            track:
                (size.track + lift * PowerCometLook.hoverTrackGrowth) * scale,
            trackColor:
                Color.lerp(tokens.colors.border, tokens.colors.divider, lift)!,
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

/// The track and, while connecting, connected or failed, the contour over it.
/// Angles in the design are clockwise from twelve; a canvas counts from three.
class _PowerCometPainter extends CustomPainter {
  const _PowerCometPainter({
    required this.ring,
    required this.contour,
    required this.contourWidth,
    required this.baseContourWidth,
    required this.track,
    required this.trackColor,
  });

  final _PowerCometRing ring;
  final Color contour;
  final double contourWidth;
  final double baseContourWidth;
  final double track;
  final Color trackColor;

  static final _fromTwelve = _radians(-90);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      outer - baseContourWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = track
        ..color = trackColor,
    );

    final contourPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = contourWidth
          ..color = contour;
    final contourRadius = outer - contourWidth / 2;
    switch (ring) {
      case _PowerCometRing.closed:
        canvas.drawCircle(center, contourRadius, contourPaint);
      case _PowerCometRing.broken:
        final start = PowerCometLook.breakAt - PowerCometLook.breakWidth / 2;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: contourRadius),
          _fromTwelve + _radians(start + PowerCometLook.breakWidth),
          _radians(360 - PowerCometLook.breakWidth),
          false,
          contourPaint,
        );
      case _PowerCometRing.empty:
        break;
    }
  }

  @override
  bool shouldRepaint(_PowerCometPainter old) =>
      old.ring != ring ||
      old.contour != contour ||
      old.contourWidth != contourWidth ||
      old.baseContourWidth != baseContourWidth ||
      old.track != track ||
      old.trackColor != trackColor;
}
