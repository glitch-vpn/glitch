// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/settings/application/app_picker_controller.dart';
import 'package:glitch/features/settings/application/split_tunneling_controller.dart';
import 'package:glitch/data/vpn/installed_apps_source.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fixed_app_picker.dart';
import '../../support/fixtures.dart' show routingRule;
import '../../support/pump_screen.dart';
import '../../support/split_tunneling_host.dart';

void main() {
  setUpAll(loadAppFonts);

  group('rows', () {
    final rules = [
      routingRule(1, RuleKind.app, 'a', RuleOutcome.direct),
      routingRule(2, RuleKind.app, 'b', RuleOutcome.proxy),
      routingRule(3, RuleKind.app, 'typed.name', RuleOutcome.direct),
      routingRule(4, RuleKind.process, 'c.exe', RuleOutcome.direct),
    ];
    const apps = [
      PickableApp(value: 'a', label: 'A', subtitle: 'a', iconKey: 'a'),
      PickableApp(value: 'b', label: 'B', subtitle: 'b', iconKey: 'b'),
      PickableApp(value: 'c', label: 'C', subtitle: 'c', iconKey: 'c'),
    ];

    test('a rule of the same outcome ticks, the other outcome conflicts', () {
      final rows = splitTunnelingRows(
        apps: apps,
        rules: rules,
        kind: RuleKind.app,
        outcome: RuleOutcome.direct,
      );

      expect(rows[0].placement, isA<AppPlacedHere>());
      expect(
        (rows[1].placement as AppPlacedElsewhere).outcome,
        RuleOutcome.proxy,
      );
      expect(rows[2].placement, isA<AppUnplaced>());
    });

    test('a value the listing lacks is folded in, a process rule is not', () {
      final rows = splitTunnelingRows(
        apps: apps,
        rules: rules,
        kind: RuleKind.app,
        outcome: RuleOutcome.direct,
      );

      expect(rows.map((row) => row.app.value), ['a', 'b', 'c', 'typed.name']);
      expect(rows.last.placement, isA<AppPlacedHere>());
    });

    test('a folded value follows the search', () {
      final rows = splitTunnelingRows(
        apps: const [],
        rules: rules,
        kind: RuleKind.app,
        outcome: RuleOutcome.direct,
        query: 'zzz',
      );

      expect(rows, isEmpty);
    });
  });

  testWidgets('opens on Through VPN where only the chosen goes through', (
    tester,
  ) async {
    final repository = await openSplitTunneling(
      tester,
      routingMode: CatchAll.directAll,
    );
    expect(find.text('Moves from Bypass VPN'), findsWidgets);

    await tester.tap(find.text('YouTube'));
    await tester.pumpAndSettle();

    expect(repository.added, [
      (1, RuleKind.app, 'com.google.android.youtube', RuleOutcome.proxy),
    ]);
  });

  for (final (mode, held) in [
    (CatchAll.proxyAll, 'Moves from Through VPN'),
    (CatchAll.directAll, 'Moves from Bypass VPN'),
  ]) {
    testWidgets('a group opens it on the list that acts in ${mode.name}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(advancedRoutingPage()),
        mode: ShellMode.desktopAdvanced,
        overrides: [
          ...advancedRoutingOverrides(
            repository: recordingRuleRepository(),
            state: splitTunnelingState(),
            catchAll: mode,
          ),
          appPickerControllerProvider.overrideWith(
            () => FixedAppPicker(splitTunnelingApps),
          ),
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester, frames: 12);
      await tapText(tester, 'Split tunneling');

      expect(find.text(held), findsWidgets);
    });
  }

  group('taps', () {
    Future<SplitTunnelingRepository> open(WidgetTester tester) =>
        openSplitTunneling(tester);

    testWidgets('an app with no rule gets one with the chosen outcome', (
      tester,
    ) async {
      final repository = await open(tester);

      await tester.tap(find.text('YouTube'));
      await tester.pumpAndSettle();

      expect(repository.added, [
        (1, RuleKind.app, 'com.google.android.youtube', RuleOutcome.direct),
      ]);
    });

    testWidgets('a ticked app loses its rule', (tester) async {
      final repository = await open(tester);

      await tester.tap(find.text('Google Chrome'));
      await tester.pumpAndSettle();

      expect(repository.deleted, [1]);
    });

    testWidgets('an app held by the other list moves, with its line drawn', (
      tester,
    ) async {
      final repository = await open(tester);

      expect(find.text('Moves from Through VPN'), findsOneWidget);

      await tester.tap(find.text('Telegram'));
      await tester.pumpAndSettle();

      expect(repository.moved, [(2, RuleOutcome.direct)]);
      expect(repository.deleted, isEmpty);
    });

    testWidgets('a hand-typed rule the listing lacks is a row', (tester) async {
      final repository = await open(tester);

      await tester.tap(find.text('com.example.typed'));
      await tester.pumpAndSettle();

      expect(repository.deleted, [3]);
    });
  });
}
