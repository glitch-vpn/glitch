// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_ip_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:glitch/core/l10n/notification_texts.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/db/tables.dart' show CatchAll;
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/data/vpn/route_targets.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/data/vpn/server_relay.dart';
import 'package:glitch/data/vpn/traffic_block.dart';
import 'package:glitch/data/vpn/vpn_service.dart';

import 'link_verdicts.dart';

/// What the core says of a session whose tunnel lost its routes.
const lostTunnelReason = '[Xray] Tunnel lost: its routes are gone';

final testNotificationTexts = notificationTexts(AppLocale.en.buildSync());

/// Stands in for the plugin, which needs a loaded native library the moment it
/// is asked anything. Records what a connection was asked to carry.
class FakeVpnService extends VpnService {
  FakeVpnService({
    Set<VpnEngine> engines = const {VpnEngine.xray},
    ConnectFailure? failure,
    RoutingPlatform? platform,
    LogLevelChoice initialLogLevel = LogLevelChoice.off,
    bool drainsCoreEvents = false,
  }) : this._(
         engines,
         failure,
         platform,
         initialLogLevel,
         drainsCoreEvents,
         [],
         [],
       );

  FakeVpnService._(
    this.engines,
    this.failure,
    RoutingPlatform? platform,
    LogLevelChoice initialLogLevel,
    bool drainsCoreEvents,
    this.logLevelsSet,
    this.verbosityHooks,
  ) : super(
        platform: platform,
        // A real port never answers under fake time, where most tests run.
        drainCoreEvents: drainsCoreEvents ? null : () async {},
        setLogsVerbosity: (verbosity) async {
          final level = LogLevelChoice.values.firstWhere(
            (level) => level.verbosity == verbosity,
          );
          logLevelsSet.add(level);
          for (final hook in verbosityHooks) {
            hook(level);
          }
        },
      ) {
    if (initialLogLevel != LogLevelChoice.off) {
      unawaited(setLogLevel(initialLogLevel));
    }
  }

  final Set<VpnEngine> engines;
  ConnectFailure? failure;

  /// When set, a stop and a start report their steps through the status
  /// stream as the core does: disconnecting then disconnected, connecting then
  /// connected or error. Without it only [status] moves, to connecting and back,
  /// as a start the core took never leaves it at disconnected.
  bool reportsSteps = false;

  /// Whether a VPN connect would raise Windows' administrator prompt.
  bool needsAdministrator = false;

  @override
  Future<bool> connectNeedsAdministrator() async => needsAdministrator;

  /// Holds every stop open until it completes.
  Completer<void>? stopGate;

  /// Holds every start open, after the core was asked, until it completes. A
  /// stop meanwhile abandons that start, as the core's does: it comes up with
  /// nothing.
  Completer<void>? connectGate;
  var _startAbandoned = false;

  /// Holds the stop of every replaced session open, inside the replace, until
  /// it completes. A disconnect meanwhile ends both sessions.
  Completer<void>? replacedStopGate;
  Completer<void>? _replace;

  /// The plugin refuses every replace before it begins, and the running session
  /// goes on. [refusalGate] holds that answer open.
  bool replaceRefused = false;

  /// The answer of every replace that leaves the running session up, or ends it
  /// with [SwitchSessionEnded].
  ConnectFailure? swapFailure;
  Completer<void>? refusalGate;

  /// Whether the core names its sessions, each a turn after `connected`. One
  /// that does not can change none in place.
  bool marksSessions = false;
  var _marks = 0;

  @override
  VpnSessionMark? sessionMark;

  final _marked = StreamController<VpnSessionMark>.broadcast(sync: true);

  @override
  Stream<VpnSessionMark> get onSessionMarkChanged => _marked.stream;

  /// Whether anything waits to hear a mark.
  bool get markAwaited => _marked.hasListener;

  /// Names the running session another way, or [mark].
  void markSession([VpnSessionMark? mark]) {
    final told = sessionMark = mark ?? VpnSessionMark('core:${++_marks}');
    _marked.add(told);
  }

  /// The mark every change in place was asked for, in order.
  final inPlace = <VpnSessionMark>[];

  /// Holds every change in place open, once the core has it.
  Completer<void>? inPlaceGate;

