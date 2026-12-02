// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/connect_looks/power_comet_look.dart';
import 'package:glitch_vpn/data/live_session.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester, {
    ConnectionPhase phase = ConnectionPhase.disconnected,
  }) => pumpScreen(
    tester,
    Center(
      child: ConnectButton(
        look: const PowerCometLook(),
        slotWidth: 217,
        phase: phase,
      ),
    ),
  );

  // A golden is one frame, so it cannot see an animation left running.
  testWidgets('nothing moves in any state', (tester) async {
    for (final phase in ConnectionPhase.values) {
      await pump(tester, phase: phase);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.hasRunningAnimations, isFalse, reason: '$phase');
    }
  });

  test('the size follows the slot it stands in', () {
    expect(PowerCometSize.fromSlotWidth(217), PowerCometSize.large);
    expect(PowerCometSize.fromSlotWidth(151.9), PowerCometSize.medium);
    expect(PowerCometSize.fromSlotWidth(140), PowerCometSize.medium);
  });

  test(
    'the layout is the disc of the size the slot gives, and gives it back',
    () {
      for (final scale in [1.0, 1.25]) {
        for (final size in PowerCometSize.values) {
          final layout = const PowerCometLook().layout(
            slotWidth: size == PowerCometSize.large ? 217 : 140,
            scale: scale,
          );
          expect(layout.art, Size.square(size.disc * scale));
          expect(layout.verticalPadding, size.padding * scale);
          expect(layout.focusRingRadius, size.disc * scale / 2);
          expect(PowerCometSize.fromDisc(layout.art.width / scale), size);
        }
      }
    },
  );
}
