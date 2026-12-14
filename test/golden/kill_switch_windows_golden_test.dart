// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/settings/presentation/kill_switch_on_dialog.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

const _off = WindowsKillSwitchState(service: WindowsServicePresence.running);

const _on = WindowsKillSwitchState(
  service: WindowsServicePresence.running,
  on: true,
  reported: true,
);

const _keeping = WindowsKillSwitchState(
  service: WindowsServicePresence.running,
  on: true,
  awaitingKeep: 15,
  trial: 1,
  reported: true,
);

/// Holds one kill-switch state. The pictures are of that state; the requests
/// are the widget tests'.
class _Pinned extends WindowsKillSwitch {
  _Pinned(this.held);

  final WindowsKillSwitchState held;

  @override
  WindowsKillSwitchState build() => held;
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late _Pinned pinned;

  setUp(() {
    db = AppDatabase.inMemory();
    pinned = _Pinned(_off);
  });

  tearDown(() => db.close());

  Future<void> pump(
    WidgetTester tester,
    ThemeVariant variant, {
    required bool advanced,
    bool header = false,
  }) => pumpScreen(
    tester,
    framed(
      header
          ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlitchTopBar(
                mode:
                    advanced
                        ? ShellMode.desktopAdvanced
                        : ShellMode.desktopSimple,
              ),
              const Expanded(child: SettingsScreen()),
            ],
          )
          : const SettingsScreen(),
    ),
    mode: advanced ? ShellMode.desktopAdvanced : ShellMode.desktopSimple,
    variant: variant,
    overrides: [
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(preferences(desktopAdvanced: advanced)),
      ),
      appDatabaseProvider.overrideWithValue(db),
      settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
      availableEnginesProvider.overrideWith(
        (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
      ),
      windowsKillSwitchProvider.overrideWith(() => pinned),
    ],
    settle: false,
    tickersEnabled: true,
  );

  Future<void> openConnection(WidgetTester tester) async {
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);
  }

  Future<void> hoverRow(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(
      location: tester.getCenter(find.text(_labels.settings.killSwitch.title)),
    );
    await pumpFrames(tester);
    addTearDown(mouse.removePointer);
  }

  // The connection mode (B-0030) is not drawn, so these frames show the kill
  // switch against the blocks the page has.
  for (final variant in goldenVariants.entries) {
    final suffix = 'simple_${variant.key}';

    // Design golden: NS24 goldens/settings_windows_kill_switch_off_simple
    testWidgets('kill switch off, simple, ${variant.key}', (tester) async {
      pinned = _Pinned(_off);
      await pump(tester, variant.value, advanced: false);
      await pumpFrames(tester);
      await openConnection(tester);
      await hoverRow(tester);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_windows_kill_switch_off_$suffix.png',
        ),
      );
    });

    // Design golden: NS25 goldens/settings_windows_kill_switch_on_dialog_simple
    testWidgets('turn on, simple, ${variant.key}', (tester) async {
      pinned = _Pinned(_off);
      await pump(tester, variant.value, advanced: false);
      await pumpFrames(tester);
      await openConnection(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.title));
      await pumpFrames(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/settings_windows_kill_switch_on_dialog_$suffix.png',
        ),
      );
    });

    // Design golden: NS28 goldens/settings_windows_kill_switch_keep_simple
    testWidgets('keep, simple, ${variant.key}', (tester) async {
      // The switch is already on: the knob is drawn at rest, not mid-spring.
      pinned = _Pinned(_keeping);
      await pump(tester, variant.value, advanced: false);
      await pumpFrames(tester);
      await openConnection(tester);
      showKillSwitchOnDialog(tester.element(find.byType(SettingsScreen)));
      // Under a second, so the count stays the 15 the event named.
      await pumpFrames(tester);
      expect(
        tester.widget<GlitchToggle>(find.byType(GlitchToggle)).value,
        isTrue,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/settings_windows_kill_switch_keep_$suffix.png',
        ),
      );
    });

    // Design golden: NS29 goldens/settings_windows_kill_switch_not_kept_simple
    testWidgets('not kept, simple, ${variant.key}', (tester) async {
      pinned = _Pinned(_off);
      await pump(tester, variant.value, advanced: false, header: true);
      await pumpFrames(tester);
      await openConnection(tester);
      GlitchToastMessenger.maybeOf(
        tester.element(find.byType(SettingsScreen)),
      )!.show(
        type: GlitchToastType.warning,
        message: _labels.settings.killSwitch.notKept,
      );
      await pumpFrames(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/settings_windows_kill_switch_not_kept_$suffix.png',
        ),
      );
    });

    final advanced = 'advanced_${variant.key}';

    // Design golden: NP39 goldens/settings_windows_kill_switch_on_advanced
    testWidgets('kill switch on, advanced, ${variant.key}', (tester) async {
      pinned = _Pinned(_on);
      await pump(tester, variant.value, advanced: true);
      await pumpFrames(tester);
      await openConnection(tester);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_windows_kill_switch_on_$advanced.png',
        ),
      );
    });

    // Design golden: NP42 goldens/settings_windows_kill_switch_not_kept_advanced
    testWidgets('not kept, advanced, ${variant.key}', (tester) async {
      pinned = _Pinned(_off);
      await pump(tester, variant.value, advanced: true, header: true);
      await pumpFrames(tester);
      await openConnection(tester);
      GlitchToastMessenger.maybeOf(
        tester.element(find.byType(SettingsScreen)),
      )!.show(
        type: GlitchToastType.warning,
        message: _labels.settings.killSwitch.notKept,
      );
      await pumpFrames(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/settings_windows_kill_switch_not_kept_$advanced.png',
        ),
      );
    });
  }
}
