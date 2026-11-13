// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_ip_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../core/result.dart';
import '../repositories/config_repository.dart' show ProviderWithServers;
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';
import '../sources/parsed_server.dart';
import 'engine_support.dart';
import 'installed_apps_source.dart';
import 'record_redaction.dart';
import 'routing_plan.dart';
import 'route_targets.dart';
import 'routing_rules_service.dart';
import 'session_records.dart';
import 'server_relay.dart';

sealed class ConnectFailure {
  const ConnectFailure();
}

final class NothingSelected extends ConnectFailure {
  const NothingSelected();
}

/// No single engine carries every protocol in the group. [available] is what
/// this build does link, which is what tells the user whether another build
/// would help.
final class NoEngineCarriesGroup extends ConnectFailure {
  const NoEngineCarriesGroup({
    required this.protocols,
    required this.available,
  });

  final Set<ServerProtocol> protocols;
  final Set<VpnEngine> available;
}

/// The system consent dialog was declined, which is the one failure here the
/// user can undo by trying again.
final class VpnPermissionDenied extends ConnectFailure {
  const VpnPermissionDenied();
}

/// The plugin refuses the connection with `NOTIFICATIONS_DENIED` when Android
/// declines the notification permission while the tunnel is prepared.
final class NotificationPermissionDenied extends ConnectFailure {
  const NotificationPermissionDenied();
}

final class TunnelSetupFailed extends ConnectFailure {
  const TunnelSetupFailed({this.cause});

  /// The runtime type of what the connect threw, when it was not a refusal the
  /// plugin names. Only the type: the message of an FFI error can quote what it
  /// was handed.
  final String? cause;
}

/// The core accepted the start and then refused it, which arrives on the status
/// stream alone as `VpnStatus.error` with a reason ([VpnService.onEngineRefused]).
final class EngineRefused extends ConnectFailure {
  const EngineRefused({required this.kind, required this.detail, this.engine});

  final EngineRefusalKind kind;

  /// The engine the last connect of this process handed the start to; null
  /// when the session predates this process.
  final VpnEngine? engine;

  /// The core's reason, redacted: the text can quote a link or an address.
  final RedactedText detail;
}

/// A rule routes to a named server, group or chain and the core in the build
/// does not carry named targets (`ROUTE_TARGETS_NOT_IN_BUILD`). Sending the
/// routes anyway would let their traffic through the proxy, so the connect does
/// not start.
final class RouteTargetsNotInBuild extends ConnectFailure {
  const RouteTargetsNotInBuild();
}

/// A rule that routes to a named target matches a geo code the session has no
/// file for. Starting without it would send what it matches to the catch-all.
final class RouteRuleUnresolved extends ConnectFailure {
  const RouteRuleUnresolved(this.value);

  /// What the rule matches.
  final String value;
}

final class EngineStartFailed extends ConnectFailure {
  const EngineStartFailed(this.engine);

  final VpnEngine engine;
}

/// The native library never loaded, so nothing this service offers can work for
/// the rest of the process. Remembered rather than retried per call: the load
/// is what failed, and it is not attempted again.
final class CoreUnavailable extends ConnectFailure {
  const CoreUnavailable();
}

/// The stored configs could not be read, so the tunnel was never asked for. The
/// read path raises its failure instead of returning one, and a connect that
/// lets the throw escape leaves the button dead and silent.
final class ConfigsUnreadable extends ConnectFailure {
  const ConfigsUnreadable();
}

/// The pick was applied in memory and refused by the store, so it holds for this
/// session and is gone at the next launch.
final class SelectionNotSaved extends ConnectFailure {
  const SelectionNotSaved();
}

/// Where traffic leaves toward the internet, one family at a time, as the core
/// observes it from inside the tunnel. This is not the address the client dials
/// in to: a provider routinely terminates ingress and egress separately.
sealed class ExternalAddress {
  const ExternalAddress();
}

final class ExternalAddressReported extends ExternalAddress {
  const ExternalAddressReported(this.value);

