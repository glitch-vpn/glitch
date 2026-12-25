// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/launcher_identity.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/features/hotspot/presentation/hotspot_screen.dart';
import 'package:glitch/features/settings/application/executable_file.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/add_rule_wizard.dart';
import 'package:glitch/features/settings/presentation/balancer_strategy_panel.dart';
import 'package:glitch/features/settings/presentation/ping_address_panel.dart';
import 'package:glitch/features/settings/presentation/routing_group_content.dart';
import 'package:glitch/features/settings/presentation/settings_controls.dart';
import 'package:glitch/features/settings/presentation/settings_mimic.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/advanced_routing_host.dart';
import '../../support/fake_hotspot_service.dart';
import '../../support/fixtures.dart';
import '../../support/hotspot_host.dart';
import '../../support/process_picker_host.dart';
import '../../support/pump_screen.dart';

// On the desktop and the tablet the rail changes the page under an open panel
// or dialog, so what it writes with cannot be the page's.

final _labels = AppLocale.en.buildSync();
final _settings = _labels.settings;

const _own = 'https://a.example.com/204';

typedef _Open = Future<void> Function(BuildContext context, WidgetRef ref);

class _RefusingSettings extends SettingsRepository {
  _RefusingSettings(super.db);

  @override
  Future<Result<void, RepositoryFailure>> setProbeAddress(
    String? address,
  ) async => const Err(StoreUnavailable(StoreUnwritable()));
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late ValueNotifier<bool> onPage;

  setUp(() {
    db = AppDatabase.inMemory();
    onPage = ValueNotifier(true);
  });

