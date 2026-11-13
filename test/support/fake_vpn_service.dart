// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_ip_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:glitch_vpn/core/l10n/notification_texts.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart'
    show EngineMode, engineFor;
import 'package:glitch_vpn/data/vpn/routing_plan.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn/data/vpn/server_relay.dart';
import 'package:glitch_vpn/data/vpn/vpn_service.dart';

final testNotificationTexts = notificationTexts(AppLocale.en.buildSync());

typedef DiagnosticsConnect =
    ({
      ParsedServer server,
      EngineMode engineMode,
      String? fingerprint,
      String probeUrl,
      String geoAssetsDir,
      VpnNotificationTexts notification,
    });

/// Stands in for the plugin, which needs a loaded native library the moment it
/// is asked anything. Records what a connection was asked to carry.
class FakeVpnService extends VpnService {
  FakeVpnService({this.engines = const {VpnEngine.xray}, this.failure});

  final Set<VpnEngine> engines;
  final ConnectFailure? failure;

  /// What the core would report about the live pool. Null is what the real one
  /// answers before the first report of a session lands.
  VpnServerSelection? reportedSelection;

  @override
  VpnServerSelection? get serverSelection => reportedSelection;

  /// Where the core says traffic leaves by. Null is what the real one answers
  /// until the first in-tunnel fetch of a session completes.
  VpnExternalIp? reportedExternalIp;

  @override
  VpnExternalIp? get externalIp => reportedExternalIp;

  final _status = StreamController<VpnStatusUpdate>.broadcast();
  final _stats = StreamController<VpnStats>.broadcast();
  final _externalIp = StreamController<VpnExternalIp>.broadcast();
  final _selections = StreamController<VpnServerSelection>.broadcast();

  List<ParsedServer>? connected;
  String? xrayStrategy;
  String? mihomoStrategy;
  String? fingerprint;
  AppPreferences? preferences;
  List<RuleGroupWithRules> groups = const [];
  ServerScope? scope;
  String? geoAssetsDir;
  Set<int> geoRuleIdsWithoutFile = const {};
  int disconnects = 0;

  @override
  Stream<VpnStatusUpdate> get onStatusChanged => _status.stream;

  @override
  Stream<VpnStats> get onStatsChanged => _stats.stream;

  @override
  Stream<VpnExternalIp> get onExternalIpChanged => _externalIp.stream;

  @override
  Stream<VpnServerSelection> get onServerSelectionChanged => _selections.stream;

  /// What the core would answer when asked cold, which is what a reconnect
  /// reads to decide whether a tunnel is up.
  VpnStatusUpdate reportedStatus = VpnStatusUpdate.now(VpnStatus.disconnected);

  @override
  VpnStatusUpdate get status => reportedStatus;

  /// While set, [initialize] waits for it: the core has not said anything yet.
  Completer<void>? initializing;

  @override
  Future<Result<void, ConnectFailure>> initialize() async {
    await initializing?.future;
    return unavailable ? const Err(CoreUnavailable()) : const Ok(null);
  }

  /// A native library that will not load, which every later call has to answer
  /// for rather than throw over.
  bool unavailable = false;

  @override
  Future<Set<VpnEngine>> availableEngines() async => engines;

  /// What the core would report about its engines; an engine the build lacks
  /// is null.
  CoreVersions reportedCoreVersions = const CoreVersions();

  @override
  Future<CoreVersions> coreVersions() async => reportedCoreVersions;