  final String value;
}

final class ExternalAddressPending extends ExternalAddress {
  const ExternalAddressPending();
}

final class ExternalAddressDisabled extends ExternalAddress {
  const ExternalAddressDisabled();
}

/// The core's text for this comes from a network stack and can carry the echo
/// URL, so only the fact of the failure is kept.
final class ExternalAddressFailed extends ExternalAddress {
  const ExternalAddressFailed();
}

class ExternalAddresses {
  const ExternalAddresses({required this.ipv4, required this.ipv6});

  factory ExternalAddresses.from(VpnExternalIp report) => ExternalAddresses(
    ipv4: _addressOf(report.ipv4, report.ipv4Error),
    ipv6: _addressOf(report.ipv6, report.ipv6Error),
  );

  static const pending = ExternalAddresses(
    ipv4: ExternalAddressPending(),
    ipv6: ExternalAddressPending(),
  );

  final ExternalAddress ipv4;
  final ExternalAddress ipv6;
}

/// `disabled` is the core's own constant, and a missing address always arrives
/// with it or with the fetch failure text.
ExternalAddress _addressOf(String? value, String? error) => switch ((
  value,
  error,
)) {
  (final String address, _) => ExternalAddressReported(address),
  (_, 'disabled') => const ExternalAddressDisabled(),
  (_, final String _) => const ExternalAddressFailed(),
  _ => const ExternalAddressPending(),
};

typedef LinkedEngineReader = Future<Set<VpnEngine>> Function();

Future<Set<VpnEngine>> _linkedEngines() async =>
    (await GlitchVpnCore.availableEngines()).toSet();

typedef CoreVersionsReader = Future<CoreVersions> Function();

typedef NotificationPermissionRequester = Future<void> Function();

/// Android 13+ shows the prompt and answers at once, before the user has
/// chosen, and the tunnel runs without notifications either way, so the answer
/// is not read.
Future<void> _askNotificationPermission() async {
  await GlitchVpnCore.requestNotificationPermission();
}

class VpnService {
  VpnService({
    GlitchVpnCore? core,
    LinkedEngineReader? readLinkedEngines,
    CoreVersionsReader? readCoreVersions,
    NotificationPermissionRequester? requestNotificationPermission,
    RoutingPlatform? platform,
    InstalledAppsSource? installedAppsSource,
    Future<void> Function()? initializeCore,
    Future<void> Function(int level)? setLogsVerbosity,
    Future<void> Function(bool on)? setConnectionInspector,
  }) : _core = core ?? GlitchVpnCore.instance,
       _initializeCore = initializeCore ?? GlitchVpnCore.initialize,
       _setLogsVerbosity = setLogsVerbosity ?? GlitchVpnCore.setLogsVerbosity,
       _setConnectionInspector =
           setConnectionInspector ?? GlitchVpnCore.setConnectionInspector,
       _readLinkedEngines = readLinkedEngines ?? _linkedEngines,
       _readCoreVersions = readCoreVersions ?? GlitchVpnCore.getCoreVersions,
       _requestNotificationPermission =
           requestNotificationPermission ?? _askNotificationPermission,
       _platform = platform ?? defaultRoutingPlatform(),
       _installedAppsSource =
           installedAppsSource ??
           InstalledAppsSource(core: core, platform: platform);

  final GlitchVpnCore _core;
  final Future<void> Function() _initializeCore;
  final Future<void> Function(int level) _setLogsVerbosity;
  final Future<void> Function(bool on) _setConnectionInspector;
  final LinkedEngineReader _readLinkedEngines;
  final CoreVersionsReader _readCoreVersions;
  final NotificationPermissionRequester _requestNotificationPermission;
  final RoutingPlatform _platform;
  final InstalledAppsSource _installedAppsSource;
  Set<VpnEngine>? _available;
  VpnEngine? _sessionEngineChoice;
  bool _unavailable = false;
  bool _initialized = false;

  Stream<VpnStatusUpdate> get onStatusChanged => _core.onStatusChanged;

