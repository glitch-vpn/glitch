// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../../data/repositories/server_group.dart';
import 'live_node.dart';

/// Whether [group] is a subscription that has brought no servers.
bool isEmptySubscription(ServerGroup group) =>
    group.kind.hasSubscription && group.members.isEmpty;

/// The subscription Home speaks for while no provider has a server: the one
/// added last. Null while there is a server, or no subscription.
ServerGroup? emptySubscriptionOfHome(List<ServerGroup> groups) {
  if (anyServers(groups)) return null;
  ServerGroup? last;
  for (final group in groups.where(isEmptySubscription)) {
    if (last == null || group.provider!.id > last.provider!.id) last = group;
  }
  return last;
}
