// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fake_system_kill_switch.dart';
import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

/// K15's Check address in the states the settings goldens do not draw: an
/// address of the user's own with its ×, and one that does not read.
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpRow(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant, {
    String? probeAddress,
  }) async {
    final List<Override> overrides = [
      systemKillSwitchProvider.overrideWithValue(FakeSystemKillSwitch(false)),
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(
          preferences(desktopAdvanced: true, probeAddress: probeAddress),
        ),
      ),
    ];
    await pumpScreen(
      tester,
      framed(const SettingsScreen()),
      mode: mode,
      variant: variant,
      overrides: overrides,
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode == ShellMode.desktopAdvanced) {
      await tester.tap(find.text(_labels.settings.tab.connection));
    } else {
      await tester.ensureVisible(find.text(_labels.settings.updates.title));
    }
    await pumpFrames(tester);
  }

  Future<void> typeAndLeave(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText), text);
    await pumpFrames(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);
  }

  for (final shell in goldenShells.entries) {
    if (shell.value == ShellMode.desktopSimple) continue;
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';

      testWidgets('check address own ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRow(
          tester,
          shell.value,
          variant.value,
          probeAddress: 'https://cp.cloudflare.com/generate_204',
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/check_address_own_$suffix.png'),
        );
      });

      testWidgets('check address invalid ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRow(tester, shell.value, variant.value);
        await typeAndLeave(tester, 'htps://cp.cloudflare.com/generate_204');

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/check_address_invalid_$suffix.png'),
        );
      });
    }
  }
}