  final _disconnectRequests = StreamController<void>.broadcast();

  /// The user's Disconnect in the tunnel notification, or the system revoking
  /// the tunnel: the plugin reports both as one request. A disconnect this
  /// class makes itself ([disconnect]) is never one, so a reader can tell the
  /// user turning the VPN off from its own teardown. Listened to after
  /// [initialize].
  Stream<void> get onDisconnectRequested => _disconnectRequests.stream;

  Stream<VpnStats> get onStatsChanged => _core.onStatsChanged;

  /// Every start the core refused after accepting it, as the plugin reports it:
  /// a status `error` that carries a reason. A refusal of a diagnostics session
  /// is not among them ([onDiagnosticsRefused]): only the user's own session
  /// reaches whoever reads this, and nothing of it is ever hidden.
  Stream<EngineRefused> get onEngineRefused =>
      _refusals().where((_) => !_diagnosticsSession);

  /// The refusals of a diagnostics session ([connectForDiagnostics]), and only
  /// those.
  Stream<EngineRefused> get onDiagnosticsRefused =>
      _refusals().where((_) => _diagnosticsSession);

  Stream<EngineRefused> _refusals() => _core.onStatusChanged
      .where(
        (update) =>
            update.status == VpnStatus.error &&
            (update.reason?.trim().isNotEmpty ?? false),
      )
      .map((update) {
        final reason = update.reason!.trim();
        return EngineRefused(
          kind: engineRefusalKindOf(reason),
          detail: recordRedactor.text(reason),
          engine: _sessionEngineChoice,
        );
      });

  /// Set by [connectForDiagnostics]; cleared by the next [connect] and by
  /// [disconnect], so a refusal the user's own session meets is never taken for
  /// the run's.
  bool _diagnosticsSession = false;

  // What is stored (told by [rememberStored]) and what the last connect handed
  // the core. A session outlives the process, so a relaunch knows the stored
  // records and no connect; a name or host too many is safe.
  var _storedServerHosts = const <String>{};
  var _storedProxyNames = const <String>{};
  var _subscriptionHosts = const <String>{};
  var _sessionServerHosts = const <String>{};
  var _sessionProxyNames = const <String>{};
  var _sessionPoolNames = const <String>{};
  var _redactor = RecordRedactor(
    serverHosts: {},
    subscriptionHosts: {},
    proxyNames: {},
    poolProxyNames: {},
  );

  /// Tells the service every stored server and the hosts every stored
  /// subscription is fetched from. A hop error quotes `host:port`, and mihomo
  /// names a proxy by its link's remark, so what a refusal or a shared record
  /// may carry is every stored one, not only what the last connect used.
  void rememberStored({
    required List<ProviderWithServers> providers,
    required Set<String> subscriptionHosts,
  }) {
    _storedServerHosts = {
      for (final provider in providers)
        for (final saved in provider.servers) saved.host,
    };
    _storedProxyNames = mihomoProxyNames([
      for (final provider in providers)
        for (final saved in provider.servers)
          (name: saved.name, rawLink: saved.rawLink),
    ]);
    _subscriptionHosts = subscriptionHosts;
    _rebuildRedactor();
  }

  /// The last connect: its [pool] is what mihomo names by remark, and the
  /// [named] servers a route picks add their hosts and remarks to what is cut
  /// from text.
  void _knowSession({
    required List<ParsedServer> pool,
    required List<ParsedServer> named,
  }) {
    ProxyLink linkOf(ParsedServer server) => (
      name: server.name,
      rawLink: server.rawLink,
    );
    final servers = [...pool, ...named];
    _sessionServerHosts = {for (final server in servers) server.host};
    _sessionProxyNames = mihomoProxyNames(servers.map(linkOf));
    _sessionPoolNames = mihomoPoolNames(pool.map(linkOf));
    _rebuildRedactor();
  }

