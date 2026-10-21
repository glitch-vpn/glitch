// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../db/app_database.dart';
import '../sources/link_parser.dart';
import '../sources/parsed_server.dart';
import '../vpn/vpn_service.dart';
import 'config_repository.dart';
import 'server_selection.dart';
import 'settings_repository.dart';
import 'store_failure.dart';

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

/// The core names a node no saved row stands for at its position — a
/// subscription that refreshed under a live tunnel leaves the link it started
/// on with no row behind it.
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

final class PooledServer {
  const PooledServer({required this.saved, required this.parsed});

  final SavedServer saved;
  final ParsedServer parsed;
}

/// The links a selection hands the core, in the order it hands them. The core
/// names its pick by position in this list and carries no database id, so the
/// connect records the ids of [servers] in this order, and the position the core
/// reports is read against that record.
final class ConnectPool {
  const ConnectPool({
    required this.provider,
    required this.servers,
    required this.balancerStrategy,
  });

  final ConfigProvider provider;
  final List<PooledServer> servers;

  /// The group's own strategy under a balancer, null for one pinned server.
  final String? balancerStrategy;

  List<int> get serverIds => [for (final pooled in servers) pooled.saved.id];
}

/// Null when [selection] names nothing stored or no link of it parses. A link
/// that does not parse is left out, so it takes no position.
ConnectPool? connectPoolFor(
  ServerSelection selection,
  List<ProviderWithServers> groups,
) {
  final ProviderWithServers? group;
  final Iterable<SavedServer> rows;
  final String? balancerStrategy;
  switch (selection) {
    case SelectedServer(:final serverId):
      group =
          groups
              .where((g) => g.servers.any((s) => s.id == serverId))
              .firstOrNull;
      rows = group?.servers.where((s) => s.id == serverId) ?? const [];
      balancerStrategy = null;
    case SelectedBalancer(:final providerId):
      group = groups.where((g) => g.provider.id == providerId).firstOrNull;
      rows = group?.servers ?? const [];
      balancerStrategy = group?.provider.balancerStrategy;
  }
  if (group == null) return null;

  final servers = [
    for (final saved in rows)
      if (parseLink(saved.rawLink) case LinkParsed(:final server))
        PooledServer(saved: saved, parsed: server),
  ];
  if (servers.isEmpty) return null;

  return ConnectPool(
    provider: group.provider,
    servers: servers,
    balancerStrategy: balancerStrategy,
  );
}

/// [handedOver] is the connect's record of the ids it handed the core, in the
/// order it handed them: the core's position is an index into it. The row it
/// names stands only while its endpoint and protocol are the ones the core
/// names, which catches a record that belongs to another session.
LiveConnection resolveLiveConnection(
  VpnServerSelection? reported,
  List<int>? handedOver,
  List<ProviderWithServers> groups,
) {
  if (reported == null) return const LiveUnreported();

  final current = reported.selected;
  if (current != null) return _identify(current, handedOver, groups);

  return switch (reported.servers) {
    [] => const LiveUnreported(),
    [final only] => _identify(only, handedOver, groups),
    final servers => LiveBalancedPool(servers.length),
  };
}

LiveConnection _identify(
  VpnServerInfo live,
  List<int>? handedOver,
  List<ProviderWithServers> groups,
) {
  final serverId = handedOver?.elementAtOrNull(live.index);
  for (final group in groups) {
    for (final server in group.servers) {
      if (server.id == serverId && _matches(live, server)) {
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

/// A host saved from a scheme read through `Uri.parse` is lowercased, while ss
/// and raw WireGuard configs keep the link's spelling, and the core reports it
/// as the link spelled it.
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
/// covers the whole session: the connect's record of the ids it handed the core,
/// which a relaunch reads back from the store, and the core's report, which only
/// stands once the session's first push lands and names servers by endpoint.
///
/// Over-claiming only refuses a delete; under-claiming deletes a server the
/// tunnel is carrying, so every case here errs toward the first.
class ActiveConnection {
  /// [replayed] completes once the core has replayed a live session onto the
  /// service, which is what says whether a record read back still has a tunnel
  /// behind it.
  ActiveConnection(this._service, this._settings, {Future<void>? replayed}) {
    restored = _restore(replayed ?? Future.value());
  }

  final VpnService _service;
  final SettingsRepository _settings;
  final _changes = StreamController<List<int>?>.broadcast(sync: true);
  List<int>? _handedOver;
  bool _starting = false;
  bool _recordedThisProcess = false;
  Future<void> _pending = Future.value();

  /// Completes once a record left by an earlier process is read back, or dropped
  /// because no tunnel is behind it. A refresh or a delete waits for it: asked
  /// before, they would find no tunnel.
  late final Future<void> restored;

  List<int>? get handedOver => _handedOver;

  Stream<List<int>?> get changes => _changes.stream;

  void _record(List<int>? serverIds) {
    _handedOver = serverIds;
    _changes.add(serverIds);
  }

  /// A record outlives the process that wrote it only while its tunnel does, so
  /// it is kept when the core reports a session after the replay and cleared
  /// when it does not: the core says nothing at launch when it has no tunnel.
  ///
  /// A store that cannot answer leaves no record, which a tunnel left running
  /// by an earlier process then answers for through the core's own report.
  Future<void> _restore(Future<void> replayed) async {
    try {
      final stored = await _settings.readConnectedServerIds();
      await replayed;
      if (_recordedThisProcess) return;

      if (_tunnelIsUp) {
        _record(stored);
      } else if (stored != null) {
        await _store(null);
      }
    } on StoreFailure {
      return;
    }
  }

  bool get _tunnelIsUp =>
      switch (_service.status.status) {
        VpnStatus.connected || VpnStatus.connecting => true,
        VpnStatus.disconnecting ||
        VpnStatus.disconnected ||
        VpnStatus.error => false,
      } ||
      _service.serverSelection != null;

  /// Held from here until [settled] or [ended], because the core tears a
  /// previous tunnel down from inside its own `connect()`: that teardown's
  /// `disconnected` arrives with the new session already recorded, and reading
  /// it as the new session dropping is what leaves a live server deletable.
  ///
  /// The record is stored before the core is asked, so a process that dies under
  /// the tunnel finds it.
  Future<void> started(List<int> serverIds) {
    _recordedThisProcess = true;
    _record(serverIds);
    _starting = true;
    return _store(serverIds);
  }

  /// The connect returned, so a reported drop is this session's own from here.
  /// A handshake that failed returns normally and says so only through the
  /// `error` status, which [dropped] ignored while [started] still held: no
  /// tunnel stands behind the record then.
  void settled() {
    _starting = false;
    switch (_service.status.status) {
      case VpnStatus.error:
        ended();
      case VpnStatus.connecting ||
          VpnStatus.connected ||
          VpnStatus.disconnecting ||
          VpnStatus.disconnected:
        break;
    }
  }

  void ended() {
    _recordedThisProcess = true;
    _record(null);
    _starting = false;
    unawaited(_store(null));
  }

  void dropped() {
    if (_starting) return;
    ended();
  }

  /// Writes follow one another, so a clear never lands ahead of the record it
  /// meant to clear. A refused write loses only what a relaunch would read.
  Future<void> _store(List<int>? serverIds) =>
      _pending = _pending.then((_) async {
        await _settings.setConnectedServerIds(serverIds);
      });

  bool carries(SavedServer server) =>
      (_handedOver?.contains(server.id) ?? false) || _reported(server);

  bool _reported(SavedServer server) {
    final pool = _service.serverSelection?.servers;
    if (pool == null) return false;

    return pool.any((live) => _matches(live, server));
  }
}
