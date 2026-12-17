// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../theme/glitch_motion.dart';

/// Where the comet stands: its head's angle and its tail's length, degrees
/// clockwise from twelve.
@immutable
class CometPlace {
  const CometPlace({required this.head, required this.tail});

  final double head;
  final double tail;
}

/// One moment of Power Comet's motion, which `PowerCometLook` paints over the
/// state it draws (K40-power-comet-motion.jsx, `cometTimeline`).
@immutable
class CometPose {
  const CometPose({
    this.comet,
    this.cometAlpha = 1,
    this.cometInStateColour = false,
    this.contourAlpha = 1,
    this.glyphMix = 1,
    this.leavingAlpha = 0,
    this.narrow = 0,
    this.pulseGrow,
    this.pulseAlpha = 0,
    this.glitchStep,
  });

  /// Nothing moves: the state's own contour and sign, the comet absent.
  static const rest = CometPose();

  /// Null draws no comet.
  final CometPlace? comet;
  final double cometAlpha;

  /// The comet in the contour's colour, the connected orbit's, rather than
  /// connecting's warning mark.
  final bool cometInStateColour;

  /// How much of the state's contour stands.
  final double contourAlpha;

  /// 0 is the sign in the colour of the state that just ended, 1 its own.
  final double glyphMix;

  /// How much of the contour of the state a new lap replaces still stands.
  final double leavingAlpha;

  /// 0 is the contour at its width, 1 narrowed to the track's line.
  final double narrow;

  /// How far Импульс's ring has moved out of the contour, null before it
  /// starts and after it ends, and its alpha.
  final double? pulseGrow;
  final double pulseAlpha;

  /// The step of the brand glitch the face is in, an index into
  /// `GlitchMotion.glitchBurst`; null outside a burst.
  final int? glitchStep;
}

/// The comet's timeline as pure functions of time, so a test drives it without
/// a clock. Every time is in milliseconds from the start of the scene it
/// names.
abstract final class PowerCometMotion {
  static double _milliseconds(Duration duration) =>
      duration.inMicroseconds / 1000;

  static final _lapMilliseconds = _milliseconds(GlitchMotion.cometLap);
  static final _fadeMilliseconds = _milliseconds(GlitchMotion.stateDuration);
  static final _contourInMilliseconds = _milliseconds(
    GlitchMotion.arrivalContourIn,
  );
  static final _ringMilliseconds = _milliseconds(
    GlitchMotion.arrivalRingDuration,
  );
  static final _orbitLapMilliseconds = _milliseconds(GlitchMotion.orbitLap);
  static final _orbitInMilliseconds = _milliseconds(
    GlitchMotion.orbitContourIn,
  );

  /// When an error's or a disconnect's fade is over.
  static final fadeMilliseconds = _fadeMilliseconds;

  static double _fraction(double milliseconds, double total) =>
      (milliseconds / total).clamp(0.0, 1.0);

  /// The comet [milliseconds] into connecting: the head leaves twelve at an even speed
  /// and the tail grows out of it.
  static CometPlace lapPlace(double milliseconds) {
    final travelled = milliseconds * 360 / _lapMilliseconds;
    return CometPlace(
      head: travelled % 360,
      tail: math.min(GlitchMotion.cometTail, travelled),
    );
  }

  /// A change of server under a session that stays up: the connecting lap, in
  /// the state's own green, over a contour narrowed to the track at 45 %.
  static CometPose switchingLap(double milliseconds) => CometPose(
    comet: lapPlace(milliseconds),
    contourAlpha: 0.45,
    narrow: 1,
    cometInStateColour: true,
  );

  /// A lap [milliseconds] in. A contour that stood before it, [leaving], fades over
  /// `GlitchMotion.stateDuration` as the lap starts.
  static CometPose lap(double milliseconds, {required bool leaving}) {
    final mix = GlitchMotion.stateCurve.transform(
      _fraction(milliseconds, _fadeMilliseconds),
    );
    return CometPose(
      comet: lapPlace(milliseconds),
      contourAlpha: 0,
      leavingAlpha: leaving ? 1 - mix : 0,
      glyphMix: leaving ? mix : 1,
    );
  }

