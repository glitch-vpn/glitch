// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_tokens.dart';

/// A thin progress bar. The fill defaults to the brand's chromatic gradient —
/// brand green through gold to pink, revealed left to right as it fills: a
/// download is passive identity, not an interactive response, so it stays
/// theme-invariant across the light palettes. A caller may supply its own
/// [colors] instead, as the subscription traffic bar does with its
/// usage-severity accent gradient. A null [value] runs an indeterminate sweep
/// for work whose size is unknown (a download with no declared length, or the
/// parse that follows one).
class GlitchProgressBar extends StatefulWidget {
  const GlitchProgressBar({this.value, this.colors, super.key});

  /// The fraction filled, `0`–`1`. Null draws the indeterminate sweep.
  final double? value;

  /// The gradient stops the fill is drawn in, left to right. Null falls back to
  /// the brand gradient. A [LinearGradient] needs at least two colours.
  final List<Color>? colors;

  static const barHeight = 4.0;

  /// The design rounds the bar tighter than `round-xs` (8): a 4-radius the token
  /// set has no name for.
  static const barRadius = 4.0;

  /// The design draws the whole bar — track and fill alike — at 70%.
  static const trackOpacity = 0.7;

  /// The indeterminate window is this fraction of the track, sliding across once
  /// per [_sweepPeriod].
  static const _windowFraction = 0.4;
  static const _sweepPeriod = Duration(milliseconds: 1200);

  @override
  State<GlitchProgressBar> createState() => _GlitchProgressBarState();
}

class _GlitchProgressBarState extends State<GlitchProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: GlitchProgressBar._sweepPeriod,
  );

  @override
  void initState() {
    super.initState();
    _syncSweep();
  }

  @override
  void didUpdateWidget(covariant GlitchProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.value == null) != (widget.value == null)) _syncSweep();
  }

  void _syncSweep() {
    if (widget.value == null) {
      _sweep.repeat();
    } else {
      _sweep.stop();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    final gradient = LinearGradient(
      colors:
          widget.colors ??
          const [
            GlitchColors.brandGreen,
            GlitchColors.brandGold,
            GlitchColors.brandPink,
          ],
    );

    final Widget fill;
    if (widget.value case final value?) {
      fill = ClipRect(
        clipper: _RevealClipper(value.clamp(0.0, 1.0)),
        child: DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
      );
    } else {
      fill = AnimatedBuilder(
        animation: _sweep,
        builder:
            (context, _) => ClipRect(
              clipper: _WindowClipper(
                start:
                    _sweep.value * (1 + GlitchProgressBar._windowFraction) -
                    GlitchProgressBar._windowFraction,
                width: GlitchProgressBar._windowFraction,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: gradient),
              ),
            ),
      );
    }

    return Opacity(
      opacity: GlitchProgressBar.trackOpacity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          GlitchProgressBar.barRadius * scale,
        ),
        child: SizedBox(
          height: GlitchProgressBar.barHeight * scale,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: colors.border)),
              Positioned.fill(child: fill),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reveals the left [fraction] of a full-width child, so the gradient stays
/// anchored to the whole track and the fill uncovers more of it as it grows.
class _RevealClipper extends CustomClipper<Rect> {
  const _RevealClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_RevealClipper oldClipper) =>
      oldClipper.fraction != fraction;
}

/// Shows a [width]-fraction window of a full-width child, its left edge at
/// [start] fraction, for the indeterminate sweep.
class _WindowClipper extends CustomClipper<Rect> {
  const _WindowClipper({required this.start, required this.width});

  final double start;
  final double width;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(size.width * start, 0, size.width * width, size.height);

  @override
  bool shouldReclip(_WindowClipper oldClipper) =>
      oldClipper.start != start || oldClipper.width != width;
}
