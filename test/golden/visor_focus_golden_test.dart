// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/mascot_look.dart';
import 'package:glitch_vpn/data/live_session.dart';

import '../support/pump_screen.dart';

// F4's focus on the connected mascot, whose live art is drawn in fg as the
// ring is: a keyboard on the desktop draws the ring in a bg halo.

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('a keyboard on the connected mascot, ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(
          Center(
            child: ConnectButton(
              phase: ConnectionPhase.connected,
              look: const MascotLook(label: 'Connected'),
              slotWidth: MascotLook.defaultWidth,
              seed: 11,
              animate: false,
              onPressed: () {},
            ),
          ),
        ),
        mode: ShellMode.desktopAdvanced,
        variant: variant.value,
        // The art and the hover cycle never settle; the ring's bake lands
        // through live tickers.
        settle: false,
        tickersEnabled: true,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await pumpFrames(tester, frames: 10);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/visor_focus_keyboard_advanced_${variant.key}.png',
        ),
      );
    });
  }
}
