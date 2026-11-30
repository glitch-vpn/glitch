// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/connect_looks/orbit_look.dart';
import 'package:glitch_vpn/data/live_session.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester, {
    ConnectionPhase phase = ConnectionPhase.disconnected,
    bool animate = true,
  }) => pumpScreen(
    tester,
    Center(
      child: ConnectButton(
        look: const OrbitLook(),
        slotWidth: 217,
        phase: phase,
        animate: animate,
      ),
    ),
    // The comet turns for as long as the phase holds, so a settle never ends
    // and the tickers it runs on must be live.
    settle: false,
    tickersEnabled: true,
  );

  testWidgets('the comet turns only while connecting', (tester) async {
    await pump(tester, phase: ConnectionPhase.connecting);
    expect(find.byType(RotationTransition), findsOneWidget);
    final turn = tester.widget<RotationTransition>(
      find.byType(RotationTransition),
    );
    final before = turn.turns.value;
    await tester.pump(const Duration(milliseconds: 400));
    expect(turn.turns.value, isNot(before));

    await pump(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(RotationTransition), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  // Guards what a golden cannot see: a frame of the comet's turn must
  // recomposite its picture, never paint it again.
  testWidgets('a frame of the comet\'s turn paints no picture again', (
    tester,
  ) async {
    final paints = <RenderObject, int>{};
    debugProfilePaintsEnabled = true;
    debugOnProfilePaint = (render) {
      if (render is RenderCustomPaint || render is RenderParagraph) {
        paints.update(render, (count) => count + 1, ifAbsent: () => 1);
      }
    };
    // The binding rejects a test that leaves a rendering debug flag set, and
    // checks before any tear-down runs.
    try {
      await pump(tester, phase: ConnectionPhase.connecting);
      await tester.pump(const Duration(milliseconds: 50));
      final pictures = {
        for (final element
            in find
                .descendant(
                  of: find.byType(ConnectButton),
                  matching: find.byType(CustomPaint),
                )
                .evaluate())
          element.renderObject,
      };
      expect(paints.keys.toSet().intersection(pictures), isNotEmpty);

      final turn = tester.widget<RotationTransition>(
        find.byType(RotationTransition),
      );
      final before = turn.turns.value;
      paints.clear();
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(turn.turns.value, isNot(before));
      expect(paints.keys.toSet().intersection(pictures), isEmpty);
    } finally {
      debugProfilePaintsEnabled = false;
      debugOnProfilePaint = null;
    }
  });

  testWidgets('the comet stands still when told not to animate', (
    tester,
  ) async {
    await pump(tester, phase: ConnectionPhase.connecting, animate: false);
    expect(tester.hasRunningAnimations, isFalse);
  });

  test('the size follows the slot it stands in', () {
    expect(OrbitSize.fromSlotWidth(217), OrbitSize.large);
    expect(OrbitSize.fromSlotWidth(151.9), OrbitSize.medium);
    expect(OrbitSize.fromSlotWidth(140), OrbitSize.medium);
  });

  test(
    'the layout is the disc of the size the slot gives, and gives it back',
    () {
      for (final scale in [1.0, 1.25]) {
        for (final size in OrbitSize.values) {
          final layout = const OrbitLook().layout(
            slotWidth: size == OrbitSize.large ? 217 : 140,
            scale: scale,
          );
          expect(layout.art, Size.square(size.disc * scale));
          expect(layout.verticalPadding, size.padding * scale);
          expect(layout.focusRingRadius, size.disc * scale / 2);
          expect(OrbitSize.fromDisc(layout.art.width / scale), size);
        }
      }
    },
  );
}
