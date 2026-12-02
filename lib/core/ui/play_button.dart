// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/live_session.dart' show ConnectionPhase;
import '../../i18n/translations.g.dart';
import '../theme/glitch_colors.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'connect_looks/power_comet_look.dart';
import 'glitch_interaction.dart';
import 'glyph_slot.dart';
import 'keyboard_focus.dart';

/// K42's Play/Stop button of Home with Play, in its «Lens» look: a round button
/// on the navigation pill's plate, its contour, glyph and lens one tone that
/// says the state. The glyph says what a tap does: Play connects or retries,
/// Stop ends the session or the attempt. Nothing in it moves, in any state or
/// mode; a frame is drawn when the state changes, at once.
///
/// The screen reader reads the action, and the status line at the top of the
/// page the state (`docs/map/app-ui.md`, *Home with Play*).
class PlayButton extends StatefulWidget {
  const PlayButton({
    required this.phase,
    this.reconnecting = false,
    this.onPressed,
    super.key,
  });

  /// The plate's own ring, which a hover and a press widen.
  static const trackWidth = 1.0;

  /// The Play triangle's shift to the right, twice its optical 2.
  static const playNudge = 4.0;

  static const playGlyphSize = 24.0;
  static const stopGlyphSize = 16.0;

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

  /// Null where a tap is not taken: no servers, before the core's first
  /// status. Disconnecting takes no tap whatever the handler.
  final VoidCallback? onPressed;

  @override
  State<PlayButton> createState() => _PlayButtonState();
}

enum _Tone { idle, moving, connected, error }

class _PlayButtonState extends State<PlayButton> {
  bool _hovered = false;
  bool _pressed = false;

  ConnectionPhase get _phase => widget.phase;

  bool get _blocked => _phase == ConnectionPhase.disconnecting;

  bool get _stops =>
      widget.reconnecting ||
      _phase == ConnectionPhase.connecting ||
      _phase == ConnectionPhase.connected;

  _Tone get _tone =>
      widget.reconnecting
          ? _Tone.moving
          : switch (_phase) {
            ConnectionPhase.disconnected => _Tone.idle,
            ConnectionPhase.connecting ||
            ConnectionPhase.disconnecting => _Tone.moving,
            ConnectionPhase.connected => _Tone.connected,
            ConnectionPhase.error => _Tone.error,
          };

  String _label(Translations translations) =>
      _blocked
          ? translations.accessibility.disconnecting
          : switch (_phase) {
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
    final look = _look(colors, _tone);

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
                            color: look.lens,
                            shape: BoxShape.circle,
                            boxShadow: [tokens.effects.navigationPill],
                          ),
                          child: CustomPaint(
                            painter: _PlayRingPainter(
                              track: (PlayButton.trackWidth + lift) * scale,
                              trackColor:
                                  lift > 0 ? colors.divider : colors.border,
                              contour:
                                  look.contour == null
                                      ? null
                                      : (PlayButton.contourWidth + lift) *
                                          scale,
                              contourColor: look.contour,
                              broken: _tone == _Tone.error,
                            ),
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  left:
                                      _stops ? 0 : PlayButton.playNudge * scale,
                                ),
                                child: GlyphSlot(
                                  icon:
                                      _stops
                                          ? tokens.icons.stopSession
                                          : tokens.icons.connect,
                                  size:
                                      _stops
                                          ? PlayButton.stopGlyphSize
                                          : PlayButton.playGlyphSize,
                                  color: look.glyph,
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
      ),
    );
  }

  static ({Color lens, Color glyph, Color? contour}) _look(
    GlitchColors colors,
    _Tone tone,
  ) => switch (tone) {
    _Tone.idle => (
      lens: colors.accentBgBlue,
      glyph: colors.accentBlueFg,
      contour: null,
    ),
    _Tone.moving => (
      lens: colors.accentBgYellow,
      glyph: colors.warningMark,
      contour: colors.warningMark,
    ),
    _Tone.connected => (
      lens: colors.accentBgGreen,
      glyph: colors.accentGreenFg,
      contour: colors.accentGreenFg,
    ),
    _Tone.error => (
      lens: colors.accentBgPink,
      glyph: colors.dangerFg,
      contour: colors.danger,
    ),
  };
}

/// The plate's ring and, over it, the state's contour, each at the disc's edge.
/// Angles are clockwise from twelve; a canvas counts from three.
class _PlayRingPainter extends CustomPainter {
  const _PlayRingPainter({
    required this.track,
    required this.trackColor,
    required this.contour,
    required this.contourColor,
    required this.broken,
  });

  final double track;
  final Color trackColor;
  final double? contour;
  final Color? contourColor;
  final bool broken;

  static double _radians(double degrees) => degrees * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      outer - track / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = track
        ..color = trackColor,
    );
    final width = contour;
    final color = contourColor;
    if (width == null || color == null) return;

    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = color;
    final radius = outer - width / 2;
    if (!broken) {
      canvas.drawCircle(center, radius, paint);
      return;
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

  @override
  bool shouldRepaint(_PlayRingPainter old) =>
      old.track != track ||
      old.trackColor != trackColor ||
      old.contour != contour ||
      old.contourColor != contourColor ||
      old.broken != broken;
}