  void _rebuildRedactor() {
    _redactor = RecordRedactor(
      serverHosts: {..._storedServerHosts, ..._sessionServerHosts},
      subscriptionHosts: _subscriptionHosts,
      proxyNames: {..._storedProxyNames, ..._sessionProxyNames},
      poolProxyNames: _sessionPoolNames,
    );
  }

  /// What mihomo calls the last connect's own pool, for `routeOutcomeOf`, which
  /// applies it to mihomo's events alone. A stored link outside that pool is
  /// cut from text but never reads as the pool.
  Set<String> get sessionPoolNames => _sessionPoolNames;

  /// The redactor for anything shared or copied, with the hosts and names above.
  RecordRedactor get recordRedactor => _redactor;

  /// The core's lines, scrubbed by the core, at the level [setLogLevel] set.
  Stream<VpnLog> get onLog => _core.onLogsChanged;

  /// The last lines the plugin kept (500). Held in memory only: the plugin's
  /// file logging is never turned on.
  List<VpnLog> get recentLogs => _core.recentLogs;

  LogLevelChoice _logLevel = LogLevelChoice.off;

  /// Off at every launch: nothing persists a level.
  LogLevelChoice get logLevel => _logLevel;

  Future<void> setLogLevel(LogLevelChoice level) async {
    _logLevel = level;
    await _setLogsVerbosity(level.verbosity);
  }

  /// One event per routed connection while [setInspector] is on. The events
  /// carry the source address, so only [RecordRedactor] hands them off the
  /// device.
  Stream<VpnConnEvent> get onConnection => _core.onConnEvent;

  List<VpnConnEvent> get recentConnections => _core.recentConns;

  /// Turns the per-connection events on or off. The plugin initialises itself
  /// when asked first, registering its callbacks a second time, so nothing is
  /// sent before [initialize] has succeeded.
  Future<void> setInspector({required bool on}) async {
    if (!_initialized) return;
    try {
      await _setConnectionInspector(on);
    } catch (_) {
      // The inspector is a view onto the session; a core that refuses it has
      // nothing to show and the connection is unaffected.
    }
  }

  VpnStatusUpdate get status => _core.status;

  /// The pool the engine was handed, as the core reports it. Unlike anything
  /// the app records for itself, this survives process death while the tunnel
  /// stays up on Android.
  VpnServerSelection? get serverSelection => _core.serverSelection;

  Stream<VpnServerSelection> get onServerSelectionChanged =>
      _core.onServerSelectionChanged;

  /// Null until the first in-tunnel fetch of a session completes. The channel
  /// is silent when a session ends, so a reader has to follow the status too.
  VpnExternalIp? get externalIp => _core.externalIp;

  Stream<VpnExternalIp> get onExternalIpChanged => _core.onExternalIpChanged;

  /// Registers the FFI callbacks and replays the live session's status and pool
  /// onto the channels, so it runs on every UI restore and not only at launch.
  ///
  /// The answer is a value rather than a throw because a library that will not
  /// load fails here before anything is watching, where a raised error reaches
  /// nobody who can report it.
  Future<Result<void, ConnectFailure>> initialize() async {
    try {
      await _initializeCore();
    } catch (_) {
      _unavailable = true;
      return const Err(CoreUnavailable());
    }
    _unavailable = false;
    GlitchVpnCore.registerDisconnectPressedHandler(() async {
      _disconnectRequests.add(null);
      await _core.disconnect();
    });
    if (!_initialized) await _silenceCore();
    _initialized = true;
    return const Ok(null);
  }

  /// The core keeps its log level and the inspector as globals across an
  /// isolate restart, and the Windows service keeps them for its next client,
  /// so a launch asks for both off instead of trusting what it finds.
  Future<void> _silenceCore() async {
    _logLevel = LogLevelChoice.off;
    try {
      await _setLogsVerbosity(LogLevelChoice.off.verbosity);
      await _setConnectionInspector(false);
    } catch (_) {
      // Both are views onto the session; a core that refuses them has none.
    }
  }

