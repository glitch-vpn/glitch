// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/dense_remove_button.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(
    WidgetTester tester, {
    ShellMode mode = ShellMode.mobile,
    VoidCallback? onPressed,
  }) => pumpScreen(
    tester,
    Center(
      child: DenseRemoveButton(semanticLabel: 'Remove', onPressed: onPressed),
    ),
    mode: mode,
    tickersEnabled: true,
  );

  testWidgets('a 24 control in a 32 slot on the phone', (tester) async {
    await pump(tester, onPressed: () {});

    expect(tester.getSize(find.byType(DenseRemoveButton)), const Size(32, 32));
    expect(tester.getSize(find.byType(GlitchSurface)), const Size.square(24));
  });

  testWidgets('the slot is the desktop icon-btn on the desktop', (
    tester,
  ) async {
    await pump(tester, mode: ShellMode.desktopSimple, onPressed: () {});

    expect(tester.getSize(find.byType(DenseRemoveButton)), const Size(28, 28));
    expect(tester.getSize(find.byType(GlitchSurface)), const Size.square(24));
  });

  testWidgets('ghost: no fill at rest, surface2 on hover, surface3 pressed', (
    tester,
  ) async {
    await pump(tester, onPressed: () {});
    Color? fill() => decorationOf(tester, GlitchSurface).color;

    expect(fill(), Colors.transparent);

    final mouse = await hoverOver(tester, find.byType(GlitchSurface));
    expect(fill(), colors.surface2);
    await mouse.moveTo(const Offset(5, 5));

    final finger = await tester.startGesture(
      tester.getCenter(find.byType(GlitchSurface)),
    );
    await tester.pumpAndSettle();
    expect(fill(), colors.surface3);
    await finger.cancel();
  });

  testWidgets('a tap calls back and the glyph is muted-fg', (tester) async {
    var taps = 0;
    await pump(tester, onPressed: () => taps++);

    await tester.tap(find.byType(DenseRemoveButton));
    expect(taps, 1);
    expect(tester.widget<Icon>(find.byType(Icon)).color, colors.mutedFg);
  });
}
