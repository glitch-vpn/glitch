// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/bottom_bar.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_controller.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_recording.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart'
    show PhoneInspectorScreen;
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/inspector_host.dart';
import '../support/inspector_tab.dart';
import '../support/pump_screen.dart';

/// K24 as IP3 draws it on the advanced Info tab and IM4 and IM5 on the phone:
/// an empty list, a row of each outcome (the proxy, direct, block, a named
/// server, a group, a chain of two and of three, a server that is gone), the
/// list on Xray-Core with no RULE column, a search and an open connection, the
/// proxy tab (IP6, IM8) and a tab with nothing under it. Both shells draw
/// the recording's four states, IM10 to IM13 and IP8 to IP11. The dot stands
/// still, as under reduced motion, so an image does not depend on the frame it
/// was taken at.
/// The simple shell has no Info screen.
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

  final epoch = DateTime.utc(2026, 11, 26, 12);

  for (final shell in shells.entries) {
    for (final variant in goldenVariants.entries) {
      var now = epoch;

      Future<FakeVpnService> pump(
        WidgetTester tester, {
        List<VpnConnEvent> events = const [],
        VpnConnEvent? selected,
        bool recording = true,
      }) async {
        final vpn = FakeVpnService();
        now = epoch;
        reduceMotion(tester);
        await pumpScreen(
          tester,
          framed(
            shell.value == ShellMode.mobile
                ? PhoneInspectorScreen(
                  onBack: () {},
                  onSelect: (_) {},
                  selected: selected,
                  bottomInset: GlitchBottomBar.clearance,
                )
                : InspectorTab(selected: selected),
          ),
          mode: shell.value,
          variant: variant.value,
          overrides: [...inspectorOverrides(vpn, clock: () => now)],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        if (recording) await startInspectorRecording(tester);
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

      testWidgets('empty while recording $suffix', (tester) async {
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

      Future<void> countDownTo(WidgetTester tester, Duration left) async {
        now = epoch.add(InspectorRecording.duration - left);
        await tester.pump(const Duration(seconds: 1));
        await pumpFrames(tester);
      }

      List<VpnConnEvent> routes(int count) => [
        for (var index = 0; index < count; index++)
          connectionSamples[index % connectionSamples.length],
      ];

      // IM10, IP8.
      // Design golden: IM10 goldens/inspector_idle_mobile
      // Design golden: IP8 goldens/inspector_idle_advanced
      testWidgets('before the first recording $suffix', (tester) async {
        await pump(tester, recording: false);
        await expectGolden(tester, 'idle');
      });

      // IM11, IP9.
      // Design golden: IM11 goldens/inspector_recording_mobile
      // Design golden: IP9 goldens/inspector_recording_advanced
      testWidgets('a recording just started $suffix', (tester) async {
        await pump(tester, events: connectionSamples.take(4).toList());
        await countDownTo(tester, const Duration(minutes: 4, seconds: 48));
        await expectGolden(tester, 'recording');
      });

      // IM12, IP10: 1,284 routes, stopped, the view at the end.
      // Design golden: IM12 goldens/inspector_stopped_mobile
      // Design golden: IP10 goldens/inspector_stopped_advanced
      testWidgets('a stopped buffer $suffix', (tester) async {
        await pump(tester, events: routes(1284));
        await tester.tap(find.text('Stop'));
        await pumpFrames(tester);
        await precacheVisibleImages(tester, settle: false);
        await pumpFrames(tester);
        await expectGolden(tester, 'stopped');
      });

      // IM13, IP11: back in the app, the list filled by other apps, at its
      // end. The two frames read different moments of the clock.
      // Design golden: IM13 goldens/inspector_background_mobile
      // Design golden: IP11 goldens/inspector_background_advanced
      testWidgets('back during a recording $suffix', (tester) async {
        await pump(tester, events: routes(60));
        await countDownTo(
          tester,
          shell.value == ShellMode.mobile
              ? const Duration(minutes: 2, seconds: 31)
              : const Duration(minutes: 1, seconds: 12),
        );
        await precacheVisibleImages(tester, settle: false);
        await pumpFrames(tester);
        await expectGolden(tester, 'background');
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
