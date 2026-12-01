// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/tv/tv_info_main.dart';
import 'package:glitch_vpn/features/connection_info/presentation/tv/tv_info_links.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'home_harness.dart';
import 'inspector_host.dart';
import 'pump_screen.dart';
import 'tv_harness.dart';

/// K22's sample as TV31 draws it: Amsterdam 1 over xhttp, the tunnel up.
final tvConnectionInfo = ConnectionInfo(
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

VpnLog _line(int second, VpnLogLevel level, String component, String text) =>
    VpnLog(
      at: DateTime(2026, 11, 11, 12, 47, 4 + second, 349),
      level: level,
      component: component,
      message: text,
    );

/// What the core's ring holds for K23: a few lines at each level.
final tvLogLines = [
  _line(0, VpnLogLevel.info, 'proxy', 'XtlsPadding 59 1254 2'),
  _line(1, VpnLogLevel.warn, 'Xray/Inbound', 'connection reset by peer'),
  _line(2, VpnLogLevel.error, 'mihomo', 'dial tcp 192.0.2.10:443: timeout'),
  _line(3, VpnLogLevel.info, 'proxy', 'Xtls Unpadding new block, content 2848'),
  _line(4, VpnLogLevel.info, 'dns', 'lookup example.com via 1.1.1.1'),
  _line(5, VpnLogLevel.warn, 'proxy', 'retrying handshake with the server'),
  _line(6, VpnLogLevel.info, 'proxy', 'XtlsPadding 59 1254 2'),
  _line(7, VpnLogLevel.info, 'dns', 'lookup example.org via 1.1.1.1'),
  _line(8, VpnLogLevel.warn, 'Xray/Inbound', 'connection reset by peer'),
  _line(9, VpnLogLevel.info, 'proxy', 'Xtls Unpadding new block, content 2848'),
  _line(10, VpnLogLevel.info, 'dns', 'lookup example.net via 1.1.1.1'),
  _line(11, VpnLogLevel.info, 'proxy', 'connection to the server is ready'),
];

/// The television's Info at 960x540: the shell on Info with the Logs and
/// Routing Inspector rows in its lead and the connection card in main.
Future<FakeVpnService> pumpTvInfo(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  LogLevelChoice level = LogLevelChoice.info,
  ValueChanged<ShellDestination>? chosen,
  List<VpnLog>? lines,
  List<Override> extraOverrides = const [],
}) async {
  final vpn = FakeVpnService();
  await vpn.setLogLevel(level);
  vpn.loggedLines.addAll(lines ?? tvLogLines);

  await pumpHome(
    tester,
    root: tvShell(
      selected: ShellDestination.info,
      onSelected: chosen,
      lead: const TvInfoLinks(),
      body: const TvInfoMain(selection: ConnectionSelection.none),
    ),
    mode: ShellMode.television,
    variant: variant,
    overrides: [
      ...homeOverrides(
        db: inMemoryStore(),
        vpn: vpn,
        groups: homeGroups(),
        subscriptions: homeSubscriptions(),
      ),
      connectionInfoProvider(
        ConnectionSelection.none,
      ).overrideWithValue(tvConnectionInfo),
      ...extraOverrides,
    ],
  );
  return vpn;
}

/// What the core's inspector reports for TV36: an Xray-Core session, which
/// names no rule, with a connection at each outcome.
final tvConnections = <VpnConnEvent>[
  for (final (index, (host, outbound))
      in const [
        ('api.telegram.org', 'proxy-2'),
        ('2a00:1450:4001:82a::200e', 'block'),
        ('www.twitch.tv', 'proxy'),
        ('192.168.1.1', 'direct'),
        ('youtube.com', 'proxy'),
        ('cdn.example.net', 'direct'),
        ('mail.example.org', 'proxy'),
        ('ads.example.com', 'block'),
        ('github.com', 'proxy'),
        ('example.com', 'direct'),
      ].indexed)
    connectionEvent(
      millisecond: 100 + index * 61,
      engine: 'xray',
      host: host,
      outbound: outbound,
    ),
];

/// TV36's screen opened from Info, with a recording started and
/// [tvConnections] reported. The screen opens on Start recording, which stays
/// under the D-pad as Stop; [onTabs] then steps the D-pad to the tab in force.
Future<FakeVpnService> pumpTvInspector(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  ValueChanged<ShellDestination>? chosen,
  List<VpnConnEvent>? connections,
  List<Override> extraOverrides = const [],
  bool onTabs = true,
}) async {
  final vpn = await pumpTvInfo(
    tester,
    variant: variant,
    chosen: chosen,
    extraOverrides: extraOverrides,
  );
  await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
  await pressKeys(tester, [LogicalKeyboardKey.select]);
  await startInspectorRecording(tester);
  (connections ?? tvConnections).forEach(vpn.emitConnection);
  await pumpFrames(tester, frames: 3);
  if (onTabs) await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
  return vpn;
}

/// The remote's Back, and the frames the popped screen takes to leave.
Future<void> popTvRoute(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await pumpFrames(tester, frames: 3);
}