  /// The engines' versions, each null for an engine the build lacks or did not
  /// stamp. Nothing is read before [initialize] has succeeded: the plugin
  /// would initialise itself, registering its callbacks a second time.
  Future<CoreVersions> coreVersions() async {
    if (!_initialized) return const CoreVersions();
    try {
      return await _readCoreVersions();
    } catch (_) {
      return const CoreVersions();
    }
  }

  /// Android only, and persistent across launches: the plugin runs [handler]
  /// when the system starts the tunnel with no app session behind it, and with
  /// none registered such a start stops at once. It runs after [initialize].
  Future<void> registerSystemStartHandler(
    Future<void> Function(VpnSystemStart start) handler,
  ) async {
    try {
      await GlitchVpnCore.registerSystemStartHandler(handler);
    } on MissingPluginException {
      // A platform without the native side has no system start to register.
    }
  }

  /// An empty answer is the core's "unknown" — it swallows a failed
  /// capabilities read and reports the same thing — so it is not remembered and
  /// a later call can still learn what this build links.
  Future<Set<VpnEngine>> availableEngines() async {
    final known = _available;
    if (known != null) return known;

    final engines = await _readLinkedEngines();
    if (engines.isEmpty) return engines;
    return _available = engines;
  }

  /// The whole group goes to the core in one call: it splits links per line and
  /// balances across them, so the engine has to accept every protocol present.
  ///
  /// [xrayBalancerStrategy] and [mihomoBalancerStrategy] are the choice of each
  /// engine, and the engine the connect starts runs its own. The core reports a
  /// different set per engine and answers
  /// `VpnStatus.error` instead of connecting when it is handed a name the
  /// engine does not know, so one it does not accept falls back to that
  /// engine's default rather than reaching it.
  ///
  /// [fingerprint] is the provider's own uTLS fingerprint, which stands over
  /// the one in [preferences]. The core answers `VpnStatus.error` instead of
  /// connecting when the engine does not list the name, so one it does not list
  /// is left out and the link's own stands.
  ///
  /// [preferences] switches the routing path on: without it the engine is
  /// picked automatically and nothing but the config and balancer reaches the
  /// core. With it the pinned engine mode applies and [groups], the ones in
  /// force on [scope], are planned for the engine settled on and assembled into
  /// routing, DNS, split tunneling and the router strategy.
  Future<Result<void, ConnectFailure>> connect({
    required List<ParsedServer> servers,
    required VpnNotificationTexts notification,
    String? xrayBalancerStrategy,
    String? mihomoBalancerStrategy,
    String? fingerprint,
    List<RuleGroupWithRules> groups = const [],
    ServerScope scope = const EveryProviderServers(),
    AppPreferences? preferences,
    String geoAssetsDir = '',
    Set<int> geoRuleIdsWithoutFile = const {},
    List<ProviderWithServers> providers = const [],
  }) async {
    if (servers.isEmpty) return const Err(NothingSelected());
    if (_unavailable) return const Err(CoreUnavailable());
    _diagnosticsSession = false;

    final available = await availableEngines();
    final protocols = servers.map((s) => s.protocol).toSet();
    final mode = preferences?.engineMode ?? EngineMode.auto;
    // The engine also has to carry the servers a rule names one by one; when no
    // engine does, the pool decides and those rules are marked not carried.
    final named =
        preferences == null
            ? const <ParsedServer>[]
            : namedServerLinks(
              groupsInForce(
                groups: groups,
                scope: scope,
                depth: routingDepthOf(preferences),
              ),
              providers,
            );
    final engine = sessionEngine(
      pool: servers,
      named: named,
      available: available,
      mode: mode,
    );
    if (engine == null) {
      return Err(
        NoEngineCarriesGroup(protocols: protocols, available: available),
      );
    }

    _sessionEngineChoice = engine;
    _knowSession(pool: servers, named: named);
    if (providers.isNotEmpty) {
      rememberStored(
        providers: providers,
        subscriptionHosts: _subscriptionHosts,
      );
    }

    final strategy = balancerStrategyRunning(
      engine,
      storedBalancerStrategy(
        engine,
        xray: xrayBalancerStrategy,
        mihomo: mihomoBalancerStrategy,
      ),
    );

    final wantedFingerprint = fingerprint ?? preferences?.tlsFingerprint;
    final acceptedFingerprint =
        wantedFingerprint != null &&
                fingerprintsFor(engine).contains(wantedFingerprint)
            ? wantedFingerprint
            : '';

    await _requestNotificationPermission();

    final config = servers.map((s) => s.rawLink).join('\n');
    final effectiveStrategy = servers.length > 1 ? strategy : '';

    try {
      if (preferences == null) {
        await _core.connect(
          engine: engine,
          config: config,
          notification: notification,
          balancerStrategy: effectiveStrategy,
          fingerprint: acceptedFingerprint,
        );
      } else {
        final plan = planRouting(
          groups: groups,
          scope: scope,
          depth: routingDepthOf(preferences),
          preferences: preferences,
          engine: engine,
        );
        final need = RoutingRulesService.installedAppsNeed(
          plan.groups,
          plan.catchAll,
        );
        Set<String>? installedApps;
        if (need != InstalledAppsNeed.none) {
          final named = RoutingRulesService.packagesSentThroughTunnel(
            plan.groups,
          );
          switch (await _installedAppsSource.installedPackages(named)) {
            case Ok(:final value):
              installedApps = value;
            case Err(failure: InstalledAppsCoreError())
                when need == InstalledAppsNeed.refuseOnUnknown:
              return const Err(TunnelSetupFailed());
            case Err():
              break;
          }
        }
        final routes = resolveRoutes(
          groups: plan.groups,
          providers: providers,
          engine: engine,
        );
        final assembled = const RoutingRulesService().assemble(
          engine: engine,
          platform: _platform,
          plan: plan,
          scope: scope,
          preferences: preferences,
          installedApps: installedApps,
          geoRuleIdsWithoutFile: geoRuleIdsWithoutFile,
          routes: routes,
        );
        if (assembled.routing?.usesTargets ?? false) {
          if (!await GlitchVpnCore.routeTargetsSupported()) {
            return const Err(RouteTargetsNotInBuild());
          }
        }
        await _core.connect(
          engine: engine,
          config: config,
          notification: notification,
          balancerStrategy: effectiveStrategy,
          fingerprint: acceptedFingerprint,
          routing: assembled.routing,
          dns: assembled.dns,
          domainStrategy: assembled.domainStrategy,
          splitTunnelingType: assembled.splitTunnelingType,
          splitTunnelingApps: assembled.splitTunnelingApps,
          geoAssetsDir: geoAssetsDir,
        );
      }
    } on PlatformException catch (error) {
      return Err(_connectFailureOf(error.code, engine));
    } catch (error) {
      return Err(TunnelSetupFailed(cause: error.runtimeType.toString()));
    }
    return const Ok(null);
  }

