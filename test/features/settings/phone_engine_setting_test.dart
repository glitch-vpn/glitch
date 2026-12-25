// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/features/settings/presentation/rule_labels.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/core/ui/standard_choice_row.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/held_routing.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();
final _auto = _labels.serverSelection.auto.title;
final _xray = engineName(VpnEngine.xray);
final _mihomo = engineName(VpnEngine.mihomo);

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    bool advanced = true,
    EngineMode engineMode = EngineMode.auto,
    Set<VpnEngine> linked = const {VpnEngine.xray, VpnEngine.mihomo},
    FakeVpnService? vpn,
    ReconnectsAsked? asks,
  }) async {
    final List<Override> overrides = [
      // A drift stream outlives the tree; the section it feeds is not under test.
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(
          preferences(engineMode: engineMode, desktopAdvanced: advanced),
        ),
      ),
      appDatabaseProvider.overrideWithValue(db),
      availableEnginesProvider.overrideWith((ref) async => linked),
      if (vpn != null) vpnServiceProvider.overrideWithValue(vpn),
      ...?asks?.overrides,
    ];
    await pumpScreen(
      tester,
      const HeldRoutingListener(child: SettingsScreen()),
      mode: mode,
      overrides: overrides,
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester);
  }

  final engineRow = find.text(_labels.settings.engine.title);

  Finder choice(String label) => find.descendant(
    of: find.byType(StandardChoiceRow),
    matching: find.text(label),
  );

  Future<void> openSheet(WidgetTester tester) async {
    await scrollTo(tester, engineRow);
    await tester.tap(engineRow);
    await pumpFrames(tester);
  }

  Future<EngineMode> stored() async =>
      (await db.select(db.appSettings).getSingle()).engineMode;

  testWidgets('a pick takes hold once its sheet closes, while a session '
      'is up', (tester) async {
    final vpn = FakeVpnService()..emit(VpnStatus.connected);
    final asks = ReconnectsAsked();
    await pumpSettings(tester, ShellMode.mobile, vpn: vpn, asks: asks);
    await openSheet(tester);

    await tester.tap(choice(_mihomo));
    await pumpFrames(tester);

    expect(asks.count, 1);
  });

  testWidgets('the phone draws the Engine row in Advanced, valued Auto', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile);
    await scrollTo(tester, engineRow);

    expect(engineRow, findsOneWidget);
    expect(find.text(_auto), findsOneWidget);
  });

  testWidgets('the phone in Standard draws no Engine row', (tester) async {
    await pumpSettings(tester, ShellMode.mobile, advanced: false);

    expect(engineRow, findsNothing);
  });

  testWidgets('the row names the pinned engine', (tester) async {
    await pumpSettings(tester, ShellMode.mobile, engineMode: EngineMode.mihomo);
    await scrollTo(tester, engineRow);

    expect(
      find.descendant(
        of: find.ancestor(
          of: engineRow,
          matching: find.byType(GlitchSettingsGroup),
        ),
        matching: find.text(_mihomo),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the sheet offers Auto and both engines, and stores a pick', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile);
    await openSheet(tester);

    expect(find.byType(StandardChoiceRow), findsNWidgets(3));
    expect(choice(_auto), findsOneWidget);
    expect(choice(_xray), findsOneWidget);
    expect(choice(_mihomo), findsOneWidget);

    await tester.tap(choice(_mihomo));
    await pumpFrames(tester);

    expect(await stored(), EngineMode.mihomo);
    expect(find.byType(StandardChoiceRow), findsNothing);
  });

  testWidgets('choosing the current engine writes nothing and closes', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile, engineMode: EngineMode.xray);
    await openSheet(tester);
    await tester.tap(choice(_xray));
    await pumpFrames(tester);

    expect(find.byType(StandardChoiceRow), findsNothing);
    expect(await stored(), isNot(EngineMode.xray));
  });

  testWidgets('an engine the build does not link is dimmed and inert', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      ShellMode.mobile,
      linked: const {VpnEngine.xray},
    );
    await openSheet(tester);

    expect(find.text(_labels.settings.engine.unavailable), findsOneWidget);
    await tester.tap(choice(_mihomo));
    await pumpFrames(tester);

    expect(find.byType(StandardChoiceRow), findsNWidgets(3));
    expect(await stored(), EngineMode.auto);
  });

  testWidgets('both strategy rows stand under Auto', (tester) async {
    await pumpSettings(tester, ShellMode.mobile);
    await scrollTo(tester, engineRow);

    expect(find.text(_labels.balancer.xrayTitle), findsOneWidget);
    expect(find.text(_labels.balancer.mihomoTitle), findsOneWidget);
  });

  testWidgets('a pinned engine leaves only its own strategy row', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile, engineMode: EngineMode.mihomo);
    await scrollTo(tester, engineRow);

    expect(find.text(_labels.balancer.xrayTitle), findsNothing);
    expect(find.text(_labels.balancer.mihomoTitle), findsOneWidget);
  });

  testWidgets('the strategy rows sit between Engine and the fingerprint', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile);
    await scrollTo(tester, find.text(_labels.settings.tlsFingerprint.title));

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(
      top(_labels.settings.engine.title),
      lessThan(top(_labels.balancer.xrayTitle)),
    );
    expect(
      top(_labels.balancer.mihomoTitle),
      lessThan(top(_labels.settings.tlsFingerprint.title)),
    );
  });

  testWidgets('every row of the connection block is divided from the next', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.mobile);
    await scrollTo(tester, find.text(_labels.settings.tlsFingerprint.title));

    final group = find.ancestor(
      of: engineRow,
      matching: find.byType(GlitchSettingsGroup),
    );
    final rows = find.descendant(
      of: group,
      matching: find.byType(GlitchSettingsRow),
    );
    final border = GlitchColors.of(ThemeVariant.dark).border;
    final dividers = find.descendant(
      of: group,
      matching: find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == border,
      ),
    );

    expect(
      tester.widgetList(dividers).length,
      tester.widgetList(rows).length - 1,
    );
  });
}
