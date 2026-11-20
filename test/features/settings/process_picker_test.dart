// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_search_field.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/data/vpn/running_processes.dart';
import 'package:glitch_vpn/features/settings/application/process_picker_controller.dart';
import 'package:glitch_vpn/features/settings/application/split_tunneling_controller.dart';

import '../../support/fixtures.dart' show routingRule;
import '../../support/process_picker_host.dart';
import '../../support/pump_screen.dart';
import '../../support/split_tunneling_host.dart';

/// Types into the picker's search and lets its debounce run out.
Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(EditableText).first, text);
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(loadAppFonts);

  group('the typed name offer', () {
    test('with no row any name is offered, a bare one with .exe', () {
      expect(typedProcessOffer('curl', const []), 'curl.exe');
      expect(typedProcessOffer(' curl.exe ', const []), 'curl.exe');
      expect(typedProcessOffer('CURL.EXE', const []), 'CURL.EXE');
    });

    test('next to matches only a name ending in .exe that no row has', () {
      expect(typedProcessOffer('curl', const ['mycurl.exe']), isNull);
      expect(typedProcessOffer('curl.exe', const ['mycurl.exe']), 'curl.exe');
      expect(typedProcessOffer('curl.exe', const ['Curl.exe']), isNull);
    });

    test('a path, a refused character or nothing is not a name', () {
      expect(typedProcessOffer('', const []), isNull);
      expect(typedProcessOffer('   ', const []), isNull);
      expect(typedProcessOffer(r'C:\tools\curl.exe', const []), isNull);
      expect(typedProcessOffer('a*b', const []), isNull);
    });
  });

  test('running processes are sorted by the shown name, ignoring case', () {
    final sorted = sortedByShownName(windowsRunningProcesses.reversed);

    expect(sorted.map(shownName), [
      'curl.exe',
      'Discord',
      'Google Chrome',
      'syncthing.exe',
    ]);
  });

  test('a held rule for a build of this app still shows, off the listing', () {
    final rows = splitTunnelingRows(
      apps: withoutOwnBuilds(const [
        PickableApp(
          value: 'glitch.exe',
          label: 'Glitch VPN',
          subtitle: null,
          iconKey: 'glitch.exe',
        ),
      ]),
      rules: [
        routingRule(1, RuleKind.process, 'glitch.exe', RuleOutcome.direct),
      ],
      kind: RuleKind.process,
      outcome: RuleOutcome.direct,
    );

    expect(rows.single.app.value, 'glitch.exe');
    expect(rows.single.placement, isA<AppPlacedHere>());
  });

  test('the names a group holds stand first on Windows, last on Android', () {
    final rules = [
      routingRule(1, RuleKind.process, 'held.exe', RuleOutcome.direct),
    ];
    final androidRules = [
      routingRule(2, RuleKind.app, 'held.app', RuleOutcome.direct),
    ];

    final windows = splitTunnelingRows(
      apps: windowsInstalledApps,
      rules: rules,
      kind: RuleKind.process,
      outcome: RuleOutcome.direct,
    );
    final android = splitTunnelingRows(
      apps: windowsInstalledApps,
      rules: androidRules,
      kind: RuleKind.app,
      outcome: RuleOutcome.direct,
    );

    expect(windows.first.app.value, 'held.exe');
    expect(windows.first.placement, isA<AppPlacedHere>());
    expect(android.last.app.value, 'held.app');
  });

  group('Windows', () {
    testWidgets(
      'the search line carries Installed and Running, Installed first',
      (tester) async {
        await openWindowsSplitTunneling(tester);

        expect(find.byType(GlitchSegmented<ProcessSource>), findsOneWidget);
        expect(find.text('Installed'), findsOneWidget);
        expect(find.text('Running'), findsOneWidget);
        expect(find.text('Telegram'), findsOneWidget);
        expect(find.text('Browse…'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'Running lists each exe with its path, read again each time it opens',
      (tester) async {
        final host = await openWindowsSplitTunneling(tester);
        expect(host.running.reads, 0);

        await tester.tap(find.text('Running'));
        await tester.pumpAndSettle();

        expect(host.running.reads, 1);
        expect(find.text('Google Chrome'), findsOneWidget);
        expect(find.text('curl.exe'), findsOneWidget);
        expect(
          find.textContaining(r'D:\Tools\curl\bin\curl.exe'),
          findsOneWidget,
        );
        expect(find.text('Telegram'), findsNothing);

        await tester.tap(find.text('Installed'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Running'));
        await tester.pumpAndSettle();

        expect(host.running.reads, 2);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'Running leaves out every build of this app',
      (tester) async {
        await openWindowsSplitTunneling(
          tester,
          processes: [
            ...windowsRunningProcesses,
            const RunningProcess(
              exeName: 'glitch.exe',
              path: r'C:\Program Files\Glitch VPN\glitch.exe',
              description: 'Glitch VPN',
            ),
            const RunningProcess(
              exeName: 'glitch_vpn.exe',
              path: r'C:\Program Files\Glitch VPN\glitch_vpn.exe',
            ),
          ],
        );

        await tester.tap(find.text('Running'));
        await tester.pumpAndSettle();

        expect(find.text('Google Chrome'), findsOneWidget);
        expect(find.text('Glitch VPN'), findsNothing);
        expect(find.text('glitch_vpn.exe'), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'a name with no row is offered last, and a tap adds it',
      (tester) async {
        final host = await openWindowsSplitTunneling(tester);

        await type(tester, 'curl');
        await tester.pumpAndSettle();

        expect(find.text('Use curl.exe'), findsOneWidget);

        final search = tester.state(find.byType(GlitchSearchField));
        await tester.tap(find.text('Use curl.exe'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 300));

        expect(host.repository.added, [
          (1, RuleKind.process, 'curl.exe', RuleOutcome.direct),
        ]);
        final field = tester.widget<EditableText>(
          find.byType(EditableText).first,
        );
        expect(field.controller.text, isEmpty);
        // Replacing the field to empty it would drop the caret.
        expect(tester.state(find.byType(GlitchSearchField)), same(search));
        expect(field.focusNode.hasFocus, isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'next to matches only an .exe name no row has is offered',
      (tester) async {
        await openWindowsSplitTunneling(tester);

        await type(tester, 'tele');
        await tester.pumpAndSettle();
        expect(find.textContaining('Use '), findsNothing);

        await type(tester, 'telegram.exe');
        await tester.pumpAndSettle();
        expect(find.textContaining('Use '), findsNothing);

        await type(tester, 'tele.exe');
        await tester.pumpAndSettle();
        expect(find.text('Use tele.exe'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'Browse adds the name of the exe the dialog returns',
      (tester) async {
        final host = await openWindowsSplitTunneling(
          tester,
          browsed: 'tool.exe',
        );

        await type(tester, 'curl');
        final search = tester.state(find.byType(GlitchSearchField));
        await tester.tap(find.text('Browse…'));
        await tester.pumpAndSettle();

        expect(host.file.asked, 1);
        expect(host.repository.added, [
          (1, RuleKind.process, 'tool.exe', RuleOutcome.direct),
        ]);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText).first)
              .controller
              .text,
          isEmpty,
        );
        // Replacing the field to empty it would drop the caret.
        expect(tester.state(find.byType(GlitchSearchField)), same(search));
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText).first)
              .focusNode
              .hasFocus,
          isTrue,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'a closed dialog adds nothing',
      (tester) async {
        final host = await openWindowsSplitTunneling(tester);

        await tester.tap(find.text('Browse…'));
        await tester.pumpAndSettle();

        expect(host.file.asked, 1);
        expect(host.repository.added, isEmpty);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'a held name the open list lacks stands first, ticked, on both tabs',
      (tester) async {
        await openWindowsSplitTunneling(tester);

        double top(String text) => tester.getTopLeft(find.text(text)).dy;
        expect(top('portable.exe'), lessThan(top('Google Chrome')));

        await tester.tap(find.text('Running'));
        await tester.pumpAndSettle();

        expect(top('portable.exe'), lessThan(top('curl.exe')));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );
  });

  group('Android', () {
    testWidgets(
      'has no tabs, no offer and no Browse',
      (tester) async {
        await openSplitTunneling(tester);

        expect(find.byType(GlitchSegmented<ProcessSource>), findsNothing);
        expect(find.text('Browse…'), findsNothing);

        await type(tester, 'curl');
        await tester.pumpAndSettle();

        expect(find.textContaining('Use '), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  });
}
