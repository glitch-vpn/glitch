// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_motion.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/play_button.dart';
import 'package:glitch/core/ui/held_key_filter.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

// K42's button: what a screen reader reads (the action, never the state) and
// which taps it takes. Its drawing is the golden's.
void main() {
  setUpAll(loadAppFonts);

  final words = AppLocale.en.translations.accessibility;

  Future<void> pump(
    WidgetTester tester, {
    ConnectionPhase phase = ConnectionPhase.disconnected,
    bool reconnecting = false,
    VoidCallback? onPressed,
  }) => pumpScreen(
    tester,
    Center(
      child: PlayButton(
        phase: phase,
        reconnecting: reconnecting,
        onPressed: onPressed,
      ),
    ),
  );

  PlayGlyphPainter glyph(WidgetTester tester) =>
      tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<PlayGlyphPainter>()
          .single;

  testWidgets('the label is the action each state offers', (tester) async {
    final handle = tester.ensureSemantics();
    final expected = {
      ConnectionPhase.disconnected: words.connect,
      ConnectionPhase.connecting: words.cancelConnection,
      ConnectionPhase.connected: words.disconnect,
      ConnectionPhase.switching: words.disconnect,
      ConnectionPhase.disconnecting: words.connect,
      ConnectionPhase.error: words.retry,
    };
    for (final entry in expected.entries) {
      await pump(tester, phase: entry.key, onPressed: () {});
      expect(find.bySemanticsLabel(entry.value), findsOneWidget);
    }

    await pump(
      tester,
      phase: ConnectionPhase.connected,
      reconnecting: true,
      onPressed: () {},
    );
    expect(find.bySemanticsLabel(words.disconnect), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a held key is one press', (tester) async {
    var taps = 0;
    await pump(tester, onPressed: () => taps++);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (final (index, key) in activationKeys.indexed) {
      await tester.sendKeyDownEvent(key);
      await tester.sendKeyRepeatEvent(key);
      await tester.sendKeyUpEvent(key);
      expect(taps, index + 1, reason: key.keyLabel);
    }
  });

  testWidgets('a tap calls back, also while disconnecting', (tester) async {
    var taps = 0;
    await pump(tester, onPressed: () => taps++);
    await tester.tap(find.byType(PlayButton));
    expect(taps, 1);

    await pump(
      tester,
      phase: ConnectionPhase.connecting,
      onPressed: () => taps++,
    );
    await tester.tap(find.byType(PlayButton));
    expect(taps, 2);

    await pump(
      tester,
      phase: ConnectionPhase.disconnecting,
      onPressed: () => taps++,
    );
    await tester.tap(find.byType(PlayButton));
    expect(taps, 3);
  });

  testWidgets('with no handler nothing is taken and the button is dimmed', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    final node = tester.getSemantics(find.bySemanticsLabel(words.connect));
    expect(node.getSemanticsData().label, words.connect);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, 0.4);
    handle.dispose();
  });

  testWidgets('it stands as high as the navigation pill in every state', (
    tester,
  ) async {
    for (final phase in ConnectionPhase.values) {
      await pump(tester, phase: phase, onPressed: () {});
      final pill =
          tester.element(find.byType(PlayButton)).tokens.metrics.pillHeight;
      expect(tester.getSize(find.byType(PlayButton)), Size.square(pill));
    }
  });

  // The frames between two states, which no golden can see: the morph's begin,
  // middle and end, and its instant change under Reduce motion.
  group('the glyph morph', () {
    // One mounted button whose state a test changes in place, since a fresh
    // pump would build a new one that starts at rest.
    Future<ValueNotifier<PlayButton>> mount(
      WidgetTester tester,
      PlayButton first,
    ) async {
      final button = ValueNotifier(first);
      addTearDown(button.dispose);
      await pumpScreen(
        tester,
        Center(
          child: ValueListenableBuilder(
            valueListenable: button,
            builder: (context, value, _) => value,
          ),
        ),
        // The test steps the controllers and reads the frames between.
        tickersEnabled: true,
      );
      return button;
    }

    PlayButton button(ConnectionPhase phase, {bool still = false}) =>
        PlayButton(phase: phase, still: still, onPressed: () {});

    testWidgets('rests as the triangle, or as the square while stopping', (
      tester,
    ) async {
      await mount(tester, button(ConnectionPhase.disconnected));
      expect(glyph(tester).morph.value, 0);

      await mount(tester, button(ConnectionPhase.connected));
      expect(glyph(tester).morph.value, 1);
    });

    testWidgets('steps from the triangle to the square on the state curve', (
      tester,
    ) async {
      final host = await mount(tester, button(ConnectionPhase.disconnected));
      final idleColor = glyph(tester).color;

      host.value = button(ConnectionPhase.connecting);
      await tester.pump();
      expect(glyph(tester).morph.value, 0);
      expect(glyph(tester).color, idleColor);

      await tester.pump(GlitchMotion.stateDuration ~/ 2);
      expect(
        glyph(tester).morph.value,
        closeTo(GlitchMotion.stateCurve.transform(0.5), 1e-6),
      );
      expect(glyph(tester).color, isNot(idleColor));

      await tester.pump(GlitchMotion.stateDuration ~/ 2);
      expect(glyph(tester).morph.value, 1);
      final movingColor = glyph(tester).color;
      await tester.pumpAndSettle();
      expect(glyph(tester).color, movingColor);
    });

    testWidgets('turns back from where it stands when the state flips', (
      tester,
    ) async {
      final host = await mount(tester, button(ConnectionPhase.connecting));

      host.value = button(ConnectionPhase.disconnected);
      await tester.pump();
      await tester.pump(GlitchMotion.stateDuration * 0.3);
      final partway = glyph(tester).morph.value;
      expect(partway, inExclusiveRange(0, 1));

      host.value = button(ConnectionPhase.connecting);
      await tester.pump();
      expect(glyph(tester).morph.value, partway);
      await tester.pumpAndSettle();
      expect(glyph(tester).morph.value, 1);
    });

    testWidgets('is at once under Reduce motion', (tester) async {
      final host = await mount(
        tester,
        button(ConnectionPhase.disconnected, still: true),
      );

      host.value = button(ConnectionPhase.connecting, still: true);
      await tester.pump();
      expect(glyph(tester).morph.value, 1);
      expect(tester.hasRunningAnimations, isFalse);

      host.value = button(ConnectionPhase.error, still: true);
      await tester.pump();
      expect(glyph(tester).morph.value, 0);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
