// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../../data/server_display_name.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/sources/parsed_server.dart';
import 'home_notifier.dart';

/// Whether any group holds a server to connect to.
bool anyServers(List<ProviderWithServers> groups) =>
    groups.any((group) => group.servers.isNotEmpty);

/// Every server of every group, in the groups' order.
List<SavedServer> allServers(List<ProviderWithServers> groups) => [
  for (final group in groups) ...group.servers,
];

/// The group and the server the user's selection points at; a balancer
/// selection names a group and no server.
({ProviderWithServers? group, SavedServer? server}) selectionIn(
  List<ProviderWithServers> groups,
  HomeState home,
) {
  final group =
      groups
          .where(
            (group) =>
                group.provider.id == home.selectedBalancerProviderId ||
                group.servers.any(
                  (server) => server.id == home.selectedServerId,
                ),
          )
          .firstOrNull;
  final server =
      group?.servers
          .where((server) => server.id == home.selectedServerId)
          .firstOrNull;
  return (group: group, server: server);
}

/// The node the tunnel is on, or the one the selection points at while it is
/// not: a live tunnel names its own node rather than the one the button was
/// pressed over, since a balancer moves its pick and a reconnect onto a new
/// selection lands before the app is told. Until the session's first report
/// arrives the selection is the better answer, being what the core was handed.
class LiveNode {
  const LiveNode({
    required this.name,
    this.countryCode,
    this.protocol,
    this.rawLink,
    this.transport,
    this.provider,
  }) : balancer = false,
       poolSize = null;

  /// A balancer: [poolSize] is how many servers it spreads over, once the core
  /// has reported them.
  const LiveNode.balancer({this.poolSize, this.provider})
    : name = null,
      countryCode = null,
      protocol = null,
      rawLink = null,
      transport = null,
      balancer = true;

  final String? name;
  final String? countryCode;
  final ServerProtocol? protocol;

  /// The saved link; null for a node the core reported with no row behind it.
  final String? rawLink;
  final String? transport;
  final ConfigProvider? provider;
  final bool balancer;
  final int? poolSize;
}

LiveNode? liveNode({
  required LiveConnection? live,
  required ConfigProvider? selectedProvider,
  required SavedServer? selectedServer,
  required bool balancerSelected,
}) => switch (live) {
  LiveSavedServer(:final provider, :final server) => _saved(provider, server),
  LiveUnsavedServer(:final name, :final protocol) => LiveNode(
    name: displayedText(name),
    protocol: protocol,
  ),
  LiveBalancedPool(:final count) => LiveNode.balancer(poolSize: count),
  LiveUnreported() || null => switch (selectedServer) {
    final server? => _saved(selectedProvider, server),
    null when balancerSelected => LiveNode.balancer(provider: selectedProvider),
    null => null,
  },
};

LiveNode _saved(ConfigProvider? provider, SavedServer server) => LiveNode(
  name: serverDisplayName(server),
  countryCode: server.countryCode,
  protocol: server.protocol,
  rawLink: server.rawLink,
  transport: server.transport,
  provider: provider,
);
