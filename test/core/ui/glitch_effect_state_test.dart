// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch/glitch_effect_state.dart';

List<double> _capture(int seed) {
  final state = GlitchEffectState(config: GlitchEffectConfig.mascot, seed: seed)
    ..settleForCapture();
  return [
    state.danceX,
    state.danceY,
    state.aberrationX,
    state.aberrationY,
    state.glitchOffsetX,
    state.glitchOffsetY,
    state.splitRed,
    state.activeSlices.length.toDouble(),
  ];
}

void main() {
  test('the same seed settles to the same frame', () {
    expect(_capture(7), _capture(7));
  });

  test('different seeds settle to different frames', () {
    expect(_capture(7), isNot(_capture(8)));
  });

  test('a settled frame actually carries the effect', () {
    final settled = _capture(7);
    expect(
      settled.take(4).any((value) => value.abs() > 0.01),
      isTrue,
      reason:
          'a frozen frame with no displacement would golden the plain image',
    );
  });

  test('an unseeded state still runs', () {
    final state = GlitchEffectState(config: GlitchEffectConfig.mascot)
      ..update(16.67);
    expect(state.aberrationX.isFinite, isTrue);
  });

  test(
    'implausible frame times are ignored rather than jumping the effect',
    () {
      final state = GlitchEffectState(
        config: GlitchEffectConfig.mascot,
        seed: 1,
      );
      final before = state.aberrationX;

      state
        ..update(0)
        ..update(-5)
        ..update(5000);

      expect(state.aberrationX, before);
    },
  );
}
