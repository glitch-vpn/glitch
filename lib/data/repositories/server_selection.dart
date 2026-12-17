// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'server_group.dart';

/// Pinning one server and handing the whole group to the engine's balancer are
/// two ways to answer the same question, so callers hold one of them rather
/// than two fields that could disagree.
sealed class ServerSelection {
  const ServerSelection();

  /// Whether the selection is Auto across every provider rather than one
  /// server or one provider's group.
  bool get choosesEveryProvider => switch (this) {
    SelectedAllProviders() => true,
    SelectedServer() || SelectedBalancer() => false,
  };

  /// The server this selection pins; null for a balancer, which names none.
  int? get pinnedServerId => switch (this) {
    SelectedServer(:final serverId) => serverId,
    SelectedBalancer() || SelectedAllProviders() => null,
  };

  /// Whether the pool this selection hands the engine can span providers, and
  /// so mix protocols: Auto across every provider, and a group that holds
  /// servers of several.
  bool get poolsAcrossProviders => switch (this) {
    SelectedAllProviders() => true,
    SelectedBalancer(:final group) => group.poolsAcrossProviders,
    SelectedServer() => false,
  };

  /// Whether the session already running on this selection is the one [other]
  /// asks for. A choice that changes only the group a server was picked from is
  /// the same session: the node is the same.
  bool sameSessionAs(ServerSelection other) => switch ((this, other)) {
    (SelectedServer(:final serverId), SelectedServer(serverId: final next)) =>
      serverId == next,
    _ => this == other,
  };
}

final class SelectedServer extends ServerSelection {
  const SelectedServer(this.serverId, {this.pickedFrom});

  final int serverId;

  /// The group the server was picked from, so the interface marks that group
  /// and no other. Null is the server's own provider's group; the only other
  /// key a server has is [GroupKey.favourites].
  final GroupKey? pickedFrom;

  bool get pickedFromFavourites => pickedFrom == GroupKey.favourites;

  @override
  bool operator ==(Object other) =>
      other is SelectedServer &&
      other.serverId == serverId &&
      other.pickedFrom == pickedFrom;

  @override
  int get hashCode => Object.hash(SelectedServer, serverId, pickedFrom);
}

/// A group's Auto: one balancer over the members of the group [group] names, a
/// provider's servers or the starred ones across providers.
final class SelectedBalancer extends ServerSelection {
  const SelectedBalancer(this.group);

  factory SelectedBalancer.ofProvider(int providerId) =>
      SelectedBalancer(ProviderGroupKey(providerId));

  final GroupKey group;

  @override
  bool operator ==(Object other) =>
      other is SelectedBalancer && other.group == group;

  @override
  int get hashCode => Object.hash(SelectedBalancer, group);
}

/// One balancer over every provider's servers and the user's own: a selection
/// that names no row.
final class SelectedAllProviders extends ServerSelection {
  const SelectedAllProviders();

  @override
  bool operator ==(Object other) => other is SelectedAllProviders;

  @override
  int get hashCode => (SelectedAllProviders).hashCode;
}
