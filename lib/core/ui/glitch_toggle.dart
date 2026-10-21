// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';

/// The settings toggle. A thin pill track with a rounded-square handle that is
/// taller and wider than the track, so it overhangs above and below. Off is a
/// filled, outlined handle at the left; on slides it right and dissolves into
/// three stacked horizontal slices — accent green on top, pink in the middle,
/// blue at the bottom — each offset sideways by a different amount so the
/// colours fan into a chromatic aberration. These are the accent triad, which
/// shifts per theme for legibility, not the theme-invariant brand triad the
/// aberration elsewhere carries.
///
/// Presentational only: it draws a value, it does not carry a gesture. The card
/// it sits in owns the tap, so the whole row flips rather than just the knob.
class GlitchToggle extends StatelessWidget {
  const GlitchToggle({required this.value, super.key});

  static const trackWidth = 46.0;
  static const trackHeight = 16.0;
  static const handleSize = 24.0;

  final bool value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final trackW = trackWidth * scale;
    final trackH = trackHeight * scale;
    final knob = handleSize * scale;

    return Material(
      type: MaterialType.transparency,
      // The box takes the handle's height, not the track's: the handle is taller
      // than the track, so the thinner track pill is centred inside it and the
      // two stay concentric — the handle overhangs the track evenly and is never
      // clipped to the track's height.
      child: SizedBox(
        width: trackW,
        height: knob,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: (knob - trackH) / 2,
              height: trackH,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(trackH / 2),
                ),
              ),
            ),
            AnimatedAlign(
              duration: GlitchMotion.stateDuration,
              curve: GlitchMotion.stateCurve,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: _Knob(on: value),
            ),
          ],
        ),
      ),
    );
  }
}

class _Knob extends StatelessWidget {
  const _Knob({required this.on});

  /// The handle is a rounded square, not a pill or a circle: its corner radius
  /// is 35% of its side, matching the web redesign's `border-radius: 35%`.
  static const _handleCornerRatio = 0.35;

  /// Each on-state slice rounds only its outer corners so the three reconstruct
  /// the same rounded-square silhouette; same ratio as the whole handle corner.
  static const _sliceCornerRatio = 0.35;

  /// The three slices fan horizontally by ±15% of their width around the middle
  /// one — the web redesign's `translateX` of 125% / 110% / 95% expressed as
  /// offsets from the centre slice. This split is the chromatic aberration.
  static const _sliceFanRatio = 0.15;

  final bool on;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final size = GlitchToggle.handleSize * scale;
    final ring = Border.all(color: colors.mutedFg, width: scale);

    if (!on) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(size * _handleCornerRatio),
          border: ring,
        ),
      );
    }

    final sliceHeight = size / 3;
    final corner = Radius.circular(size * _sliceCornerRatio);
    final fan = size * _sliceFanRatio;
    final side = BorderSide(color: colors.mutedFg, width: scale);

    Widget slice(
      double top,
      double dx,
      Color color,
      BorderRadius radius,
      Border border,
    ) {
      return Positioned(
        top: top,
        left: 0,
        child: Transform.translate(
          offset: Offset(dx, 0),
          child: Container(
            width: size,
            height: sliceHeight,
            decoration: BoxDecoration(
              color: color,
              border: border,
              borderRadius: radius,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      // Painted bottom-to-top so green lands over pink over blue where the
      // fanned slices overlap. Each band carries only the outer edges of the
      // ring — none between adjacent bands — so the three reconstruct one square
      // outline: bottom keeps sides + bottom, middle only the sides, top sides +
      // top.
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          slice(
            sliceHeight * 2,
            -fan,
            colors.accentBlue,
            BorderRadius.only(bottomLeft: corner, bottomRight: corner),
            Border(left: side, right: side, bottom: side),
          ),
          slice(
            sliceHeight,
            0,
            colors.accentPink,
            BorderRadius.zero,
            Border(left: side, right: side),
          ),
          slice(
            0,
            fan,
            colors.accentGreen,
            BorderRadius.only(topLeft: corner, topRight: corner),
            Border(top: side, left: side, right: side),
          ),
        ],
      ),
    );
  }
}