  Future<void> disconnect() async {
    await _core.disconnect();
    _diagnosticsSession = false;
  }

  /// A session for one server of a diagnostics run: the pool is [server] alone,
  /// with no routing, DNS or split tunnelling, and the core's exit echo off,
  /// since it would dial a public service the user did not list. [probeUrl] is
  /// the core's own liveness probe for the session, [geoAssetsDir] the folder
  /// of geo files the user's own session reads (xray keeps the matchers of a
  /// session that ran before in the process and reloads them from this folder),
  /// and [notification] the words of the tunnel notification.
  ///
  /// Refusals of the session go to [onDiagnosticsRefused] alone, until the next
  /// [connect] or [disconnect]. Answers the engine the session runs on, which
  /// a relay for the same server is opened on too.
  Future<Result<VpnEngine, ConnectFailure>> connectForDiagnostics(
    ParsedServer server,
    EngineMode engineMode,
    String? fingerprint,
    String probeUrl, {
    required String geoAssetsDir,
    required VpnNotificationTexts notification,
  }) async {
    if (_unavailable) return const Err(CoreUnavailable());

    final available = await availableEngines();
    final engine = sessionEngine(
      pool: [server],
      named: const [],
      available: available,
      mode: engineMode,
    );
    if (engine == null) {
      return Err(
        NoEngineCarriesGroup(
          protocols: {server.protocol},
          available: available,
        ),
      );
    }

    _diagnosticsSession = true;
    _sessionEngineChoice = engine;
    _knowSession(pool: [server], named: const []);

    final acceptedFingerprint =
        fingerprint != null && fingerprintsFor(engine).contains(fingerprint)
            ? fingerprint
            : '';

    await _requestNotificationPermission();

    try {
      await _core.connect(
        engine: engine,
        config: server.rawLink,
        notification: notification,
        balancerStrategy: '',
        fingerprint: acceptedFingerprint,
        probeUrl: probeUrl,
        resolveExternalIp: false,
        geoAssetsDir: geoAssetsDir,
      );
    } on PlatformException catch (error) {
      return Err(_connectFailureOf(error.code, engine));
    } catch (error) {
      return Err(TunnelSetupFailed(cause: error.runtimeType.toString()));
    }
    return Ok(engine);
  }

