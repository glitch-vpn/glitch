// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/net/check_addresses.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';

final manualProvider = ConfigProvider(
  id: 1,
  name: manualProviderDefaultName,
  kind: ProviderKind.manual,
  pinned: false,
  sortIndex: 0,
  deletable: false,
  folded: false,
);

/// A group a subscription fills, the kind the picker shows under its own name.
ConfigProvider subscriptionProvider(
  int id,
  String name, {
  DateTime? lastUsedAt,
  bool deletable = true,
  bool folded = false,
}) => ConfigProvider(
  id: id,
  name: name,
  kind: ProviderKind.subscription,
  pinned: false,
  sortIndex: id,
  deletable: deletable,
  lastUsedAt: lastUsedAt,
  folded: folded,
);

/// The server [link] parses to, failing the test when it does not parse.
ParsedServer parsedServer(String link) {
  final result = parseLink(link);
  expect(result, isA<LinkParsed>(), reason: 'expected $link to parse');
  return (result as LinkParsed).server;
}

/// The failure [link] parses to, failing the test when it parses.
ParseFailure parseFailureOf(String link) {
  final result = parseLink(link);
  expect(result, isA<LinkFailed>(), reason: 'expected $link to fail');
  return (result as LinkFailed).failure;
}

final wireguardPrivateKey = base64.encode(List.filled(32, 7));
final wireguardPublicKey = base64.encode(List.filled(32, 9));

/// A `wireguard://` link in the v2rayNG spelling, with [query] appended to the
/// keys, address and endpoint it always carries.
String wireguardLink({
  String scheme = 'wireguard',
  String? userInfo,
  String query = '',
  String fragment = '',
}) =>
    '$scheme://${userInfo ?? Uri.encodeComponent(wireguardPrivateKey)}'
    '@wg.example.com:51820'
    '?publickey=${Uri.encodeComponent(wireguardPublicKey)}&address=10.0.0.2'
    '$query$fragment';

/// A link that parses, for a subscription body that needs one good entry.
const oneServerLink = 'vless://uuid@one.example.com:443#One';

/// The unit the traffic figures on a subscription card are written in.
const gb = 1024 * 1024 * 1024;

/// Stores a subscription provider and its address, for a screen that reads
/// the address from the database.
Future<void> seedSubscription(
  AppDatabase db, {
  required int id,
  required String name,
  required String url,
}) async {
  await db
      .into(db.providers)
      .insert(
        ProvidersCompanion.insert(
          id: Value(id),
          name: name,
          kind: ProviderKind.subscription,
        ),
      );
  await db
      .into(db.subscriptions)
      .insert(SubscriptionsCompanion.insert(providerId: Value(id), url: url));
}

/// A subscription that has used [usedGigabytes] of a 20 GB allowance.
SubscriptionWithProvider meteredSubscription(
  int id,
  String name,
  int usedGigabytes, {
  SubscriptionState state = SubscriptionState.ok,
  DateTime? expiresAt,
  DateTime? refillAt,
  DateTime? lastSuccessAt,
  String? supportUrl,
  String? webPageUrl,
}) => subscriptionWithProvider(
  providerId: id,
  providerName: name,
  state: state,
  lastSuccessAt: lastSuccessAt,
  supportUrl: supportUrl,
  webPageUrl: webPageUrl,
  trafficDown: usedGigabytes * gb,
  trafficTotal: 20 * gb,
  expiresAt: expiresAt,
  refillAt: refillAt,
);

final refillDate = DateTime(2026, 8, 12, 22, 30);

/// An announcement as the notification centre reads it from the repository.
NoticeItem announcementNotice({
  int id = 1,
  int providerId = 1,
  String providerName = 'Example VPN',
  required String text,
  required DateTime arrivedAt,
  bool unread = true,
}) => NoticeItem(
  id: id,
  kind: NoticeKind.announcement,
  providerId: providerId,
  providerName: providerName,
  text: text,
  arrivedAt: arrivedAt,
  readAt: unread ? null : arrivedAt,
);

