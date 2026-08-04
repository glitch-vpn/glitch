import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_effects.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';

import '../support/pump_screen.dart';

BoxDecoration _decoration(WidgetTester tester) =>
    decorationOf(tester, GlitchButton);

GlitchEffects _effects(WidgetTester tester) =>
    tester.element(find.byType(GlitchButton)).tokens.effects;

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  Widget buttons() => framed(
    Builder(
      builder: (context) {
        final tokens = context.tokens;

        return Padding(
          padding: EdgeInsets.all(tokens.metrics.spacingLg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GlitchButton(label: 'Add configuration', onPressed: () {}),
              SizedBox(height: tokens.metrics.spacingLg),
              GlitchButton(
                label: 'Add configuration',
                icon: tokens.icons.add,
                onPressed: () {},
              ),
              SizedBox(height: tokens.metrics.spacingLg),
              GlitchButton(
                label: 'Add configuration',
                icon: tokens.icons.add,
                enabled: false,
                onPressed: () {},
              ),
              SizedBox(height: tokens.metrics.spacingLg),
              GlitchButton(
                label: 'Add configuration',
                busy: true,
                onPressed: () {},
              ),
            ],
          ),
        );
      },
    ),
  );

  for (final variant in goldenVariants.entries) {
    testWidgets('glitch buttons ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        buttons(),
        size: const Size(393, 500),
        variant: variant.value,
        // The busy button holds an indefinite `GlitchLoader`, which
        // `pumpAndSettle` would wait on forever.
        settle: false,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_button_${variant.key}.png'),
      );
    });
  }

  Future<void> pumpButton(WidgetTester tester, {bool enabled = true}) =>
      pumpScreen(
        tester,
        Center(
          child: GlitchButton(
            label: 'Add configuration',
            enabled: enabled,
            onPressed: () {},
          ),
        ),
        size: const Size(393, 200),
      );

  group('the surface ladder', () {
    testWidgets('moves one rung on hover and two on press, widening the '
        'aberration with each', (tester) async {
      await pumpButton(tester);
      expect(_decoration(tester).color, colors.bg);
      expect(_decoration(tester).boxShadow, _effects(tester).buttonPrimary);

      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.surface);
      expect(
        _decoration(tester).boxShadow,
        _effects(tester).buttonPrimaryHovered,
      );

      final press = await tester.startGesture(
        tester.getCenter(find.byType(GlitchButton)),
      );
      await tester.pumpAndSettle();
      expect(_decoration(tester).color, colors.surface2);
      expect(
        _decoration(tester).boxShadow,
        _effects(tester).buttonPrimaryPressed,
      );

      await press.up();
      await tester.pumpAndSettle();
    });

    testWidgets('holds a disabled button on its calm rung', (tester) async {
      await pumpButton(tester, enabled: false);
      expect(_decoration(tester).color, colors.bg);

      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.bg);
      expect(_decoration(tester).boxShadow, _effects(tester).buttonPrimary);
    });
  });

  testWidgets('the fills are the whole of the feedback', (tester) async {
    await pumpButton(tester);

    final ink = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(GlitchButton),
        matching: find.byType(InkWell),
      ),
    );
    expect(
      ink.overlayColor?.resolve(const {WidgetState.hovered}),
      Colors.transparent,
    );
    expect(
      ink.overlayColor?.resolve(const {WidgetState.pressed}),
      Colors.transparent,
    );
  });

  testWidgets('the icon slot keeps the design height', (tester) async {
    await pumpScreen(
      tester,
      buttons(),
      size: const Size(393, 500),
      // The busy button holds an indefinite `GlitchLoader`, which
      // `pumpAndSettle` would wait on forever.
      settle: false,
    );

    for (final index in [1, 2, 3]) {
      expect(
        tester.getSize(find.byType(GlitchButton).at(index)).height,
        GlitchButton.height,
      );
    }
  });
}
