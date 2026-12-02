// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/device_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/tables.dart' show HomeStyle;
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/fixtures.dart';
import '../support/pump_screen.dart';

// K30's switches in Settings: General's Notifications section on the desktop
// (NS1, NP1) and the phone's block after INTERFACE (UM3), with SpeedyVPN
// switched off. The providers' names are made up.
List<Override> _overrides(ThemeVariant variant, {required bool advanced}) => [
  // Home style is offered by the device, so the table is stored for the desktop.
  deviceShellProvider.overrideWithValue(
    advanced ? ShellMode.desktopAdvanced : ShellMode.desktopSimple,
  ),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.mode,
        lightPalette: LightPalette.neutral,
        desktopAdvanced: advanced,
        // Home style picks the desktop's shell, so the advanced frame stands
        // for the Table home.
        homeStyle: advanced ? HomeStyle.table : HomeStyle.button,
      ),
    ),
  ),
  subscriptionsProvider.overrideWith(
    (ref) => Stream.value({
      1: subscriptionWithProvider(providerId: 1, providerName: 'Glitch VPN'),
      2: subscriptionWithProvider(providerId: 2, providerName: 'SecureNet VPN'),
      3: subscriptionWithProvider(
        providerId: 3,
        providerName: 'SpeedyVPN',
        announceEnabled: false,
      ),
    }),
  ),
  availableEnginesProvider.overrideWith(
    (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
  ),
];

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell in goldenShells.entries) {
      // Design golden: NS1 goldens/announcement_switches_simple
      // Design golden: NP1 goldens/announcement_switches_advanced
      // Design golden: UM3 goldens/announcement_switches_mobile
      testWidgets('switches ${shell.key} ${variant.key}', (tester) async {
        await pumpScreen(
          tester,
          framed(const SettingsScreen()),
          mode: shell.value,
          variant: variant.value,
          overrides: _overrides(
            variant.value,
            advanced: shell.value == ShellMode.desktopAdvanced,
          ),
          // The screen shows its loader until the preferences stream emits, and that
          // stream rebuilds on a ticker: frames are pumped by hand instead.
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        // The Interface tiles push the switches below the frame on the desktop.
        if (shell.value != ShellMode.mobile) {
          await tester.scrollUntilVisible(
            find.text('SpeedyVPN'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await pumpFrames(tester);
        }

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/announcement_switches_${shell.key}_${variant.key}.png',
          ),
        );
      });
    }
  }
}