  /// The notification follows the session and never decides it, so a refusal
  /// here (no tunnel up, a platform without the notification) is not an error.
  Future<void> updateNotificationTexts(VpnNotificationTexts texts) async {
    try {
      await _core.updateNotification(texts: texts);
    } catch (_) {}
  }

  /// A run the core refuses as a whole is [PingRunFailed]; a single link that
  /// fails arrives as a result of its own. With a pinned [engine] a link it
  /// cannot carry arrives not alive, never measured on another engine. With
  /// [probeUrl] the latency is the time of that address through the server; null
  /// keeps the engine's default.
  Future<Result<List<PingResult>, PingRunFailed>> measurePings(
    List<String> links, {
    VpnEngine? engine,
    String? probeUrl,
  }) async {
    try {
      return Ok(
        await GlitchVpnCore.measurePings(
          links,
          engine: engine,
          probeUrl: probeUrl,
        ),
      );
    } on PlatformException catch (error) {
      if (error.code != 'PING_FAILED') rethrow;
      return const Err(PingRunFailed());
    }
  }

  /// Opens a relay whose connections leave through [link], on the pinned
  /// [engine] alone when one is given. It starts no tunnel and changes no
  /// status, so it is safe beside a connection, a proxy-mode session or none.
  Future<Result<ServerRelay, RelayFailure>> openRelay(
    String link, {
    VpnEngine? engine,
  }) async {
    try {
      final relay = await GlitchVpnCore.openLinkRelay(
        link,
        engine: engine,
        idleSec: ServerRelay.idle.inSeconds,
      );
      return Ok(ServerRelay(address: relay.address, close: relay.close));
    } on PlatformException catch (error) {
      return switch (error.code) {
        'LINK_RELAY_NOT_IN_BUILD' => const Err(RelaysNotInBuild()),
        'LINK_RELAY_FAILED' => const Err(RelayRefused()),
        _ => throw error,
      };
    }
  }
}

/// The core refused the whole ping run, so no server has a fresh latency.
final class PingRunFailed {
  const PingRunFailed();
}

/// `DENIED` is what the Android side answers when the consent dialog is
/// declined. Anything else means the tunnel never came up, which is the only
/// other thing a throw out of `connect` can mean.
ConnectFailure _connectFailureOf(String code, VpnEngine engine) =>
    switch (code) {
      'DENIED' => const VpnPermissionDenied(),
      'NOTIFICATIONS_DENIED' => const NotificationPermissionDenied(),
      'ROUTE_TARGETS_NOT_IN_BUILD' => const RouteTargetsNotInBuild(),
      'XRAY_START_FAILED' || 'MIHOMO_START_FAILED' => EngineStartFailed(engine),
      _ => const TunnelSetupFailed(),
    };
