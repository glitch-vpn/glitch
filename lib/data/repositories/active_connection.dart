// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnEngine, VpnSessionKind, VpnSessionMark;
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:hand_disconnect/hand_disconnect.dart';

import '../../core/result.dart';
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
import '../vpn/session_routing.dart' show SessionRouting;
import '../vpn/vpn_service.dart';
import 'carried_servers.dart';
import 'config_repository.dart';
import 'proxy_settings.dart';
import 'repository_failure.dart';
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
  const LiveBalancedPool(this.count, {this.provider});

  final int count;

  /// Null when the pool mixes providers or holds a row the record cannot name.
  final ConfigProvider? provider;
}

/// Connected, with the session's first report not in yet. The core replays the
/// pool when the status port is registered, so this is a window rather than a
/// standing state — including after process death, where the replay is what
/// repopulates the channel.
final class LiveUnreported extends LiveConnection {
  const LiveUnreported();
}

/// A switch left no confirmed saved selection or server report.
final class LiveUnconfirmed extends LiveConnection {
  const LiveUnconfirmed();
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
    final servers => LiveBalancedPool(
      servers.length,
      provider: _poolProvider(servers, handedOver, groups),
    ),
  };
}

ConfigProvider? _poolProvider(
  List<VpnServerInfo> pool,
  List<int>? handedOver,
  List<ProviderWithServers> groups,
) {
  ConfigProvider? only;
  for (final live in pool) {
    final identified = _identify(live, handedOver, groups);
    if (identified is! LiveSavedServer) return null;
    if (only != null && only.id != identified.provider.id) return null;
    only = identified.provider;
  }
  return only;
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
  unreported;

  /// The mode of a session with no proxy on record. Null while its kind is not
  /// known.
  ConnectionMode? get mode => switch (this) {
    proxy => ConnectionMode.proxy,
    unknown => null,
    tunnel || unreported => ConnectionMode.vpn,
  };
}

/// The core names the protocol it carries the link as, not the scheme it was
/// written with, and reports plain WireGuard as AmneziaWG. Comparing labels
/// directly would never match a `[Interface]` paste against the live pool.
String _reportedLabelOf(ServerProtocol protocol) =>
    protocol == ServerProtocol.wireguard
        ? ServerProtocol.amneziaWg.label
        : protocol.label;

enum ConnectionStartRecord { recorded, cancelled }

sealed class SwitchReconciliation {
  const SwitchReconciliation();
}

final class NoSwitchRecord extends SwitchReconciliation {
  const NoSwitchRecord();
}

final class SwitchConfirmed extends SwitchReconciliation {
  const SwitchConfirmed();
}

final class SwitchRestored extends SwitchReconciliation {
  const SwitchRestored({required this.requested, required this.previous});

  final ServerSelection? requested;
  final ServerSelection? previous;
}

