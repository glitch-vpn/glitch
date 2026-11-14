// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  List<Override> overrides({
    bool advanced = true,
    EngineMode engineMode = EngineMode.auto,
  }) => [
    // A drift stream outlives the tree; the section it feeds is not under test.
    subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
    preferencesProvider.overrideWith(
      (ref) => Stream.value(
        preferences(desktopAdvanced: advanced, engineMode: engineMode),
      ),
    ),
    appDatabaseProvider.overrideWithValue(db),
    settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
    availableEnginesProvider.overrideWith(
      (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
    ),
  ];

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    bool advanced = true,
    EngineMode engineMode = EngineMode.auto,
  }) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: overrides(advanced: advanced, engineMode: engineMode),
      // The screen shows its loader until the preferences stream emits, and
      // that stream rebuilds on a ticker: frames are pumped by hand instead.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  Future<Settings> stored() => db.select(db.appSettings).getSingle();

  testWidgets('the advanced window has five tabs less DNS, in order', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);

    final x = [
      for (final label in [
        _labels.settings.tab.general,
        _labels.settings.tab.connection,
        _labels.settings.routing.title,
        _labels.settings.tab.about,
      ])
        tester.getTopLeft(find.text(label)).dx,
    ];
    expect(x, orderedEquals([...x]..sort()));
  });

  testWidgets('the simple window has no Connection tab', (tester) async {
    await pumpSettings(tester, ShellMode.desktopSimple, advanced: false);

    expect(find.text(_labels.settings.tab.general), findsOneWidget);
    expect(find.text(_labels.settings.tab.connection), findsNothing);
    expect(find.text(_labels.settings.routing.title), findsOneWidget);
  });

  testWidgets('Connection holds HWID, IPv6 and UDP', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);

    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);

    expect(find.text(_labels.settings.hwid.title), findsOneWidget);
    expect(find.text(_labels.settings.disableIpv6.title), findsOneWidget);
    expect(find.text(_labels.settings.disableUdp.title), findsOneWidget);
    expect(find.text(_labels.settings.language.title), findsNothing);
  });

  testWidgets('a toggle row writes on a tap anywhere on it', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);

    await tester.tap(find.text(_labels.settings.disableIpv6.description));
    await pumpFrames(tester);

    expect((await stored()).disableIpv6, isTrue);
  });

  testWidgets('the simple window has no engine control', (tester) async {
    await pumpSettings(tester, ShellMode.desktopSimple, advanced: false);

    expect(find.text(_labels.settings.engine.title), findsNothing);
    expect(find.text(_labels.settings.mode.title), findsOneWidget);
  });

  testWidgets('the engine control pins an engine', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);

    await tester.tap(find.text('XRAY-CORE'));
    await pumpFrames(tester);

    expect((await stored()).engineMode, EngineMode.xray);
  });

  testWidgets('the engine control marks the chosen engine selected', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpSettings(
      tester,
      ShellMode.desktopAdvanced,
      engineMode: EngineMode.xray,
    );

    bool isSelected(String label) =>
        tester.getSemantics(find.text(label)).flagsCollection.isSelected ==
        Tristate.isTrue;

    expect(isSelected('XRAY-CORE'), isTrue);
    expect(isSelected('AUTO'), isFalse);
    expect(isSelected('MIHOMO'), isFalse);
    semantics.dispose();
  });

  testWidgets('leaving Advanced keeps a pinned engine', (tester) async {
    await SettingsRepository(db).setEngineMode(EngineMode.mihomo);
    await SettingsRepository(db).setDesktopAdvanced(true);
    await pumpSettings(
      tester,
      ShellMode.desktopAdvanced,
      engineMode: EngineMode.mihomo,
    );

    await tester.tap(find.text(_labels.settings.mode.title));
    await pumpFrames(tester);
    expect(
      find.text(_labels.settings.mode.description.advanced),
      findsOneWidget,
    );
    await tester.tap(find.text(_labels.settings.mode.standard));
    await pumpFrames(tester);

    final row = await stored();
    expect(row.desktopAdvanced, isFalse);
    expect(row.engineMode, EngineMode.mihomo);
  });

  testWidgets('Advanced keeps the engine as it is', (tester) async {
    await SettingsRepository(db).setEngineMode(EngineMode.xray);
    await pumpSettings(
      tester,
      ShellMode.desktopSimple,
      advanced: false,
      engineMode: EngineMode.xray,
    );

    await tester.tap(find.text(_labels.settings.mode.title));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.mode.advanced));
    await pumpFrames(tester);

    final row = await stored();
    expect(row.desktopAdvanced, isTrue);
    expect(row.engineMode, EngineMode.xray);
  });

  testWidgets('the phone has Mode and no engine control', (tester) async {
    await pumpSettings(tester, ShellMode.mobile, advanced: false);

    expect(find.text(_labels.settings.mode.title), findsOneWidget);
    expect(find.text(_labels.settings.engine.title), findsNothing);
  });

  testWidgets('the phone opens Mode as a sheet and a pick writes it', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile, advanced: false);

    await tester.tap(find.text(_labels.settings.mode.title));
    await pumpFrames(tester);
    expect(
      find.text(_labels.settings.mode.description.standard),
      findsOneWidget,
    );
    expect(
      find.text(_labels.settings.mode.description.advanced),
      findsOneWidget,
    );

    await tester.tap(find.text(_labels.settings.mode.advanced));
    await pumpFrames(tester);

    expect((await stored()).desktopAdvanced, isTrue);
    expect(find.text(_labels.settings.mode.description.advanced), findsNothing);
  });

  testWidgets('picking the current mode only closes the sheet', (tester) async {
    await pumpSettings(tester, ShellMode.mobile, advanced: false);

    await tester.tap(find.text(_labels.settings.mode.title));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.mode.standard).last);
    await pumpFrames(tester);

    expect((await stored()).desktopAdvanced, isFalse);
    expect(find.text(_labels.settings.mode.description.standard), findsNothing);
  });

  testWidgets('the phone opens Routing as a screen with a back button', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile);

    // Advanced's CONNECTION block is long enough to push the row off screen.
    await tester.scrollUntilVisible(
      find.text(_labels.settings.routing.title),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.routing.title));
    await pumpFrames(tester);

    expect(find.text(_labels.settings.title), findsNothing);
    expect(find.bySemanticsLabel(_labels.accessibility.back), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(_labels.accessibility.back));
    await pumpFrames(tester);

    expect(find.text(_labels.settings.title), findsOneWidget);
  });
}
