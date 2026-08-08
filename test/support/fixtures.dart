// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';

final manualProvider = ConfigProvider(
  id: 1,
  name: manualProviderDefaultName,
  kind: ProviderKind.manual,
  pinned: false,
  sortIndex: 0,
  deletable: false,
);

SavedServer savedServer(
  int id,
  String name, {
  ServerProtocol protocol = ServerProtocol.vless,
  String? countryCode,
  int providerId = 1,
  bool pendingRemoval = false,
}) => SavedServer(
  id: id,
  providerId: providerId,
  rawLink: '${protocol.label}://uuid@$name.example.com:443#$name',
  protocol: protocol,
  name: name,
  host: '$name.example.com',
  port: 443,
  countryCode: countryCode,
  sortIndex: id,
  addedAt: DateTime.utc(2026),
  pendingRemoval: pendingRemoval,
);

/// One entry of the pool as the core names it. [host] defaults to the one
/// [savedServer] gives the row of the same name, so the two match.
VpnServerInfo liveServer(
  String name, {
  String protocol = 'vless',
  String? host,
  int port = 443,
  int index = 0,
}) => VpnServerInfo(
  index: index,
  name: name,
  host: host ?? '$name.example.com',
  port: port,
  protocol: protocol,
);

/// What the core pushes about the pool it was handed. [selected] is null for a
/// strategy that dispatches per connection.
VpnServerSelection reportedPool({
  required List<VpnServerInfo> servers,
  VpnServerInfo? selected,
  String engine = 'xray',
  String strategy = '',
}) => VpnServerSelection(
  engine: engine,
  strategy: strategy,
  total: servers.length,
  selected: selected,
  servers: servers,
  at: DateTime.utc(2026),
);
