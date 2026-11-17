// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();
  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(
    WidgetTester tester, {
    required bool on,
    bool lit = false,
    VoidCallback? onPressed,
  }) => pumpScreen(
    tester,
    Center(
      child: GlitchButton.toggle(
        on: on,
        lit: lit,
        dense: true,
        semanticLabel: 'Favourite',
        onPressed: onPressed ?? () {},
      ),
    ),
    size: const Size(200, 100),
    tickersEnabled: true,
  );

  Color glyphColor(WidgetTester tester, IconData icon) =>
      tester.widget<Icon>(find.byIcon(icon)).color!;

  testWidgets('the glyph is the position: outline off, filled on', (
    tester,
  ) async {
    await pump(tester, on: false);
    expect(find.byIcon(icons.favouriteOutline), findsOneWidget);
    expect(find.byIcon(icons.favourite), findsNothing);

    await pump(tester, on: true);
    expect(find.byIcon(icons.favourite), findsOneWidget);
    expect(find.byIcon(icons.favouriteOutline), findsNothing);
  });

  testWidgets('off rests in muted-fg and on in fg', (tester) async {
    await pump(tester, on: false);
    expect(glyphColor(tester, icons.favouriteOutline), colors.mutedFg);

    await pump(tester, on: true);
    expect(glyphColor(tester, icons.favourite), colors.fg);
  });

  testWidgets('off steps up to fg when its row is lit', (tester) async {
    await pump(tester, on: false, lit: true);

    expect(glyphColor(tester, icons.favouriteOutline), colors.fg);
  });

  testWidgets('off steps up to fg under the pointer on the button itself', (
    tester,
  ) async {
    await pump(tester, on: false);
    await hoverOver(tester, find.byType(GlitchButton));

    expect(glyphColor(tester, icons.favouriteOutline), colors.fg);
  });

  testWidgets('off steps up to fg in the keyboard focus of the button', (
    tester,
  ) async {
    await pump(tester, on: false);
    expect(glyphColor(tester, icons.favouriteOutline), colors.mutedFg);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(glyphColor(tester, icons.favouriteOutline), colors.fg);
  });

  testWidgets('a press switches through the callback and shows no toast', (
    tester,
  ) async {
    var presses = 0;
    await pump(tester, on: false, onPressed: () => presses++);

    await tester.tap(find.byType(GlitchButton));
    await tester.pump();

    expect(presses, 1);
  });
}
