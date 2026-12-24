// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/geo_downloads.dart';
import '../support/golden_frames.dart';
import '../support/play_home_harness.dart';
import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';
import '../support/tv_harness.dart';

const _coming = ProviderGeoFile.coming;
const _failed = ProviderGeoFile.failed;

/// K35's smallest phone at the large text size, LM35's frame.
const _smallPhone = Size(320, 640);

void _largeText(WidgetTester tester) {
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

// K4's «Geo files of the provider» on every Home: the note in the date's place
// while the files of the provider in use come, and once they did not.
void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  void frame(
    String name,
    String label,
    Future<void> Function(WidgetTester tester, ThemeVariant variant) pump, {
    bool settleDPad = false,
  }) => goldenFrames(
    file: 'provider_geo_files',
    name: name,
    label: label,
    pump: pump,
    variants: goldenVariants,
    settleDPad: settleDPad,
  );

  // Design golden: SM64 goldens/provider_geo_files_sm64
  // Design golden: SM65 goldens/provider_geo_files_sm65
  // Design golden: SM66 goldens/provider_geo_files_sm66
  // Design golden: SM67 goldens/provider_geo_files_sm67
  // Design golden: SM74 goldens/provider_geo_files_sm74
  // Design golden: SM75 goldens/provider_geo_files_sm75
  // Design golden: SS49 goldens/provider_geo_files_ss49
  // Design golden: SS50 goldens/provider_geo_files_ss50
  // Design golden: SP35 goldens/provider_geo_files_sp35
  // Design golden: SP36 goldens/provider_geo_files_sp36
  for (final (name, mode, size, file, connected) in const [
    ('sm64', ShellMode.mobile, null, _coming, false),
    ('sm65', ShellMode.mobile, null, _coming, true),
    ('sm66', ShellMode.mobile, null, _failed, true),
    ('sm67', ShellMode.mobile, null, _coming, false),
    ('sm74', ShellMode.mobile, playPhone360, _failed, true),
    ('sm75', ShellMode.mobile, playPhone360, _failed, false),
    ('ss49', ShellMode.desktopSimple, null, _coming, false),
    ('ss50', ShellMode.desktopSimple, null, _failed, true),
    ('sp35', ShellMode.desktopAdvanced, null, _coming, true),
    ('sp36', ShellMode.desktopAdvanced, null, _failed, true),
  ]) {
    frame(name, 'the files are ${file.name}', (tester, variant) async {
      if (name == 'sm75') _largeText(tester);
      await pumpHomeOver(
        tester,
        variant: variant,
        root: const HomeShell(animate: false),
        mode: mode,
        size: size,
        selection: const SelectedServer(11),
        connected: connected,
        liveServerId: connected ? 11 : null,
        subscriptions: {
          2:
              name == 'sm67'
                  ? subscriptionWithProvider(providerId: 2)
                  : meteredSubscription(
                    2,
                    'Example VPN',
                    7,
                    refillAt: refillDate,
                  ),
        },
        geoFileWaits: providerGeoFileOverride(2, file),
      );
      await precacheVisibleImages(tester, settle: false);
      await pumpFrames(tester);
    });
  }

  // Design golden: LM32 goldens/provider_geo_files_lm32
  // Design golden: LM33 goldens/provider_geo_files_lm33
  // Design golden: LM34 goldens/provider_geo_files_lm34
  // Design golden: LM35 goldens/provider_geo_files_lm35
  // Design golden: LS15 goldens/provider_geo_files_ls15
  // Design golden: LS16 goldens/provider_geo_files_ls16
  for (final (name, mode, size, file, connected) in const [
    ('lm32', ShellMode.mobile, null, _coming, false),
    ('lm33', ShellMode.mobile, null, _failed, true),
    ('lm34', ShellMode.mobile, playPhone360, _failed, true),
    ('lm35', ShellMode.mobile, _smallPhone, _failed, false),
    ('ls15', ShellMode.desktopSimple, null, _coming, false),
    ('ls16', ShellMode.desktopSimple, null, _failed, true),
  ]) {
    frame(name, 'the files are ${file.name}', (tester, variant) async {
      if (name == 'lm35') _largeText(tester);
      await pumpPlayHome(
        tester,
        variant: variant,
        mode: mode,
        size: size,
        connected: connected,
        geoFileWaits: providerGeoFileOverride(2, file),
      );
    });
  }

  // Auto with one provider.
  // Design golden: SM76 goldens/provider_geo_files_sm76
  // Design golden: SM77 goldens/provider_geo_files_sm77
  // Design golden: SM78 goldens/provider_geo_files_sm78
  // Design golden: SS56 goldens/provider_geo_files_ss56
  for (final (name, mode, size, file, locale) in const [
    ('sm76', ShellMode.mobile, null, _coming, AppLocale.en),
    ('sm77', ShellMode.mobile, playPhone360, _failed, AppLocale.de),
    ('sm78', ShellMode.mobile, _smallPhone, _failed, AppLocale.en),
    ('ss56', ShellMode.desktopSimple, null, _coming, AppLocale.en),
  ]) {
    frame(name, 'under Auto the files are ${file.name}', (
      tester,
      variant,
    ) async {
      if (name == 'sm78') _largeText(tester);
      await pumpHomeOver(
        tester,
        variant: variant,
        locale: locale,
        groups: parseableGroups([homeGroups().first]),
        root: const HomeShell(animate: false),
        mode: mode,
        size: size,
        selection: const SelectedAllProviders(),
        geoFileWaits: providerGeoFileOverride(2, file),
      );
      await precacheVisibleImages(tester, settle: false);
      await pumpFrames(tester);
    });
  }

  // Design golden: LM40 goldens/provider_geo_files_lm40
  // Design golden: LM41 goldens/provider_geo_files_lm41
  // Design golden: LM42 goldens/provider_geo_files_lm42
  // Design golden: LM43 goldens/provider_geo_files_lm43
  // Design golden: LS20 goldens/provider_geo_files_ls20
  // Design golden: LS21 goldens/provider_geo_files_ls21
  for (final (name, mode, size, file, pooled, locale) in const [
    ('lm40', ShellMode.mobile, null, _coming, true, AppLocale.en),
    ('lm41', ShellMode.mobile, null, _failed, false, AppLocale.en),
    ('lm42', ShellMode.mobile, playPhone360, _failed, false, AppLocale.de),
    ('lm43', ShellMode.mobile, _smallPhone, _failed, true, AppLocale.en),
    ('ls20', ShellMode.desktopSimple, null, _coming, true, AppLocale.en),
    ('ls21', ShellMode.desktopSimple, null, _failed, false, AppLocale.en),
  ]) {
    frame(name, 'the head says the files are ${file.name}', (
      tester,
      variant,
    ) async {
      if (name == 'lm43') _largeText(tester);
      await pumpPlayHome(
        tester,
        variant: variant,
        locale: locale,
        groups: parseableGroups(pooled ? [homeGroups().first] : homeGroups()),
        mode: mode,
        size: size,
        selection:
            pooled
                ? const SelectedAllProviders()
                : const SelectedServer(15, pickedFrom: GroupKey.favourites),
        connected: !pooled,
        liveServerId: pooled ? null : 15,
        geoFileWaits: providerGeoFileOverride(2, file),
      );
    });
  }

  // Design golden: TB50 goldens/provider_geo_files_tb50
  // Design golden: TB51 goldens/provider_geo_files_tb51
  for (final (name, file, pooled) in const [
    ('tb50', _coming, true),
    ('tb51', _failed, false),
  ]) {
    frame(name, 'the head says the files are ${file.name}', (
      tester,
      variant,
    ) async {
      await pumpTabletHome(
        tester,
        variant: variant,
        groups: parseableGroups(pooled ? [homeGroups().first] : homeGroups()),
        selection:
            pooled
                ? const SelectedAllProviders()
                : const SelectedServer(15, pickedFrom: GroupKey.favourites),
        connected: !pooled,
        liveServerId: pooled ? null : 15,
        geoFileWaits: providerGeoFileOverride(2, file),
      );
    });
  }

  // Design golden: TV187 goldens/provider_geo_files_tv187
  // Design golden: TV188 goldens/provider_geo_files_tv188
  for (final (name, file, pooled) in const [
    ('tv187', _coming, true),
    ('tv188', _failed, false),
  ]) {
    frame(name, 'the head says the files are ${file.name}', settleDPad: true, (
      tester,
      variant,
    ) async {
      await pumpHomeOver(
        tester,
        variant: variant,
        groups: parseableGroups(pooled ? [homeGroups().first] : homeGroups()),
        selection:
            pooled
                ? const SelectedAllProviders()
                : const SelectedServer(15, pickedFrom: GroupKey.favourites),
        connected: !pooled,
        liveServerId: pooled ? null : 15,
        geoFileWaits: providerGeoFileOverride(2, file),
      );
    });
  }

  // Design golden: TB47 goldens/provider_geo_files_tb47
  // Design golden: TB48 goldens/provider_geo_files_tb48
  for (final (name, file) in const [('tb47', _coming), ('tb48', _failed)]) {
    frame(name, 'the files are ${file.name}', (tester, variant) async {
      final connected = file != _coming;
      await pumpTabletHome(
        tester,
        variant: variant,
        selection: const SelectedServer(11),
        connected: connected,
        liveServerId: connected ? 11 : null,
        geoFileWaits: providerGeoFileOverride(2, file),
      );
    });
  }

  // Design golden: TV184 goldens/provider_geo_files_tv184
  // Design golden: TV185 goldens/provider_geo_files_tv185
  for (final (name, file) in const [('tv184', _coming), ('tv185', _failed)]) {
    frame(name, 'the files are ${file.name}', settleDPad: true, (
      tester,
      variant,
    ) async {
      final connected = file != _coming;
      await pumpHomeOver(
        tester,
        variant: variant,
        selection: const SelectedServer(11),
        connected: connected,
        liveServerId: connected ? 11 : null,
        geoFileWaits: providerGeoFileOverride(2, file),
      );
      if (file == _failed) {
        await pressKeys(tester, const [
          LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.arrowUp,
          LogicalKeyboardKey.arrowRight,
        ]);
        expect(focusedSpot(), const TvSpot(TvZone.update).toString());
      }
    });
  }
}
