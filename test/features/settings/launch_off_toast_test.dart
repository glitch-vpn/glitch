// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/traffic_block.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/settings/application/settings_section.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fixtures.dart';
import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

Stream<AppPreferences> _preferencesThen(
  StreamController<AppPreferences> updates,
) async* {
  yield preferences();
  yield* updates.stream;
}

class _HeldSwitch extends WindowsKillSwitch {
  _HeldSwitch(this.on, {this.service = WindowsServicePresence.running});

  bool on;
  final WindowsServicePresence service;
  bool turnedOff = false;

  @override
  WindowsKillSwitchState build() => _held();

  WindowsKillSwitchState _held() =>
      WindowsKillSwitchState(service: service, on: on, reported: true);

  void setOn(bool value) {
    on = value;
    state = _held();
  }

  @override
  Future<TrafficBlockAnswer> turnOff() async {
    turnedOff = true;
    return TrafficBlockAnswer.applied;
  }
}

void main() {
  setUpAll(loadAppFonts);
  setUp(GlitchFocusVisibility.instance.reset);

  late AppDatabase db;
  late _HeldSwitch killSwitch;

  setUp(() {
    db = AppDatabase.inMemory();
    killSwitch = _HeldSwitch(true);
  });

  tearDown(() => db.close());

  Future<ProviderContainer> pumpSettings(
    WidgetTester tester, {
    required Map<String, bool> stored,
    bool advanced = false,
    Stream<AppPreferences>? preferencesStream,
  }) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      windowsTrayChannel,
      (call) async => switch (call.method) {
        'readSettings' => stored,
        'setMinimizeOnClose' =>
          stored['minimizeOnClose'] = call.arguments as bool,
        'setLaunchAtSignIn' =>
          stored['launchAtSignIn'] = call.arguments as bool,
        _ => throw MissingPluginException(),
      },
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(windowsTrayChannel, null),
    );

    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: advanced ? ShellMode.desktopAdvanced : ShellMode.desktopSimple,
      overrides: [
        subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
        preferencesProvider.overrideWith(
          (ref) =>
              preferencesStream ??
              Stream.value(preferences(desktopAdvanced: advanced)),
        ),
        appDatabaseProvider.overrideWithValue(db),
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
        availableEnginesProvider.overrideWith(
          (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
        ),
        windowsKillSwitchProvider.overrideWith(() => killSwitch),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    return ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
    );
  }

  Future<void> turnLaunchOff(WidgetTester tester) async {
    final row = find.text(_labels.settings.launchAtSignIn);
    await tester.ensureVisible(row);
    await tester.tap(row);
    await pumpFrames(tester);
  }

  Finder killSwitchRow() =>
      find.widgetWithText(GlitchSettingsRow, _labels.settings.killSwitch.title);

  testWidgets(
    'turning Launch at sign-in off while the kill switch is on warns',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      final stored = <String, bool>{
        'minimizeOnClose': true,
        'launchAtSignIn': true,
      };
      await pumpSettings(tester, stored: stored);

      await turnLaunchOff(tester);

      expect(stored['launchAtSignIn'], isFalse);
      expect(
        find.text(_labels.settings.killSwitch.launchOff.title),
        findsOneWidget,
      );
      expect(find.text(_labels.common.show), findsOneWidget);
      expect(find.byType(GlitchToast), findsOneWidget);
    },
  );

  testWidgets(
    'turning Launch at sign-in off while the kill switch is off is silent',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      killSwitch = _HeldSwitch(false);
      final stored = <String, bool>{
        'minimizeOnClose': true,
        'launchAtSignIn': true,
      };
      await pumpSettings(tester, stored: stored);

      await turnLaunchOff(tester);

      expect(stored['launchAtSignIn'], isFalse);
      expect(find.byType(GlitchToast), findsNothing);
    },
  );

  testWidgets(
    'turning Launch at sign-in on raises no toast',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      final stored = <String, bool>{
        'minimizeOnClose': true,
        'launchAtSignIn': false,
      };
      await pumpSettings(tester, stored: stored);

      await turnLaunchOff(tester);

      expect(stored['launchAtSignIn'], isTrue);
      expect(find.byType(GlitchToast), findsNothing);
    },
  );

  testWidgets(
    'Show opens Connection and focuses the kill switch row',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      final stored = <String, bool>{
        'minimizeOnClose': true,
        'launchAtSignIn': true,
      };
      final container = await pumpSettings(tester, stored: stored);
      final shell = container.listen(shellControllerProvider, (_, _) {});
      addTearDown(shell.close);

      await turnLaunchOff(tester);
      await tester.tap(find.text(_labels.common.show));
      await pumpFrames(tester);

      expect(
        container.read(requestedSettingsSectionProvider),
        SettingsSection.connection,
      );
      expect(
        container.read(shellControllerProvider).destination,
        ShellDestination.settings,
      );
      expect(find.text(_labels.settings.launchAtSignIn), findsNothing);
      expect(killSwitchRow(), findsOneWidget);
      expect(focusRing(within: killSwitchRow()), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      expect(focusRing(within: killSwitchRow()), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await pumpFrames(tester);
      expect(killSwitch.turnedOff, isTrue);
    },
  );

  testWidgets(
    'Show opens Connection and focuses the row from Routing',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      final stored = <String, bool>{
        'minimizeOnClose': true,
        'launchAtSignIn': true,
      };
      await pumpSettings(tester, stored: stored);
      await turnLaunchOff(tester);

      final routing = tester.getRect(find.text(_labels.settings.routing.title));
      await tester.tapAt(routing.topLeft + Offset(4, routing.height / 2));
      await pumpFrames(tester);
      expect(find.text(_labels.settings.launchAtSignIn), findsNothing);
      expect(find.text(_labels.settings.routing.addRule), findsOneWidget);

      await tester.tap(find.text(_labels.common.show));
      await pumpFrames(tester);

      expect(killSwitchRow(), findsOneWidget);
      expect(focusRing(within: killSwitchRow()), findsOneWidget);
    },
  );

  testWidgets(
    'Show leaves General when the kill switch row is absent',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      killSwitch = _HeldSwitch(true, service: WindowsServicePresence.absent);
      final stored = <String, bool>{
        'minimizeOnClose': true,
        'launchAtSignIn': true,
      };
      final updates = StreamController<AppPreferences>();
      addTearDown(updates.close);
      await pumpSettings(
        tester,
        stored: stored,
        preferencesStream: _preferencesThen(updates),
      );
      await turnLaunchOff(tester);
      await tester.tap(find.text(_labels.common.show));
      await pumpFrames(tester);

      expect(find.text(_labels.settings.launchAtSignIn), findsOneWidget);
      expect(find.text(_labels.settings.tab.connection), findsNothing);

      updates.add(preferences(desktopAdvanced: true));
      await pumpFrames(tester);

      expect(find.text(_labels.settings.launchAtSignIn), findsOneWidget);
      expect(find.text(_labels.settings.hwid.title), findsNothing);
      expect(find.text(_labels.settings.tab.connection), findsOneWidget);
    },
  );

  testWidgets(
    'Show is finished when the kill switch row cannot take focus',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      killSwitch = _HeldSwitch(true, service: WindowsServicePresence.stopped);
      final stored = <String, bool>{
        'minimizeOnClose': true,
        'launchAtSignIn': true,
      };
      await pumpSettings(tester, stored: stored);
      await turnLaunchOff(tester);
      await tester.tap(find.text(_labels.common.show));
      await pumpFrames(tester);

      final general = tester.getRect(find.text(_labels.settings.tab.general));
      await tester.tapAt(general.topLeft + Offset(4, general.height / 2));
      await pumpFrames(tester);

      expect(find.text(_labels.settings.launchAtSignIn), findsOneWidget);
    },
  );
}
