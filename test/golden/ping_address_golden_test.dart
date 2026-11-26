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
import 'package:glitch_vpn/features/settings/presentation/standard_routing_rows.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fake_system_kill_switch.dart';
import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

const _own = 'https://cp.cloudflare.com/generate_204';

/// K15's Ping address: the row, default and with an address of the user's own
/// (NP2, NM33), and its panel, a drawer on the desktop (NP27–NP29) and a sheet
/// on the phone (NM37–NM39), in Default, Custom and an address that does not
/// read.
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

  Future<void> openPanel(WidgetTester tester) async {
    await tester.tap(find.text(_labels.settings.pingAddress.title));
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

      testWidgets('ping address row default ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRow(tester, shell.value, variant.value);

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/ping_address_row_default_$suffix.png'),
        );
      });

      testWidgets('ping address row own ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRow(tester, shell.value, variant.value, probeAddress: _own);

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/ping_address_row_own_$suffix.png'),
        );
      });

      // Design golden: NP27 goldens/ping_address_panel_default_advanced
      // Design golden: NM37 goldens/ping_address_panel_default_mobile
      testWidgets('ping address panel default ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRow(tester, shell.value, variant.value);
        await openPanel(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/ping_address_panel_default_$suffix.png'),
        );
      });

      // Design golden: NP28 goldens/ping_address_panel_own_advanced
      // Design golden: NM38 goldens/ping_address_panel_own_mobile
      testWidgets('ping address panel own ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRow(tester, shell.value, variant.value, probeAddress: _own);
        await openPanel(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/ping_address_panel_own_$suffix.png'),
        );
      });

      // Design golden: NP29 goldens/ping_address_panel_invalid_advanced
      // Design golden: NM39 goldens/ping_address_panel_invalid_mobile
      testWidgets('ping address panel invalid ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRow(tester, shell.value, variant.value, probeAddress: _own);
        await openPanel(tester);
        await typeAndLeave(tester, 'htps://cp.cloudflare.com/generate_204');

        expect(find.byType(StandardChoiceRow), findsNWidgets(2));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/ping_address_panel_invalid_$suffix.png'),
        );
      });
    }
  }
}