  /// What the core answers to a change in place.
  ConnectFailure? inPlaceFailure;

  /// The engine a start settles on; the first of [engines] where not set.
  VpnEngine? assembledEngine;
  ResolvedRoutes assembledRoutes = ResolvedRoutes.none;

  /// How many starts came this far, whether or not the core was then asked.
  var connectsPrepared = 0;

  /// What the service itself answers before it asks `confirmStart`, as the
  /// Windows traffic block does to a proxy.
  ConnectFailure? refusalBeforeHandover;

  /// Holds that answer until it completes.
  Completer<void>? refusalBeforeHandoverGate;

  /// Delivers the end of a native stop separately from its acknowledgement.
  bool stopReportsLater = false;

  /// What [sessionKind] answers. Null is no report.
  VpnSessionKind? reportedSessionKind;

  /// Holds that answer open until it completes.
  Completer<void>? sessionKindGate;

  /// How many times [sessionKind] was asked.
  int sessionKindReads = 0;

  /// What [systemStartStands] answers.
  bool startStands = true;

  /// Holds that answer open until it completes.
  Completer<void>? startStandsGate;

  /// How many times [systemStartStands] was asked.
  int startStandsReads = 0;

  @override
  Future<bool> systemStartStands() async {
    startStandsReads++;
    await startStandsGate?.future;
    return startStands;
  }

  @override
  ProxyCredentials? proxyCredentials;

  /// The core's own teardown: a start force-cleans a tunnel left in
  /// `disconnecting` and says `disconnected` doing so, with the new session
  /// already recorded.
  bool dropsWhileConnecting = false;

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
  final _sessionChanges = StreamController<VpnSessionChange>.broadcast();
  final _unreadGeoLists = StreamController<Set<String>>.broadcast();

  @override
  Set<String>? unreadGeoLists;

  @override
  Stream<Set<String>> get onUnreadGeoListsChanged => _unreadGeoLists.stream;

  /// The geo lists no engine can read, as the core names them. While there are
  /// some, a change in place says which of them the session runs without.
  final brokenGeoLists = <String>{};

  Set<String> _brokenIn(List<RuleGroupWithRules> groups) => {
    for (final group in groups)
      for (final rule in group.rules)
        if ('${rule.kind.name}:${rule.value}' case final name
            when brokenGeoLists.contains(name))
          name,
  };

  /// Has the core say which geo lists the session runs without.
  void leaveOutGeoLists(Set<String> lists) {
    unreadGeoLists = lists;
    _unreadGeoLists.add(lists);
  }

  List<ParsedServer>? connected;
  String? xrayStrategy;
  String? mihomoStrategy;
  String? fingerprint;
  AppPreferences? preferences;
  VpnNotificationTexts? notification;
  List<RuleGroupWithRules> groups = const [];
  ServerScope? scope;
  String? geoAssetsDir;
  Set<int> geoRuleIdsWithoutFile = const {};
  int disconnects = 0;

  /// What [disconnect] throws, leaving the session up.
  Object? disconnectFailure;

  /// Whether each connect was let raise the administrator prompt, in order.
  final elevationAllowed = <bool>[];

  /// Whether each start asked might have a disabled service enabled.
  final serviceEnabling = <bool>[];

  /// The servers of each connect that took a running session's place, in order.
  final replacements = <List<ParsedServer>>[];

  @override
  Stream<VpnStatusUpdate> get onStatusChanged => _status.stream;

  @override
  Stream<VpnStats> get onStatsChanged => _stats.stream;

  @override
  Stream<VpnExternalIp> get onExternalIpChanged => _externalIp.stream;

  @override
  Stream<VpnServerSelection> get onServerSelectionChanged => _selections.stream;

  @override
  Stream<VpnSessionChange> get onSessionChange => _sessionChanges.stream;

  /// What the core would answer when asked cold, which is what a reconnect
  /// reads to decide whether a tunnel is up.
  VpnStatusUpdate reportedStatus = VpnStatusUpdate.now(VpnStatus.disconnected);

  @override
  VpnStatusUpdate get status => reportedStatus;

  final _systemProxyTakenChanges = StreamController<bool>.broadcast(sync: true);
  bool _taken = false;

