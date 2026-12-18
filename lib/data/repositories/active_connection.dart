// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnEngine, VpnSessionKind;
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:hand_disconnect/hand_disconnect.dart';

import '../db/app_database.dart';
import '../db/tables.dart' show ConnectionMode;
import '../server_choice.dart';
import '../sources/link_parser.dart';
import '../sources/link_syntax.dart' show hostAndPort, hostInCoreSpelling;
import '../sources/parsed_server.dart';
import '../vpn/engine_support.dart';
import '../vpn/link_verdicts.dart';
import '../vpn/process_end.dart';
import '../vpn/routing_plan.dart'
    show EveryProviderServers, ProviderServers, ServerScope;
import '../vpn/vpn_service.dart';
import 'carried_servers.dart';
import 'config_repository.dart';
import 'proxy_settings.dart';
import 'server_group.dart';
import 'server_selection.dart';
import 'settings_repository.dart';
import 'stored_configs.dart';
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
  const LiveUnsavedServer({
    required this.name,
    required this.protocol,
    this.countryCode,
  });

  final String name;
  final ServerProtocol? protocol;
  final String? countryCode;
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
    required this.providers,
    required this.servers,
    required this.xrayBalancerStrategy,
    required this.mihomoBalancerStrategy,
    required this.fingerprint,
  });

  /// The providers [servers] came from, in the order their links sit.
  final List<ConfigProvider> providers;
  final List<PooledServer> servers;

  /// The strategy the user chose for each engine's pools, null for one pinned
  /// server or for the engine's own. The engine is settled at connect, and it
  /// runs the strategy of its own.
  final String? xrayBalancerStrategy;
  final String? mihomoBalancerStrategy;

  List<int> get serverIds => [for (final pooled in servers) pooled.saved.id];

  /// The fingerprint agreed by the providers that made this pool.
  final String? fingerprint;
}

/// Null when [selection] names nothing stored or no link of it parses. A link
/// that does not parse is left out, so it takes no position.
ConnectPool? connectPoolFor(
  ServerSelection selection,
  List<ProviderWithServers> groups, {
  String? xrayBalancerStrategy,
  String? mihomoBalancerStrategy,
  LinkParseResult Function(String) parse = parseLink,
}) {
  final List<ProviderWithServers> chosen;
  final bool balances;
  switch (selection) {
    case SelectedServer(:final serverId):
      final group =
          groups
              .where((g) => g.servers.any((s) => s.id == serverId))
              .firstOrNull;
      chosen = [
        if (group != null)
          ProviderWithServers(
            provider: group.provider,
            servers: [
              for (final saved in group.servers)
                if (saved.id == serverId) saved,
            ],
          ),
      ];
      balances = false;
    case SelectedBalancer(:final group):
      chosen = serverGroupFor(group, groups)?.poolSources ?? const [];
      balances = true;
    case SelectedAllProviders():
      chosen = groups;
      balances = true;
  }

  final providers = <ConfigProvider>[];
  final servers = <PooledServer>[];
  for (final group in chosen) {
    final before = servers.length;
    for (final saved in group.servers) {
      if (parse(saved.rawLink) case LinkParsed(:final server)) {
        servers.add(PooledServer(saved: saved, parsed: asPoolLink(server)));
      }
    }
    if (servers.length > before) providers.add(group.provider);
  }
  if (servers.isEmpty) return null;

  final fingerprints = {for (final provider in providers) provider.fingerprint};
  return ConnectPool(
    providers: providers,
    servers: servers,
    xrayBalancerStrategy: balances ? xrayBalancerStrategy : null,
    mihomoBalancerStrategy: balances ? mihomoBalancerStrategy : null,
    fingerprint: fingerprints.length == 1 ? fingerprints.single : null,
  );
}

/// At most how many servers a balancing pool hands the core.
const autoPoolSize = 50;