  tearDown(() async {
    onPage.dispose();
    await db.close();
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    ShellMode mode = ShellMode.desktopSimple,
    List<Override> overrides = const [],
    FakeHotspotService? hotspot,
  }) async {
    await pumpScreen(
      tester,
      Material(
        child: ValueListenableBuilder(
          valueListenable: onPage,
          builder: (_, shown, _) => shown ? page : const Text('Home'),
        ),
      ),
      mode: mode,
      overrides: overrides,
      hotspot: hotspot,
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  Future<void> leavePage(WidgetTester tester) async {
    onPage.value = false;
    await pumpFrames(tester);
    expect(find.text('Home'), findsOneWidget);
  }

  /// Opens a panel from a page that is gone before anything is pressed in it.
  Future<void> openAndLeave(
    WidgetTester tester,
    _Open open, {
    ShellMode mode = ShellMode.desktopSimple,
    SettingsRepository? settings,
    List<Override> overrides = const [],
  }) async {
    await pumpPage(
      tester,
      Consumer(
        builder:
            (context, ref, _) => TextButton(
              onPressed: () => open(context, ref),
              child: const Text('open'),
            ),
      ),
      mode: mode,
      overrides: [
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? SettingsRepository(db),
        ),
        availableEnginesProvider.overrideWith(
          (ref) async => VpnEngine.values.toSet(),
        ),
        ...overrides,
      ],
    );
    await tester.tap(find.text('open'));
    await pumpFrames(tester);
    await leavePage(tester);
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await pumpFrames(tester, frames: 14);
  }

  Future<void> saveOwnAddress(WidgetTester tester) async {
    await press(tester, _settings.pingAddress.custom);
    await tester.enterText(find.byType(EditableText), _own);
    await pumpFrames(tester);
    await press(tester, _labels.common.save);
  }

  final panels = <
    String,
    (_Open, String, Object? Function(Settings stored), Object?)
  >{
    'the engine': (
      (context, ref) => showEnginePanel(context, ref, current: EngineMode.auto),
      engineModeName(_labels, EngineMode.mihomo),
      (stored) => stored.engineMode,
      EngineMode.mihomo,
    ),
    "the balancer's strategy": (
      (context, ref) => showBalancerStrategyPanel(
        context,
        ref,
        engine: VpnEngine.xray,
        current: balancerStrategyOptions(VpnEngine.xray, _labels).first.value,
      ),
      balancerStrategyOptions(VpnEngine.xray, _labels).last.label,
      (stored) => stored.xrayBalancerStrategy,
      balancerStrategyOptions(VpnEngine.xray, _labels).last.value,
    ),
    'the TLS fingerprint': (
      (context, ref) => showTlsFingerprintPanel(context, ref, preferences()),
      'firefox',
      (stored) => stored.tlsFingerprint,
      'firefox',
    ),
    'the theme': (
      (context, ref) =>
          showThemePanel(context, ref, current: ThemeVariant.dark),
      _settings.theme.lightRose,
      (stored) => (stored.themeMode, stored.lightPalette),
      (AppThemeMode.light, LightPalette.rose),
    ),
    'the interface scale': (
      (context, ref) => showScalePanel(context, ref, current: 1),
      interfaceScaleName(1.25),
      (stored) => stored.interfaceScale,
      1.25,
    ),
  };

  for (final MapEntry(key: name, value: (open, choice, read, expected))
      in panels.entries) {
    testWidgets('$name is stored from a panel whose page is gone', (
      tester,
    ) async {
      await openAndLeave(tester, open);

      await press(tester, choice);

      expect(read(await db.select(db.appSettings).getSingle()), expected);
    });
  }

  for (final mode in [ShellMode.desktopSimple, ShellMode.mobile]) {
    testWidgets('Save stores the ping address on $mode once its page is gone', (
      tester,
    ) async {
      await openAndLeave(
        tester,
        (context, ref) => showPingAddressPanel(context, ref, stored: null),
        mode: mode,
      );

      await saveOwnAddress(tester);

      final stored = await db.select(db.appSettings).getSingle();
      expect(stored.probeAddress, _own);
    });
  }

  testWidgets('a refused Save is told once the page is gone', (tester) async {
    await openAndLeave(
      tester,
      (context, ref) => showPingAddressPanel(context, ref, stored: null),
      settings: _RefusingSettings(db),
    );

    await saveOwnAddress(tester);

    expect(find.text(_labels.storeFailure.notSaved), findsOneWidget);
    // The toast's own time.
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets("Save stores the hotspot's network once its page is gone", (
    tester,
  ) async {
    final service = FakeHotspotService.supported(snapshot: hotspotSnapshot());
    await pumpPage(
      tester,
      const HotspotScreen(),
      hotspot: service,
      overrides: hotspotOverrides(),
    );
    await press(tester, _labels.hotspot.password);
    await leavePage(tester);

    await tester.enterText(find.byType(EditableText).first, 'Living room');
    await pumpFrames(tester);
    await press(tester, _labels.common.save);

    expect(service.calls.single, startsWith('saveNetwork Living room'));
  });

  testWidgets(
    'Browse adds a program to a new rule once the page is gone',
    (tester) async {
      final projection = StandardProjection.read(
        mode: CatchAll.proxyAll,
        appKind: RuleKind.process,
        groups: [ruleGroupWithRules()],
      );
      await openAndLeave(
        tester,
        (context, ref) =>
            showAddRuleWizard(context, ref, projection: projection),
        overrides: [
          windowsAppPicker(),
          runningProcessesSourceProvider.overrideWithValue(
            FakeRunningProcesses(windowsRunningProcesses),
          ),
          executableFileProvider.overrideWithValue(
            FakeExecutableFile('tool.exe'),
          ),
        ],
      );
      await press(tester, _settings.routing.entryKind.app);

      await press(tester, _settings.routing.wizard.browse);

      expect(find.text('tool.exe'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('Delete takes the rule group away once its page is gone', (
    tester,
  ) async {
    final repository = recordingRuleRepository();
    final group = sampleRoutingState().groups.firstWhere(
      (group) => group.isOwn,
    );
    await pumpPage(
      tester,
      CustomScrollView(slivers: [RoutingGroupContent(group: group)]),
      mode: ShellMode.desktopAdvanced,
      overrides: advancedRoutingOverrides(repository: repository),
    );
    await tester.tap(find.byType(GlitchOptionsMenu).first);
    await pumpFrames(tester);
    await press(tester, _settings.routing.group.delete);
    await leavePage(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(GlitchDialog),
        matching: find.widgetWithText(GlitchButton, _labels.common.delete),
      ),
    );
    await pumpFrames(tester);

    expect(repository.deletedGroups, [group.id]);
  });

  testWidgets("the app's disguise changes once its page is gone", (
    tester,
  ) async {
    final selected = <LauncherIdentity>[];
    await pumpPage(
      tester,
      GlitchSettingsGroup(
        children: [
          SettingsMimic(
            readIdentity: () async => LauncherIdentity.glitch,
            selectIdentity: (identity) async {
              selected.add(identity);
              return identity;
            },
          ),
        ],
      ),
      mode: ShellMode.tablet,
    );
    await press(tester, _settings.mimic.title);
    await leavePage(tester);

    await press(tester, _settings.mimic.camera);
    await press(tester, _settings.mimic.confirm.action);

    expect(selected, [LauncherIdentity.camera]);
  });
}