  /// Another program sets Windows' proxy elsewhere under the session.
  void takeSystemProxy() => _systemProxyTakenChanges.add(_taken = true);

  @override
  bool get systemProxyTaken => _taken;

  @override
  bool systemProxyEndAsked = false;

  @override
  Stream<bool> get onSystemProxyTakenChanged => _systemProxyTakenChanges.stream;

  @override
  Future<VpnSessionKind?> sessionKind() async {
    sessionKindReads++;
    await sessionKindGate?.future;
    return reportedSessionKind;
  }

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
  bool get coreUnavailable => unavailable;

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
    ServerScope scope = const EveryProviderServers({}),
    AppPreferences? preferences,
    String geoAssetsDir = '',
    Set<int> geoRuleIdsWithoutFile = const {},
    List<ProviderWithServers> providers = const [],
    bool allowElevation = true,
    bool enablesService = false,
    bool replace = false,
    VpnSessionMark? inPlaceOf,
    Set<String>? mayLack,
    void Function(CatchAll catchAll, VpnEngine engine, ResolvedRoutes routes)?
    onAssembled,
    Future<bool> Function()? confirmStart,
  }) async {
    connectsPrepared++;
    if (refusalBeforeHandover case final refused?) {
      await refusalBeforeHandoverGate?.future;
      return Err(refused);
    }
    if (preferences != null) {
      onAssembled?.call(
        preferences.catchAll,
        assembledEngine ?? engines.first,
        assembledRoutes,
      );
    }
    if (confirmStart != null && !await confirmStart()) return const Ok(null);
    elevationAllowed.add(allowElevation);
    serviceEnabling.add(enablesService);
    if (inPlaceOf != null) {
      inPlace.add(inPlaceOf);
      if (inPlaceOf != sessionMark) return Err(_notInPlace);
      _startAbandoned = false;
      await inPlaceGate?.future;
      if (_startAbandoned) return const Err(StartCancelled());
      if (inPlaceFailure case final failed?) {
        if (failed case SwitchSessionEnded()) await _step(VpnStatus.error);
        return Err(failed);
      }
      final leftOut = _brokenIn(groups);
      if (mayLack != null && !mayLack.containsAll(leftOut)) {
        return Err(RulesWouldBeLost(unreadLists: leftOut.difference(mayLack)));
      }
      connected = servers;
      this.groups = groups;
      markSession();
      if (brokenGeoLists.isNotEmpty) leaveOutGeoLists(leftOut);
      return const Ok(null);
    }
    _startAbandoned = false;
    if (dropsWhileConnecting) {
      emit(VpnStatus.disconnected);
      await Future<void>.delayed(Duration.zero);
    }
    if (replace && _sessionIsUp) {
      if (swapFailure case final failed?) {
        await refusalGate?.future;
        if (failed case SwitchSessionEnded()) await _step(VpnStatus.error);
        return Err(failed);
      }
      if (replaceRefused) {
        await refusalGate?.future;
        return const Err(ReplaceRefused());
      }
      replacements.add(servers);
      if (await _stopReplaced()) return const Ok(null);
    }
    if (reportsSteps) await _step(VpnStatus.connecting);
    await connectGate?.future;
    if (_startAbandoned) return const Ok(null);
    unreadGeoLists = null;
    connected = servers;
    xrayStrategy = xrayBalancerStrategy;
    mihomoStrategy = mihomoBalancerStrategy;
    this.fingerprint = fingerprint;
    this.groups = groups;
    this.scope = scope;
    this.preferences = preferences;
    this.notification = notification;
    this.geoAssetsDir = geoAssetsDir;
    this.geoRuleIdsWithoutFile = geoRuleIdsWithoutFile;
    final refused = failure;
    if (reportsSteps) {
      await _step(refused == null ? VpnStatus.connected : VpnStatus.error);
    } else if (refused == null &&
        reportedStatus.status == VpnStatus.disconnected) {
      reportedStatus = VpnStatusUpdate.now(VpnStatus.connecting);
    }
    return refused == null ? const Ok(null) : Err(refused);
  }

  ConnectFailure get _notInPlace =>
      _sessionIsUp ? const ReplaceRefused() : const StartCancelled();

  bool get _sessionIsUp =>
      reportedStatus.status == VpnStatus.connected ||
      reportedStatus.status == VpnStatus.connecting;

  /// The replaced session ends under the status `connecting`. Answers whether a
  /// disconnect ended the replace too.
  Future<bool> _stopReplaced() async {
    final replace = _replace = Completer<void>();
    if (reportsSteps) await _step(VpnStatus.connecting);
    await replacedStopGate?.future;
    _replace = null;
    if (_startAbandoned && reportsSteps) await _step(VpnStatus.disconnected);
    replace.complete();
    return _startAbandoned;
  }

  /// One report with a turn of the event loop after it, as the core's own
  /// reports arrive apart rather than in one microtask.
  Future<void> _step(VpnStatus status) async {
    emit(status);
    await Future<void>.delayed(Duration.zero);
  }

  @override
  Future<void> disconnect() async {
    await stopGate?.future;
    disconnects++;
    if (disconnectFailure case final failure?) throw failure;
    if (_replace case final replace?) {
      _startAbandoned = true;
      await replace.future;
      return;
    }
    for (final gate in [connectGate, inPlaceGate]) {
      if (gate != null && !gate.isCompleted) _startAbandoned = true;
    }
    if (reportsSteps) {
      await _step(VpnStatus.disconnecting);
      if (!stopReportsLater) await _step(VpnStatus.disconnected);
    } else {
      reportedStatus = VpnStatusUpdate.now(VpnStatus.disconnected);
    }
  }

  final _logs = StreamController<VpnLog>.broadcast(sync: true);
  final _connections = StreamController<VpnConnEvent>.broadcast();
  final _refusals = StreamController<ReportedConnectFailure>.broadcast();

  /// What the plugin's rings would hold.
  final loggedLines = <VpnLog>[];
  final loggedConnections = <VpnConnEvent>[];

  /// Every level asked for, in order.
  final List<LogLevelChoice> logLevelsSet;

  /// Run as the core takes a level, before the request returns.
  final List<void Function(LogLevelChoice)> verbosityHooks;

  /// Every inspector switch asked for, in order.
  final inspectorSwitches = <bool>[];

  @override
  Stream<VpnLog> get onLog => _logs.stream;

  @override
  List<VpnLog> get recentLogs => List.unmodifiable(loggedLines);

  @override
  Stream<VpnConnEvent> get onConnection => _connections.stream;

  @override
  List<VpnConnEvent> get recentConnections =>
      List.unmodifiable(loggedConnections);

  @override
  Future<void> setInspector({required bool on}) async =>
      inspectorSwitches.add(on);

  @override
  Stream<ReportedConnectFailure> get onEngineRefused => _refusals.stream;

  void emitLog(VpnLog line) {
    loggedLines.add(line);
    _logs.add(line);
  }

  void emitConnection(VpnConnEvent event) {
    loggedConnections.add(event);
    _connections.add(event);
  }

  /// The session that is up loses its tunnel.
  void loseTunnel() {
    emit(VpnStatus.error, reason: lostTunnelReason);
    tellTunnelLost();
  }

  /// The reason of a [loseTunnel], on the stream of its own.
  void tellTunnelLost() {
    emitEngineRefused(
      EngineRefused(
        kind: EngineRefusalKind.tunnelLost,
        detail: recordRedactor.text(lostTunnelReason),
      ),
    );
  }

  void emitEngineRefused(ReportedConnectFailure refusal) =>
      _refusals.add(refusal);

  void emit(VpnStatus status, {String? reason, String? switching}) {
    reportedStatus = VpnStatusUpdate.now(
      status,
      reason: reason,
      switching: switching,
    );
    _status.add(reportedStatus);
    sessionMark = null;
    if (marksSessions && status == VpnStatus.connected && switching == null) {
      scheduleMicrotask(() {
        if (reportedStatus.status == VpnStatus.connected) markSession();
      });
    }
  }

  /// The core pushes the pool it was handed, and pushes it again whenever a
  /// balancer moves its pick.
  void emitSelection(VpnServerSelection selection) {
    reportedSelection = selection;
    _selections.add(selection);
  }

  void emitStats(VpnStats stats) => _stats.add(stats);

  void emitSwitching() {
    _sessionChanges.add(
      VpnSessionChangeSwitching(
        engine: 'xray',
        from: 'xray',
        at: DateTime.utc(2026),
      ),
    );
  }

  void emitSwitched({String id = '', bool replayed = false}) {
    _sessionChanges.add(
      VpnSessionChangeSwitched(
        id: id,
        engine: 'xray',
        from: 'xray',
        replayed: replayed,
        at: DateTime.utc(2026),
      ),
    );
  }

  void emitSwitchFailure(VpnSessionChangeReason reason, {String id = ''}) {
    _sessionChanges.add(
      VpnSessionChangeFailed(
        id: id,
        engine: 'xray',
        from: 'xray',
        reason: reason,
        at: DateTime.utc(2026),
      ),
    );
  }

  void emitExternalIp({
    String? ipv4,
    String? ipv6,
    String? ipv4Country,
    String? ipv6Country,
    String? ipv4Error,
    String? ipv6Error,
  }) {
    final report = VpnExternalIp(
      ipv4: ipv4,
      ipv6: ipv6,
      ipv4Country: ipv4Country,
      ipv6Country: ipv6Country,
      ipv4Error: ipv4Error,
      ipv6Error: ipv6Error,
      at: DateTime.utc(2026),
    );
    reportedExternalIp = report;
    _externalIp.add(report);
  }

  /// Every link-check batch asked of this fake, in order.
  final checkedLinkBatches = <({List<String> links, String fingerprint})>[];

  /// Per-link stub verdicts; overrides [defaultStubVerdict] when set.
  final Map<String, LinkCheckResult> stubVerdicts = {};

  /// Custom verdict callback when a test wants fingerprint-dependent answers.
  LinkCheckResult Function(String link, String fingerprint)? verdictAnswer;

  /// The core refusing a whole link check, as `LINK_CHECK_FAILED`.
  bool linkCheckFailed = false;

  /// Holds every link check open until it completes.
  Completer<void>? linkCheckGate;

  @override
  Future<Result<List<LinkCheckResult>, LinkCheckRefused>> checkLinks(
    List<String> links, {
    String fingerprint = '',
  }) async {
    checkedLinkBatches.add((links: List.of(links), fingerprint: fingerprint));
    await linkCheckGate?.future;
    if (linkCheckFailed) return const Err(LinkCheckRefused());
    return Ok([
      for (final link in links)
        verdictAnswer?.call(link, fingerprint) ??
            stubVerdicts[link] ??
            defaultStubVerdict(link),
    ]);
  }

  @override
  Stream<PingResult> measurePings(
    List<String> links, {
    required String probeUrl,
    VpnEngine? engine,
    bool checkCut = false,
  }) {
    pingedProbeUrls.add(probeUrl);
    pingedForCut.add(checkCut);
    pingedEngines.add(engine);
    pingedLinks.add(List<String>.of(links));
    pingSubscriptionCancelled = false;
    if (holdPingRun) return _heldPingRun();

    if (pingGate == null) {
      if (pingRunFailed) return Stream<PingResult>.error(const PingRunFailed());
      return Stream<PingResult>.fromIterable(_resultsFor(links));
    }

    late final StreamController<PingResult> controller;
    var ended = false;
    controller = StreamController<PingResult>(
      onListen: () async {
        await pingGate?.future;
        if (!controller.hasListener) return;
        if (pingRunFailed) {
          controller.addError(const PingRunFailed());
        } else {
          for (final result in _resultsFor(links)) {
            if (!controller.hasListener) return;
            controller.add(result);
          }
        }
        if (controller.isClosed) return;
        ended = true;
        await controller.close();
      },
      onCancel: () {
        if (ended) return;
        pingSubscriptionCancelled = true;
        pingCancelCount++;
        if (pingCancelThrows) throw StateError('cancel refused');
      },
    );
    return controller.stream;
  }

  /// The next runs stay open until [endPingRun], so a test can emit each
  /// result. A result after the caller cancels is dropped.
  bool holdPingRun = false;

  /// The latest run's subscription was cancelled.
  bool pingSubscriptionCancelled = false;

  /// How many ping subscriptions this fake has cancelled.
  int pingCancelCount = 0;

  /// The next cancel completes with an error, as a plugin cancel can.
  bool pingCancelThrows = false;

  /// A cancel of a held run that the core never confirms.
  bool pingCancelHangs = false;

  StreamController<PingResult>? _heldPing;

  Stream<PingResult> _heldPingRun() {
    final held = StreamController<PingResult>();
    _heldPing = held;
    late final StreamController<PingResult> relay;
    StreamSubscription<PingResult>? source;
    var ended = false;
    relay = StreamController<PingResult>(
      onListen: () {
        source = held.stream.listen(
          relay.add,
          onError: relay.addError,
          onDone: () {
            ended = true;
            relay.close();
          },
        );
      },
      onCancel: () async {
        if (!ended) {
          pingSubscriptionCancelled = true;
          pingCancelCount++;
        }
        if (pingCancelThrows) throw StateError('cancel refused');
        if (pingCancelHangs) await Completer<void>().future;
        await source?.cancel();
      },
    );
    return relay.stream;
  }

  /// One link's result on the open held run. After the caller cancels, the
  /// result is dropped.
  void emitPing({required int index, required bool alive, int delayMs = -1}) {
    final held = _heldPing;
    if (held == null || held.isClosed || !held.hasListener) return;
    held.add(
      PingResult(
        index: index,
        engine: 'xray',
        alive: alive,
        delayMs: alive ? delayMs : -1,
      ),
    );
  }

  /// Closes the open held run.
  void endPingRun() {
    final held = _heldPing;
    if (held == null || held.isClosed) return;
    held.close();
  }

  /// The open held run fails after whatever [emitPing] already delivered.
  void failPingRun() {
    final held = _heldPing;
    if (held == null || held.isClosed) return;
    held.addError(const PingRunFailed());
    held.close();
  }

  List<PingResult> _resultsFor(List<String> links) {
    final delays = pingDelays;
    if (delays == null) return const [];
    return [
      for (final (index, link) in links.indexed)
        PingResult(
          index: index,
          engine: 'xray',
          alive: delays.containsKey(link),
          delayMs: delays[link] ?? -1,
          error: switch (link) {
            _ when unmeasuredLinks.contains(link) => 'not_measured',
            _ when delays.containsKey(link) => null,
            _ => pingError,
          },
        ),
    ];
  }

  /// The probe address each ping run was asked to measure through.
  final pingedProbeUrls = <String>[];

  /// The engine each ping run was asked to measure on; null is none pinned.
  final pingedEngines = <VpnEngine?>[];

  /// What the core says of a measured link that did not answer.
  String? pingError;

  /// Whether each ping run was asked to look for cut servers.
  final pingedForCut = <bool>[];

  /// The links each ping run was asked to measure.
  final pingedLinks = <List<String>>[];

  /// The latency of each link that answers a ping, in milliseconds; a link not
  /// in it is not alive. Null answers with no results at all.
  Map<String, int>? pingDelays;

  /// The links a ping run answers for without having measured them.
  Set<String> unmeasuredLinks = const {};

  /// The core refusing a whole ping run, as `PING_FAILED`.
  bool pingRunFailed = false;

  /// Holds every ping run open until it completes.
  Completer<void>? pingGate;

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

  /// Whether the core knows of passes.
  bool supportsFetchPass = false;

  @override
  Future<bool> fetchPassSupported() async => supportsFetchPass;

  @override
  Future<FetchPass> openFetchPass(
    String host,
    int port, {
    required List<String> servers,
  }) async {
    fetchPassServers.add(servers);
    throw PlatformException(code: 'FETCH_PASS_FAILED');
  }

  /// The DNS servers every pass was asked for with.
  final List<List<String>> fetchPassServers = [];

  /// Event 601. Empty until [reportBlock].
  final blockReports = StreamController<TrafficBlockReport>.broadcast();

  @override
  Stream<TrafficBlockReport> get onTrafficBlockChanged => blockReports.stream;

  void reportBlock({required bool on, bool linkRelay = false}) =>
      blockReports.add(
        TrafficBlockReport(
          on: on,
          localNetworks: false,
          error: null,
          awaitingKeep: null,
          trial: null,
          notKept: false,
          linkRelay: linkRelay,
        ),
      );
}
