// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import 'fixtures.dart';

/// K22's sample: a VLESS server over XHTTP and TLS with the tunnel up.
ConnectionInfo connectedInfo({
  String name = 'Amsterdam 1',
  String host = 'amsterdam1.example.net',
}) => ConnectionInfo(
  phase: ConnectionPhase.connected,
  node: LiveNode(
    name: name,
    countryCode: 'nl',
    protocol: ServerProtocol.vless,
    rawLink: 'vless://uuid@$host:443?security=tls&type=xhttp',
    transport: 'xhttp',
    provider: subscriptionProvider(2, 'Example VPN'),
  ),
  stats: VpnStats.now(4404019, 439398, 23 * 60000 + 58000),
  ipv4: const AddressReported('198.51.100.43'),
  ipv6: const AddressReported('2001:db8:381:76cb::'),
);

/// The session on a server whose link turns the certificate check off.
ConnectionInfo connectedUnverifiedInfo() {
  final info = connectedInfo();
  return ConnectionInfo(
    phase: info.phase,
    node: const LiveNode(
      name: 'Helsinki 2',
      countryCode: 'fi',
      protocol: ServerProtocol.hysteria2,
      rawLink: 'hysteria2://fake@203.0.113.60:8443?insecure=1',
    ),
    stats: info.stats,
    ipv4: info.ipv4,
    ipv6: info.ipv6,
  );
}

/// A core log line [second] seconds into the sample's minute.
VpnLog sampleLogLine(
  int second,
  VpnLogLevel level,
  String component,
  String text,
) => VpnLog(
  at: DateTime(2026, 11, 11, 12, 47, 4 + second, 349),
  level: level,
  component: component,
  message: text,
);

/// The four lines K23's sample shows.
final sampleLogs = [
  sampleLogLine(0, VpnLogLevel.info, 'proxy', 'XtlsPadding 59 1254 2'),
  sampleLogLine(
    1,
    VpnLogLevel.warn,
    'Xray/Inbound',
    'connection reset by peer',
  ),
  sampleLogLine(
    2,
    VpnLogLevel.error,
    'mihomo',
    'dial tcp 192.0.2.10:443: i/o timeout',
  ),
  sampleLogLine(
    3,
    VpnLogLevel.info,
    'proxy',
    'Xtls Unpadding new block, content 2848',
  ),
];
