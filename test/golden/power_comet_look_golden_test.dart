// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/connect_looks/power_comet_look.dart';
import 'package:glitch_vpn/core/ui/connect_looks/power_comet_motion.dart';
import 'package:glitch_vpn/data/live_session.dart';

import '../support/pump_screen.dart';

// K40's Power Comet alone: the four states in the large and the medium disc
// under Reduce motion, the pointer's hover on the idle orbit, which lifts its
// track, the focus ring on the remote's button, and the comet's key moments
// outside Reduce motion, each played on the test's clock to the frame K40 names.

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
        still: true,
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

    // The head's place when Connected, an error or a disconnect arrives, as in
    // K40's strips: 250 degrees into the lap.
    const outcomeAtMs = 1111;
    const lapStrip = [
      // Design golden: SM39 goldens/power_comet_look_motion_sm39
      ('sm39', ConnectionPhase.connecting, 300, null),
      // Design golden: SM40 goldens/power_comet_look_motion_sm40
      ('sm40', ConnectionPhase.connecting, outcomeAtMs, null),
      // Design golden: SM41 goldens/power_comet_look_motion_sm41
      ('sm41', ConnectionPhase.connected, outcomeAtMs, 46),
      // Design golden: SM42 goldens/power_comet_look_motion_sm42
      ('sm42', ConnectionPhase.connected, outcomeAtMs, 212),
      // Design golden: SM43 goldens/power_comet_look_motion_sm43
      ('sm43', ConnectionPhase.error, outcomeAtMs, 100),
      // Design golden: SM44 goldens/power_comet_look_motion_sm44
      ('sm44', ConnectionPhase.disconnected, outcomeAtMs, 100),
    ];
    for (final (frame, outcome, at, after) in lapStrip) {
      testWidgets('Power Comet moving $frame ${variant.key}', (tester) async {
        final phase = ValueNotifier(ConnectionPhase.connecting);
        addTearDown(phase.dispose);
        await _pumpMoving(tester, phase, variant.value);
        await tester.pump(Duration(milliseconds: at));
        if (after != null) {
          phase.value = outcome;
          await tester.pump();
          await tester.pump(Duration(milliseconds: after));
        }

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/power_comet_look_motion_${frame}_${variant.key}.png',
          ),
        );
      });
    }

    // Connected at rest: the orbit a half-lap in, and the first step of the
    // glitch, which the seed fixes.
    testWidgets('Power Comet orbit ${variant.key}', (tester) async {
      final phase = ValueNotifier(ConnectionPhase.connected);
      addTearDown(phase.dispose);
      await _pumpMoving(tester, phase, variant.value);
      await tester.pump(const Duration(seconds: 6));

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/power_comet_look_orbit_${variant.key}.png'),
      );
    });

    testWidgets('Power Comet glitch ${variant.key}', (tester) async {
      final phase = ValueNotifier(ConnectionPhase.connected);
      addTearDown(phase.dispose);
      await _pumpMoving(tester, phase, variant.value);
      final gap = PowerCometMotion.glitchGapMilliseconds(math.Random(_seed));
      // The orbit ticks every 33 ms, so the first tick past the gap is in the
      // burst's first step.
      const tick = 33;
      await tester.pump(Duration(milliseconds: (gap / tick).ceil() * tick));

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/power_comet_look_glitch_${variant.key}.png'),
      );
    });
  }
}

const _seed = 3;

/// A Power Comet moving, its phase a notifier the test changes as the session
/// would, in the phone's frame with room for Импульс's ring.
Future<void> _pumpMoving(
  WidgetTester tester,
  ValueNotifier<ConnectionPhase> phase,
  ThemeVariant variant,
) => pumpScreen(
  tester,
  framed(
    Center(
      child: ValueListenableBuilder(
        valueListenable: phase,
        builder:
            (context, phase, _) => ConnectButton(
              look: const PowerCometLook(),
              slotWidth: _slotWidths[PowerCometSize.large]!,
              phase: phase,
              seed: _seed,
              onPressed: () {},
            ),
      ),
    ),
  ),
  size: _aloneFrame,
  variant: variant,
  // The comet's ticker and the orbit's timer run on the test's clock.
  tickersEnabled: true,
  settle: false,
);