/// At most [autoPoolSize] servers of a balancing pool: the best last ping in
/// [serversByPing]'s order (measured before unmeasured and failed, the store's
/// order among ties), handed over in the store's order so a position the core
/// reports stays an index into that order. A pool of [autoPoolSize] or fewer
/// is [pool]. Providers and the fingerprint are those of the servers kept.
ConnectPool autoPoolOf(ConnectPool pool) {
  if (pool.servers.length <= autoPoolSize) return pool;

  final servers = _bestPooled(pool.servers);
  final providers = [
    for (final provider in pool.providers)
      if (servers.any((pooled) => pooled.saved.providerId == provider.id))
        provider,
  ];
  final fingerprints = {for (final provider in providers) provider.fingerprint};
  return ConnectPool(
    providers: providers,
    servers: servers,
    xrayBalancerStrategy: pool.xrayBalancerStrategy,
    mihomoBalancerStrategy: pool.mihomoBalancerStrategy,
    fingerprint: fingerprints.length == 1 ? fingerprints.single : null,
  );
}

/// What [selection] hands the core from a built [pool]: [narrowToEngine] when
/// the selection spans providers, then [autoPoolOf] for a balancing selection.
/// A pinned server is [pool] unchanged. Null when the narrowing leaves nothing
/// an engine carries. The connect and [sessionPoolFor] both take the pool here.
ConnectPool? poolHandedOver(
  ConnectPool pool,
  ServerSelection selection, {
  required Set<VpnEngine> available,
  required EngineMode mode,
  required LinkVerdicts verdicts,
  String? fingerprint,
}) {
  final settled =
      selection.poolsAcrossProviders
          ? narrowToEngine(
            pool,
            available: available,
            mode: mode,
            verdicts: verdicts,
            fingerprint: fingerprint,
          )
          : pool;
  if (settled == null) return null;
  return switch (selection) {
    SelectedServer() => settled,
    SelectedBalancer() || SelectedAllProviders() => autoPoolOf(settled),
  };
}

/// The pool the session [selection] makes connects to: [connectPoolFor], then
/// [poolHandedOver]. Null when nothing is selected, no link parses or no
/// engine carries any. What reads the session a selection makes, such as the
/// rule screens and the view of what applies, takes its pool here so it
/// agrees with the connect.
ConnectPool? sessionPoolFor(
  ServerSelection selection,
  List<ProviderWithServers> groups, {
  required Set<VpnEngine> available,
  required EngineMode mode,
  required LinkVerdicts verdicts,
  String? globalFingerprint,
  LinkParseResult Function(String) parse = parseLink,
}) {
  final pool = connectPoolFor(selection, groups, parse: parse);
  if (pool == null) return null;
  return poolHandedOver(
    pool,
    selection,
    available: available,
    mode: mode,
    verdicts: verdicts,
    fingerprint: pool.fingerprint ?? globalFingerprint,
  );
}

/// The servers the routing groups are read against for a session on [pool].
ServerScope serverScopeOf(ServerSelection selection, ConnectPool pool) =>
    selection.poolsAcrossProviders
        ? EveryProviderServers({
          for (final provider in pool.providers) provider.id,
        })
        : ProviderServers(pool.providers.first.id);

/// The core refuses a raw `[Interface]` config that shares a pool with other
/// links and reads the same config as an `awg://` link, so a pasted one goes to
/// it in that form, named as the app names it.
ParsedServer asPoolLink(ParsedServer server) {
  if (!isRawWireguardConfig(server.rawLink)) return server;
  return ParsedServer(
    rawLink: awgLinkFor(server.rawLink, name: server.name),
    protocol: server.protocol,
    name: server.name,
    host: server.host,
    port: server.port,
    transport: server.transport,
    countryCode: server.countryCode,
  );
}

/// Builds the `(fingerprint -> links)` batches for every stored server across
/// [groups] under the fingerprints in use: empty (the link's own, also needed
/// for named route targets and for an engine that does not list a setting's
/// name), each provider's own fingerprint, and [globalFingerprint].
Future<Map<String, Set<String>>> linkCheckBatchesFor(
  StoredLinks stored, {
  String? globalFingerprint,
  LinkParseResult Function(String) parse = parseLink,
}) async {
  final batches = <String, Set<String>>{};
  for (final group in stored.groups) {
    final fingerprints = effectiveFingerprintsFor([
      null,
      group.fingerprint,
      globalFingerprint,
    ]);
    for (final portion in group.links.slices(storedConfigPortion)) {
      final links = [
        for (final link in portion)
          if (parse(link) case LinkParsed(:final server))
            asPoolLink(server).rawLink,
      ];
      if (links.isNotEmpty) {
        for (final fingerprint in fingerprints) {
          batches.putIfAbsent(fingerprint, () => <String>{}).addAll(links);
        }
      }
      if (group.links.length > storedConfigPortion) {
        await nextStoredConfigPortion();
      }
    }
  }
  return batches;
}