  /// How long the comet runs on from [from] to twelve: the share of a whole
  /// lap's closing run that the arc left is of a whole lap.
  static double closingMilliseconds(CometPlace from) =>
      _milliseconds(GlitchMotion.cometCloseDuration) * (360 - from.head) / 360;

  static CometPlace _closingPlace(CometPlace from, double milliseconds) {
    final arc = 360 - from.head;
    final run = closingMilliseconds(from);
    final travelled =
        arc *
        (run > 0
            ? GlitchMotion.cometCloseCurve.transform(
              _fraction(milliseconds, run),
            )
            : 1);
    return CometPlace(
      head: from.head + travelled,
      tail: math.min(GlitchMotion.cometTail, from.tail + travelled),
    );
  }

  /// From Connected to rest: the closing run, then Импульс.
  static double arrivalMilliseconds(CometPlace from) =>
      closingMilliseconds(from) + _ringMilliseconds;

  /// Импульс, [after] milliseconds past Connected, which came with the comet at [from].
  /// Valid for `after` under [arrivalMilliseconds].
  static CometPose arrival(CometPlace from, double after) {
    final run = closingMilliseconds(from);
    if (after < run) {
      return CometPose(
        comet: _closingPlace(from, after),
        contourAlpha: 0,
        glyphMix: 0,
      );
    }
    final sinceLanding = after - run;
    final mix = GlitchMotion.stateCurve.transform(
      _fraction(sinceLanding, _contourInMilliseconds),
    );
    final progress = _fraction(sinceLanding, _ringMilliseconds);
    return CometPose(
      comet: _closingPlace(from, run),
      cometAlpha: 1 - mix,
      contourAlpha: mix,
      glyphMix: mix,
      pulseGrow:
          GlitchMotion.arrivalRingGrowth *
          GlitchMotion.arrivalRingCurve.transform(progress),
      pulseAlpha: GlitchMotion.arrivalRingAlpha * (1 - progress),
    );
  }

  /// An error or a disconnect [after] milliseconds in: the comet stays where it stood
  /// and fades while the new state's contour and sign come in. Valid for
  /// `after` under [fadeMilliseconds].
  static CometPose fade(CometPlace from, double after) {
    final mix = GlitchMotion.stateCurve.transform(
      _fraction(after, _fadeMilliseconds),
    );
    return CometPose(
      comet: from,
      cometAlpha: 1 - mix,
      contourAlpha: mix,
      glyphMix: mix,
    );
  }

  /// Connected at rest [milliseconds] in, from where Импульс ended: the comet comes in
  /// and runs on slowly in green while the contour narrows to the track's
  /// line. [glitchStep] is the burst's step the face is in, if any.
  static CometPose orbit(double milliseconds, {int? glitchStep}) {
    final mix = GlitchMotion.stateCurve.transform(
      _fraction(milliseconds, _orbitInMilliseconds),
    );
    return CometPose(
      comet: CometPlace(
        head: (milliseconds * 360 / _orbitLapMilliseconds) % 360,
        tail: GlitchMotion.orbitTail * mix,
      ),
      cometAlpha: mix,
      cometInStateColour: true,
      narrow: mix,
      glitchStep: glitchStep,
    );
  }

  /// A gap to the next glitch, drawn between `GlitchMotion.glitchGapMin` and
  /// `GlitchMotion.glitchGapMax`, in milliseconds.
  static double glitchGapMilliseconds(math.Random random) {
    final min = _milliseconds(GlitchMotion.glitchGapMin);
    return min +
        random.nextDouble() * (_milliseconds(GlitchMotion.glitchGapMax) - min);
  }

  /// The burst's step at [milliseconds] for a burst that began at [burstStart], null
  /// before it begins and after it ends.
  static int? glitchStepAt(double milliseconds, double burstStart) {
    final step =
        ((milliseconds - burstStart) / _milliseconds(GlitchMotion.glitchStep))
            .floor();
    final steps = GlitchMotion.glitchBurst.length;
    return milliseconds >= burstStart && step < steps ? step : null;
  }

  static double get glitchBurstMilliseconds =>
      _milliseconds(GlitchMotion.glitchStep) * GlitchMotion.glitchBurst.length;
}
