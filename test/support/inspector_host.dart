// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart' show Element;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/time/clock.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/route_target.dart';
import 'package:glitch_vpn/data/repositories/table_column_widths.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_controller.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_recording.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import 'fake_vpn_service.dart';
import 'fixtures.dart';

/// A connection at a fixed local moment, which the row writes as it is.
VpnConnEvent connectionEvent({
  required int millisecond,
  String engine = 'mihomo',
  String network = 'tcp',
  String host = 'example.com',
  String port = '443',
  String src = '10.0.14.23:50097',
  String outbound = 'proxy',
  String rule = '',
  String status = 'accepted',
}) => VpnConnEvent(
  engine: engine,
  src: src,
  status: status,
  network: network,
  host: host,
  port: port,
  inbound: 'tun',
  outbound: outbound,
  rule: rule,
  at: DateTime(2026, 11, 11, 12, 47, 4, millisecond),
);

/// What the stored side of a session holds that a connection can name: a
/// provider with two servers, and two chains of the user's rules.
final inspectorProviders = [
  ProviderWithServers(
    provider: subscriptionProvider(3, 'Glitch VPN'),
    servers: [
      savedServer(5, 'Amsterdam 1 Amsterdam 2', countryCode: 'nl', providerId: 3),
      savedServer(6, 'Mug Helsinki 4', countryCode: 'fi', providerId: 3),
      savedServer(7, 'Ragadas Frankfurt', countryCode: 'de', providerId: 3),
    ],
  ),
];

final inspectorRuleGroups = [
  ruleGroupWithRules(
    targets: {
      9: const RouteTarget.chain([
        RouteHop(serverId: 5, label: 'Amsterdam 1 Amsterdam 2'),
        RouteHop(serverId: 6, label: 'Mug Helsinki 4'),
      ]),
      10: const RouteTarget.chain([
        RouteHop(serverId: 5, label: 'Amsterdam 1 Amsterdam 2'),
        RouteHop(serverId: 6, label: 'Mug Helsinki 4'),
        RouteHop(serverId: 7, label: 'Ragadas Frankfurt'),
      ]),
    },
  ),
];

/// Each outcome a row can take, in the order the golden reads them.
final connectionSamples = [
  connectionEvent(
    millisecond: 448,
    network: 'udp',
    host: 'api.telegram.org',
    outbound: 'proxy-2',
    rule: 'GeoSite telegram',
  ),
  connectionEvent(
    millisecond: 733,
    network: 'udp',
    host: '2a00:1450:4001:82a::200e',
    src: '[fd12::1]:39201',
    outbound: 'block',
    rule: 'GeoSite ads',
  ),
  connectionEvent(
    millisecond: 766,
    host: 'netflix.com',
    outbound: 'rt-s5',
    rule: 'Domain netflix.com',
  ),
  connectionEvent(
    millisecond: 892,
    host: '192.168.1.1',
    port: '80',
    src: '192.168.1.42:61003',
    outbound: 'direct',
    rule: 'GeoIP private',
  ),
  connectionEvent(
    millisecond: 955,
    host: 'www.twitch.tv',
    outbound: 'rb-g3',
    rule: 'GeoSite twitch',
  ),
  connectionEvent(
    millisecond: 131,
    host: 'bank.example.com',
    outbound: 'rc-c9',
    rule: 'Domain bank.example.com',
  ),
  connectionEvent(
    millisecond: 187,
    host: 'mail.example.org',
    port: '993',
    outbound: 'rc-c10',
    rule: 'Domain example.org',
  ),
  connectionEvent(
    millisecond: 244,
    host: 'old.example.org',
    outbound: 'rt-s99',
    rule: 'Domain old.example.org',
  ),
  connectionEvent(
    millisecond: 390,
    host: 'youtube.com',
    outbound: 'proxy',
    rule: 'GeoSite youtube',
  ),
];

/// Starts the Routing Inspector's recording in the pumped app, as the person's
/// Start would, so the routes a test emits afterwards are caught.
Future<void> startInspectorRecording(WidgetTester tester) {
  // The scope's own element is not below it; its child is.
  Element? belowScope;
  tester
      .element(find.byType(UncontrolledProviderScope).first)
      .visitChildren((child) => belowScope ??= child);
  return ProviderScope.containerOf(
    belowScope!,
  ).read(inspectorRecordingProvider.notifier).start();
}

/// Reduced motion for the pump that follows, as the system setting gives it.
void reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// The providers the inspector reads, standing in for the store; [clock] is
/// the moment a recording counts its time from.
List<Override> inspectorOverrides(
  FakeVpnService vpn, {
  DateTime Function()? clock,
  TableColumnWidths columnWidths = const TableColumnWidths(),
}) => [
  vpnServiceProvider.overrideWithValue(vpn),
  // A plain stream, so the table's store query does not outlive the tree.
  tableColumnWidthsProvider(
    StoredTable.inspector,
  ).overrideWith((ref) => Stream.value(columnWidths)),
  if (clock != null) clockProvider.overrideWithValue(clock),
  configGroupsProvider.overrideWith((ref) => Stream.value(inspectorProviders)),
  inspectorRuleGroupsProvider.overrideWith(
    (ref) => Stream.value(inspectorRuleGroups),
  ),
];