/// The pool of [SelectedAllProviders], and of a group that holds servers of
/// several providers (`ServerSelection.poolsAcrossProviders`), mixes protocols,
/// and a group runs on one engine, so the engine is settled first and the links
/// it cannot carry are left out rather than refusing the whole pool.
///
/// Under [EngineMode.auto] that is the engine [engineForServers] picks over
/// every link in the pool, xray counted only when it carries every link. When
/// no engine carries them all, the available one carrying the most links,
/// mihomo before xray. A pinned engine keeps what it carries; one this build
/// does not link leaves the pool whole for the connect to refuse.
///
/// Until the core has answered for a link nothing calls it left out. Null when
/// every answered link is refused and nothing is left. [available] is empty
/// when the build's engines are unknown, which means every engine is a
/// candidate.
ConnectPool? narrowToEngine(
  ConnectPool pool, {
  required Set<VpnEngine> available,
  required EngineMode mode,
  required LinkVerdicts verdicts,
  String? fingerprint,
}) {
  final parsed = [for (final pooled in pool.servers) pooled.parsed];
  final candidates = candidateEngines(available);
  if (mode == EngineMode.auto &&
      !parsed.every(
        (server) => candidates.every(
          (engine) =>
              verdicts.carries(
                engine,
                server.rawLink,
                fingerprint: fingerprint,
              ) !=
              null,
        ),
      )) {
    return pool;
  }

  final engine = poolEngine(
    parsed,
    available,
    mode,
    verdicts: verdicts,
    fingerprint: fingerprint,
  );
  if (engine == null) return pool;

  final kept = <PooledServer>[];
  final leftOut = <PooledServer>[];
  for (final pooled in pool.servers) {
    final carried = verdicts.carries(
      engine,
      pooled.parsed.rawLink,
      fingerprint: fingerprint,
    );
    (carried == false ? leftOut : kept).add(pooled);
  }
  if (kept.isEmpty) return null;
  if (leftOut.isEmpty) return pool;

  return ConnectPool(
    providers: [
      for (final provider in pool.providers)
        if (kept.any((pooled) => pooled.saved.providerId == provider.id))
          provider,
    ],
    servers: kept,
    xrayBalancerStrategy: pool.xrayBalancerStrategy,
    mihomoBalancerStrategy: pool.mihomoBalancerStrategy,
    fingerprint: pool.fingerprint,
  );
}

/// The servers [autoPoolOf] keeps, in the order of [servers]. Only parsed links
/// are ranked, so a link that does not parse takes no place.
List<PooledServer> _bestPooled(List<PooledServer> servers) {
  if (servers.length <= autoPoolSize) return servers;
  final bestIds = {
    for (final saved in serversByPing([
      for (final pooled in servers) pooled.saved,
    ]).take(autoPoolSize))
      saved.id,
  };
  return [
    for (final pooled in servers)
      if (bestIds.contains(pooled.saved.id)) pooled,
  ];
}

/// The engine an Auto row's pool of [servers] runs on, as the connect settles
/// it: [poolEngine] over the servers [autoPoolOf] would hand the core, in the
/// store's order, xray when none carries a link. [available] is empty while the
/// build's engines are unknown, which keeps every engine a candidate.
VpnEngine autoPoolEngine(
  Iterable<SavedServer> servers,
  EngineMode mode, {
  required LinkVerdicts verdicts,
  Set<VpnEngine> available = const {},
  String? fingerprint,
  LinkParseResult Function(String) parse = parseLink,
}) {
  final pooled = _bestPooled([
    for (final saved in servers)
      if (parse(saved.rawLink) case LinkParsed(:final server))
        PooledServer(saved: saved, parsed: asPoolLink(server)),
  ]);
  final engine = poolEngine(
    [for (final kept in pooled) kept.parsed],
    available,
    mode,
    verdicts: verdicts,
    fingerprint: fingerprint,
  );
  return engine ?? VpnEngine.xray;
}

