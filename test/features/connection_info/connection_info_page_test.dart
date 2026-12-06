// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/core/ui/glitch_tab_strip.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_info_page.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/logs_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/record_details.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';
import '../../support/tab_order.dart';

void main() {
  setUpAll(loadAppFonts);

  late FakeVpnService vpn;

  setUp(() => vpn = FakeVpnService());

  Future<void> pumpPage(WidgetTester tester, ShellMode mode) => pumpScreen(
    tester,
    const ConnectionInfoPage(),
    mode: mode,
    overrides: [
      ...inspectorOverrides(vpn),
      connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
        const ConnectionInfo(
          phase: ConnectionPhase.disconnected,
          node: null,
          stats: null,
          ipv4: AddressUnavailable(AddressPhrase.pending),
          ipv6: AddressUnavailable(AddressPhrase.pending),
        ),
      ),
    ],
    settle: false,
    tickersEnabled: true,
  );

  testWidgets('leaving the inspector tab leaves a recording running', (
    tester,
  ) async {
    await pumpPage(tester, ShellMode.desktopAdvanced);
    await pumpFrames(tester);
    expect(vpn.inspectorSwitches, isEmpty);

    await tester.tap(find.text('Routing Inspector'));
    await pumpFrames(tester);
    expect(vpn.inspectorSwitches, isEmpty);
    await startInspectorRecording(tester);
    expect(vpn.inspectorSwitches, [true]);

    await tester.tap(find.text('Logs'));
    await pumpFrames(tester);
    expect(vpn.inspectorSwitches, [true]);
  });

  testWidgets(
    'the phone\'s inspector keeps recording once its screen is left',
    (tester) async {
      await pumpPage(tester, ShellMode.mobile);
      await pumpFrames(tester);

      // The Info screen shows the connection card and the two entries.
      expect(find.text('Connection info'), findsOneWidget);
      expect(find.text('Logs'), findsOneWidget);

      await tester.tap(find.text('Routing Inspector'));
      await pumpFrames(tester);
      await startInspectorRecording(tester);
      expect(vpn.inspectorSwitches, [true]);

      await tester.tap(find.byIcon(const AppIcons().collapse));
      await pumpFrames(tester);
      expect(vpn.inspectorSwitches, [true]);
      expect(find.text('Connection info'), findsOneWidget);
    },
  );

  testWidgets('a tapped record opens its details beside the table', (
    tester,
  ) async {
    await pumpPage(tester, ShellMode.desktopAdvanced);
    await pumpFrames(tester);
    await tester.tap(find.text('Routing Inspector'));
    await pumpFrames(tester);
    await startInspectorRecording(tester);

    vpn.emitConnection(connectionSamples[2]);
    await pumpFrames(tester);
    await tester.tap(find.text('netflix.com:443'));
    await pumpFrames(tester);
    expect(find.text('Copy JSON'), findsOneWidget);

    // Leaving the tab drops the open record.
    await tester.tap(find.text('Logs'));
    await pumpFrames(tester);
    expect(find.text('Copy JSON'), findsNothing);
  });

  testWidgets(
    'the simple window leaves source and inbound to the drawer a record opens in',
    (tester) async {
      await pumpPage(tester, ShellMode.desktopSimple);
      await pumpFrames(tester);
      await tester.tap(find.text('Routing Inspector'));
      await pumpFrames(tester);
      await startInspectorRecording(tester);

      vpn.emitConnection(connectionSamples[2]);
      await pumpFrames(tester);
      expect(find.text('SOURCE'), findsNothing);
      expect(find.text('INBOUND'), findsNothing);

      await tester.tap(find.text('netflix.com:443'));
      await pumpFrames(tester);
      expect(find.text('Copy JSON'), findsOneWidget);
      expect(find.byType(GlitchDrawer), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFrames(tester);
      expect(find.text('Copy JSON'), findsNothing);
    },
  );

  testWidgets('the advanced window keeps its details column', (tester) async {
    await pumpPage(tester, ShellMode.desktopAdvanced);
    await pumpFrames(tester);
    await tester.tap(find.text('Routing Inspector'));
    await pumpFrames(tester);
    await startInspectorRecording(tester);

    vpn.emitConnection(connectionSamples[2]);
    await pumpFrames(tester);
    expect(find.text('SOURCE'), findsOneWidget);
    await tester.tap(find.text('netflix.com:443'));
    await pumpFrames(tester);
    expect(find.byType(GlitchDrawer), findsNothing);
  });

  final firstLog = VpnLog(
    at: DateTime.utc(2026, 11, 11, 12, 47, 4),
    level: VpnLogLevel.info,
    component: 'proxy',
    message: 'connection established',
  );
  final secondLog = VpnLog(
    at: DateTime.utc(2026, 11, 11, 12, 47, 5),
    level: VpnLogLevel.warn,
    component: 'dns',
    message: 'lookup timed out',
  );

  // The golden shows the open drawer, not what each dismissal clears.
  testWidgets('Simple Logs keeps the table full width under its drawer', (
    tester,
  ) async {
    vpn.loggedLines.addAll([firstLog, secondLog]);
    await pumpPage(tester, ShellMode.desktopSimple);
    await pumpFrames(tester);

    final table = find.byType(LogsView);
    final tableSize = tester.getSize(table);
    final row = find.widgetWithText(LogRow, firstLog.message);
    final drawer = find.byType(GlitchDrawer);

    Future<void> openLog() async {
      await tester.tap(row);
      await pumpFrames(tester);
      expect(drawer, findsOneWidget);
      expect(find.byType(LogDetailsColumn), findsNothing);
      expect(tester.getSize(table), tableSize);
      expect(tester.widget<LogRow>(row).selected, isTrue);
      expect(
        find.descendant(of: drawer, matching: find.text(firstLog.message)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: drawer, matching: find.text('Copy JSON')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }

    Future<void> expectLogClosed() async {
      await pumpFrames(tester);
      expect(drawer, findsNothing);
      expect(tester.widget<LogRow>(row).selected, isFalse);
    }

    await openLog();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await expectLogClosed();

    await openLog();
    await tester.tap(
      find.descendant(
        of: drawer,
        matching: find.byIcon(const AppIcons().close),
      ),
    );
    await expectLogClosed();

    await openLog();
    await tester.tapAt(tester.getTopLeft(table) + const Offset(8, 8));
    await expectLogClosed();
  });

  testWidgets('Table Logs lets another row replace the open details', (
    tester,
  ) async {
    vpn.loggedLines.addAll([firstLog, secondLog]);
    await pumpPage(tester, ShellMode.desktopAdvanced);
    await pumpFrames(tester);

    final details = find.byType(LogDetailsColumn);
    for (final log in [firstLog, secondLog]) {
      final row = find.widgetWithText(LogRow, log.message);
      await tester.tap(row);
      await pumpFrames(tester);
      expect(find.byType(GlitchDrawer), findsNothing);
      expect(tester.widget<LogDetailsColumn>(details).log, same(log));
      expect(tester.widget<LogRow>(row).selected, isTrue);
    }
  });

  testWidgets('Logs opens on the newest line and follows it at the end', (
    tester,
  ) async {
    for (var i = 0; i < 200; i++) {
      vpn.loggedLines.add(
        VpnLog(
          at: DateTime.utc(2026, 11, 11, 12, 47, 4),
          level: VpnLogLevel.info,
          component: 'proxy',
          message: 'line $i',
        ),
      );
    }
    await pumpPage(tester, ShellMode.mobile);
    await pumpFrames(tester);
    await tester.tap(find.text('Logs'));
    await pumpFrames(tester);

    expect(find.text('line 199'), findsOneWidget);
    expect(find.text('line 0'), findsNothing);

    vpn.emitLog(
      VpnLog(
        at: DateTime.utc(2026, 11, 11, 12, 47, 5),
        level: VpnLogLevel.info,
        component: 'proxy',
        message: 'line 200',
      ),
    );
    await pumpFrames(tester);
    expect(find.text('line 200'), findsOneWidget);
  });

  testWidgets('Tab finishes the inspector table before its open record', (
    tester,
  ) async {
    await pumpPage(tester, ShellMode.desktopAdvanced);
    await pumpFrames(tester);
    await tester.tap(find.text('Routing Inspector'));
    await pumpFrames(tester);
    await startInspectorRecording(tester);
    vpn.emitConnection(connectionSamples[2]);
    vpn.emitConnection(connectionSamples[1]);
    await pumpFrames(tester);
    await tester.tap(find.text('netflix.com:443'));
    await pumpFrames(tester);
    expect(find.text('Copy JSON'), findsOneWidget);

    final owners = [
      for (final stop in await tabRound(tester))
        stop.elementOf<GlitchTabStrip>() != null
            ? 'tabs'
            : stop.elementOf<InspectorView>() != null
            ? 'table'
            : stop.elementOf<ConnectionDetailsColumn>() != null
            ? 'record'
            : 'other',
    ];

    expect(owners.toSet(), containsAll(['tabs', 'table', 'record']));
    expectEachOwnerFinished(owners);
  });
}
