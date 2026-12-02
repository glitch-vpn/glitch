// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/connect_looks/power_comet_look.dart';
import 'package:glitch_vpn/data/live_session.dart';

import '../support/pump_screen.dart';

// K40's Power Comet alone: the four states in the large and the medium disc,
// the pointer's hover on the idle orbit, which lifts its track, and the focus
// ring on the remote's button.

/// Four buttons of each size side by side, and one button alone.
const _statesFrame = Size(800, 420);
const _aloneFrame = Size(240, 240);

const _states = [
  ConnectionPhase.disconnected,
  ConnectionPhase.connecting,
  ConnectionPhase.connected,
  ConnectionPhase.error,
];

/// A slot width that gives each Power Comet size.
const _slotWidths = {PowerCometSize.large: 217.0, PowerCometSize.medium: 140.0};

Widget _row(PowerCometSize size) => Row(
  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  children: [
    for (final phase in _states)
      ConnectButton(
        phase: phase,
        look: const PowerCometLook(),
        slotWidth: _slotWidths[size]!,
        onPressed: () {},
      ),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('Power Comet states ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _row(PowerCometSize.large),
              const SizedBox(height: 16),
              _row(PowerCometSize.medium),
            ],
          ),
        ),
        size: _statesFrame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/power_comet_look_states_${variant.key}.png'),
      );
    });

    testWidgets('Power Comet hover ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Center(
            child: ConnectButton(
              look: const PowerCometLook(),
              slotWidth: _slotWidths[PowerCometSize.large]!,
              phase: ConnectionPhase.disconnected,
              onPressed: () {},
            ),
          ),
        ),
        size: _aloneFrame,
        variant: variant.value,
        mode: ShellMode.desktopSimple,
        // The track's lift eases, so its ticker must run.
        tickersEnabled: true,
      );
      await hoverOver(tester, find.byType(ConnectButton));

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/power_comet_look_hover_${variant.key}.png'),
      );
    });

    testWidgets('Power Comet focus ${variant.key}', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpScreen(
        tester,
        framed(
          Center(
            child: ConnectButton(
              look: const PowerCometLook(),
              slotWidth: _slotWidths[PowerCometSize.large]!,
              phase: ConnectionPhase.disconnected,
              remoteFocus: focus,
              onPressed: () {},
            ),
          ),
        ),
        size: _aloneFrame,
        variant: variant.value,
        mode: ShellMode.desktopSimple,
      );
      focus.requestFocus();
      await tester.pumpAndSettle();

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/power_comet_look_focus_${variant.key}.png'),
      );
    });
  }
}
