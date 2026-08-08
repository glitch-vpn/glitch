// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_effects.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';

import '../../support/pump_screen.dart';

const _label = 'Add configuration';

BoxDecoration _decoration(WidgetTester tester) =>
    decorationOf(tester, GlitchButton);

GlitchEffects _effects(WidgetTester tester) =>
    tester.element(find.byType(GlitchButton)).tokens.effects;

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();
  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(WidgetTester tester, {bool enabled = true}) => pumpScreen(
    tester,
    Center(
      child: GlitchButton(label: _label, enabled: enabled, onPressed: () {}),
    ),
    size: const Size(393, 200),
  );

  group('the surface ladder', () {
    testWidgets('moves one rung on hover and two on press, widening the '
        'aberration with each', (tester) async {
      await pump(tester);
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
      await pump(tester, enabled: false);
      expect(_decoration(tester).color, colors.bg);

      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.bg);
      expect(_decoration(tester).boxShadow, _effects(tester).buttonPrimary);
    });
  });

  testWidgets('the fills are the whole of the feedback', (tester) async {
    await pump(tester);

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
    const variants = [Key('icon'), Key('disabled'), Key('busy')];

    await pumpScreen(
      tester,
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlitchButton(
              key: variants[0],
              label: _label,
              icon: icons.add,
              onPressed: () {},
            ),
            GlitchButton(
              key: variants[1],
              label: _label,
              icon: icons.add,
              enabled: false,
              onPressed: () {},
            ),
            GlitchButton(
              key: variants[2],
              label: _label,
              busy: true,
              onPressed: () {},
            ),
          ],
        ),
      ),
      size: const Size(393, 300),
      // The busy button holds an indefinite `GlitchLoader`, which
      // `pumpAndSettle` would wait on forever.
      settle: false,
    );

    for (final key in variants) {
      expect(tester.getSize(find.byKey(key)).height, GlitchButton.height);
    }
  });
}
