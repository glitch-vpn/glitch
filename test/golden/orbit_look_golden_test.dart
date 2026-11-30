// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/connect_looks/orbit_look.dart';
import 'package:glitch_vpn/data/live_session.dart';

import '../support/pump_screen.dart';

// K40's Orbit alone: the four states in the large and the medium disc,
// the pointer's hover on the idle orbit, which lifts its track, and the focus
// ring on the remote's button. The comet is held where it starts, since a
// turning layer has no frame of its own to compare.

/// Four buttons of each size side by side, and one button alone.
const _statesFrame = Size(800, 420);
const _aloneFrame = Size(240, 240);

const _states = [
  ConnectionPhase.disconnected,
  ConnectionPhase.connecting,
  ConnectionPhase.connected,
  ConnectionPhase.error,
];

/// A slot width that gives each Orbit size.
const _slotWidths = {OrbitSize.large: 217.0, OrbitSize.medium: 140.0};

Widget _row(OrbitSize size) => Row(
  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  children: [
    for (final phase in _states)
      ConnectButton(
        phase: phase,
        look: const OrbitLook(),
        slotWidth: _slotWidths[size]!,
        animate: false,
        onPressed: () {},
      ),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('Orbit states ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _row(OrbitSize.large),
              const SizedBox(height: 16),
              _row(OrbitSize.medium),
            ],
          ),
        ),
        size: _statesFrame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/orbit_look_states_${variant.key}.png'),
      );
    });

    testWidgets('Orbit hover ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Center(
            child: ConnectButton(
              look: const OrbitLook(),
              slotWidth: _slotWidths[OrbitSize.large]!,
              phase: ConnectionPhase.disconnected,
              animate: false,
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
        matchesGoldenFile('goldens/orbit_look_hover_${variant.key}.png'),
      );
    });

    testWidgets('Orbit focus ${variant.key}', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpScreen(
        tester,
        framed(
          Center(
            child: ConnectButton(
              look: const OrbitLook(),
              slotWidth: _slotWidths[OrbitSize.large]!,
              phase: ConnectionPhase.disconnected,
              animate: false,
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
        matchesGoldenFile('goldens/orbit_look_focus_${variant.key}.png'),
      );
    });
  }
}
