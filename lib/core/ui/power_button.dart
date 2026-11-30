// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/live_session.dart' show ConnectionPhase;
import '../../i18n/translations.g.dart';
import '../theme/glitch_colors.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'connect_button.dart';
import 'glitch_interaction.dart';
import 'glyph_slot.dart';
import 'keyboard_focus.dart';

/// K40's two sizes of the power button. Large stands where the mascot is the
/// phone's D 217 (phone, desktop simple, tablet), medium where it is smaller
/// (desktop advanced, television); [fromMascotWidth] picks the one a mascot
/// slot of that width gives way to.
enum PowerButtonSize {
  large(disc: 160, glyph: 72, band: 8, track: 2, gap: 8, padding: 8),
  medium(disc: 112, glyph: 48, band: 6, track: 2, gap: 6, padding: 16);

  const PowerButtonSize({
    required this.disc,
    required this.glyph,
    required this.band,
    required this.track,
    required this.gap,
    required this.padding,
  });

  /// The mascot width from which the large button stands: K40 gives the large
  /// size to a mascot of 200 or more (K40-reduce-motion.jsx:128, HomeConnect).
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

  static PowerButtonSize fromMascotWidth(double mascotWidth) =>
      mascotWidth >= largeFrom ? large : medium;
}

/// Connect on Home in Reduce motion: the mascot's place taken by an orbit round
/// the bare power sign (K40). The orbit's shape says the state: an empty dim
/// track when idle, a comet turning on it while connecting, a closed ring in
/// the four brand colours when connected, a broken danger ring on an error.
///
/// Nothing moves at rest and nothing moves under focus; the comet is the only
/// motion, and it turns as a layer whose picture never repaints. The pointer's
/// hover and press ease the track and the ring.
class PowerButton extends StatefulWidget {
  const PowerButton({
    required this.phase,
    this.onPressed,
    this.size = PowerButtonSize.large,
    this.dimmed = false,
    this.animate = true,
    this.remoteFocus,
    super.key,
  });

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

  final ConnectionPhase phase;
  final VoidCallback? onPressed;
  final PowerButtonSize size;
  final bool dimmed;

  /// False holds the comet where it starts, for a picture of the state.
  final bool animate;

  /// A remote's focus (K32): the node the D-pad holds, with the ring drawn
  /// whenever it has focus, key or not.
  final FocusNode? remoteFocus;

  @override
  State<PowerButton> createState() => _PowerButtonState();
}

