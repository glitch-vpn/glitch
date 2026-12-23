// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_select.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/core/ui/standard_choice_row.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  List<Override> overrides({
    EngineMode engineMode = EngineMode.auto,
    bool advanced = false,
  }) => [
    // A drift stream outlives the tree; the section it feeds is not under test.
    subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
    preferencesProvider.overrideWith(
      (ref) => Stream.value(
        preferences(engineMode: engineMode, desktopAdvanced: advanced),
      ),
    ),
    settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
  ];

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    EngineMode engineMode = EngineMode.auto,
    bool advanced = false,
  }) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: overrides(engineMode: engineMode, advanced: advanced),
      // The screen shows its loader until the preferences stream emits, and
      // that stream rebuilds on a ticker: frames are pumped by hand instead.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode == ShellMode.mobile) {
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
    }
  }

  Future<void> scrollTo(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester);
  }

  Future<String?> stored() async =>
      (await db.select(db.appSettings).getSingle()).xrayBalancerStrategy;

  Future<String?> storedMihomo() async =>
      (await db.select(db.appSettings).getSingle()).mihomoBalancerStrategy;

  testWidgets('the simple desktop draws no strategy row', (tester) async {
    await pumpSettings(tester, ShellMode.desktopSimple);

    expect(find.text(_labels.balancer.xrayTitle), findsNothing);
    expect(find.text(_labels.balancer.mihomoTitle), findsNothing);
  });

  Finder choice(String label) => find.descendant(
    of: find.byType(StandardChoiceRow),
    matching: find.text(label),
  );

  Future<void> openPanel(WidgetTester tester, String title) async {
    await tester.ensureVisible(find.text(title));
    await pumpFrames(tester);
    await tester.tap(find.text(title));
    await pumpFrames(tester);
  }

  testWidgets('a row shows the strategy in force', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced, advanced: true);

    expect(find.text(_labels.balancer.kDefault), findsOneWidget);
    expect(find.text(_labels.balancer.urlTest), findsOneWidget);
    expect(find.byType(GlitchSelect<String?>), findsNothing);
  });

  testWidgets('the advanced desktop’s panel lists xray’s strategies and '
      'stores a pick', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced, advanced: true);
    await openPanel(tester, _labels.balancer.xrayTitle);

    expect(find.byType(StandardChoiceRow), findsNWidgets(4));
    expect(choice(_labels.balancer.kDefault), findsOneWidget);
    expect(choice(_labels.balancer.fallback), findsNothing);

    await tester.tap(choice(_labels.balancer.random));
    await pumpFrames(tester);

    expect(await stored(), 'random');
    expect(find.byType(StandardChoiceRow), findsNothing);
  });

  testWidgets('mihomo’s pick is stored apart from xray’s', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced, advanced: true);
    await openPanel(tester, _labels.balancer.mihomoTitle);

    expect(find.byType(StandardChoiceRow), findsNWidgets(4));
    expect(choice(_labels.balancer.random), findsNothing);
    await tester.tap(choice(_labels.balancer.fallback));
    await pumpFrames(tester);

    expect(await storedMihomo(), 'fallback');
    expect(await stored(), isNull);
  });

  testWidgets('choosing the strategy in force writes nothing and closes', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced, advanced: true);
    await openPanel(tester, _labels.balancer.xrayTitle);
    await tester.tap(choice(_labels.balancer.kDefault));
    await pumpFrames(tester);

    expect(find.byType(StandardChoiceRow), findsNothing);
    expect(await stored(), isNull);
  });

  testWidgets('the phone’s sheet stores the pick and closes', (tester) async {
    await pumpSettings(tester, ShellMode.mobile, advanced: true);

    await scrollTo(tester, _labels.balancer.xrayTitle);
    expect(find.text(_labels.balancer.mihomoTitle), findsOneWidget);
    await openPanel(tester, _labels.balancer.xrayTitle);
    await tester.tap(choice(_labels.balancer.roundrobin));
    await pumpFrames(tester);

    expect(await stored(), 'roundrobin');
    expect(find.byType(StandardChoiceRow), findsNothing);
  });

  for (final mode in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
    testWidgets('a pinned mihomo leaves its own row and strategies ($mode)', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        mode,
        engineMode: EngineMode.mihomo,
        advanced: true,
      );

      await scrollTo(tester, _labels.balancer.mihomoTitle);
      expect(find.text(_labels.balancer.xrayTitle), findsNothing);
      await openPanel(tester, _labels.balancer.mihomoTitle);

      expect(choice(_labels.balancer.fallback), findsOneWidget);
      expect(choice(_labels.balancer.random), findsNothing);
    });
  }

  testWidgets(
    'the phone in Standard draws none of Advanced’s connection rows',
    (tester) async {
      await pumpSettings(tester, ShellMode.mobile);

      for (final title in [
        _labels.balancer.xrayTitle,
        _labels.balancer.mihomoTitle,
        _labels.settings.hwid.title,
        _labels.settings.disableIpv6.title,
        _labels.settings.disableUdp.title,
        _labels.settings.tlsFingerprint.title,
      ]) {
        expect(
          find.text(title, skipOffstage: false),
          findsNothing,
          reason: title,
        );
      }
    },
  );
}
