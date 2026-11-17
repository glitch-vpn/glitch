// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(
    WidgetTester tester, {
    VoidCallback? onTap,
    VoidCallback? onSecondaryTap,
    VoidCallback? onLongPress,
    Color? calm,
    Color? hovered,
    Color? pressed,
    bool selected = false,
  }) => pumpScreen(
    tester,
    Center(
      child: GlitchSurface(
        calm: calm ?? colors.surface2,
        onTap: onTap,
        onSecondaryTap: onSecondaryTap,
        onLongPress: onLongPress,
        hovered: hovered,
        pressed: pressed,
        selected: selected,
        decoration: (fill, state) => BoxDecoration(color: fill),
        child: const SizedBox(width: 120, height: 60, child: Text('label')),
      ),
    ),
    size: const Size(393, 200),
  );

  Color fillOf(WidgetTester tester) =>
      decorationOf(tester, GlitchSurface).color!;

  testWidgets('a transparent calm rests as the hovered fill at alpha 0', (
    tester,
  ) async {
    await pump(
      tester,
      onTap: () {},
      calm: Colors.transparent,
      hovered: colors.surface2,
      pressed: colors.surface3,
    );

    expect(fillOf(tester), colors.surface2.withValues(alpha: 0));
  });

  /// Text with no `Material` above it draws the debug underline, which a golden
  /// renders and does not fail on.
  testWidgets('a surface with no gesture still supplies a Material', (
    tester,
  ) async {
    await pump(tester);

    expect(
      find.ancestor(of: find.text('label'), matching: find.byType(Material)),
      findsAtLeast(1),
    );
  });

  testWidgets('the same holds once a gesture is given', (tester) async {
    await pump(tester, onTap: () {});

    expect(
      find.ancestor(of: find.text('label'), matching: find.byType(Material)),
      findsAtLeast(1),
    );
  });

  testWidgets('a long press runs its callback and does not also tap', (
    tester,
  ) async {
    var taps = 0;
    var longPresses = 0;
    await pump(tester, onTap: () => taps++, onLongPress: () => longPresses++);

    await tester.longPress(find.byType(GlitchSurface));
    await tester.pumpAndSettle();

    expect(longPresses, 1);
    expect(taps, 0);
  });

  testWidgets('a right click runs its callback and does not tap', (
    tester,
  ) async {
    var taps = 0;
    var secondaries = 0;
    await pump(
      tester,
      onTap: () => taps++,
      onSecondaryTap: () => secondaries++,
    );

    await tester.tap(
      find.byType(GlitchSurface),
      buttons: kSecondaryMouseButton,
    );
    await tester.pumpAndSettle();

    expect(secondaries, 1);
    expect(taps, 0);
  });

  testWidgets('hover moves one rung and press two', (tester) async {
    await pump(tester, onTap: () {});
    expect(fillOf(tester), colors.surface2);

    await hoverOver(tester, find.byType(GlitchSurface));
    expect(fillOf(tester), colors.surface3);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(GlitchSurface)),
    );
    await tester.pumpAndSettle();
    expect(fillOf(tester), colors.border);

    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a selected surface is surface3 and the pointer leaves it', (
    tester,
  ) async {
    await pump(tester, onTap: () {}, selected: true);
    expect(fillOf(tester), colors.surface3);

    await hoverOver(tester, find.byType(GlitchSurface));
    expect(fillOf(tester), colors.surface3);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(GlitchSurface)),
    );
    await tester.pumpAndSettle();
    expect(fillOf(tester), colors.surface3);

    await press.up();
    await tester.pumpAndSettle();
  });

  /// `accent-bg-yellow` is off the ladder and sits on no rung, so the
  /// ladder has nothing to count from. Without the rungs the surface would paint
  /// one colour in every state and nothing would fail.
  testWidgets('a calm off the ladder without rungs is refused', (tester) async {
    await pump(tester, onTap: () {}, calm: colors.accentBgYellow);

    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('the fills are the whole of the feedback', (tester) async {
    await pump(tester, onTap: () {});
    final ink = tester.widget<InkWell>(find.byType(InkWell));

    expect(
      ink.overlayColor?.resolve(const {WidgetState.hovered}),
      Colors.transparent,
    );
    expect(
      ink.overlayColor?.resolve(const {WidgetState.pressed}),
      Colors.transparent,
    );
  });

  /// A clip would cut the aberration, so painting stays unclipped — but a round
  /// control must not answer a tap in the corners its shape does not cover.
  testWidgets('a tap outside the painted shape is not the surface', (
    tester,
  ) async {
    var taps = 0;
    await pumpScreen(
      tester,
      Center(
        child: GlitchSurface(
          calm: colors.surface2,
          onTap: () => taps++,
          decoration:
              (fill, state) =>
                  BoxDecoration(color: fill, shape: BoxShape.circle),
          child: const SizedBox(width: 56, height: 56),
        ),
      ),
      size: const Size(393, 200),
    );

    await tester.tapAt(
      tester.getTopLeft(find.byType(GlitchSurface)) + const Offset(3, 3),
    );
    await tester.pump();
    expect(taps, 0);

    await tester.tap(find.byType(GlitchSurface));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('explicit rungs win over the ladder', (tester) async {
    await pump(
      tester,
      onTap: () {},
      calm: colors.accentBgYellow,
      hovered: colors.border,
      pressed: colors.border,
    );

    await hoverOver(tester, find.byType(GlitchSurface));
    expect(fillOf(tester), colors.border);
  });
}
