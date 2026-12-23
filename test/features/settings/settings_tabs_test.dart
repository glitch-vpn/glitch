// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show Size, Tristate;

import 'package:flutter/widgets.dart' show Focus, Scrollable;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_pushed_screen.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/notifications_section.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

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
    configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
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

  testWidgets('the simple window holds Connection for the mode', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.desktopSimple, advanced: false);

    expect(find.text(_labels.settings.tab.general), findsOneWidget);
    expect(find.text(_labels.settings.tab.connection), findsOneWidget);
    expect(find.text(_labels.settings.routing.title), findsOneWidget);

    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);

    expect(find.text(_labels.proxy.mode.title), findsOneWidget);
    expect(find.text(_labels.settings.hwid.title), findsNothing);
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
    expect(find.text(_labels.settings.advancedSettings.title), findsOneWidget);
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

    await tester.tap(find.text(_labels.settings.advancedSettings.title));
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

    await tester.tap(find.text(_labels.settings.advancedSettings.title));
    await pumpFrames(tester);

    final row = await stored();
    expect(row.desktopAdvanced, isTrue);
    expect(row.engineMode, EngineMode.xray);
  });

  for (final advanced in [false, true]) {
    testWidgets(
      'the phone lists four sections in order (advanced: $advanced)',
      (tester) async {
        await pumpSettings(tester, ShellMode.mobile, advanced: advanced);
        final labels = _labels.settings;
        final links = [
          labels.interfaceSection,
          _labels.notificationCentre.title,
          labels.tab.connection,
          labels.routing.title,
        ];
        final positions = [
          for (final title in [
            labels.language.title,
            labels.advancedSettings.title,
            ...links,
          ])
            tester.getTopLeft(find.text(title).hitTestable()).dy,
        ];
        expect(positions, orderedEquals([...positions]..sort()));
        expect(find.text(labels.theme.title), findsNothing);
        expect(find.text(_labels.proxy.mode.title), findsNothing);
        expect(find.byType(NotificationsBlock), findsNothing);
        for (final title in links) {
          await tester.tap(find.text(title));
          await pumpFrames(tester);
          expect(
            find.widgetWithText(GlitchPushedScreen, title),
            findsOneWidget,
          );
          expect(find.text(labels.language.title), findsNothing);
          await tester.binding.handlePopRoute();
          await pumpFrames(tester);
          expect(find.text(labels.title), findsOneWidget);
          expect(
            Focus.of(tester.element(find.text(title))).hasPrimaryFocus,
            isTrue,
          );
        }
      },
    );
  }

  testWidgets(
    'Back restores the list and a sheet preserves Connection scroll',
    (tester) async {
      await pumpSettings(tester, ShellMode.mobile);
      final labels = _labels.settings;
      final link = find.text(labels.tab.connection);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -110));
      await pumpFrames(tester);
      final before = tester.getTopLeft(link);
      await tester.tap(link);
      await pumpFrames(tester);
      final address = find.text(labels.pingAddress.title);
      await tester.ensureVisible(address);
      await pumpFrames(tester);
      final scrolled = tester.getTopLeft(address);
      await tester.tap(address);
      await pumpFrames(tester);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester, frames: 30);
      expect(tester.getTopLeft(address), scrolled);
      await tester.tap(find.bySemanticsLabel(_labels.accessibility.back));
      await pumpFrames(tester);
      expect(tester.getTopLeft(link), before);
      expect(Focus.of(tester.element(link)).hasPrimaryFocus, isTrue);
    },
  );

  testWidgets(
    'More rules reveals and focuses Advanced settings above the saved offset',
    (tester) async {
      final labels = _labels.settings;
      await pumpScreen(
        tester,
        const SettingsScreen(),
        mode: ShellMode.mobile,
        size: const Size(390, 380),
        settle: false,
        tickersEnabled: true,
        overrides: [
          ...overrides(advanced: false),
          standardRoutingProvider.overrideWith(
            (ref) => Stream.value(
              StandardProjection.read(
                mode: CatchAll.proxyAll,
                appKind: RuleKind.app,
                groups: [
                  ruleGroupWithRules(
                    rules: [
                      routingRule(
                        1,
                        RuleKind.keyword,
                        'ads',
                        RuleOutcome.reject,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      await pumpFrames(tester);
      final advanced = find.text(labels.advancedSettings.title);
      final routing = find.text(labels.routing.title);
      await tester.ensureVisible(routing);
      await pumpFrames(tester);
      expect(advanced.hitTestable(), findsNothing);
      await tester.tap(routing);
      await pumpFrames(tester);
      final more = find.text(labels.routing.moreRules(n: 1));
      await tester.ensureVisible(more);
      await pumpFrames(tester);
      await tester.tap(more);
      await pumpFrames(tester, frames: 30);
      expect(advanced.hitTestable(), findsOneWidget);
      expect(Focus.of(tester.element(advanced)).hasPrimaryFocus, isTrue);
    },
  );

  testWidgets('the phone has the Advanced settings switch and no engine', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile, advanced: false);

    expect(find.text(_labels.settings.advancedSettings.title), findsOneWidget);
    expect(find.text(_labels.settings.engine.title), findsNothing);
  });

  testWidgets('the phone Advanced settings switch writes the mode', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile, advanced: false);

    await tester.tap(find.text(_labels.settings.advancedSettings.title));
    await pumpFrames(tester);

    expect((await stored()).desktopAdvanced, isTrue);
  });

  testWidgets('the phone opens Routing as a screen with a back button', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile);

    await tester.tap(find.text(_labels.settings.routing.title));
    await pumpFrames(tester);

    expect(find.text(_labels.settings.title), findsNothing);
    expect(find.bySemanticsLabel(_labels.accessibility.back), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(_labels.accessibility.back));
    await pumpFrames(tester);

    expect(find.text(_labels.settings.title), findsOneWidget);
  });
}
