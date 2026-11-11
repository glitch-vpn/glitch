// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart' show SingleChildScrollView;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show CoreVersions, VpnEngine;

import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

List<Override> _overrides(
  ThemeVariant variant,
  CoreVersions versions, {
  required bool advanced,
}) => [
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: LightPalette.neutral,
        desktopAdvanced: advanced,
      ),
    ),
  ),
  availableEnginesProvider.overrideWith(
    (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
  ),
  // A drift stream outlives the tree; the phone's announcement switches it
  // feeds are not under test.
  subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
  coreVersionsProvider.overrideWith((ref) async => versions),
];

/// The desktop shells draw About as a tab; the phone draws it as the last
/// section of the settings home, scrolled to.
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpAbout(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant,
    CoreVersions versions,
  ) async {
    // The screen reads async providers that Riverpod rebuilds on a ticker, so
    // these run their tickers live and pump a fixed number of frames.
    await pumpScreen(
      tester,
      framed(const SettingsScreen()),
      mode: mode,
      variant: variant,
      overrides: _overrides(
        variant,
        versions,
        advanced: mode == ShellMode.desktopAdvanced,
      ),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode == ShellMode.mobile) {
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -4000),
      );
    } else {
      await tester.tap(find.text(_labels.settings.tab.about));
    }
    await pumpFrames(tester);
  }

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';

      testWidgets('about ${shell.key} ${variant.key}', (tester) async {
        await pumpAbout(
          tester,
          shell.value,
          variant.value,
          const CoreVersions(xrayCore: '1.260204.0', mihomo: '1.19.15'),
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/about_$suffix.png'),
        );
      });

      testWidgets('about without a reported version ${shell.key} '
          '${variant.key}', (tester) async {
        await pumpAbout(
          tester,
          shell.value,
          variant.value,
          const CoreVersions(xrayCore: '1.260204.0'),
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/about_missing_$suffix.png'),
        );
      });
    }
  }
}
