// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart' show SingleChildScrollView;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/presentation/about_tab.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show CoreVersions, VpnEngine;

import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

// The shapes the core reports: a Go module pseudo-version for Xray-Core and an
// alpha build's for Mihomo.
const _xrayVersion = 'v1.260327.1-0.20261021115930-1b1647cd9ddf';
const _mihomoVersion = 'v1.19.34-0.20261105120044-7e1c4f9a2b3d';
const _coreVersion = 'v0.2.18';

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

  testWidgets('the advanced window centres About in its body, as NP7 does', (
    tester,
  ) async {
    await pumpAbout(
      tester,
      ShellMode.desktopAdvanced,
      goldenVariants.values.first,
      const CoreVersions(core: _coreVersion),
    );

    final block = tester.getRect(find.byType(AboutVersions));
    final window = tester.getRect(find.byKey(frameKey));
    expect(block.center.dx, closeTo(window.center.dx, 1));
  });

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';

      testWidgets('about ${shell.key} ${variant.key}', (tester) async {
        await pumpAbout(
          tester,
          shell.value,
          variant.value,
          const CoreVersions(
            core: _coreVersion,
            xrayCore: _xrayVersion,
            mihomo: _mihomoVersion,
          ),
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
          const CoreVersions(core: _coreVersion, xrayCore: _xrayVersion),
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/about_missing_$suffix.png'),
        );
      });
    }
  }
}