/// How long the core gets to name a session that is up, which it does just
/// after the connect. Some it never names.
const sessionMarkWait = Duration(seconds: 1);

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
  ConnectedSession? _session;
  SessionProxy? _proxy;
  HeldSession _held = HeldSession.unreported;
  List<int>? _preparing;
  bool _clearingForReplacement = false;
  bool _replacementPending = false;
  Map<int, String> _switchLinks = const {};
  Map<int, String> _confirmedSwitchLinks = const {};
  final _unconfirmedServers = <int>{};
  VpnServerSelection? _unconfirmedReport;
  ({
    String id,
    ConnectedSession? previous,
    ConnectedSession? requested,
    bool expectsMark,
  })?
  _unconfirmedChange;

  /// The record [started] took over from.
  ({
    ConnectedSession? session,
    VpnServerSelection? report,
    SessionProxy? proxy,
    HeldSession held,
    VpnStatusUpdate status,
    bool expectsMark,
    bool forGeoFiles,
  })?
  _replaced;

  /// Whether the mark the core tells next names the session on record: this
  /// process started that session or changed it, and has not kept its mark since.
  bool _expectsMark = false;
  bool _recordedThisProcess = false;

  /// The record [_restore] cleared with no session up. On Android it can be of a
  /// headless start, which stores it before it asks the core.
  ConnectedSession? _clearedByRestore;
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
  List<int>? get handedOver => _session?.serverIds;

  String? confirmedSwitchLink(int serverId) => _confirmedSwitchLinks[serverId];

  bool get switchOutcomeUnconfirmed => _unconfirmedServers.isNotEmpty;

  bool lacksConfirmedReport(VpnServerSelection? report) =>
      switchOutcomeUnconfirmed &&
      (report == null || identical(report, _unconfirmedReport));

  /// The core can report the incoming pool before it confirms the handover.
  ({List<int>? servers, VpnServerSelection? report}) carriedBeforeStart(
    VpnServerSelection? report,
  ) {
    final replaced = _replaced;
    return replaced == null
        ? (servers: handedOver, report: report)
        : (servers: replaced.session?.serverIds, report: replaced.report);
  }

  /// The choice recorded with [handedOver].
  ServerSelection? get selection => _session?.selection;

  /// What the session on record took of the routing.
  SessionRouting? get routing => _session?.routing;

  /// Whether the core has the session on record up. One that is starting is on
  /// record before the core answers, and the core can still refuse it.
  bool get confirmed =>
      _replaced == null && _service.status.status == VpnStatus.connected;

  /// The core's mark of the running session where that is the one on record. A
  /// record read back can be of a session that is gone, and the servers the core
  /// reports do not tell: two links can share an endpoint. Null too where the
  /// core names no session within [sessionMarkWait].
  Future<VpnSessionMark?> recordedSessionMark() async {
    if (await _nextMark() == null) return null;
    if (await _markOnRecord() case final mark?) return mark;
    // The isolate that started the session can still be writing its mark.
    await Future<void>.delayed(sessionMarkWait);
    return _markOnRecord();
  }

  Future<VpnSessionMark?> _nextMark() async {
    if (_service.sessionMark case final mark?) return mark;
    try {
      // The stream's own timeout, which also ends the listening.
      return await _service.onSessionMarkChanged.timeout(sessionMarkWait).first;
    } on TimeoutException {
      return null;
    }
  }

  /// The mark the core tells now, where the record holds that very one.
  Future<VpnSessionMark?> _markOnRecord() async {
    final running = _service.sessionMark;
    final session = _session;
    final routing = session?.routing;
    if (running == null || session == null || routing == null) return null;
    if (session.mark == running) return running;
    final ConnectedSession? stored;
    try {
      stored = await _settings.readConnectedSession();
    } on StoreFailure {
      return null;
    }
    if (!identical(_session?.routing, routing) ||
        stored?.mark != running ||
        stored?.routing?.digest != routing.digest ||
        stored?.routing?.awaited?.connection != routing.awaited?.connection) {
      return null;
    }
    _session = _withMark(session, running);
    return running;
  }

  /// The core named the running session.
  void markTold() {
    if (_keepMark()) unawaited(_remember(_session));
  }

  /// Puts the mark on the record, while that waits for geo files: a later
  /// process knows by it that the session is the one on record. Answers whether
  /// there is something to write.
  bool _keepMark() {
    final session = _session;
    final mark = _service.sessionMark;
    if (!_expectsMark ||
        !confirmed ||
        mark == null ||
        session?.routing?.awaited == null) {
      return false;
    }
    _expectsMark = false;
    if (session!.mark == mark) return false;
    _session = _withMark(session, mark);
    return true;
  }

  static ConnectedSession _withMark(
    ConnectedSession session,
    VpnSessionMark mark,
  ) => (
    serverIds: session.serverIds,
    selection: session.selection,
    proxy: session.proxy,
    routing: session.routing,
    mark: mark,
  );

  /// Completes once the session started here is stored with its mark, or the
  /// core gives none in time. A process that ends with the start waits for it.
  Future<void> markRecorded() async {
    if (_expectsMark && _session?.routing?.awaited != null) {
      await _nextMark();
    }
    await recorded;
  }

  /// Null while a tunnel and a proxy take each other's place, as
  /// [heldSession] is unknown then.
  SessionProxy? get proxy => _changesKind ? null : _proxy;

  /// [proxy] as the words name it: a System proxy Windows no longer points at is
  /// a plain one.
  SessionProxy? get namedProxy => _named(proxy);

  SessionProxy? _named(SessionProxy? proxy) => switch (proxy) {
    SessionProxy(mode: ConnectionMode.systemProxy, :final port)
        when _service.systemProxyTaken =>
      SessionProxy.leftBySystem(port: port),
    _ => proxy,
  };

  /// The kind the plugin reported, once known. Until then an Android relaunch
  /// does not call a live session a tunnel. While a tunnel and a proxy take each
  /// other's place either one can be running, so neither is named. The same goes
  /// for a session of unknown kind that is being replaced.
  HeldSession get heldSession => _changesKind ? HeldSession.unknown : _held;

  bool get _changesKind {
    final replaced = _replaced;
    if (replaced == null || !_replacementPending) return false;
    return replaced.held == HeldSession.unknown ||
        (replaced.held == HeldSession.proxy) != (_held == HeldSession.proxy);
  }

  /// The mode of the session a replacement is to end, until the plugin's first
  /// report after the handover: it stops a proxy, or the VPN before one, under
  /// a status of its own.
  ConnectionMode? get replacedMode {
    final replaced = _replaced;
    if (replaced == null ||
        !_replacementPending ||
        !identical(replaced.status, _service.status)) {
      return null;
    }
    return _named(replaced.proxy)?.mode ?? replaced.held.mode;
  }

  /// The user disconnected in this process. A new process starts clear.
  bool get disconnectedByHand => _hand.value;

  /// Completes when the last record of this connection has been written.
  /// A caller that closes the database next waits for this first.
  Future<void> get recorded => _pending;

  /// The servers on record, told as the record changes and once more when the
  /// session on it is [settled].
  Stream<List<int>?> get changes => _changes.stream;

  /// [proxy] is a running proxy whose servers no record names.
  void _record(ConnectedSession? session, {SessionProxy? proxy}) {
    _session = session;
    _proxy = session?.proxy ?? proxy;
    _changes.add(session?.serverIds);
  }

  /// Keep the record when the core replays that a session is live. A proxy on
  /// Windows belongs to the old process even if the service replays a tunnel.
  /// On Android the plugin's session kind wins; the stored proxy supplies the
  /// port, and the login where the settings still hold it.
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
        // A headless start can have stored its record during the replay.
        await _restoreAndroid(
          await _settings.readConnectedSession(),
          stillWanted: () => !_recordedThisProcess,
        );
      } else if (_sessionIsUp && stored?.proxy == null) {
        _record(stored);
      } else if (stored != null) {
        if (stored.proxy == null) {
          // The id list is a delete guard and dies with the tunnel.
          final previousExit = await _processEnd.read();
          if (_recordedThisProcess) return;
          _noteSystemStopped(systemKilledTheTunnel(previousExit));
        }
        if (_service.proxyCanOutliveInterface) {
          _clearedByRestore = await _settings.readConnectedSession();
          if (_recordedThisProcess) return;
        }
        await _remember(null);
      }
    } on StoreFailure {
      await replayed;
      if (!_recordedThisProcess &&
          _service.proxyCanOutliveInterface &&
          _sessionIsUp) {
        await _restoreAndroid(null, stillWanted: () => !_recordedThisProcess);
      }
    } finally {
      _noteSystemStopped(false);
    }
  }

  /// Whether a session is up that nothing in this isolate accounts for. Only
  /// Android has one: a headless start of the same process.
  bool get _sessionIsUnaccounted =>
      _held == HeldSession.unknown &&
      _session == null &&
      _replaced == null &&
      _sessionIsUp;

  /// Whether the running proxy's login is still to be read from its record.
  bool get _proxyLacksLogin =>
      _held == HeldSession.proxy &&
      _replaced == null &&
      _proxy?.canCopyUrl == false &&
      _service.status.status == VpnStatus.connected;

  /// Takes on a session another isolate started, once it is reported connecting
  /// or connected. That isolate stores the record before it asks the core, and
  /// a proxy's login only after the core has taken the start.
  Future<void> adoptReported() async {
    if (_sessionIsUnaccounted) await _adopt();
    if (_proxyLacksLogin) await _completeProxy();
  }

  Future<void> _adopt() async {
    await restored;
    if (!_sessionIsUnaccounted) return;
    ConnectedSession? stored;
    try {
      stored = await _settings.readConnectedSession();
      if (stored == null && !_recordedThisProcess && _sessionIsUnaccounted) {
        stored = _clearedByRestore;
        if (stored != null) unawaited(_remember(stored));
      }
    } on StoreFailure {
      stored = null;
    }
    await _restoreAndroid(stored, stillWanted: () => _sessionIsUnaccounted);
  }

  Future<void> _completeProxy() async {
    final ConnectedSession? stored;
    try {
      stored = await _settings.readConnectedSession();
    } on StoreFailure {
      return;
    }
    final storedProxy = stored?.proxy;
    if (storedProxy == null) return;
    final proxy = await _withStoredLogin(storedProxy);
    if (!_proxyLacksLogin || !proxy.canCopyUrl) return;
    _record(_withStoredProxy(stored, proxy));
  }

  /// Settings that cannot be read cost the proxy its login alone.
  Future<SessionProxy> _withStoredLogin(SessionProxy proxy) async {
    try {
      return proxy.withLoginOf((await _settings.read()).proxy);
    } on StoreFailure {
      return proxy;
    }
  }

  static ConnectedSession? _withStoredProxy(
    ConnectedSession? stored,
    SessionProxy? proxy,
  ) =>
      stored == null
          ? null
          : (
            serverIds: stored.serverIds,
            selection: stored.selection,
            proxy: proxy,
            routing: stored.routing,
            mark: stored.mark,
          );

  /// The plugin names the session. A stored proxy supplies the port and the
  /// login when known. [stillWanted] is asked after the waits, in which a start
  /// or a disconnect can settle what runs.
  Future<void> _restoreAndroid(
    ConnectedSession? recorded, {
    required bool Function() stillWanted,
  }) async {
    final storedProxy = switch (recorded?.proxy) {
      null => null,
      final proxy => await _withStoredLogin(proxy),
    };
    final stored = _withStoredProxy(recorded, storedProxy);
    final kind = await _service.sessionKind();
    if (!stillWanted()) return;
    switch (kind) {
      case VpnSessionKind.tunnel:
        _held = HeldSession.tunnel;
        final tunnel = _withStoredProxy(stored, null);
        _record(tunnel);
        if (stored?.proxy != null) await _remember(tunnel);
      case VpnSessionKind.proxy:
        _held = HeldSession.proxy;
        final proxy = switch (stored?.proxy) {
          final proxy? when proxy.mode == ConnectionMode.proxy => proxy,
          final other => SessionProxy(
            mode: ConnectionMode.proxy,
            port: other?.port,
          ),
        };
        final session = _withStoredProxy(stored, proxy);
        _record(session, proxy: proxy);
        if (stored?.proxy != null && stored?.proxy != proxy) {
          await _remember(session);
        }
      case null:
        _held = HeldSession.unknown;
        _record(stored);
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
  /// A fresh start stores the record before asking the core. During a replace,
  /// both candidates stay in memory and the stored record waits for the result.
  /// A start clears a prior manual disconnect, and a tunnel's clears a prior
  /// takeover, since the user is connected through this app again.
  ///
  /// [forGeoFiles] is a replace the app makes by itself, on the same servers. The
  /// store then keeps the running session's record as [SessionRouting.spent], so
  /// whatever becomes of this replace, the app does not try another.
  ///
  /// A replace asks [lastLook] once that is stored. False puts the running
  /// session's record back and answers [ConnectionStartRecord.cancelled].
  Future<Result<ConnectionStartRecord, RepositoryFailure>> started(
    List<int> serverIds, {
    SessionProxy? proxy,
    ServerSelection? selection,
    SessionRouting? routing,
    bool replacing = false,
    bool forGeoFiles = false,
    Map<int, String> switchLinks = const {},
    bool Function()? stillCurrent,
    Future<bool> Function()? lastLook,
  }) async {
    final preparing = _preparing;
    final kept = forGeoFiles ? _spent(_session) : null;
    if (replacing) {
      final sessionBeforeClear = _session;
      final Result<void, RepositoryFailure> cleared;
      _clearingForReplacement = true;
      try {
        cleared = await _remember(kept);
      } finally {
        _clearingForReplacement = false;
      }
      if (cleared is Err ||
          stillCurrent?.call() == false ||
          await lastLook?.call() == false) {
        final running = _session;
        // A cancelled replacement has cleared the record of a session that goes
        // on. A clear the store refused has left it.
        if (running != null &&
            (cleared is Ok || !identical(running, sessionBeforeClear))) {
          unawaited(_remember(running));
        }
        if (cleared case Err(:final failure)) {
          if (identical(_preparing, preparing)) _preparing = null;
          return Err(failure);
        }
        return const Ok(ConnectionStartRecord.cancelled);
      }
    } else if (stillCurrent?.call() == false) {
      return const Ok(ConnectionStartRecord.cancelled);
    }
    _recordedThisProcess = true;
    if (identical(_preparing, preparing)) _preparing = null;
    _unconfirmedChange = null;
    _switchLinks = switchLinks;
    _replaced = (
      session: forGeoFiles ? kept : _session,
      report: _service.serverSelection,
      proxy: _proxy,
      held: _held,
      status: _service.status,
      expectsMark:
          _expectsMark ||
          (_session?.mark != null && _session?.mark == _service.sessionMark),
      forGeoFiles: forGeoFiles,
    );
    _expectsMark = false;
    _replacementPending = replacing;
    _held = proxy == null ? HeldSession.tunnel : HeldSession.proxy;
    final session = (
      serverIds: serverIds,
      selection: selection,
      proxy: proxy,
      routing: routing,
      mark: null,
    );
    _record(session);
    // Not awaited: a connect must not wait on the host, and the channel
    // delivers this ahead of any later stop's write.
    unawaited(_hand.write(false));
    if (!replacing) await _remember(session);
    unawaited(_processEnd.rememberBoot());
    if (proxy == null) unawaited(forgetTunnelTaken());
    return const Ok(ConnectionStartRecord.recorded);
  }

  static ConnectedSession? _spent(ConnectedSession? session) =>
      session == null
          ? null
          : (
            serverIds: session.serverIds,
            selection: session.selection,
            proxy: session.proxy,
            routing: session.routing?.spent,
            mark: session.mark,
          );

  /// The connect returned, so a reported drop is this session's own from here.
  /// An `error` or `disconnected` status means that nothing runs: the tunnel did
  /// not stay up, or a disconnect ended the start. The delete guard goes.
  /// [keepPreparing] preserves the delete guard for a start taking over.
  void settled({bool keepPreparing = false}) {
    if (!keepPreparing) _preparing = null;
    _replaced = null;
    _unconfirmedServers.clear();
    _unconfirmedReport = null;
    final replacementPending = _replacementPending;
    _replacementPending = false;
    switch (_service.status.status) {
      case VpnStatus.error || VpnStatus.disconnected:
        _finish();
      case VpnStatus.connecting || VpnStatus.connected:
        _confirmedSwitchLinks = _switchLinks;
        _expectsMark = true;
        if (_session case (
          :final serverIds,
          :final selection,
          proxy: SessionProxy(:final mode, port: final port?),
          :final routing,
          mark: _,
        )) {
          final credentials = _service.proxyCredentials;
          _service.rememberProxyCredentials(credentials);
          _record((
            serverIds: serverIds,
            selection: selection,
            proxy: SessionProxy.withReportedLogin(
              mode: mode,
              port: port,
              credentials: credentials,
            ),
            routing: routing,
            mark: null,
          ));
          unawaited(_remember(_session));
        } else {
          if (_keepMark() || replacementPending) {
            unawaited(_remember(_session));
          }
          _changes.add(handedOver);
        }
      case VpnStatus.disconnecting:
        break;
    }
    _switchLinks = const {};
  }

  /// The core refused to begin the replace [started] recorded, and the session
  /// before it runs on. A later start may be [preparing] already.
  void replaceRefused() {
    final replaced = _replaced;
    if (replaced == null) return;
    _replaced = null;
    _replacementPending = false;
    _switchLinks = const {};
    _held = replaced.held;
    _expectsMark = replaced.expectsMark;
    _record(replaced.session, proxy: replaced.proxy);
    _keepMark();
    unawaited(_remember(_session));
  }

  /// The core did not say whether the replace for the geo files went through.
  /// Both sessions run the same servers, so the one before it goes back on
  /// record until a late answer to [requestId] names the other. Without an id
  /// another change took over and no answer comes.
  void geoFilesUnconfirmed(String? requestId) {
    if (_replaced == null) return;
    final requested = _session;
    final links = _switchLinks;
    replaceRefused();
    if (requestId == null) return;
    _switchLinks = links;
    _unconfirmedChange = (
      id: requestId,
      previous: null,
      requested: requested,
      expectsMark: false,
    );
  }

  /// A start ended before the core was asked, and the running session goes on.
  void preparationEnded() => _preparing = null;

  /// Keep the candidate rows guarded until a new session is confirmed or the
  /// tunnel ends. Neither candidate can identify the live pool by index.
  void switchUnconfirmed(String? requestId) {
    final previous = _replaced?.session;
    _unconfirmedChange =
        requestId == null
            ? null
            : (
              id: requestId,
              previous: previous,
              requested: _session,
              expectsMark: _replaced?.expectsMark ?? false,
            );
    _unconfirmedServers.addAll(handedOver ?? const []);
    _unconfirmedServers.addAll(previous?.serverIds ?? const []);
    _expectsMark = false;
    _replaced = null;
    _replacementPending = false;
    _unconfirmedReport = _service.serverSelection;
    _record(null);
    unawaited(_remember(null));
  }

  SwitchReconciliation reconcileSwitch(
    String requestId, {
    required bool switched,
  }) {
    final change = _unconfirmedChange;
    if (change == null || change.id != requestId) return const NoSwitchRecord();
    _unconfirmedChange = null;
    final confirmed = switched ? change.requested : change.previous;
    if (confirmed == null) return const NoSwitchRecord();
    if (switched) _confirmedSwitchLinks = _switchLinks;
    _expectsMark = switched || change.expectsMark;
    _switchLinks = const {};
    _unconfirmedServers.clear();
    _unconfirmedReport = null;
    _record(confirmed);
    _keepMark();
    // A replacement must enter the core with an empty durable record. If its
    // clear is in flight, started writes the confirmed session on refusal.
    if (!_clearingForReplacement) unawaited(_remember(_session));
    if (switched) return const SwitchConfirmed();
    return SwitchRestored(
      requested: change.requested?.selection,
      previous: confirmed.selection,
    );
  }

  /// A start taking over keeps its delete guard when the older start ends.
  void startEnded() => _finish();

  /// The user asked to disconnect, and the stop is still to come. A start asked
  /// for meanwhile can end before it reaches the core, and the choice stands
  /// until one is [started].
  void disconnectAsked() => unawaited(_hand.write(true));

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

  /// The running session ended on its own. A start being prepared goes on. A
  /// replace takes the previous tunnel down itself, save one for the geo files,
  /// which leaves it standing.
  void dropped() {
    if (_replaced case final replaced? when !replaced.forGeoFiles) return;
    _finish();
  }

  void _finish({bool? disconnectedByHand}) {
    _recordedThisProcess = true;
    _expectsMark = false;
    _replaced = null;
    _replacementPending = false;
    _unconfirmedServers.clear();
    _unconfirmedReport = null;
    _unconfirmedChange = null;
    _switchLinks = const {};
    _confirmedSwitchLinks = const {};
    // The next session can be one this process did not start.
    _held =
        _service.proxyCanOutliveInterface
            ? HeldSession.unknown
            : HeldSession.unreported;
    _record(null);
    unawaited(_remember(null, disconnectedByHand: disconnectedByHand));
  }

  /// Writes follow one another, so a clear never lands ahead of the record it
  /// meant to clear.
  Future<Result<void, RepositoryFailure>> _remember(
    ConnectedSession? session, {
    bool? disconnectedByHand,
  }) {
    final write = _pending.then((_) async {
      final result = await _settings.setConnectedServerIds(
        session?.serverIds,
        selection: session?.selection,
        proxy: session?.proxy,
        routing: session?.routing,
        mark: session?.mark,
      );
      if (disconnectedByHand != null) {
        await _hand.write(disconnectedByHand);
      }
      return result;
    });
    _pending = write.then((_) {});
    return write;
  }

  @override
  bool get isLive => _session != null || _preparing != null || _sessionIsUp;

  @override
  bool carries(SavedServer server) =>
      (handedOver?.contains(server.id) ?? false) ||
      (_replaced?.session?.serverIds.contains(server.id) ?? false) ||
      (_preparing?.contains(server.id) ?? false) ||
      _unconfirmedServers.contains(server.id) ||
      _reported(server);

  bool _reported(SavedServer server) {
    final pool = _service.serverSelection?.servers;
    if (pool == null) return false;

    return pool.any((live) => _matches(live, server));
  }
}