  @override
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
    connected = servers;
    xrayStrategy = xrayBalancerStrategy;
    mihomoStrategy = mihomoBalancerStrategy;
    this.fingerprint = fingerprint;
    this.groups = groups;
    this.scope = scope;
    this.preferences = preferences;
    this.geoAssetsDir = geoAssetsDir;
    this.geoRuleIdsWithoutFile = geoRuleIdsWithoutFile;
    final refused = failure;
    return refused == null ? const Ok(null) : Err(refused);
  }

  @override
  Future<void> disconnect() async {
    disconnects++;
    diagnosticsSessionUp = false;
  }

  /// Whether a diagnostics session came up and no disconnect followed.
  bool diagnosticsSessionUp = false;

  final _disconnectRequests = StreamController<void>.broadcast();

  @override
  Stream<void> get onDisconnectRequested => _disconnectRequests.stream;

  /// The notification's Disconnect, or the system revoking the tunnel.
  void emitDisconnectRequested() => _disconnectRequests.add(null);

  /// What each diagnostics session was asked for, in order.
  final diagnosticsConnects = <DiagnosticsConnect>[];

  /// What [connectForDiagnostics] answers per server link; a link not in it
  /// connects.
  final diagnosticsFailures = <String, ConnectFailure>{};

  /// Held for a session to connect only when a test releases it.
  Completer<void>? diagnosticsConnecting;

  final _diagnosticsRefusals = StreamController<EngineRefused>.broadcast();

  @override
  Stream<EngineRefused> get onDiagnosticsRefused => _diagnosticsRefusals.stream;

  void emitDiagnosticsRefused(EngineRefused refusal) =>
      _diagnosticsRefusals.add(refusal);

  @override
  Future<Result<VpnEngine, ConnectFailure>> connectForDiagnostics(
    ParsedServer server,
    EngineMode engineMode,
    String? fingerprint,
    String probeUrl, {
    required String geoAssetsDir,
    required VpnNotificationTexts notification,
  }) async {
    diagnosticsConnects.add((
      server: server,
      engineMode: engineMode,
      fingerprint: fingerprint,
      probeUrl: probeUrl,
      geoAssetsDir: geoAssetsDir,
      notification: notification,
    ));
    await diagnosticsConnecting?.future;
    final refused = diagnosticsFailures[server.rawLink];
    if (refused != null) return Err(refused);
    diagnosticsSessionUp = true;
    return Ok(engineFor(engineMode) ?? engines.first);
  }

  final _logs = StreamController<VpnLog>.broadcast();
  final _connections = StreamController<VpnConnEvent>.broadcast();
  final _refusals = StreamController<EngineRefused>.broadcast();

  /// What the plugin's rings would hold.
  final loggedLines = <VpnLog>[];
  final loggedConnections = <VpnConnEvent>[];

  /// Every level and inspector switch asked for, in order.
  final logLevelsSet = <LogLevelChoice>[];
  final inspectorSwitches = <bool>[];

  LogLevelChoice _level = LogLevelChoice.off;

  @override
  LogLevelChoice get logLevel => _level;

  @override
  Stream<VpnLog> get onLog => _logs.stream;

  @override
  List<VpnLog> get recentLogs => List.unmodifiable(loggedLines);

  @override
  Future<void> setLogLevel(LogLevelChoice level) async {
    _level = level;
    logLevelsSet.add(level);
  }

  @override
  Stream<VpnConnEvent> get onConnection => _connections.stream;

  @override
  List<VpnConnEvent> get recentConnections =>
      List.unmodifiable(loggedConnections);

  @override
  Future<void> setInspector({required bool on}) async =>
      inspectorSwitches.add(on);

  @override
  Stream<EngineRefused> get onEngineRefused => _refusals.stream;

  void emitLog(VpnLog line) {
    loggedLines.add(line);
    _logs.add(line);
  }

  void emitConnection(VpnConnEvent event) {
    loggedConnections.add(event);
    _connections.add(event);
  }

  void emitEngineRefused(EngineRefused refusal) => _refusals.add(refusal);

  void emit(VpnStatus status) {
    reportedStatus = VpnStatusUpdate.now(status);
    _status.add(reportedStatus);
  }

  /// The core pushes the pool it was handed, and pushes it again whenever a
  /// balancer moves its pick.
  void emitSelection(VpnServerSelection selection) {
    reportedSelection = selection;
    _selections.add(selection);
  }

  void emitStats(VpnStats stats) => _stats.add(stats);

  void emitExternalIp({
    String? ipv4,
    String? ipv6,
    String? ipv4Error,
    String? ipv6Error,
  }) {
    final report = VpnExternalIp(
      ipv4: ipv4,
      ipv6: ipv6,
      ipv4Error: ipv4Error,
      ipv6Error: ipv6Error,
      at: DateTime.utc(2026),
    );
    reportedExternalIp = report;
    _externalIp.add(report);
  }

  @override
  Future<Result<List<PingResult>, PingRunFailed>> measurePings(
    List<String> links, {
    VpnEngine? engine,
    String? probeUrl,
  }) async {
    pingedProbeUrls.add(probeUrl);
    pingedEngines.add(engine);
    pingedLinks.add(links);
    if (pingRunFailed) return const Err(PingRunFailed());
    final delays = pingDelays;
    if (delays == null) return const Ok([]);
    return Ok([
      for (final (index, link) in links.indexed)
        PingResult(
          index: index,
          engine: 'xray',
          alive: delays.containsKey(link),
          delayMs: delays[link] ?? -1,
        ),
    ]);
  }

  /// The probe address each ping run was asked to measure through; null is the
  /// engine's own.
  final pingedProbeUrls = <String?>[];

  /// The engine each ping run was asked to measure on; null is none pinned.
  final pingedEngines = <VpnEngine?>[];

  /// The links each ping run was asked to measure.
  final pingedLinks = <List<String>>[];

  /// The latency of each link that answers a ping, in milliseconds; a link not
  /// in it is not alive. Null answers with no results at all.
  Map<String, int>? pingDelays;

  /// The core refusing a whole ping run, as `PING_FAILED`.
  bool pingRunFailed = false;

  /// The links a relay was opened through, in order, and the engine pinned.
  final relayLinks = <String>[];
  final relayEngines = <VpnEngine?>[];

  /// Relays still open: one closes when its owner closes it.
  final openRelays = <String>[];

  /// What a relay's address is, by the link it goes through; a link not in the
  /// map gets a made-up loopback address.
  final relayAddresses = <String, String>{};

  /// Links the core refuses to open a relay through.
  final relayRefusals = <String, RelayFailure>{};

  /// Held for a relay to open only when a test releases it.
  Completer<void>? relayOpening;

  @override
  Future<Result<ServerRelay, RelayFailure>> openRelay(
    String link, {
    VpnEngine? engine,
  }) async {
    relayLinks.add(link);
    relayEngines.add(engine);
    await relayOpening?.future;
    final refusal = relayRefusals[link];
    if (refusal != null) return Err(refusal);
    final address =
        relayAddresses[link] ??
        'socks5://user:password@127.0.0.1:${40000 + relayLinks.length}';
    openRelays.add(address);
    return Ok(
      ServerRelay(
        address: address,
        close: () async => openRelays.remove(address),
      ),
    );
  }
}