/// The last fetch's projection for one subscription group, healthy and carrying
/// nothing by default: every figure a card draws is named by the caller.
SubscriptionWithProvider subscriptionWithProvider({
  int providerId = 1,
  String providerName = 'Example VPN',
  SubscriptionState state = SubscriptionState.ok,
  bool hideTraffic = false,
  bool insecure = false,
  DateTime? lastSuccessAt,
  DateTime? lastTryAt,
  int? updateIntervalHours,
  RefreshInterval refreshInterval = RefreshInterval.auto,
  String? autoroutingUrl,
  String subscriptionHost = 'panel.example.com',
  int? subscriptionPort,
  String? supportUrl,
  String? webPageUrl,
  int? trafficUp,
  int? trafficDown,
  int? trafficTotal,
  DateTime? expiresAt,
  DateTime? refillAt,
  bool announceEnabled = true,
  NoServers? noServers,
  String? refusalText,
  RefusalReason? noticeReason,
}) => SubscriptionWithProvider(
  providerId: providerId,
  providerName: providerName,
  state: state,
  hideTraffic: hideTraffic,
  insecure: insecure,
  subscriptionScheme: 'https',
  subscriptionHost: subscriptionHost,
  subscriptionPort: subscriptionPort,
  announceEnabled: announceEnabled,
  noServers: noServers,
  refusalText: refusalText,
  noticeReason: noticeReason,
  lastSuccessAt: lastSuccessAt,
  lastTryAt: lastTryAt,
  updateIntervalHours: updateIntervalHours,
  refreshInterval: refreshInterval,
  autoroutingUrl: autoroutingUrl,
  supportUrl: supportUrl,
  webPageUrl: webPageUrl,
  trafficUp: trafficUp,
  trafficDown: trafficDown,
  trafficTotal: trafficTotal,
  expiresAt: expiresAt,
  refillAt: refillAt,
);

SavedServer savedServer(
  int id,
  String name, {
  ServerProtocol protocol = ServerProtocol.vless,
  String? countryCode,
  int providerId = 1,
  bool pendingRemoval = false,
  bool favourite = false,
}) => SavedServer(
  id: id,
  providerId: providerId,
  rawLink:
      protocol == ServerProtocol.vless
          ? xrayCarriedLink(protocol.label, name)
          : '${protocol.label}://uuid@$name.example.com:443#$name',
  protocol: protocol,
  name: name,
  host: '$name.example.com',
  port: 443,
  countryCode: countryCode,
  sortIndex: id,
  addedAt: DateTime.utc(2026),
  pendingRemoval: pendingRemoval,
  favourite: favourite,
);

/// A link xray carries, which one with no security to a public host is not.
String xrayCarriedLink(String scheme, String name) {
  final host = name.replaceAll(' ', '-');
  return '$scheme://uuid@$host.example.com:443?security=tls#${Uri.encodeComponent(name)}';
}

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

/// The number K15's frames draw.
const sampleHwid = '7f3a9c1e5b2d48609ae4c7f1038bd652';

AppPreferences preferences({
  AppThemeMode themeMode = AppThemeMode.dark,
  LightPalette lightPalette = LightPalette.neutral,
  EngineMode engineMode = EngineMode.auto,
  CatchAll catchAll = CatchAll.proxyAll,
  bool shareHwid = false,
  String? hwid = sampleHwid,
  bool disableIpv6 = false,
  bool disableUdp = false,
  bool fakeIp = true,
  StandardDns standardDns = StandardDns.automatic,
  bool desktopAdvanced = false,
  String? tlsFingerprint,
  String? xrayBalancerStrategy,
  String? mihomoBalancerStrategy,
  UpdateRouteChoice updateRoute = UpdateRouteChoice.directly,
  String? updateProxy,
  ServerSelection? updateServer,
  bool backgroundWifiOnly = false,
  ServerSelection? selection,
  List<String> checkAddresses = defaultCheckAddresses,
  String? probeAddress,
  bool? reduceMotion,
  String? localeCode,
  HomeStyle homeStyle = HomeStyle.button,
  ConnectLookChoice? connectLook,
  bool firstRunDone = false,
  bool appUpdateChecks = true,
  bool? testVersions,
  bool announcementsEnabled = true,
  bool startWithSystem = false,
  bool connectOnLaunch = false,
  ConnectionMode connectionMode = ConnectionMode.vpn,
  ProxySettings proxy = const ProxySettings(),
}) => AppPreferences(
  themeMode: themeMode,
  lightPalette: lightPalette,
  interfaceScale: 1,
  reduceMotion: reduceMotion,
  localeCode: localeCode,
  homeStyle: homeStyle,
  firstRunDone: firstRunDone,
  appUpdateChecks: appUpdateChecks,
  testVersions: testVersions,
  announcementsEnabled: announcementsEnabled,
  startWithSystem: startWithSystem,
  connectOnLaunch: connectOnLaunch,
  connectionMode: connectionMode,
  proxy: proxy,
  connectLook: connectLook,
  engineMode: engineMode,
  catchAll: catchAll,
  shareHwid: shareHwid,
  hwid: hwid,
  disableIpv6: disableIpv6,
  disableUdp: disableUdp,
  fakeIp: fakeIp,
  standardDns: standardDns,
  desktopAdvanced: desktopAdvanced,
  tlsFingerprint: tlsFingerprint,
  xrayBalancerStrategy: xrayBalancerStrategy,
  mihomoBalancerStrategy: mihomoBalancerStrategy,
  updateRoute: updateRoute,
  updateProxy: updateProxy,
  updateServer: updateServer,
  backgroundWifiOnly: backgroundWifiOnly,
  selection: selection,
  checkAddresses: checkAddresses,
  probeAddress: probeAddress,
);

