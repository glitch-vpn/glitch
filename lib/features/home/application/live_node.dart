// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../../data/db/app_database.dart';
import '../../../data/repositories/server_group.dart';
import 'home_notifier.dart';

/// Whether any group holds a server to connect to.
bool anyServers(List<ServerGroup> groups) =>
    groups.any((group) => group.members.isNotEmpty);

/// Every server once, in the groups' order: a reference stands in the group
/// that owns the server too, so it is left to its owner.
List<SavedServer> allServers(List<ServerGroup> groups) => [
  for (final group in groups)
    for (final member in group.members)
      if (!member.isReference) member.server,
];

/// The provider and the server the user's selection points at. A group's Auto
/// names the provider of a provider's group and none for Favourites, whose
/// servers belong to several; a server names its owner, whichever list it was
/// picked from.
({ConfigProvider? provider, SavedServer? server}) selectionIn(
  List<ServerGroup> groups,
  HomeState home,
) {
  final group = groups.where(home.choiceIsIn).firstOrNull;
  final member =
      group?.members
          .where((member) => member.server.id == home.selectedServerId)
          .firstOrNull;
  return (provider: member?.owner ?? group?.provider, server: member?.server);
}
