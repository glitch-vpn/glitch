// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart' show MaterialApp, SingleChildScrollView;
import 'package:flutter/foundation.dart' show LicenseRegistry;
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
import '../support/licence_registry.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

/// K20's open-source licences: the list in the drawer over About on the simple
/// desktop (NS10) and one licence's text in its place (NS11), the sheet on the
/// phone (NM44), the list scrolled into the Flutter packages (NM45) and a
/// licence's text (NM46). The drawer is drawn on the Windows build's list, which
/// carries Wintun; the sheet on Android's.
///
/// All four themes are drawn, not the harness's two: the frames name the
/// palette each theme draws the group blocks and the note in.
const _themes = <String, ThemeVariant>{
  'dark': ThemeVariant.dark,
  'light': ThemeVariant.lightNeutral,
  'rose': ThemeVariant.lightRose,
  'cyan': ThemeVariant.lightCyan,
};

List<Override> _overrides(ThemeVariant variant) => [
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: switch (variant) {
          ThemeVariant.lightRose => LightPalette.rose,
          ThemeVariant.lightCyan => LightPalette.cyan,
          _ => LightPalette.neutral,
        },
      ),
    ),
  ),
  availableEnginesProvider.overrideWith(
    (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
  ),
  subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
  coreVersionsProvider.overrideWith(
    (ref) async => const CoreVersions(
      core: 'v0.2.21',
      xrayCore: 'v1.260327.1-0.20261021115930-1b1647cd9ddf',
      mihomo: 'v1.19.33',
    ),
  ),
];

void main() {
  setUpAll(loadAppFonts);
  tearDown(LicenseRegistry.reset);

  Future<void> openLicences(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant,
  ) async {
    final windows = mode.isDesktop;
    await pumpScreen(
      tester,
      framed(const SettingsScreen()),
      mode: mode,
      variant: variant,
      overrides: [
        ..._overrides(variant),
        ...await licenceCatalogueOverrides(tester, windows: windows),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode.isDesktop) {
      await tester.tap(find.text(_labels.settings.tab.about));
    } else {
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -4000),
      );
    }
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.about.licences.title));
    await pumpFrames(tester, frames: 24);
  }

  Future<void> openMihomo(WidgetTester tester) async {
    await tester.tap(find.text('Mihomo').last);
    await pumpFrames(tester, frames: 24);
  }

  for (final theme in _themes.entries) {
    testWidgets('licences list simple ${theme.key}', (tester) async {
      await openLicences(tester, ShellMode.desktopSimple, theme.value);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/licences_list_simple_${theme.key}.png'),
      );
    });

    testWidgets('licences text simple ${theme.key}', (tester) async {
      await openLicences(tester, ShellMode.desktopSimple, theme.value);
      await openMihomo(tester);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/licences_text_simple_${theme.key}.png'),
      );
    });

    testWidgets('licences list mobile ${theme.key}', (tester) async {
      await openLicences(tester, ShellMode.mobile, theme.value);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/licences_list_mobile_${theme.key}.png'),
      );
    });

    testWidgets('licences packages mobile ${theme.key}', (tester) async {
      await openLicences(tester, ShellMode.mobile, theme.value);
      await tester.ensureVisible(find.text('async').last);
      await pumpFrames(tester);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/licences_packages_mobile_${theme.key}.png'),
      );
    });

    testWidgets('licences text mobile ${theme.key}', (tester) async {
      await openLicences(tester, ShellMode.mobile, theme.value);
      await openMihomo(tester);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/licences_text_mobile_${theme.key}.png'),
      );
    });
  }
}
