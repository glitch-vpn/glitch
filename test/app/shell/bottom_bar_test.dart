// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/bottom_bar.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/semantics_expectations.dart';

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();
  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(WidgetTester tester) => pumpScreen(
    tester,
    Align(
      alignment: Alignment.bottomCenter,
      child: GlitchBottomBar(
        destinations: ShellDestination.values,
        selected: ShellDestination.home,
        onSelected: (_) {},
      ),
    ),
  );

  Color fillOf(WidgetTester tester, IconData icon) =>
      decorationAroundIcon(tester, icon).color!;

  // The names and the selected state a screen reader gets, which no golden
  // shows.
  testWidgets('each destination is a button named by its destination', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    final labels = AppLocale.en.buildSync();

    for (final destination in ShellDestination.values) {
      expectSelectableButton(
        tester,
        destination.label(labels),
        selected: destination == ShellDestination.home,
      );
    }
    handle.dispose();
  });

  testWidgets('an unselected destination climbs the surface ladder', (
    tester,
  ) async {
    await pump(tester);
    final settings = find.byIcon(icons.settings);
    expect(fillOf(tester, icons.settings), colors.bg);

    await hoverOver(tester, settings);
    expect(fillOf(tester, icons.settings), colors.surface);

    final press = await tester.startGesture(tester.getCenter(settings));
    await tester.pumpAndSettle();
    expect(fillOf(tester, icons.settings), colors.surface2);

    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the selected destination holds its accent in every state', (
    tester,
  ) async {
    await pump(tester);
    final home = find.byIcon(icons.home);
    expect(fillOf(tester, icons.home), colors.accentBlue);

    await hoverOver(tester, home);
    expect(fillOf(tester, icons.home), colors.accentBlue);

    final press = await tester.startGesture(tester.getCenter(home));
    await tester.pumpAndSettle();
    expect(fillOf(tester, icons.home), colors.accentBlue);

    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the icon takes its design box and overflows the glyph', (
    tester,
  ) async {
    await pump(tester);
    final metrics = tester.element(find.byType(GlitchBottomBar)).tokens.metrics;

    expect(
      tester.getSize(find.byType(OverflowBox).first),
      const Size(GlitchBottomBar.iconSize, GlitchBottomBar.iconSize),
    );
    expect(
      tester.getSize(find.byIcon(icons.home)).width,
      metrics.icon(GlitchBottomBar.iconSize),
    );
  });
}
