// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';

/// F1's stop face: a ring 16 across, stroke 2, with a stop square 6 inside.
/// The arc is the share of a ping run measured, from the top, and it turns a
/// lap in [GlitchMotion.gaugeTurn] so a gap between results does not look
/// stuck. Reduce motion holds the arc still and steps it.
class PingGauge extends StatefulWidget {
  const PingGauge({
    required this.measured,
    required this.total,
    this.still = false,
    super.key,
  });

  final int measured;
  final int total;

  /// Reduce motion, from the setting. The system flag stops the turn as well.
  final bool still;

  /// The arc drawn before the first result, so the turn is visible at once.
  static const firstArc = 0.08;

  /// The ring in the icon's 16 slot (`F1-buttons.jsx`).
  static const box = 16.0;

  static const _stroke = 2.0;
  static const _stop = 6.0;
  static const _stopRadius = 1.0;

  /// [measured] of [total], never under [firstArc], so an empty run still
  /// shows the turn. A total of none is that first arc.
  static double shareOf({required int measured, required int total}) {
    if (total <= 0) return firstArc;
    final share = measured / total;
    if (share < firstArc) return firstArc;
    if (share > 1) return 1;
    return share;
  }

  @override
  State<PingGauge> createState() => _PingGaugeState();
}

class _PingGaugeState extends State<PingGauge> with TickerProviderStateMixin {
  late final AnimationController _turn;
  late final AnimationController _ease;
  late double _from;
  late double _to;
  var _still = false;

  @override
  void initState() {
    super.initState();
    _to =
        _from = PingGauge.shareOf(
          measured: widget.measured,
          total: widget.total,
        );
    _turn = AnimationController(vsync: this, duration: GlitchMotion.gaugeTurn);
    _ease = AnimationController(vsync: this, duration: GlitchMotion.gaugeEase)
      ..addListener(_onEase);
  }

  void _onEase() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _holdTurn();
  }

  @override
  void didUpdateWidget(PingGauge old) {
    super.didUpdateWidget(old);
    _holdTurn();
    final next = PingGauge.shareOf(
      measured: widget.measured,
      total: widget.total,
    );
    if (next == _to) return;
    _from = _displayed;
    _to = next;
    if (_still) {
      _ease.value = 1;
    } else {
      _ease.forward(from: 0);
    }
  }

  void _holdTurn() {
    final still = widget.still || MediaQuery.disableAnimationsOf(context);
    if (still == _still && (_still || _turn.isAnimating)) return;
    _still = still;
    if (still) {
      _turn.stop();
      _turn.value = 0;
      _ease.removeListener(_onEase);
      _ease.value = 1;
      _ease.addListener(_onEase);
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  double get _displayed {
    if (_still || _ease.value >= 1) return _to;
    final t = GlitchMotion.stateCurve.transform(_ease.value);
    return _from + (_to - _from) * t;
  }

  @override
  void dispose() {
    _ease.removeListener(_onEase);
    _turn.dispose();
    _ease.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        IconTheme.of(context).color ??
        DefaultTextStyle.of(context).style.color ??
        context.tokens.colors.fg;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _turn,
        builder:
            (context, _) => CustomPaint(
              painter: PingGaugePainter(
                share: _displayed,
                turn: _still ? 0 : _turn.value,
                track: context.tokens.colors.border,
                color: color,
              ),
              child: const SizedBox.expand(),
            ),
      ),
    );
  }
}

/// The ring, its arc and the stop square. [turn] is the fraction of a lap,
/// 0 under Reduce motion. The square does not turn.
class PingGaugePainter extends CustomPainter {
  const PingGaugePainter({
    required this.share,
    required this.turn,
    required this.track,
    required this.color,
  });

  final double share;
  final double turn;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / PingGauge.box;
    final stroke = PingGauge._stroke * unit;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - stroke) / 2;
    final ring =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, ring..color = track);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(turn * math.pi * 2);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      share * math.pi * 2,
      false,
      ring
        ..color = color
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    final side = PingGauge._stop * unit;
    final origin = (size.shortestSide - side) / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(origin, origin, side, side),
        Radius.circular(PingGauge._stopRadius * unit),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(PingGaugePainter old) =>
      old.share != share ||
      old.turn != turn ||
      old.track != track ||
      old.color != color;
}
