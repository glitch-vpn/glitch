// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_select.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  List<Override> overrides({EngineMode engineMode = EngineMode.auto}) => [
    preferencesProvider.overrideWith(
      (ref) => Stream.value(preferences(engineMode: engineMode)),
    ),
    settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
  ];

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    EngineMode engineMode = EngineMode.auto,
  }) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: overrides(engineMode: engineMode),
      // The screen shows its loader until the preferences stream emits, and
      // that stream rebuilds on a ticker: frames are pumped by hand instead.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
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
      (await db.select(db.appSettings).getSingle()).balancerStrategy;

  testWidgets('the simple desktop draws no strategy row', (tester) async {
    await pumpSettings(tester, ShellMode.desktopSimple);

    expect(find.text(_labels.balancer.title), findsNothing);
  });

  testWidgets('the advanced desktop stores what its select picks', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);

    await tester.tap(find.byType(GlitchSelect<String?>));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.balancer.random));
    await pumpFrames(tester);

    expect(await stored(), 'random');
  });

  testWidgets('the phone opens the list in place and stores the pick', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile);

    await scrollTo(tester, _labels.balancer.title);
    await tester.tap(find.text(_labels.balancer.title));
    await pumpFrames(tester);
    await scrollTo(tester, _labels.balancer.roundrobin);
    await tester.tap(find.text(_labels.balancer.roundrobin));
    await pumpFrames(tester);

    expect(await stored(), 'roundrobin');
  });

  testWidgets('a pinned mihomo lists mihomo’s strategies only', (tester) async {
    await pumpSettings(tester, ShellMode.mobile, engineMode: EngineMode.mihomo);

    await scrollTo(tester, _labels.balancer.title);
    await tester.tap(find.text(_labels.balancer.title));
    await pumpFrames(tester);

    await scrollTo(tester, _labels.balancer.fallback);
    expect(find.text(_labels.balancer.fallback), findsOneWidget);
    expect(find.text(_labels.balancer.random), findsNothing);
  });
}
