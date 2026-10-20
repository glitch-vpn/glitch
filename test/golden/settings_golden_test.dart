// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';

/// The swatch the theme grid highlights follows the stored preference, so the
/// rendered theme and the marked swatch agree in every golden.
List<Override> _overrides(ThemeVariant variant) => [
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: LightPalette.neutral,
        shareHwid: true,
      ),
    ),
  ),
];

void main() {
  setUpAll(loadAppFonts);

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      testWidgets('settings ${shell.key} ${variant.key}', (tester) async {
        // The screen reads an async preferences stream, and Riverpod reschedules
        // that rebuild on a ticker a muted `TickerMode` would freeze — so this
        // golden runs its tickers live and pumps a fixed number of frames rather
        // than settling. The loaded screen holds no indefinite animation, so the
        // captured frame is stable.
        await pumpScreen(
          tester,
          framed(const SettingsScreen()),
          mode: shell.value,
          variant: variant.value,
          overrides: _overrides(variant.value),
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/settings_${shell.key}_${variant.key}.png'),
        );
      });
    }
  }
}
