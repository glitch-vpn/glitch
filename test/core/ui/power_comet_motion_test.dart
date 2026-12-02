// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_motion.dart';
import 'package:glitch_vpn/core/ui/connect_looks/power_comet_motion.dart';

void main() {
  group('the lap', () {
    test('starts at twelve with no tail and turns at an even speed', () {
      expect(PowerCometMotion.lapPlace(0).head, 0);
      expect(PowerCometMotion.lapPlace(0).tail, 0);
      expect(PowerCometMotion.lapPlace(400).head, closeTo(90, 1e-9));
      expect(PowerCometMotion.lapPlace(800).head, closeTo(180, 1e-9));
    });

    test('grows its tail to its length and holds it, round after round', () {
      expect(PowerCometMotion.lapPlace(150).tail, closeTo(33.75, 1e-9));
      expect(PowerCometMotion.lapPlace(533).tail, closeTo(119.925, 1e-9));
      expect(PowerCometMotion.lapPlace(1100).tail, GlitchMotion.cometTail);
      expect(PowerCometMotion.lapPlace(1600).head, closeTo(0, 1e-9));
      expect(PowerCometMotion.lapPlace(1700).head, closeTo(22.5, 1e-9));
    });

    test('draws no contour of its own, and fades a contour that stood', () {
      expect(PowerCometMotion.lap(300, leaving: false).contourAlpha, 0);
      expect(PowerCometMotion.lap(300, leaving: false).leavingAlpha, 0);
      expect(PowerCometMotion.lap(0, leaving: true).leavingAlpha, 1);
      expect(PowerCometMotion.lap(200, leaving: true).leavingAlpha, 0);
      expect(PowerCometMotion.lap(200, leaving: true).glyphMix, 1);
    });
  });

  group('the arrival', () {
    const nearTwelve = CometPlace(head: 250, tail: 120);
    const early = CometPlace(head: 40, tail: 40);

    test('closes the arc left in a share of 300 ms', () {
      expect(
        PowerCometMotion.closingMilliseconds(nearTwelve),
        closeTo(300 * 110 / 360, 1e-9),
      );
      expect(
        PowerCometMotion.closingMilliseconds(early),
        closeTo(300 * 320 / 360, 1e-9),
      );
    });

    test('is over within 700 ms even from the start of a lap', () {
      const start = CometPlace(head: 0, tail: 0);
      expect(PowerCometMotion.arrivalMilliseconds(start), 700);
      expect(PowerCometMotion.arrivalMilliseconds(nearTwelve), lessThan(700));
    });

    test('lands the head on twelve before the contour comes in', () {
      final run = PowerCometMotion.closingMilliseconds(nearTwelve);
      final running = PowerCometMotion.arrival(nearTwelve, run / 2);
      expect(running.comet!.head, inExclusiveRange(250, 360));
      expect(running.contourAlpha, 0);
      expect(running.pulseGrow, isNull);

      final landed = PowerCometMotion.arrival(nearTwelve, run);
      expect(landed.comet!.head, closeTo(360, 1e-9));
      expect(landed.contourAlpha, 0);
      expect(landed.cometAlpha, 1);
      expect(landed.pulseGrow, 0);
      expect(landed.pulseAlpha, GlitchMotion.arrivalRingAlpha);
    });

    test('brings the contour in over 100 ms and moves one ring out', () {
      final run = PowerCometMotion.closingMilliseconds(nearTwelve);
      final entered = PowerCometMotion.arrival(nearTwelve, run + 100);
      expect(entered.contourAlpha, closeTo(1, 1e-9));
      expect(entered.glyphMix, closeTo(1, 1e-9));
      expect(entered.cometAlpha, closeTo(0, 1e-9));

      final ending = PowerCometMotion.arrival(
        nearTwelve,
        PowerCometMotion.arrivalMilliseconds(nearTwelve) - 1,
      );
      expect(ending.pulseGrow, closeTo(GlitchMotion.arrivalRingGrowth, 0.1));
      expect(ending.pulseAlpha, closeTo(0, 0.01));
    });
  });

  test('an error or a disconnect fades the comet where it stands', () {
    const stood = CometPlace(head: 250, tail: 120);
    final start = PowerCometMotion.fade(stood, 0);
    expect(start.comet, same(stood));
    expect(start.cometAlpha, 1);
    expect(start.contourAlpha, 0);

    final end = PowerCometMotion.fade(stood, 200);
    expect(end.comet, same(stood));
    expect(end.cometAlpha, closeTo(0, 1e-9));
    expect(end.contourAlpha, closeTo(1, 1e-9));
  });

  group('the orbit', () {
    test('turns once in 12 s, green, and comes in over 1.2 s', () {
      final start = PowerCometMotion.orbit(0);
      expect(start.cometInStateColour, isTrue);
      expect(start.cometAlpha, 0);
      expect(start.narrow, 0);

      expect(PowerCometMotion.orbit(6000).comet!.head, closeTo(180, 1e-9));
      final settled = PowerCometMotion.orbit(1200);
      expect(settled.cometAlpha, closeTo(1, 1e-9));
      expect(settled.narrow, closeTo(1, 1e-9));
      expect(settled.comet!.tail, closeTo(GlitchMotion.orbitTail, 1e-9));
      expect(PowerCometMotion.orbit(12000).comet!.head, closeTo(0, 1e-9));
    });

    test('draws each gap between 6 and 9 s', () {
      final random = math.Random(7);
      for (var i = 0; i < 200; i++) {
        expect(
          PowerCometMotion.glitchGapMilliseconds(random),
          inInclusiveRange(6000, 9000),
        );
      }
    });

    test('plays a burst of three steps of 60 milliseconds, then nothing', () {
      expect(PowerCometMotion.glitchStepAt(6499, 6500), isNull);
      expect(PowerCometMotion.glitchStepAt(6500, 6500), 0);
      expect(PowerCometMotion.glitchStepAt(6559, 6500), 0);
      expect(PowerCometMotion.glitchStepAt(6560, 6500), 1);
      expect(PowerCometMotion.glitchStepAt(6620, 6500), 2);
      expect(PowerCometMotion.glitchStepAt(6680, 6500), isNull);
      expect(PowerCometMotion.glitchBurstMilliseconds, 180);
      expect(PowerCometMotion.orbit(7000, glitchStep: 1).glitchStep, 1);
    });
  });
}
