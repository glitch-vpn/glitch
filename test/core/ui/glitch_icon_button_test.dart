// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_icon_button.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();
  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(WidgetTester tester, {bool bordered = true}) => pumpScreen(
    tester,
    Center(
      child: GlitchIconButton(
        icon: icons.refresh,
        bordered: bordered,
        onPressed: () {},
      ),
    ),
    size: const Size(393, 200),
  );

  BoxDecoration? decoration(WidgetTester tester) =>
      tester
              .widget<AnimatedContainer>(find.byType(AnimatedContainer))
              .decoration
          as BoxDecoration?;

  InkWell ink(WidgetTester tester) =>
      tester.widget<InkWell>(find.byType(InkWell));

  testWidgets('the bordered button climbs the surface ladder', (tester) async {
    await pump(tester);
    expect(decoration(tester)!.color, colors.surface2);
    expect(decoration(tester)!.border!.top.color, colors.border);

    await hoverOver(tester, find.byType(GlitchIconButton));
    expect(decoration(tester)!.color, colors.surface3);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(GlitchIconButton)),
    );
    await tester.pumpAndSettle();
    expect(decoration(tester)!.color, colors.border);
    expect(decoration(tester)!.border!.top.color, colors.mutedFg);

    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the bordered button paints its states instead of tinting them', (
    tester,
  ) async {
    await pump(tester);

    expect(
      ink(tester).overlayColor?.resolve(const {WidgetState.hovered}),
      Colors.transparent,
    );
    expect(
      ink(tester).overlayColor?.resolve(const {WidgetState.pressed}),
      Colors.transparent,
    );
  });

  testWidgets('the unbordered button keeps the ripple and paints no fill', (
    tester,
  ) async {
    await pump(tester, bordered: false);

    expect(find.byType(GlitchSurface), findsNothing);
    expect(find.byType(AnimatedContainer), findsNothing);
    expect(ink(tester).overlayColor, isNull);
  });

  testWidgets('a busy button spins its glyph, dims, and stops answering', (
    tester,
  ) async {
    var taps = 0;
    await pumpScreen(
      tester,
      Center(
        child: GlitchIconButton(
          icon: icons.refresh,
          busy: true,
          onPressed: () => taps++,
        ),
      ),
      size: const Size(393, 200),
      // The busy glyph turns on a repeating ticker `pumpAndSettle` would wait on
      // forever, so this frame is pumped rather than settled.
      settle: false,
      tickersEnabled: true,
    );

    expect(find.byType(RotationTransition), findsOneWidget);
    final opacity = tester.widget<Opacity>(
      find
          .descendant(
            of: find.byType(GlitchIconButton),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(opacity.opacity, GlitchIconButton.disabledOpacity);

    await tester.tap(find.byType(GlitchIconButton));
    await tester.pump();
    expect(taps, 0);
  });
}
