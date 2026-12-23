// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Rect, SizedBox;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/layout/settings_column.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_tab_strip.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/settings_host.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  List<Override> overrides({required bool advanced}) => [
    subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
    preferencesProvider.overrideWith(
      (ref) => Stream.value(preferences(desktopAdvanced: advanced)),
    ),
    appDatabaseProvider.overrideWithValue(db),
    settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
    availableEnginesProvider.overrideWith(
      (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
    ),
  ];

  Future<void> pumpSettings(WidgetTester tester, ShellMode mode) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: overrides(advanced: mode == ShellMode.desktopAdvanced),
      // The screen shows its loader until the preferences stream emits, and
      // that stream rebuilds on a ticker: frames are pumped by hand instead.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  GlitchMetrics metrics(WidgetTester tester) =>
      tester.element(find.byType(SettingsScreen)).tokens.metrics;

  Rect firstGroup(WidgetTester tester) =>
      tester.getRect(find.byType(GlitchSettingsGroup).first);

  Future<void> open(WidgetTester tester, String tab) async {
    await tester.tap(find.text(tab));
    await pumpFrames(tester);
  }

  testWidgets('the simple window starts its column at the page padding', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.desktopSimple);

    final strip = tester.getRect(
      find.byWidgetPredicate((widget) => widget is GlitchTabStrip),
    );
    final group = firstGroup(tester);

    expect(group.left, strip.left + metrics(tester).spacingMd);
    expect(group.width, settingsColumnWidth);
  });

  testWidgets('both windows hold every tab to the same column', (tester) async {
    await pumpSettings(tester, ShellMode.desktopSimple);
    final simple = [firstGroup(tester)];
    await open(tester, _labels.settings.routing.title);
    simple.add(firstGroup(tester));
    await open(tester, _labels.settings.tab.about);
    simple.add(firstGroup(tester));

    await tester.pumpWidget(const SizedBox());
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    final advanced = [firstGroup(tester)];
    await open(tester, _labels.settings.tab.connection);
    advanced.add(firstGroup(tester));
    await open(tester, _labels.settings.tab.about);
    advanced.add(firstGroup(tester));

    for (final rect in [...simple, ...advanced]) {
      expect(rect.left, simple.first.left);
      expect(rect.width, settingsColumnWidth);
    }
  });

  testWidgets('a control ends inside the surface, not on its edge', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    await open(tester, _labels.settings.tab.connection);

    final group = firstGroup(tester);
    final toggle = tester.getRect(find.byType(GlitchRowToggle).first);

    expect(group.right - toggle.right, metrics(tester).spacingSm);
  });

  testWidgets(
    'the Windows tray rows write and display their stored settings',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      final stored = <String, bool>{};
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
      await pumpSettings(tester, ShellMode.desktopSimple);

      final minimize = find.text(_labels.settings.minimizeToTrayOnClose);
      final signIn = find.text(_labels.settings.launchAtSignIn);
      bool valueOf(Finder label) {
        final row = find.ancestor(
          of: label,
          matching: find.byType(GlitchSettingsRow),
        );
        final toggle = find.descendant(
          of: row,
          matching: find.byType(GlitchRowToggle),
        );
        return tester.widget<GlitchRowToggle>(toggle).value;
      }

      expect(valueOf(minimize), isTrue);
      expect(valueOf(signIn), isFalse);
      for (final row in [minimize, signIn]) {
        await tester.ensureVisible(row);
        await tester.tap(row);
        await pumpFrames(tester);
      }
      expect(stored, {'minimizeOnClose': false, 'launchAtSignIn': true});
      expect(valueOf(minimize), isFalse);
      expect(valueOf(signIn), isTrue);
    },
  );

  for (final mode in [ShellMode.desktopSimple, ShellMode.desktopAdvanced]) {
    testWidgets(
      'Windows General toggles Connect on launch in ${mode.name}',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        final settings = SettingsRepository(db);
        await settings.setDesktopAdvanced(mode == ShellMode.desktopAdvanced);
        await pumpScreen(
          tester,
          const SettingsScreen(),
          mode: mode,
          overrides: settingsStoreOverrides(db, repository: settings),
          // Keep the preferences stream live across both writes.
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);

        final connect = find.text(_labels.settings.connectOnLaunch);
        expect(connect, findsOneWidget);
        await tester.ensureVisible(connect);
        for (final enabled in [true, false]) {
          await tester.tap(connect);
          await pumpFrames(tester);
          expect((await settings.read()).connectOnLaunch, enabled);
        }
      },
    );
  }

  testWidgets('Android General has no Windows tray rows', (tester) async {
    await pumpSettings(tester, ShellMode.mobile);
    expect(find.text(_labels.settings.minimizeToTrayOnClose), findsNothing);
    expect(find.text(_labels.settings.launchAtSignIn), findsNothing);
  });
}
