// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/power_button.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final words = AppLocale.en.translations.accessibility;

  Future<void> pump(
    WidgetTester tester, {
    ConnectionPhase phase = ConnectionPhase.disconnected,
    VoidCallback? onPressed,
    FocusNode? remoteFocus,
    bool dimmed = false,
    bool animate = true,
  }) => pumpScreen(
    tester,
    Center(
      child: PowerButton(
        phase: phase,
        onPressed: onPressed,
        remoteFocus: remoteFocus,
        dimmed: dimmed,
        animate: animate,
      ),
    ),
    // The comet turns for as long as the phase holds, so a settle never ends
    // and the tickers it runs on must be live.
    settle: false,
    tickersEnabled: true,
  );

  testWidgets('names each state for a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    final expected = {
      ConnectionPhase.disconnected: words.connect,
      ConnectionPhase.connecting: words.connecting,
      ConnectionPhase.connected: words.disconnect,
      ConnectionPhase.error: words.retry,
    };

    for (final entry in expected.entries) {
      await pump(tester, phase: entry.key, onPressed: () {}, animate: false);
      expect(find.bySemanticsLabel(entry.value), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('a press calls back, except while connecting', (tester) async {
    var presses = 0;
    await pump(tester, onPressed: () => presses++);
    await tester.tap(find.byType(PowerButton));
    expect(presses, 1);

    await pump(
      tester,
      phase: ConnectionPhase.connecting,
      onPressed: () => presses++,
    );
    await tester.tap(find.byType(PowerButton));
    expect(presses, 1);
  });

  testWidgets('a dimmed button is drawn at the dimmed opacity', (tester) async {
    await pump(tester, dimmed: true);
    expect(
      tester.widget<Opacity>(find.byType(Opacity).first).opacity,
      closeTo(ConnectButton.dimmedOpacity, 1e-9),
    );
  });

  testWidgets('a remote keeps its focus while connecting and OK does nothing', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var presses = 0;
    await pump(
      tester,
      phase: ConnectionPhase.connecting,
      remoteFocus: focus,
      onPressed: () => presses++,
    );
    focus.requestFocus();
    await tester.pump();
    expect(focus.hasPrimaryFocus, isTrue);

    await tester.tap(find.byType(PowerButton));
    await tester.pump();
    expect(presses, 0);
    expect(focus.hasPrimaryFocus, isTrue);
  });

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
                  of: find.byType(PowerButton),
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

  test('the size follows the mascot slot it replaces', () {
    expect(PowerButtonSize.fromMascotWidth(217), PowerButtonSize.large);
    expect(PowerButtonSize.fromMascotWidth(151.9), PowerButtonSize.medium);
    expect(PowerButtonSize.fromMascotWidth(140), PowerButtonSize.medium);
  });
}
