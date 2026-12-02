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

  // A golden is one frame, so it cannot see an animation left running: these
  // read what the look schedules. The phase is a notifier so a test can change
  // it under the running look, as the session does.
  Future<ValueNotifier<ConnectionPhase>> pump(
    WidgetTester tester, {
    ConnectionPhase phase = ConnectionPhase.disconnected,
    bool still = false,
  }) async {
    final notifier = ValueNotifier(phase);
    addTearDown(notifier.dispose);
    await pumpScreen(
      tester,
      Center(
        child: ValueListenableBuilder(
          valueListenable: notifier,
          builder:
              (context, phase, _) => ConnectButton(
                look: const PowerCometLook(),
                slotWidth: 217,
                phase: phase,
                still: still,
              ),
        ),
      ),
      settle: false,
      tickersEnabled: true,
    );
    return notifier;
  }

  Future<void> run(WidgetTester tester, int milliseconds) =>
      tester.pump(Duration(milliseconds: milliseconds));

  group('under Reduce motion', () {
    for (final phase in ConnectionPhase.values) {
      testWidgets('nothing ticks in $phase', (tester) async {
        await pump(tester, phase: phase, still: true);
        await run(tester, 400);
        expect(tester.hasRunningAnimations, isFalse);
        await run(tester, 1000);
        expect(tester.binding.hasScheduledFrame, isFalse);
      });
    }

    testWidgets('a mode switched on mid-lap stops the comet at once', (
      tester,
    ) async {
      final phase = ValueNotifier(ConnectionPhase.connecting);
      addTearDown(phase.dispose);
      final still = ValueNotifier(false);
      addTearDown(still.dispose);
      await pumpScreen(
        tester,
        Center(
          child: ListenableBuilder(
            listenable: Listenable.merge([phase, still]),
            builder:
                (context, _) => ConnectButton(
                  look: const PowerCometLook(),
                  slotWidth: 217,
                  phase: phase.value,
                  still: still.value,
                ),
          ),
        ),
        // Nothing here settles, and the test reads what the look schedules.
        settle: false,
        tickersEnabled: true,
      );
      await run(tester, 500);
      expect(tester.hasRunningAnimations, isTrue);

      still.value = true;
      await run(tester, 16);
      await run(tester, 16);
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('outside Reduce motion', () {
    testWidgets('the comet laps for as long as it connects', (tester) async {
      await pump(tester, phase: ConnectionPhase.connecting);
      for (var lap = 0; lap < 3; lap++) {
        await run(tester, 1600);
        expect(tester.hasRunningAnimations, isTrue);
      }
    });

    testWidgets('a disconnected button holds nothing running', (tester) async {
      await pump(tester);
      await run(tester, 400);
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('Connected closes the lap within 700 ms, then the orbit ticks '
        'on a timer, not a ticker', (tester) async {
      final phase = await pump(tester, phase: ConnectionPhase.connecting);
      await run(tester, 1111);
      phase.value = ConnectionPhase.connected;
      await run(tester, 16);
      expect(tester.hasRunningAnimations, isTrue);

      await run(tester, 700);
      expect(tester.hasRunningAnimations, isFalse);

      // The timer's tick asks for a frame, and nothing else does.
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.binding.delayed(const Duration(milliseconds: 34));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await run(tester, 12000);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('an error mid-lap fades the comet and rests', (tester) async {
      final phase = await pump(tester, phase: ConnectionPhase.connecting);
      await run(tester, 1111);
      phase.value = ConnectionPhase.error;
      await run(tester, 16);
      expect(tester.hasRunningAnimations, isTrue);

      await run(tester, 250);
      expect(tester.hasRunningAnimations, isFalse);
      await run(tester, 1000);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('a disconnect mid-lap fades the comet and rests', (
      tester,
    ) async {
      final phase = await pump(tester, phase: ConnectionPhase.connecting);
      await run(tester, 700);
      phase.value = ConnectionPhase.disconnected;
      await run(tester, 16);
      expect(tester.hasRunningAnimations, isTrue);

      await run(tester, 250);
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('leaving the screen stops the orbit', (tester) async {
      await pump(tester, phase: ConnectionPhase.connected);
      await run(tester, 100);
      await tester.pumpWidget(const SizedBox());
      // A timer left behind fails the test at its end.
      await run(tester, 1000);
    });

    testWidgets('a hidden route holds the orbit still', (tester) async {
      await pumpScreen(
        tester,
        const Center(
          child: TickerMode(
            enabled: false,
            child: ConnectButton(
              look: PowerCometLook(),
              slotWidth: 217,
              phase: ConnectionPhase.connected,
            ),
          ),
        ),
        // Nothing here settles, and the test reads what the look schedules.
        settle: false,
        tickersEnabled: true,
      );
      await run(tester, 1000);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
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
