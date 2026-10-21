// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/vpn_server_channel.dart';

import '../db/app_database.dart';
import '../sources/parsed_server.dart';
import '../vpn/vpn_service.dart';
import 'config_repository.dart';
import 'server_selection.dart';

/// Which exit node the tunnel is carrying traffic through, as the core reports
/// it. A balancer's pick moves during a session and a reconnect lands before
/// the app hears about it, so anything naming a node reads this rather than the
/// selection it was started from.
sealed class LiveConnection {
  const LiveConnection();
}

final class LiveSavedServer extends LiveConnection {
  const LiveSavedServer({required this.provider, required this.server});

  final ConfigProvider provider;
  final SavedServer server;
}

/// The core names a node no saved row matches — a subscription that refreshed
/// under a live tunnel leaves the link it started on with no row behind it.
final class LiveUnsavedServer extends LiveConnection {
  const LiveUnsavedServer({required this.name, required this.protocol});

  final String name;
  final ServerProtocol? protocol;
}

/// A strategy that dispatches per connection picks no single node, so the pool
/// is everything the tunnel can be said to be carrying.
final class LiveBalancedPool extends LiveConnection {
  const LiveBalancedPool(this.count);

  final int count;
}

/// Connected, with the session's first report not in yet. The core replays the
/// pool when the status port is registered, so this is a window rather than a
/// standing state — including after process death, where the replay is what
/// repopulates the channel.
final class LiveUnreported extends LiveConnection {
  const LiveUnreported();
}

/// [reported] is the core's own account of the pool and [groups] is what the
/// app has saved. Joining them on the endpoint and the protocol is the only
/// option: the core carries no database id.
LiveConnection resolveLiveConnection(
  VpnServerSelection? reported,
  List<ProviderWithServers> groups,
) {
  if (reported == null) return const LiveUnreported();

  final current = reported.selected;
  if (current != null) return _identify(current, groups);

  return switch (reported.servers) {
    [] => const LiveUnreported(),
    [final only] => _identify(only, groups),
    final pool => LiveBalancedPool(pool.length),
  };
}

LiveConnection _identify(VpnServerInfo live, List<ProviderWithServers> groups) {
  for (final group in groups) {
    for (final server in group.servers) {
      if (_matches(live, server)) {
        return LiveSavedServer(provider: group.provider, server: server);
      }
    }
  }

  return LiveUnsavedServer(
    name: live.displayName,
    protocol:
        ServerProtocol.values
            .where((protocol) => protocol.label == live.protocol)
            .firstOrNull,
  );
}

/// A saved host is lowercased by `Uri.parse`, while the core reports it as the
/// link spelled it.
bool _matches(VpnServerInfo live, SavedServer server) =>
    live.host.toLowerCase() == server.host.toLowerCase() &&
    live.port == server.port &&
    live.protocol == _reportedLabelOf(server.protocol);

/// The core names the engine that carries the link, not the scheme it was
/// written with, and plain WireGuard is carried by awg. Comparing labels
/// directly would never match a `[Interface]` paste against the live pool.
String _reportedLabelOf(ServerProtocol protocol) =>
    protocol == ServerProtocol.wireguard
        ? ServerProtocol.amneziaWg.label
        : protocol.label;

/// Which saved servers the tunnel is carrying, which is what a delete has to be
/// refused against. The answer is the union of two sources because neither
/// covers the whole session: the app's own record is lost with the process, and
/// the core's report only stands once the session's first push lands.
///
/// Over-claiming only refuses a delete; under-claiming deletes a server the
/// tunnel is carrying, so every case here errs toward the first.
class ActiveConnection {
  ActiveConnection(this._service);

  final VpnService _service;
  ServerSelection? _carrying;
  bool _starting = false;

  ServerSelection? get carrying => _carrying;

  /// Held from here until [settled] or [ended], because the core tears a
  /// previous tunnel down from inside its own `connect()`: that teardown's
  /// `disconnected` arrives with the new session already recorded, and reading
  /// it as the new session dropping is what leaves a live server deletable.
  void started(ServerSelection selection) {
    _carrying = selection;
    _starting = true;
  }

  /// The handshake is over and stood, so a reported drop is this session's own
  /// from here.
  void settled() => _starting = false;

  void ended() {
    _carrying = null;
    _starting = false;
  }

  void dropped() {
    if (_starting) return;
    ended();
  }

  bool carries(SavedServer server) => _recorded(server) || _reported(server);

  /// A balancer hands the whole group to the engine, so every server in it is
  /// live, not just the one currently carrying traffic.
  bool _recorded(SavedServer server) => switch (_carrying) {
    SelectedServer(:final serverId) => serverId == server.id,
    SelectedBalancer(:final providerId) => providerId == server.providerId,
    null => false,
  };

  bool _reported(SavedServer server) {
    final pool = _service.serverSelection?.servers;
    if (pool == null) return false;

    return pool.any((live) => _matches(live, server));
  }
}
