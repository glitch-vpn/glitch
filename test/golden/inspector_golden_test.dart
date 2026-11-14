// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_controller.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/inspector_host.dart';
import '../support/pump_screen.dart';

/// K24 as IP3 draws it on the advanced Info tab and IM4 and IM5 on the phone:
/// an empty list, a row of each outcome (the proxy, direct, block, a named
/// server, a group, a chain of two and of three, a server that is gone), the
/// list on Xray-Core with no RULE column, a held stream, a search and an open
/// connection, the proxy tab (IP6, IM8) and a tab with nothing under it. The
/// simple shell has no Info screen.
void main() {
  setUpAll(loadAppFonts);

  const shells = {
    'advanced': ShellMode.desktopAdvanced,
    'mobile': ShellMode.mobile,
  };

  VpnConnEvent withoutRule(VpnConnEvent event) => VpnConnEvent(
    engine: 'xray',
    src: event.src,
    status: event.status,
    network: event.network,
    host: event.host,
    port: event.port,
    inbound: event.inbound,
    outbound: event.outbound,
    rule: '',
    at: event.at,
  );

  for (final shell in shells.entries) {
    for (final variant in goldenVariants.entries) {
      Future<FakeVpnService> pump(
        WidgetTester tester, {
        List<VpnConnEvent> events = const [],
        VpnConnEvent? selected,
      }) async {
        final vpn = FakeVpnService();
        await pumpScreen(
          tester,
          framed(
            shell.value == ShellMode.mobile
                ? PhoneInspectorScreen(
                  onBack: () {},
                  onSelect: (_) {},
                  selected: selected,
                )
                : InspectorView(onSelect: (_) {}, selected: selected),
          ),
          mode: shell.value,
          variant: variant.value,
          overrides: inspectorOverrides(vpn),
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        for (final event in events) {
          vpn.emitConnection(event);
        }
        await pumpFrames(tester);
        // The rows that name a server carry its flag, which decodes off the
        // frame clock.
        await precacheVisibleImages(tester, settle: false);
        await pumpFrames(tester);
        return vpn;
      }

      Future<void> expectGolden(WidgetTester tester, String state) =>
          expectLater(
            find.byKey(frameKey),
            matchesGoldenFile(
              'goldens/inspector_${state}_${shell.key}_${variant.key}.png',
            ),
          );

      final suffix = '${shell.key} ${variant.key}';

      testWidgets('empty $suffix', (tester) async {
        await pump(tester);
        await expectGolden(tester, 'empty');
      });

      testWidgets('rows on Mihomo $suffix', (tester) async {
        await pump(tester, events: connectionSamples);
        await expectGolden(tester, 'rows');
      });

      testWidgets('rows on Xray-Core $suffix', (tester) async {
        await pump(tester, events: connectionSamples.map(withoutRule).toList());
        await expectGolden(tester, 'rows_xray');
      });

      testWidgets('paused $suffix', (tester) async {
        await pump(tester, events: connectionSamples);
        await tester.tap(find.bySemanticsLabel('Pause'));
        await pumpFrames(tester);
        await expectGolden(tester, 'paused');
      });

      testWidgets('searching $suffix', (tester) async {
        await pump(tester, events: connectionSamples);
        await tester.enterText(find.byType(EditableText), 'example');
        await pumpFrames(tester);
        await expectGolden(tester, 'searching');
      });

      testWidgets('proxy tab $suffix', (tester) async {
        await pump(tester, events: connectionSamples);
        await tester.tap(
          find.descendant(
            of: find.byType(GlitchSegmented<InspectorFilter>),
            matching: find.text('proxy'),
          ),
        );
        await pumpFrames(tester);
        await precacheVisibleImages(tester, settle: false);
        await pumpFrames(tester);
        await expectGolden(tester, 'proxy_tab');
      });

      testWidgets('a tab with nothing under it $suffix', (tester) async {
        await pump(tester, events: [connectionSamples[0]]);
        await tester.tap(
          find.descendant(
            of: find.byType(GlitchSegmented<InspectorFilter>),
            matching: find.text('reject'),
          ),
        );
        await pumpFrames(tester);
        await expectGolden(tester, 'tab_empty');
      });

      testWidgets('a connection open $suffix', (tester) async {
        await pump(
          tester,
          events: connectionSamples,
          selected: connectionSamples[2],
        );
        await expectGolden(tester, 'selected');
      });
    }
  }
}
