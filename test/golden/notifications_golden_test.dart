// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/device_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart' show HomeStyle;
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/fake_system_consents.dart';
import '../support/fixtures.dart';
import '../support/pump_screen.dart';

// K46's Settings › Notifications: the section on the phone under the back header
// with System notifications under it (UM9) and General's on the desktop
// (US9); the providers' list in its sheet (UM14) and drawer (US10, All
// providers off). The providers' names are made up.
List<Override> _overrides(
  ThemeVariant variant, {
  required bool advanced,
  required bool allProviders,
  required bool android,
}) => [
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
        announcementsEnabled: allProviders,
        // Home style picks the desktop's shell, so the advanced frame stands
        // for the Table home.
        homeStyle: advanced ? HomeStyle.table : HomeStyle.button,
      ),
    ),
  ),
  subscriptionsProvider.overrideWith(
    (ref) => Stream.value({
      1: subscriptionWithProvider(providerId: 1, providerName: 'Example VPN'),
      2: subscriptionWithProvider(providerId: 2, providerName: 'SecureNet VPN'),
      3: subscriptionWithProvider(
        providerId: 3,
        providerName: 'SpeedyVPN',
        announceEnabled: false,
      ),
      4: subscriptionWithProvider(providerId: 4, providerName: 'Northwind'),
    }),
  ),
  // Android's verdicts, shown on the phone's System notifications; the desktop has none.
  if (android) notificationPermissionProvider.overrideWith((ref) async => true),
  systemConsentsProvider.overrideWithValue(
    FakeSystemConsents(
      offersStatusNotification: android,
      channels: {
        NoticeChannel.vpnStatus: ChannelSound.silent,
        NoticeChannel.announcements: ChannelSound.silent,
        NoticeChannel.subscriptionEnding: ChannelSound.silent,
        NoticeChannel.appUpdates: ChannelSound.sound,
      },
    ),
  ),
  availableEnginesProvider.overrideWith(
    (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
  ),
];

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.buildSync();

  Future<void> pumpSettings(
    WidgetTester tester,
    MapEntry<String, ShellMode> shell,
    MapEntry<String, ThemeVariant> variant, {
    bool allProviders = true,
  }) async {
    await pumpScreen(
      tester,
      framed(const SettingsScreen()),
      mode: shell.value,
      variant: variant.value,
      overrides: _overrides(
        variant.value,
        advanced: shell.value == ShellMode.desktopAdvanced,
        allProviders: allProviders,
        android: shell.value == ShellMode.mobile,
      ),
      // The screen shows its loader until the preferences stream emits, and that
      // stream rebuilds on a ticker: frames are pumped by hand instead.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  /// Opens Notifications or scrolls to its overline on desktop.
  Future<void> showSection(WidgetTester tester, ShellMode mode) async {
    if (mode == ShellMode.mobile) {
      await tester.tap(find.text(labels.notificationCentre.title));
      await pumpFrames(tester);
      return;
    }
    final title = find.text(labels.notificationCentre.title.toUpperCase());
    await Scrollable.ensureVisible(tester.element(title.first), alignment: 0);
    await pumpFrames(tester);
  }

  for (final variant in goldenVariants.entries) {
    for (final shell in goldenShells.entries) {
      // Design golden: UM9 goldens/notifications_mobile
      // Design golden: US9 goldens/notifications_simple
      testWidgets('section ${shell.key} ${variant.key}', (tester) async {
        await pumpSettings(tester, shell, variant);
        // The Interface tiles push the section below the frame on the desktop.
        await showSection(tester, shell.value);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/notifications_${shell.key}_${variant.key}.png',
          ),
        );
      });

      // Design golden: UM14 goldens/notifications_providers_mobile
      // Design golden: US10 goldens/notifications_providers_simple
      testWidgets('providers ${shell.key} ${variant.key}', (tester) async {
        await pumpSettings(
          tester,
          shell,
          variant,
          // The desktop's drawer is drawn with All providers off, the phone's
          // sheet with it on.
          allProviders: shell.value == ShellMode.mobile,
        );
        await showSection(tester, shell.value);
        await tester.tap(find.text(labels.settings.announcementsSection).first);
        await pumpFrames(tester, frames: 30);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/notifications_providers_${shell.key}_${variant.key}.png',
          ),
        );
      });
    }
  }
}
