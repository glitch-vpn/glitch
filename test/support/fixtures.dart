// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';

final manualProvider = ConfigProvider(
  id: 1,
  name: manualProviderDefaultName,
  kind: ProviderKind.manual,
  pinned: false,
  sortIndex: 0,
  deletable: false,
);

/// A link that parses, for a subscription body that needs one good entry.
const oneServerLink = 'vless://uuid@one.example.com:443#One';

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

AppPreferences preferences({
  AppThemeMode themeMode = AppThemeMode.dark,
  LightPalette lightPalette = LightPalette.neutral,
  EngineMode engineMode = EngineMode.auto,
  CatchAll catchAll = CatchAll.proxyAll,
  bool overrideProviderRules = false,
  bool shareHwid = false,
  bool disableIpv6 = false,
  bool disableUdp = false,
  bool fakeIp = true,
  bool allowProviderDnsSettings = false,
  String? dnsServers,
  String? dnsDirectServers,
  String? dnsHosts,
  String? domainStrategy,
}) => AppPreferences(
  themeMode: themeMode,
  lightPalette: lightPalette,
  interfaceScale: 1,
  engineMode: engineMode,
  catchAll: catchAll,
  overrideProviderRules: overrideProviderRules,
  shareHwid: shareHwid,
  disableIpv6: disableIpv6,
  disableUdp: disableUdp,
  fakeIp: fakeIp,
  allowProviderDnsSettings: allowProviderDnsSettings,
  dnsServers: dnsServers,
  dnsDirectServers: dnsDirectServers,
  dnsHosts: dnsHosts,
  domainStrategy: domainStrategy,
);

RoutingRule routingRule(
  int id,
  RuleKind kind,
  String value,
  RuleOutcome outcome, {
  int groupId = 0,
}) => RoutingRule(
  id: id,
  groupId: groupId,
  kind: kind,
  value: value,
  outcome: outcome,
  sortIndex: id,
);

RuleGroupWithRules ruleGroupWithRules({
  int id = 1,
  bool provider = false,
  bool enabled = true,
  String? domainStrategy,
  String? dnsServers,
  String? dnsDirectServers,
  String? geoipUrl,
  String? geositeUrl,
  List<RoutingRule> rules = const [],
}) => RuleGroupWithRules(
  group: RuleGroup(
    id: id,
    providerId: provider ? 42 : null,
    enabled: enabled,
    domainStrategy: domainStrategy,
    dnsServers: dnsServers,
    dnsDirectServers: dnsDirectServers,
    geoipUrl: geoipUrl,
    geositeUrl: geositeUrl,
  ),
  rules: rules,
  providerName: provider ? 'ACME' : null,
);