/// The engine a pool of [parsed] links runs on, null when [mode] pins one that
/// [available] lacks or none carries any link. When no engine carries them all,
/// the one carrying the most.
VpnEngine? poolEngine(
  List<ParsedServer> parsed,
  Set<VpnEngine> available,
  EngineMode mode, {
  required LinkVerdicts verdicts,
  String? fingerprint,
}) {
  final wholePool = engineForServers(
    parsed,
    available,
    mode,
    verdicts: verdicts,
    fingerprint: fingerprint,
  );
  if (wholePool != null || mode != EngineMode.auto) return wholePool;

  final candidates = candidateEngines(available);
  VpnEngine? best;
  var bestCount = 0;
  for (final engine in [VpnEngine.mihomo, VpnEngine.xray]) {
    if (!candidates.contains(engine)) continue;
    final count =
        parsed
            .where(
              (server) => engineCarries(
                engine,
                server,
                verdicts,
                fingerprint: fingerprint,
              ),
            )
            .length;
    if (count > bestCount) {
      best = engine;
      bestCount = count;
    }
  }
  return best;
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

  final (:name, :countryCode) = splitCountryFlag(live.displayName);
  return LiveUnsavedServer(
    name:
        name.isEmpty
            ? hostAndPort(live.host, live.port == 0 ? null : live.port)
            : name,
    countryCode: countryCode,
    protocol:
        ServerProtocol.values
            .where((protocol) => protocol.label == live.protocol)
            .firstOrNull,
  );
}

/// A host saved from a scheme read through `Uri.parse` is lowercased, while ss
/// and raw WireGuard configs keep the link's spelling, and the core reports it
/// as the link spelled it. A saved host may hold an escaped IDN or brackets, so
/// only it is put in the core's spelling; the live host already is. The core
/// takes the host of a socks, http or WireGuard link as written, escapes
/// included, where it decodes the host of a URI scheme, so either spelling of
/// the saved host counts.
bool _matches(VpnServerInfo live, SavedServer server) {
  final liveHost = live.host.toLowerCase();
  final isSameHost =
      liveHost == hostInCoreSpelling(server.host).toLowerCase() ||
      liveHost == server.host.toLowerCase();
  return isSameHost &&
      live.port == server.port &&
      live.protocol == _reportedLabelOf(server.protocol);
}

/// The core names the protocol it carries the link as, not the scheme it was
/// written with, and reports plain WireGuard as AmneziaWG. Comparing labels
/// directly would never match a `[Interface]` paste against the live pool.
/// What this process can say the running session is.
enum HeldSession {
  /// Android has not answered, or the answer failed, so nothing may call it a
  /// tunnel.
  unknown,

  /// The plugin reported a tunnel, or this process started one.
  tunnel,

  /// The plugin reported a proxy, or this process started one.
  proxy,

  /// This platform does not report a session kind. The stored record decides.
  unreported,
}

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
class ActiveConnection implements CarriedServers {
  /// [replayed] completes once the core has replayed a live session onto the
  /// service, which is what says whether a record read back still has a tunnel
  /// behind it.
  ActiveConnection(
    this._service,
    this._settings, {
    Future<void>? replayed,
    HandDisconnectMemory? hand,
    PreviousProcessEnd? processEnd,
  }) : _hand = hand ?? HandDisconnectMemory(),
       _processEnd = processEnd ?? PlatformPreviousProcessEnd() {
    if (_service.proxyCanOutliveInterface) _held = HeldSession.unknown;
    restored = _restore(replayed ?? Future.value());
  }

  final VpnService _service;
  final SettingsRepository _settings;
  final HandDisconnectMemory _hand;
  final PreviousProcessEnd _processEnd;
  final _changes = StreamController<List<int>?>.broadcast(sync: true);
  List<int>? _handedOver;
  SessionProxy? _proxy;
  HeldSession _held = HeldSession.unreported;
  List<int>? _preparing;

  /// The record [started] took over from.
  ({List<int>? serverIds, SessionProxy? proxy}) _replaced = (
    serverIds: null,
    proxy: null,
  );
  bool _starting = false;
  bool _recordedThisProcess = false;
  Future<void> _pending = Future.value();

  /// Completes once a record left by an earlier process is read back, or dropped
  /// because no tunnel is behind it. A refresh or a delete waits for it: asked
  /// before, they would find no tunnel.
  @override
  late final Future<void> restored;

  final _systemStoppedTheTunnel = Completer<bool>();

  /// Whether that session ended because the system killed the process. A
  /// reboot, an update, a force-stop, a crash and a release before Android 11
  /// are not this.
  Future<bool> get systemStoppedTheTunnel => _systemStoppedTheTunnel.future;

