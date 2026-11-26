// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_info_page.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/inspector_host.dart';
import '../support/pump_screen.dart';

/// The Info destination as IP1–IP3 draw it on the advanced desktop (the strip
/// and the tabs over the logs, a log open, the inspector with a connection
/// open) and IM1 on the phone (the connection card and the two entries), and
/// IM14, the entries while a recording runs. The recording's dot stands still,
/// as under reduced motion.
void main() {
  setUpAll(loadAppFonts);

  final info = ConnectionInfo(
    phase: ConnectionPhase.connected,
    node: LiveNode(
      name: 'Amsterdam 1',
      countryCode: 'nl',
      protocol: ServerProtocol.vless,
      rawLink: 'vless://uuid@fasgot.example.com:443',
      transport: 'xhttp',
      provider: subscriptionProvider(2, 'Glitch VPN'),
    ),
    stats: VpnStats.now(4404019, 439398, 23 * 60000 + 58000),
    ipv4: const AddressReported('198.51.100.43'),
    ipv6: const AddressReported('2001:db8:381:76cb::'),
  );

  VpnLog line(int second, VpnLogLevel level, String component, String text) =>
      VpnLog(
        at: DateTime(2026, 11, 11, 12, 47, 4 + second, 349),
        level: level,
        component: component,
        message: text,
      );

  final lines = [
    line(0, VpnLogLevel.info, 'proxy', 'XtlsPadding 59 1254 2'),
    line(1, VpnLogLevel.warn, 'Xray/Inbound', 'connection reset by peer'),
    line(
      2,
      VpnLogLevel.error,
      'mihomo',
      'dial tcp 192.0.2.10:443: i/o timeout',
    ),
    line(
      3,
      VpnLogLevel.info,
      'proxy',
      'Xtls Unpadding new block, content 2848',
    ),
  ];

  // The advanced body under the window header, beside the rail.
  const advancedBody = Size(1124, 690);

  final epoch = DateTime.utc(2026, 11, 26, 12);
  var now = epoch;

  Future<FakeVpnService> pumpPage(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant,
  ) async {
    final vpn = FakeVpnService()..loggedLines.addAll(lines);
    now = epoch;
    reduceMotion(tester);
    await pumpScreen(
      tester,
      framed(
        const Material(
          type: MaterialType.transparency,
          child: ConnectionInfoPage(),
        ),
      ),
      mode: mode,
      size: mode == ShellMode.mobile ? null : advancedBody,
      variant: variant,
      overrides: [
        ...inspectorOverrides(vpn, clock: () => now),
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(info),
      ],
      settle: false,
      // The tabs and the open record are widget state, which a tap drives.
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await precacheVisibleImages(tester, settle: false);
    await pumpFrames(tester);
    return vpn;
  }

  for (final variant in goldenVariants.entries) {
    // Design golden: IM1 goldens/info_mobile
    testWidgets('info phone ${variant.key}', (tester) async {
      await pumpPage(tester, ShellMode.mobile, variant.value);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_mobile_${variant.key}.png'),
      );
    });

    // IM14.
    // Design golden: IM14 goldens/info_recording_mobile
    testWidgets('info phone recording ${variant.key}', (tester) async {
      await pumpPage(tester, ShellMode.mobile, variant.value);
      await startInspectorRecording(tester);
      now = epoch.add(const Duration(minutes: 2, seconds: 29));
      await tester.pump(const Duration(seconds: 1));
      await pumpFrames(tester);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_recording_mobile_${variant.key}.png'),
      );
    });

    // Design golden: IP1 goldens/info_logs_advanced
    testWidgets('info logs advanced ${variant.key}', (tester) async {
      await pumpPage(tester, ShellMode.desktopAdvanced, variant.value);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_logs_advanced_${variant.key}.png'),
      );
    });

    // Design golden: IP2 goldens/info_log_open_advanced
    testWidgets('info log open advanced ${variant.key}', (tester) async {
      await pumpPage(tester, ShellMode.desktopAdvanced, variant.value);
      await tester.tap(find.text('connection reset by peer'));
      await pumpFrames(tester);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_log_open_advanced_${variant.key}.png'),
      );
    });

    // Design golden: IP3 goldens/info_inspector_open_advanced
    testWidgets('info inspector open advanced ${variant.key}', (tester) async {
      final vpn = await pumpPage(
        tester,
        ShellMode.desktopAdvanced,
        variant.value,
      );
      await tester.tap(find.text('Routing Inspector'));
      await pumpFrames(tester);
      await startInspectorRecording(tester);
      for (final event in connectionSamples.take(4)) {
        vpn.emitConnection(event);
      }
      await pumpFrames(tester);
      await precacheVisibleImages(tester, settle: false);
      await pumpFrames(tester);
      await tester.tap(find.text('netflix.com:443'));
      await pumpFrames(tester);
      await precacheVisibleImages(tester, settle: false);
      await pumpFrames(tester);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/info_inspector_open_advanced_${variant.key}.png',
        ),
      );
    });
  }
}
