// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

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
}

final class SelectedServer extends ServerSelection {
  const SelectedServer(this.serverId);

  final int serverId;

  @override
  bool operator ==(Object other) =>
      other is SelectedServer && other.serverId == serverId;

  @override
  int get hashCode => Object.hash(SelectedServer, serverId);
}

final class SelectedBalancer extends ServerSelection {
  const SelectedBalancer(this.providerId);

  final int providerId;

  @override
  bool operator ==(Object other) =>
      other is SelectedBalancer && other.providerId == providerId;

  @override
  int get hashCode => Object.hash(SelectedBalancer, providerId);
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