class _PowerButtonState extends State<PowerButton>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  bool _pressed = false;

  late final AnimationController _turn;

  @override
  void initState() {
    super.initState();
    _turn = AnimationController(vsync: this, duration: PowerButton.cometTurn)
      ..value = PowerButton.cometStart;
    _syncTurn();
  }

  @override
  void didUpdateWidget(PowerButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTurn();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _syncTurn() {
    final turning = widget.phase.busy && widget.animate;
    if (turning == _turn.isAnimating) return;
    if (turning) {
      _turn.repeat();
    } else {
      _turn.stop();
      _turn.value = PowerButton.cometStart;
    }
  }

  _PowerLook _look(GlitchTokens tokens) {
    final colors = tokens.colors;
    return switch (widget.phase) {
      ConnectionPhase.connected => _PowerLook(
        ring: _OrbitRing.closed,
        glow: colors.accentBgGreen,
        glyph: colors.accentGreenFg,
      ),
      ConnectionPhase.error => _PowerLook(
        ring: _OrbitRing.broken,
        brand: colors.danger,
        glow: colors.accentBgPink,
        glyph: colors.dangerFg,
      ),
      ConnectionPhase.connecting || ConnectionPhase.disconnecting => _PowerLook(
        ring: _OrbitRing.comet,
        brand: GlitchColors.brandGold,
        glow: colors.accentBgYellow,
        glyph: colors.warningMark,
      ),
      ConnectionPhase.disconnected => _PowerLook(
        ring: _OrbitRing.empty,
        glow: colors.accentBgBlue,
        glyph: colors.accentBlueFg,
      ),
    };
  }

  String _semanticLabel(Translations translations) => switch (widget.phase) {
    ConnectionPhase.connected => translations.accessibility.disconnect,
    ConnectionPhase.error => translations.accessibility.retry,
    ConnectionPhase.connecting ||
    ConnectionPhase.disconnecting => translations.accessibility.connecting,
    ConnectionPhase.disconnected => translations.accessibility.connect,
  };

  Widget _orbit(_PowerLook look, {required bool focused}) => _Orbit(
    look: look,
    size: widget.size,
    // Hover and press are one look: K40 says a press is drawn the same as a
    // hover (K40-reduce-motion.rules.md:69).
    lifted: (_hovered || _pressed) && !widget.phase.busy,
    turn: _turn,
    focused: focused,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final size = widget.size;
    final look = _look(tokens);
    final remote = widget.remoteFocus;

    return Opacity(
      opacity: widget.dimmed ? ConnectButton.dimmedOpacity : 1,
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Semantics(
            button: true,
            label: _semanticLabel(context.t),
            child: GlitchKeyboardFocus(
              includeSemantics: false,
              builder:
                  (context, keyboardFocused) => InkWell(
                    focusNode: remote,
                    customBorder: const CircleBorder(),
                    onTap: ConnectButton.tapWhile(
                      busy: widget.phase.busy,
                      hasRemote: remote != null,
                      onPressed: widget.onPressed,
                    ),
                    mouseCursor: glitchClickCursor,
                    overlayColor: const WidgetStatePropertyAll(
                      Colors.transparent,
                    ),
                    onHighlightChanged:
                        (value) => setState(() => _pressed = value),
                    onHover: (value) => setState(() => _hovered = value),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: size.padding * tokens.metrics.scale,
                      ),
                      child:
                          remote == null
                              ? _orbit(look, focused: keyboardFocused)
                              : ListenableBuilder(
                                listenable: remote,
                                builder:
                                    (context, _) => _orbit(
                                      look,
                                      focused: remote.hasPrimaryFocus,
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
}

/// The disc: the orbit, the comet over it while connecting, the glowing centre
/// and the sign, with F1's ring round it while [focused]. [lifted] is a
/// pointer's hover or press, which eases the track and the ring wider. The
/// connection's own change of state is instant: K40 draws no transition between
/// states (K40-reduce-motion.rules.md:96).
class _Orbit extends StatelessWidget {
  const _Orbit({
    required this.look,
    required this.size,
    required this.lifted,
    required this.turn,
    required this.focused,
  });

  /// The glow's stops: solid to 40 %, then out to the backdrop.
  static const glowStops = [0.0, 0.4, 1.0];

  final _PowerLook look;
  final PowerButtonSize size;
  final bool lifted;
  final Animation<double> turn;
  final bool focused;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: lifted ? 1 : 0),
    duration: GlitchMotion.stateDuration,
    curve: GlitchMotion.stateCurve,
    builder: (context, lift, _) => _disc(context, lift),
  );

  Widget _disc(BuildContext context, double lift) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final disc = size.disc * scale;
    final baseBand = size.band * scale;

    return GlitchFocusRing.around(
      visible: focused,
      radius: disc / 2,
      child: SizedBox.square(
        dimension: disc,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _OrbitPainter(
                ring: look.ring,
                brand: look.brand,
                baseBand: baseBand,
                band: baseBand + lift * PowerButton.hoverBandGrowth * scale,
                track:
                    (size.track + lift * PowerButton.hoverTrackGrowth) * scale,
                trackColor:
                    Color.lerp(
                      tokens.colors.border,
                      tokens.colors.divider,
                      lift,
                    )!,
              ),
            ),
            if (look.ring == _OrbitRing.comet)
              // The outer boundary keeps the turn's own frame from repainting
              // anything but its transform; the inner one holds the comet's
              // picture, drawn once.
              RepaintBoundary(
                child: RotationTransition(
                  turns: turn,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _CometPainter(
                        brand: look.brand!,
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
                    colors: [look.glow, look.glow, tokens.colors.bg],
                    stops: glowStops,
                  ),
                ),
              ),
            ),
            Center(
              child: GlyphSlot(
                icon: tokens.icons.power,
                size: size.glyph,
                color: look.glyph,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _OrbitRing { empty, comet, closed, broken }

class _PowerLook {
  const _PowerLook({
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
              colors: PowerButton.spectrum,
              stops: PowerButton.spectrumStops,
              transform: GradientRotation(_fromTwelve),
            ).createShader(bandRect),
        );
      case _OrbitRing.broken:
        final start = PowerButton.breakAt - PowerButton.breakWidth / 2;
        canvas.drawArc(
          bandRect,
          _fromTwelve + _radians(start + PowerButton.breakWidth),
          _radians(360 - PowerButton.breakWidth),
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
    final start = _radians(PowerButton.cometFrom - 90);
    final sweep = _radians(PowerButton.cometSweep);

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
            brand.withValues(alpha: PowerButton.cometTailAlpha),
            brand,
          ],
          stops: const [0, PowerButton.cometTailStop, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    final head = start + sweep;
    final dot = center + Offset(math.cos(head), math.sin(head)) * radius;
    final dotRadius = (band + PowerButton.cometDotExtra * scale) / 2;
    canvas.drawCircle(
      dot,
      dotRadius + PowerButton.cometDotOutline * scale,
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
