// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/glitch_colors.dart';

/// A spinning brand-coloured ring drawn over the child's own border while
/// [active]. At rest it paints nothing and the child keeps the border the
/// design gives it.
class GradientRing extends StatefulWidget {
  const GradientRing({
    required this.child,
    required this.active,
    this.strokeWidth = designStroke,
    super.key,
  });

  static const designStroke = 1.5;
  static const spinDuration = Duration(milliseconds: 1400);

  final Widget child;
  final bool active;
  final double strokeWidth;

  @override
  State<GradientRing> createState() => _GradientRingState();
}

class _GradientRingState extends State<GradientRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: GradientRing.spinDuration,
    );
    if (widget.active) _spin.repeat();
  }

  @override
  void didUpdateWidget(GradientRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;
    if (widget.active) {
      _spin.repeat();
    } else {
      _spin.stop();
      _spin.value = 0;
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;

    return AnimatedBuilder(
      animation: _spin,
      builder:
          (context, child) => CustomPaint(
            foregroundPainter: _RingPainter(
              turns: _spin.value,
              strokeWidth: widget.strokeWidth,
            ),
            child: child,
          ),
      child: widget.child,
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.turns, required this.strokeWidth});

  final double turns;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..shader = SweepGradient(
            transform: GradientRotation(turns * 2 * math.pi),
            colors: const [
              GlitchColors.brandBlue,
              GlitchColors.brandPink,
              GlitchColors.brandGold,
              GlitchColors.brandGreen,
              GlitchColors.brandBlue,
            ],
          ).createShader(rect);

    canvas.drawCircle(
      rect.center,
      (math.min(size.width, size.height) - strokeWidth) / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.turns != turns || oldDelegate.strokeWidth != strokeWidth;
}