  /// The running session's servers. While another session is prepared or
  /// waits to take its place these stay the running one's.
  List<int>? get handedOver => _handedOver;

  SessionProxy? get proxy => _proxy;

  /// The kind the plugin reported, once known. Until then an Android relaunch
  /// does not call a live session a tunnel.
  HeldSession get heldSession => _held;

  /// The user disconnected in this process. A new process starts clear.
  bool get disconnectedByHand => _hand.value;

  /// Completes when the last record of this connection has been written.
  /// A caller that closes the database next waits for this first.
  Future<void> get recorded => _pending;

  Stream<List<int>?> get changes => _changes.stream;

  void _record(List<int>? serverIds, {SessionProxy? proxy}) {
    _handedOver = serverIds;
    _proxy = proxy;
    _changes.add(serverIds);
  }

  /// Keep the record when the core replays that a session is live. A proxy on
  /// Windows belongs to the old process even if the service replays a tunnel.
  /// On Android the plugin's session kind wins; the stored proxy only supplies
  /// the port.
  ///
  /// A store that cannot answer leaves no record, which a tunnel left running
  /// by an earlier process then answers for through the core's own report.
  /// The kind is still asked, so a live proxy is not called a tunnel.
  Future<void> _restore(Future<void> replayed) async {
    try {
      await _hand.load();
      final stored = await _settings.readConnectedSession();
      await replayed;
      if (_recordedThisProcess) return;

      if (_sessionIsUp && _service.proxyCanOutliveInterface) {
        await _restoreAndroid(stored);
      } else if (_sessionIsUp && stored.proxy == null) {
        _record(stored.serverIds);
      } else if (stored.serverIds != null) {
        if (stored.proxy == null) {
          _noteSystemStopped(systemKilledTheTunnel(await _processEnd.read()));
        }
        if (!_recordedThisProcess) await _remember(serverIds: null);
      }
    } on StoreFailure {
      await replayed;
      if (_recordedThisProcess || !_service.proxyCanOutliveInterface) return;
      if (!_sessionIsUp) return;
      final kind = await _service.sessionKind();
      if (_recordedThisProcess) return;
      if (kind == VpnSessionKind.proxy) {
        _held = HeldSession.proxy;
        _record(
          null,
          proxy: const SessionProxy(
            mode: ConnectionMode.proxy,
            port: defaultProxyPort,
          ),
        );
      } else if (kind == VpnSessionKind.tunnel) {
        _held = HeldSession.tunnel;
        _changes.add(_handedOver);
      }
    } finally {
      _noteSystemStopped(false);
    }
  }

  /// The plugin names the session. A stored proxy fills in the port and does
  /// not override a tunnel the service is holding.
  Future<void> _restoreAndroid(
    ({List<int>? serverIds, SessionProxy? proxy}) stored,
  ) async {
    final kind = await _service.sessionKind();
    if (_recordedThisProcess) return;
    switch (kind) {
      case VpnSessionKind.tunnel:
        _held = HeldSession.tunnel;
        _record(stored.serverIds);
        if (stored.proxy != null) {
          await _remember(serverIds: stored.serverIds);
        }
      case VpnSessionKind.proxy:
        _held = HeldSession.proxy;
        final proxy = SessionProxy(
          mode: ConnectionMode.proxy,
          port: stored.proxy?.port ?? defaultProxyPort,
        );
        _record(stored.serverIds, proxy: proxy);
        if (stored.proxy != proxy) {
          await _remember(serverIds: stored.serverIds, proxy: proxy);
        }
      case null:
        _held = HeldSession.unknown;
        _record(stored.serverIds, proxy: stored.proxy);
    }
  }

  void _noteSystemStopped(bool stopped) {
    if (_systemStoppedTheTunnel.isCompleted) return;
    _systemStoppedTheTunnel.complete(stopped);
  }

  bool get _sessionIsUp =>
      switch (_service.status.status) {
        VpnStatus.connected || VpnStatus.connecting => true,
        VpnStatus.disconnecting ||
        VpnStatus.disconnected ||
        VpnStatus.error => false,
      } ||
      _service.serverSelection != null;

  /// A start on [serverIds] is being prepared: they are kept from a delete
  /// beside those of the session still running.
  void preparing(List<int> serverIds) => _preparing = serverIds;

