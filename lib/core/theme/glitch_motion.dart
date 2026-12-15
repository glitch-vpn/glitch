// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart' show immutable;

/// A control's state transition (F1, F3's hover): a fill, a shadow, a ring and
/// a label.
abstract final class GlitchMotion {
  static const stateDuration = Duration(milliseconds: 200);
  static const stateCurve = Curves.ease;

  /// F19's found fill: held after the row is reached, then faded back to the
  /// row's calm fill. A touch, a hover or a scroll clears it at once (K50).
  static const foundHold = Duration(seconds: 2);
  static const foundFade = Duration(milliseconds: 400);

  /// With reduced motion every shift and scale becomes an opacity change of
  /// this length (F11, F14, F16, F17).
  static const reducedDuration = Duration(milliseconds: 150);

  /// The curve of F14's drawer, F16's press and F17's flow.
  static const sharedCurve = Cubic(0.32, 0.72, 0, 1);

  /// F1's stop gauge (Ping all): the arc eases to the share measured as a
  /// batch of results lands. `design/tokens.css` has no duration for it; the
  /// page states 300 ms (`F1-buttons.jsx`, K8 «Ping all runs»).
  static const gaugeEase = Duration(milliseconds: 300);

  /// One lap of that arc, linear, so a wait between results still reads as
  /// moving. The page's `gl-turn` keyframe is 2 s (`design/tokens.css`).
  static const gaugeTurn = Duration(seconds: 2);

  /// The damped spring of F16 and F17, ζ 0.6 and ω 16.
  static const spring = SpringDescription(
    mass: 1,
    stiffness: 256,
    damping: 19.2,
  );

  // Power Comet's comet (K40). Angles are degrees clockwise from twelve.

  /// One lap of the comet while connecting, at an even speed.
  static const cometLap = Duration(milliseconds: 1600);

  /// The comet's tail behind its head, fading out with alpha t^[cometTailFade].
  static const cometTail = 120.0;
  static const cometTailFade = 1.5;

  /// The comet's closing run to twelve once Connected arrives, for a whole
  /// lap's arc; a shorter arc takes the same share of it. The curve's first
  /// slope is the lap's own speed (0.075 / 0.4 = 300 / 1600), so there is no jolt.
  static const cometCloseDuration = Duration(milliseconds: 300);
  static const cometCloseCurve = Cubic(0.4, 0.075, 0.2, 1);

  /// Импульс, the moment of Connected: the contour and the sign come in over
  /// [arrivalContourIn] while one ring [arrivalRingWidth] wide moves
  /// [arrivalRingGrowth] out from the contour, fading from [arrivalRingAlpha]
  /// to nothing over [arrivalRingDuration].
  static const arrivalContourIn = Duration(milliseconds: 100);
  static const arrivalRingDuration = Duration(milliseconds: 400);
  static const arrivalRingWidth = 2.0;
  static const arrivalRingGrowth = 12.0;
  static const arrivalRingAlpha = 0.8;
  static const arrivalRingCurve = Curves.easeOut;

  /// Connected at rest, Орбита со сбоем: the comet runs on in green, a lap
  /// every [orbitLap], while the contour narrows to the track's line over
  /// [orbitContourIn].
  static const orbitLap = Duration(milliseconds: 12000);
  static const orbitTail = 180.0;
  static const orbitContourIn = Duration(milliseconds: 1200);

  /// The orbit repaints at this period, 30 Hz: a step of the orbit stays under a pixel.
  static const orbitTick = Duration(milliseconds: 33);

  /// The brand glitch over the connected button, every gap drawn between
  /// [glitchGapMin] and [glitchGapMax]: [glitchBurst] in turn, one every
  /// [glitchStep].
  static const glitchStep = Duration(milliseconds: 60);
  static const glitchGapMin = Duration(milliseconds: 6000);
  static const glitchGapMax = Duration(milliseconds: 9000);
  static const glitchBurst = [
    GlitchBurstStep(
      channelSplit: 3,
      bands: [
        GlitchBurstBand(0, 22, 0),
        GlitchBurstBand(22, 38, -5),
        GlitchBurstBand(38, 62, 0),
        GlitchBurstBand(62, 76, 4),
        GlitchBurstBand(76, 100, 0),
      ],
    ),
    GlitchBurstStep(
      channelSplit: 2,
      bands: [
        GlitchBurstBand(0, 46, 0),
        GlitchBurstBand(46, 60, 3),
        GlitchBurstBand(60, 100, 0),
      ],
    ),
    GlitchBurstStep(
      channelSplit: 1,
      bands: [
        GlitchBurstBand(0, 70, 0),
        GlitchBurstBand(70, 80, -1),
        GlitchBurstBand(80, 100, 0),
      ],
    ),
  ];
}

/// One step of the glitch burst: the brand-pink copy shifts left and the
/// brand-blue one right by [channelSplit], and the face is cut into [bands].
@immutable
class GlitchBurstStep {
  const GlitchBurstStep({required this.channelSplit, required this.bands});

  /// Design pixels, scaled with the stage.
  final double channelSplit;
  final List<GlitchBurstBand> bands;
}

/// A band of the face, [top] to [bottom] in percent of its height, shifted
/// sideways by [shift] design pixels.
@immutable
class GlitchBurstBand {
  const GlitchBurstBand(this.top, this.bottom, this.shift);

  final double top;
  final double bottom;
  final double shift;
}
