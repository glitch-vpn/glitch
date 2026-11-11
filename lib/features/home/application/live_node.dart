// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../../data/db/app_database.dart';
import '../../../data/repositories/config_repository.dart';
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
