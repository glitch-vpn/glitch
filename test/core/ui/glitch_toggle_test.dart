// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_metrics.dart';
import 'package:glitch_vpn/core/theme/glitch_motion.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

typedef _Props = ({bool value, bool hovered, bool pressed, bool focused});

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);
  const calm = (value: false, hovered: false, pressed: false, focused: false);
  late ValueNotifier<_Props> props;

  Future<void> pumpToggle(
    WidgetTester tester, {
    _Props initial = calm,
    bool reducedMotion = false,
    bool enabled = true,
  }) async {
    props = ValueNotifier(initial);
    addTearDown(props.dispose);
    if (reducedMotion) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: ValueListenableBuilder(
          valueListenable: props,
          builder:
              (context, state, _) => GlitchToggle(
                value: state.value,
                hovered: state.hovered,
                pressed: state.pressed,
                focused: state.focused,
                enabled: enabled,
              ),
        ),
      ),
      // The tests drive the spring and the press, which a muted ticker freezes.
      tickersEnabled: true,
    );
  }

  void set(_Props next) => props.value = next;

  /// The knob's left and right edge from the track's left edge; the last
  /// positioned box of the toggle is the knob.
  (double, double) knobEdges(WidgetTester tester) {
    final knob = tester.widget<Positioned>(
      find
          .descendant(
            of: find.byType(GlitchToggle),
            matching: find.byType(Positioned),
          )
          .last,
    );
    return (knob.left!, knob.left! + knob.width!);
  }

  group('GlitchToggle', () {
    testWidgets('the track is 36 by 20 and the knob 16, inset 2', (
      tester,
    ) async {
      await pumpToggle(tester);
      expect(tester.getSize(find.byType(GlitchToggle)), const Size(36, 20));
      expect(knobEdges(tester), (2.0, 18.0));

      set((value: true, hovered: false, pressed: false, focused: false));
      await tester.pumpAndSettle();
      expect(knobEdges(tester), (18.0, 34.0));
    });

    testWidgets('off is a muted ring and knob, on an fg track and a bg knob', (
      tester,
    ) async {
      await pumpToggle(tester);
      var boxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(GlitchToggle),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((boxes.first.decoration as BoxDecoration).border, isNotNull);
      expect(
        ((boxes.first.decoration as BoxDecoration).border! as Border).top.color,
        colors.mutedFg,
      );
      expect((boxes.last.decoration as BoxDecoration).color, colors.mutedFg);

      set((value: true, hovered: false, pressed: false, focused: false));
      await tester.pumpAndSettle();
      boxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(GlitchToggle),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((boxes.elementAt(1).decoration as BoxDecoration).color, colors.fg);
      expect((boxes.last.decoration as BoxDecoration).color, colors.bg);
    });

    testWidgets('hover lifts the ring and the knob to strong-muted', (
      tester,
    ) async {
      await pumpToggle(tester);
      set((value: false, hovered: true, pressed: false, focused: false));
      await tester.pumpAndSettle();
      final boxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(GlitchToggle),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(
        (boxes.last.decoration as BoxDecoration).color,
        colors.strongMuted,
      );
    });

    testWidgets('focus draws the ring, disabled dims to 0.4', (tester) async {
      await pumpToggle(tester, enabled: false);
      expect(focusRing(), findsNothing);
      expect(
        tester.widget<Opacity>(find.byType(Opacity).first).opacity,
        GlitchMetrics.disabledOpacity,
      );

      set((value: false, hovered: false, pressed: false, focused: true));
      await tester.pump();
      expect(focusRing(), findsOneWidget);
    });

    testWidgets('a press widens the knob 16 to 21 toward its travel', (
      tester,
    ) async {
      await pumpToggle(tester);
      set((value: false, hovered: false, pressed: true, focused: false));
      await tester.pump();
      await tester.pump(GlitchToggle.pressDuration);
      expect(knobEdges(tester), (2.0, 23.0));

      set((value: false, hovered: false, pressed: false, focused: false));
      await tester.pumpAndSettle();
      expect(knobEdges(tester), (2.0, 18.0));
    });

    testWidgets('a press on an on toggle widens it toward the left', (
      tester,
    ) async {
      await pumpToggle(
        tester,
        initial: (value: true, hovered: false, pressed: false, focused: false),
      );
      set((value: true, hovered: false, pressed: true, focused: false));
      await tester.pump();
      await tester.pump(GlitchToggle.pressDuration);
      expect(knobEdges(tester), (13.0, 34.0));
    });

    testWidgets('the switch stops its leading edge at the track and bounces', (
      tester,
    ) async {
      await pumpToggle(tester);
      set((value: true, hovered: false, pressed: false, focused: false));
      await tester.pump();

      var narrowest = double.infinity;
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        final (left, right) = knobEdges(tester);
        expect(right, lessThanOrEqualTo(34.0 + 1e-9));
        narrowest = narrowest < right - left ? narrowest : right - left;
      }

      expect(narrowest, lessThan(16.0));
      expect(narrowest, greaterThan(14.0));
      await tester.pumpAndSettle();
      expect(knobEdges(tester), (18.0, 34.0));
    });

    testWidgets('a press released over the track carries on from its pill', (
      tester,
    ) async {
      await pumpToggle(tester);
      set((value: false, hovered: false, pressed: true, focused: false));
      await tester.pump();
      await tester.pump(GlitchToggle.pressDuration);

      set((value: true, hovered: false, pressed: false, focused: false));
      await tester.pump();
      final (_, right) = knobEdges(tester);
      expect(right, closeTo(23.0, 0.01));

      await tester.pumpAndSettle();
      expect(knobEdges(tester), (18.0, 34.0));
    });

    for (final direction in [
      (from: false, to: true),
      (from: true, to: false),
    ]) {
      testWidgets(
        'the first frames of switching ${direction.to ? 'on' : 'off'} '
        'start from the old state',
        (tester) async {
          await pumpToggle(
            tester,
            initial: (
              value: direction.from,
              hovered: false,
              pressed: false,
              focused: false,
            ),
          );
          set((
            value: direction.from,
            hovered: false,
            pressed: true,
            focused: false,
          ));
          await tester.pump();
          await tester.pump(GlitchToggle.pressDuration);

          set((
            value: direction.to,
            hovered: false,
            pressed: false,
            focused: false,
          ));
          await tester.pump();
          // The first frame after the change may run long, as a settings page
          // rebuilding around the toggle makes it.
          await tester.pump(const Duration(milliseconds: 120));
          await tester.pump(const Duration(milliseconds: 16));
          final (left, right) = knobEdges(tester);
          final restFrom = direction.from ? 18.0 : 2.0;
          final restTo = direction.to ? 18.0 : 2.0;
          // The trailing edge is still near where it was, not at the far end.
          expect(
            (left - restFrom).abs(),
            lessThan((restTo - restFrom).abs() / 2),
          );
          expect(left, isNot(restTo));
          expect(right - left, greaterThan(16));

          final track = tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(GlitchToggle),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .elementAt(1);
          final alpha = (track.decoration as BoxDecoration).color!.a;
          expect(alpha, inExclusiveRange(0.0, 1.0));
        },
      );
    }

    testWidgets('a change in flight is reversed from where the knob is', (
      tester,
    ) async {
      await pumpToggle(tester);
      set((value: true, hovered: false, pressed: false, focused: false));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final (leftBefore, _) = knobEdges(tester);
      expect(leftBefore, inExclusiveRange(2.0, 18.0));

      set((value: false, hovered: false, pressed: false, focused: false));
      await tester.pump();
      expect(knobEdges(tester).$1, closeTo(leftBefore, 0.01));

      await tester.pumpAndSettle();
      expect(knobEdges(tester), (2.0, 18.0));
    });

    testWidgets('reduced motion crossfades the knob between its two ends', (
      tester,
    ) async {
      await pumpToggle(tester, reducedMotion: true);

      set((value: false, hovered: false, pressed: true, focused: false));
      await tester.pump();
      await tester.pump(GlitchToggle.pressDuration);
      expect(knobEdges(tester), (18.0, 34.0));

      set((value: true, hovered: false, pressed: false, focused: false));
      await tester.pump();
      await tester.pump();
      await tester.pump(GlitchMotion.reducedDuration ~/ 2);
      final opacities =
          tester
              .widgetList<Opacity>(
                find.descendant(
                  of: find.byType(GlitchToggle),
                  matching: find.byType(Opacity),
                ),
              )
              .map((opacity) => opacity.opacity)
              .toList();
      expect(opacities.where((o) => o > 0 && o < 1), hasLength(greaterThan(1)));

      await tester.pumpAndSettle();
      expect(knobEdges(tester), (18.0, 34.0));
    });
  });
}