/// A stored rule. A `geoip:` or `geosite:` one finds its tag in the file held
/// for it, unless [geoFileHeld] is false: then it waits for that file.
RoutingRule routingRule(
  int id,
  RuleKind kind,
  String value,
  RuleOutcome outcome, {
  int groupId = 0,
  bool fromAppList = false,
  bool geoFileHeld = true,
}) => RoutingRule(
  id: id,
  groupId: groupId,
  kind: kind,
  value: value,
  outcome: outcome,
  sortIndex: id,
  geoTagPresent:
      geoFileHeld && (kind == RuleKind.geoip || kind == RuleKind.geosite)
          ? true
          : null,
  fromAppList: fromAppList,
);

RuleGroupWithRules ruleGroupWithRules({
  int id = 1,
  bool provider = false,
  bool? isDefault,
  String? name,
  bool enabled = true,
  String? domainStrategy,
  String? dnsServers,
  String? dnsDirectServers,
  String? dnsHosts,
  Set<int>? serverGroupIds,
  int position = 0,
  int? providerId,
  String? geoipUrl,
  String? geositeUrl,
  Uri? subscriptionOrigin,
  List<RoutingRule> rules = const [],
  Map<int, RouteTarget> targets = const {},
}) => RuleGroupWithRules(
  targets: targets,
  serverGroupIds: serverGroupIds,
  group: RuleGroup(
    providerContentEdited: false,
    droppedEntryCount: 0,
    scopedToServerGroups: serverGroupIds != null,
    position: position,
    id: id,
    providerId: provider ? (providerId ?? 42) : null,
    isDefault: isDefault ?? !provider,
    name: name,
    enabled: enabled,
    domainStrategy: domainStrategy,
    dnsServers: dnsServers,
    dnsDirectServers: dnsDirectServers,
    dnsHosts: dnsHosts,
    geoipUrl: geoipUrl,
    geositeUrl: geositeUrl,
  ),
  rules: rules,
  providerName: provider ? 'ACME' : null,
  subscriptionOrigin: subscriptionOrigin,
);

/// A Hysteria2 server, which mihomo carries and xray does not.
SavedServer hysteriaServer(
  int id,
  String name, {
  int providerId = 1,
  String? countryCode,
  int? ping,
}) => savedServer(
  id,
  name,
  protocol: ServerProtocol.hysteria2,
  countryCode: countryCode,
  providerId: providerId,
).copyWith(
  rawLink: 'hysteria2://p@${name.replaceAll(' ', '')}.example.com:443#$name',
  lastPingMs: Value(ping),
  transport: const Value(null),
);

/// A VLESS server as a provider's answer lists it.
ParsedServer vlessServer(
  String link, {
  String name = 'S',
  String host = 'h.example.com',
}) => ParsedServer(
  rawLink: link,
  protocol: ServerProtocol.vless,
  name: name,
  host: host,
  port: 443,
);

/// The refresh's answer when the tunnel is on none of the servers.
bool isNotConnected(SavedServer server) => false;
