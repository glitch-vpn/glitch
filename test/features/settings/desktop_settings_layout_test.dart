// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart' show Rect, SizedBox;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/settings_column.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_metrics.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_settings_group.dart';
import 'package:glitch_vpn/core/ui/glitch_tab_strip.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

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

    expect(group.left, strip.left + metrics(tester).spacingLg);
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
}
