// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_recording.dart';
import 'package:glitch_vpn/features/connection_info/presentation/info_toolbar.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_toolbar.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/logs_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/record_details.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../support/copy_button.dart';
import '../support/fake_vpn_service.dart';
import '../support/inspector_host.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

/// K25 as IP2 and IP3 draw it beside the table and IM3 and IM5 as the phone's
/// F6 sheet: a log, a connection on Mihomo with its rule, one on Xray-Core with
/// the engine note and the copied button, one that took a chain, and an IPv6
/// host in the sheet's title.
void main() {
  setUpAll(loadAppFonts);

  final log = VpnLog(
    at: DateTime(2026, 11, 11, 12, 47, 8, 349),
    level: VpnLogLevel.warn,
    component: 'Xray/Inbound',
    message:
        'connection reset by peer while reading the response from the remote '
        'end, the stream will be restarted on the next attempt',
  );
  final mihomo = connectionSamples[2];
  final xray = VpnConnEvent(
    engine: 'xray',
    src: mihomo.src,
    status: mihomo.status,
    network: mihomo.network,
    host: mihomo.host,
    port: mihomo.port,
    inbound: mihomo.inbound,
    outbound: 'proxy-2',
    rule: '',
    at: mihomo.at,
  );
  final chain = connectionSamples[6];
  final ipv6 = connectionSamples[1];

  final epoch = DateTime.utc(2026, 11, 26, 12);
  var now = epoch;
  setUp(() => now = epoch);

  // The advanced body under the strip and the tabs: the toolbar's 48 over the
  // 420 the table and the details column had.
  const tableFrame = Size(1124, 468);

  Future<void> pumpBeside(
    WidgetTester tester, {
    required Widget toolbar,
    required Widget table,
    required Widget details,
    ThemeVariant variant = ThemeVariant.dark,
    FakeVpnService? vpn,
    List<VpnConnEvent> events = const [],
    AppLocale locale = AppLocale.en,
  }) async {
    final service = vpn ?? FakeVpnService();
    reduceMotion(tester);
    await pumpScreen(
      tester,
      framed(
        Material(
          type: MaterialType.transparency,
          child: InfoTabBody(toolbar: toolbar, table: table, details: details),
        ),
      ),
      mode: ShellMode.desktopAdvanced,
      size: tableFrame,
      variant: variant,
      locale: locale,
      overrides: inspectorOverrides(service, clock: () => now),
      settle: false,
      // The stored servers a chain names arrive through providers, which a
      // muted ticker leaves loading.
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await startInspectorRecording(tester);
    events.forEach(service.emitConnection);
    await pumpFrames(tester);
    await precacheVisibleImages(tester, settle: false);
    await pumpFrames(tester);
  }

  final connections = {'mihomo': mihomo, 'xray': xray, 'chain': chain};

  for (final variant in goldenVariants.entries) {
    testWidgets('log details advanced ${variant.key}', (tester) async {
      await pumpBeside(
        tester,
        toolbar: const LogsToolbar(),
        table: LogsView(selected: log, onSelected: (_) {}),
        details: LogDetailsColumn(log: log, onClose: () {}),
        variant: variant.value,
        vpn: FakeVpnService()..loggedLines.add(log),
      );
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/log_details_advanced_${variant.key}.png'),
      );
    });

    for (final connection in connections.entries) {
      testWidgets('connection details ${connection.key} advanced '
          '${variant.key}', (tester) async {
        await pumpBeside(
          tester,
          toolbar: const InspectorToolbar(),
          table: InspectorView(selected: connection.value, onSelect: (_) {}),
          events: [connection.value],
          details: ConnectionDetailsColumn(
            event: connection.value,
            onClose: () {},
          ),
          variant: variant.value,
        );
        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/connection_details_${connection.key}_advanced_'
            '${variant.key}.png',
          ),
        );
      });
    }

    final sheets = <String, Future<void> Function(BuildContext, WidgetRef)>{
      'log': (context, ref) => showLogDetails(context, ref, log),
      'xray': (context, ref) => showConnectionDetails(context, ref, xray),
      'ipv6': (context, ref) => showConnectionDetails(context, ref, ipv6),
      'chain': (context, ref) => showConnectionDetails(context, ref, chain),
    };
    for (final sheet in sheets.entries) {
      testWidgets('details sheet ${sheet.key} mobile ${variant.key}', (
        tester,
      ) async {
        final host = await pumpPanelHost(
          tester,
          variant: variant.value,
          overrides: inspectorOverrides(FakeVpnService()),
        );
        await pumpFrames(tester);
        unawaited(sheet.value(host.context, host.ref));
        await tester.pumpAndSettle();
        await precacheVisibleImages(tester, settle: false);
        await tester.pump(const Duration(milliseconds: 300));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/details_sheet_${sheet.key}_mobile_${variant.key}.png',
          ),
        );
      });
    }
  }

  // IP12 and IP13: the toolbar keeps the whole body beside an open record, in
  // the longest language of the recording's buttons. The running one reads
  // 4:12 left, as IP12 does.
  final routes = [
    for (var index = 0; index < 1284; index++)
      connectionEvent(
        millisecond: index % 900,
        host: 'host-$index.example',
        outbound: index % 3 == 0 ? 'direct' : 'proxy',
      ),
  ];
  for (final variant in goldenVariants.entries) {
    for (final state in ['running', 'stopped']) {
      // Design golden: IP12 goldens/inspector_toolbar_running_details_ru_advanced
      // Design golden: IP13 goldens/inspector_toolbar_stopped_details_ru_advanced
      testWidgets('toolbar beside details $state advanced ${variant.key}', (
        tester,
      ) async {
        await pumpBeside(
          tester,
          toolbar: const InspectorToolbar(),
          table: InspectorView(selected: routes.last, onSelect: (_) {}),
          events: routes,
          details: ConnectionDetailsColumn(event: routes.last, onClose: () {}),
          variant: variant.value,
          locale: AppLocale.ru,
        );
        if (state == 'running') {
          now = epoch.add(
            InspectorRecording.duration -
                const Duration(minutes: 4, seconds: 12),
          );
          await tester.pump(const Duration(seconds: 1));
          await pumpFrames(tester);
        } else {
          await tester.tap(find.text(t.inspector.stopRecording));
          await pumpFrames(tester);
        }
        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/inspector_toolbar_${state}_details_ru_advanced_'
            '${variant.key}.png',
          ),
        );
      });
    }
  }

  testWidgets('connection details copied advanced', (tester) async {
    captureClipboard((_) {});
    await pumpBeside(
      tester,
      toolbar: const InspectorToolbar(),
      table: InspectorView(selected: xray, onSelect: (_) {}),
      events: [xray],
      details: ConnectionDetailsColumn(event: xray, onClose: () {}),
    );
    await tester.tap(find.text('Copy JSON'));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byKey(frameKey),
      matchesGoldenFile('goldens/connection_details_copied_advanced_dark.png'),
    );
    await tester.pump(GlitchButton.copiedDuration);
  });
}