  /// The session running until now ends and this one takes its record. It is
  /// held from here until [settled] or [ended], because the core tears a
  /// previous tunnel down from inside its own `connect()`: that teardown's
  /// `disconnected` arrives with the new session already recorded, and reading
  /// it as the new session dropping is what leaves a live server deletable.
  ///
  /// The record is stored before the core is asked, so a process that dies under
  /// the tunnel finds it. The boot count and the process id are stored with
  /// that record, so a later launch can tell a reboot from a kill of that
  /// process. A start also ends an earlier disconnect by hand: a drop after
  /// it is not the user's choice. A takeover noted before this start is
  /// dropped: the next open is a connection this app holds.
  Future<void> started(List<int> serverIds, {SessionProxy? proxy}) async {
    _recordedThisProcess = true;
    _preparing = null;
    _held = proxy == null ? HeldSession.tunnel : HeldSession.proxy;
    _replaced = (serverIds: _handedOver, proxy: _proxy);
    _record(serverIds, proxy: proxy);
    _starting = true;
    // Not awaited: a connect must not wait on the host, and the channel
    // delivers this ahead of any later stop's write.
    unawaited(_hand.write(false));
    await _remember(serverIds: serverIds, proxy: proxy);
    unawaited(_processEnd.rememberBoot());
    unawaited(forgetTunnelTaken());
  }

  /// The connect returned, so a reported drop is this session's own from here.
  /// An `error` or `disconnected` status means that nothing runs: the tunnel did
  /// not stay up, or a disconnect ended the start. The delete guard goes.
  void settled() {
    final starting = _starting;
    _preparing = null;
    _starting = false;
    switch (_service.status.status) {
      case VpnStatus.error || VpnStatus.disconnected:
        ended();
      case VpnStatus.connecting || VpnStatus.connected:
        if (_proxy case final proxy? when starting) {
          final credentials = _service.proxyCredentials;
          _service.rememberProxyCredentials(credentials);
          _record(
            _handedOver,
            proxy: SessionProxy.withReportedLogin(
              mode: proxy.mode,
              port: proxy.port,
              credentials: credentials,
            ),
          );
        }
      case VpnStatus.disconnecting:
        break;
    }
  }

  /// The core refused to begin the replace [started] recorded, and the session
  /// before it runs on. A later start may be [preparing] already.
  void replaceRefused() {
    _starting = false;
    final (:serverIds, :proxy) = _replaced;
    _held = proxy == null ? HeldSession.tunnel : HeldSession.proxy;
    _record(serverIds, proxy: proxy);
    unawaited(_remember(serverIds: serverIds, proxy: proxy));
  }

  /// The user asked to disconnect. A later start in this process does not
  /// connect over that choice.
  void stoppedByUser() {
    _hand.value = true;
    _preparing = null;
    _finish(disconnectedByHand: true);
  }

  /// A disconnect the user asked for is [stoppedByUser], which also remembers
  /// that choice for this process.
  void ended() {
    _preparing = null;
    _finish();
  }

  /// The running session ended on its own. A start being prepared goes on.
  void dropped() {
    if (_starting) return;
    _finish();
  }

  void _finish({bool? disconnectedByHand}) {
    _recordedThisProcess = true;
    _record(null);
    _starting = false;
    unawaited(
      _remember(serverIds: null, disconnectedByHand: disconnectedByHand),
    );
  }

  /// Writes follow one another, so a clear never lands ahead of the record it
  /// meant to clear. A refused write loses only what a relaunch would read.
  Future<void> _remember({
    required List<int>? serverIds,
    SessionProxy? proxy,
    bool? disconnectedByHand,
  }) =>
      _pending = _pending.then((_) async {
        await _settings.setConnectedServerIds(serverIds, proxy: proxy);
        if (disconnectedByHand != null) {
          await _hand.write(disconnectedByHand);
        }
      });

  @override
  bool get isLive => _handedOver != null || _preparing != null || _sessionIsUp;

  @override
  bool carries(SavedServer server) =>
      (_handedOver?.contains(server.id) ?? false) ||
      (_preparing?.contains(server.id) ?? false) ||
      _reported(server);

  bool _reported(SavedServer server) {
    final pool = _service.serverSelection?.servers;
    if (pool == null) return false;

    return pool.any((live) => _matches(live, server));
  }
}
