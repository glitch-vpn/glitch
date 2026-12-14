// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/settings/application/kill_switch_row_focus.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/fake_windows_kill_switch.dart';
import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

const _on = WindowsKillSwitchState(
  service: WindowsServicePresence.running,
  on: true,
  reported: true,
);

/// Launch at sign-in is Windows only, so the phone's frame is left out.
final _desktopShells = Map.fromEntries(
  goldenShells.entries.where((shell) => shell.value.isDesktopScope),
);

void main() {
  setUpAll(loadAppFonts);
  setUp(GlitchFocusVisibility.instance.reset);

  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  Future<void> pump(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant, {
    bool header = false,
  }) => pumpScreen(
    tester,
    framed(
      header
          ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlitchTopBar(mode: mode),
              const Expanded(child: SettingsScreen()),
            ],
          )
          : const SettingsScreen(),
    ),
    mode: mode,
    variant: variant,
    overrides: [
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(
          preferences(desktopAdvanced: mode == ShellMode.desktopAdvanced),
        ),
      ),
      appDatabaseProvider.overrideWithValue(db),
      settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
      availableEnginesProvider.overrideWith(
        (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
      ),
      windowsKillSwitchProvider.overrideWith(() => FakeWindowsKillSwitch(_on)),
    ],
    settle: false,
    tickersEnabled: true,
  );

  for (final variant in goldenVariants.entries) {
    for (final shell in _desktopShells.entries) {
      final suffix = '${shell.key}_${variant.key}';

      // Design golden: NS26 goldens/settings_launch_off_toast_simple
      // Design golden: NP40 goldens/settings_launch_off_toast_advanced
      testWidgets(
        'launch off toast $suffix',
        variant: TargetPlatformVariant.only(TargetPlatform.windows),
        (tester) async {
          final messenger = tester.binding.defaultBinaryMessenger;
          messenger.setMockMethodCallHandler(
            windowsTrayChannel,
            (call) async => switch (call.method) {
              'readSettings' => <String, bool>{
                'minimizeOnClose': true,
                'launchAtSignIn': false,
              },
              _ => throw MissingPluginException(),
            },
          );
          addTearDown(
            () => messenger.setMockMethodCallHandler(windowsTrayChannel, null),
          );

          await pump(tester, shell.value, variant.value, header: true);
          await pumpFrames(tester);

          final launch = find.text(_labels.settings.launchAtSignIn);
          await tester.ensureVisible(launch);
          await pumpFrames(tester);

          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: tester.getCenter(launch));
          addTearDown(mouse.removePointer);

          GlitchToastMessenger.maybeOf(
            tester.element(find.byType(SettingsScreen)),
          )!.show(
            type: GlitchToastType.warning,
            message: _labels.settings.killSwitch.launchOff.title,
            actionLabel: _labels.common.show,
            onAction: () {},
          );
          await pumpFrames(tester);

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/settings_launch_off_toast_$suffix.png'),
          );
        },
      );

      // Design golden: NS27 goldens/settings_kill_switch_focused_simple
      // Design golden: NP41 goldens/settings_kill_switch_focused_advanced
      testWidgets('kill switch row focused $suffix', (tester) async {
        await pump(tester, shell.value, variant.value);
        await pumpFrames(tester);

        final container = ProviderScope.containerOf(
          tester.element(find.byType(SettingsScreen)),
        );
        container.read(killSwitchRowFocusProvider.notifier).request();
        await pumpFrames(tester);

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/settings_kill_switch_focused_$suffix.png'),
        );
      });
    }
  }
}
