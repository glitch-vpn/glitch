// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:isolate';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_ip_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../core/result.dart';
import '../db/tables.dart' show CatchAll, ConnectionMode;
import '../net/check_addresses.dart' show defaultProbeAddress;
import '../repositories/active_connection.dart' show poolLinkOf;
import '../repositories/config_repository.dart' show ProviderWithServers;
import '../repositories/proxy_settings.dart' show ProxyCredentials;
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/stored_configs.dart';
import '../sources/parsed_server.dart';
import 'engine_support.dart';
import 'installed_apps_source.dart';
import 'link_verdicts.dart';
import 'record_redaction.dart';
import 'routing_plan.dart';
import 'route_targets.dart';
import 'routing_rules_service.dart';
import 'session_records.dart';
import 'server_relay.dart';
import 'server_names.dart';
import 'system_proxy.dart';
import 'system_proxy_session.dart';
import 'traffic_block.dart';
import 'windows_service_presence.dart';

sealed class ConnectFailure {
  const ConnectFailure();

  /// The plugin also set the status to `error` with a reason for this refusal,
  /// which supplies the detailed [EngineRefused] for the connection notice.
  bool get toldByStatus => false;

  /// The session that was running goes on, with its servers and its place as the
  /// stored choice. With none running it fails as any connect does.
  bool get keepsRunningSession => false;

  /// It says why there is no session, which a connected one makes untrue.
  bool get endsOnceConnected => !keepsRunningSession;
}

final class NothingSelected extends ConnectFailure {
  const NothingSelected();
}

/// The selected pool has no engine it can start on. [pinnedEngine] identifies a
/// pin the user can change when another linked engine carries a candidate.
final class NoEngineCarriesGroup extends ConnectFailure {
  const NoEngineCarriesGroup({this.pinnedEngine});

  final VpnEngine? pinnedEngine;
}

/// The system consent dialog was declined. Connecting again shows it once more.
final class VpnPermissionDenied extends ConnectFailure {
  const VpnPermissionDenied();
}

/// Windows' administrator prompt was declined. Connecting again asks once more.
final class AdministratorRightsNeeded extends ConnectFailure {
  const AdministratorRightsNeeded();

  @override
  bool get toldByStatus => true;
}

/// The Windows service does not run, and the connect was not let ask for
/// administrator rights, or the service went away during the start.
final class ServiceNotRunning extends ConnectFailure {
  const ServiceNotRunning();
}

/// Android closed the consent before drawing it. Another app is the
/// always-on VPN. A cancel is [VpnPermissionDenied].
final class ConsentClosedAtOnce extends ConnectFailure {
  const ConsentClosedAtOnce();
}

final class TunnelSetupFailed extends ConnectFailure {
  const TunnelSetupFailed({this.cause});

  /// The runtime type of what the connect threw, when it was not a refusal the
  /// plugin names. Only the type: the message of an FFI error can quote what it
  /// was handed.
  final String? cause;
}

/// The core accepted the start and then refused it, or ended a session that was
/// up, which arrives on the status stream alone as `VpnStatus.error` with a
/// reason ([VpnService.onEngineRefused]).
sealed class ReportedConnectFailure extends ConnectFailure {
  const ReportedConnectFailure();
}

final class EngineRefused extends ReportedConnectFailure {
  const EngineRefused({
    required this.kind,
    required this.detail,
    this.pinnedEngine,
  });

  final EngineRefusalKind kind;

  /// The engine chosen by hand, when it carries none of the servers of the last
  /// connect and another linked engine does ([pinRefusing]).
  final VpnEngine? pinnedEngine;

  /// The core's reason, redacted: the text can quote a link or an address.
  final RedactedText detail;
}

final class ProxyPortInUse extends ReportedConnectFailure {
  const ProxyPortInUse(this.port);

  final int port;
}

/// Windows was not pointed at the proxy: a policy, an app that runs as another
/// account, or a setting that could not be written. The session was ended.
final class SystemProxyRefused extends ReportedConnectFailure {
  const SystemProxyRefused();
}

final class KillSwitchBlocksProxy extends ConnectFailure {
  const KillSwitchBlocksProxy();

  @override
  bool get keepsRunningSession => true;
}

final class AlwaysOnRequiresTunnel extends ConnectFailure {
  const AlwaysOnRequiresTunnel();

  @override
  bool get keepsRunningSession => true;
}

/// A rule routes to a named server, group or chain and the core in the build
/// does not carry named targets (`ROUTE_TARGETS_NOT_IN_BUILD`). Sending the
/// routes anyway would let their traffic through the proxy, so the connect does
/// not start.
final class RouteTargetsNotInBuild extends ConnectFailure {
  const RouteTargetsNotInBuild();
}

/// A rule that no engine takes: one of the user's own that routes to a named
/// target, or any of a provider's, makes no matcher. Starting without it would
/// send what it matches to the catch-all.
final class RuleUnbuildable extends ConnectFailure {
  const RuleUnbuildable(this.ruleId);

  final int ruleId;

  @override
  bool get keepsRunningSession => true;

  @override
  bool get endsOnceConnected => true;
}

final class EngineStartFailed extends ConnectFailure {
  const EngineStartFailed();

  @override
  bool get toldByStatus => true;
}

/// The plugin refused the start with a code the app has no words for. Its
/// status carries the reason ([EngineRefused]); `BUSY` is the one refusal that
/// sets none, and stays a [TunnelSetupFailed].
final class CoreRefusedStart extends ConnectFailure {
  const CoreRefusedStart();

  @override
  bool get toldByStatus => true;
}

/// Android restarted the service after the process died and an app's VPN is up:
/// a restart does not take the VPN from it.
final class AnotherVpnActive extends ConnectFailure {
  const AnotherVpnActive();

  @override
  bool get toldByStatus => true;
}

/// A start that ended before it connected with nothing gone wrong: the person's
/// Disconnect, or a start with no press behind it that found the mode changed
/// from the one it was for. The status reads disconnected.
final class StartCancelled extends ConnectFailure {
  const StartCancelled();

  @override
  bool get toldByStatus => true;
}

/// The app refused a VPN start that no disclosure stood before, because Android
/// does not report the consent. The core was not asked.
final class VpnConsentMissing extends ConnectFailure {
  const VpnConsentMissing();

  @override
  bool get keepsRunningSession => true;
}

/// The plugin refused a replace before it stopped anything, and the running
/// session goes on as it was. The status still reads that session, so there is
/// no error to tell.
final class ReplaceRefused extends ConnectFailure {
  const ReplaceRefused();

  @override
  bool get toldByStatus => true;

  @override
  bool get keepsRunningSession => true;
}

/// A change nobody pressed for would have cost the running session a geo rule
/// that works, or nobody could tell beforehand. Nothing was stopped for it, and
/// there is nothing to tell.
final class RulesWouldBeLost extends ConnectFailure {
  const RulesWouldBeLost({this.unreadLists = const {}});

  /// The geo lists the engine could not read in the new files, as the core names
  /// them. Empty where it was not asked.
  final Set<String> unreadLists;

  @override
  bool get toldByStatus => true;

  @override
  bool get keepsRunningSession => true;
}

/// The new engine did not start. The session that was running is still up,
/// and [server] is what Home calls it.
final class SwitchFailed extends ConnectFailure {
  const SwitchFailed([this.server]);

  final String? server;

  @override
  bool get keepsRunningSession => true;
}

/// The switch ended the tunnel. Status reports the terminal reason.
final class SwitchSessionEnded extends ConnectFailure {
  const SwitchSessionEnded();

  @override
  bool get toldByStatus => true;
}

/// Clearing the stored running identity failed before a switch could begin.
final class SwitchRecordNotSaved extends ConnectFailure {
  const SwitchRecordNotSaved();

  @override
  bool get keepsRunningSession => true;
}

/// The attempted switch did not establish which session is now running.
final class SwitchUnconfirmed extends ConnectFailure {
  const SwitchUnconfirmed({this.requestId});

  final String? requestId;

  // The session that is up may be the old one or the new.
  @override
  bool get endsOnceConnected => false;
}

/// Another request took over before this switch could confirm its outcome.
final class SwitchSuperseded extends ConnectFailure {
  const SwitchSuperseded();

  @override
  bool get toldByStatus => true;
}

/// The core refused to check which engines carry the links (`LINK_CHECK_FAILED`).
final class LinkCheckFailed extends ConnectFailure {
  const LinkCheckFailed();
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

  // The session runs on a choice that is still not saved.
  @override
  bool get endsOnceConnected => false;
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

/// The core judged that the exit carries no IPv6 and reported none, as against
/// an echo that failed for another reason.
final class ExternalAddressAbsent extends ExternalAddress {
  const ExternalAddressAbsent();
}

class ExternalAddresses {
  const ExternalAddresses({
    required this.ipv4,
    required this.ipv6,
    this.country,
  });

  factory ExternalAddresses.from(VpnExternalIp report) => ExternalAddresses(
    ipv4: _addressOf(report.ipv4, report.ipv4Error),
    ipv6:
        report.ipv6 == null && report.ipv6Verdict == VpnIpv6Verdict.absent
            ? const ExternalAddressAbsent()
            : _addressOf(report.ipv6, report.ipv6Error),
    country: (report.ipv4Country ?? report.ipv6Country)?.toLowerCase(),
  );

  static const pending = ExternalAddresses(
    ipv4: ExternalAddressPending(),
    ipv6: ExternalAddressPending(),
  );

  final ExternalAddress ipv4;
  final ExternalAddress ipv6;

  /// The exit's country the core named, the IPv4's else the IPv6's, lower-cased
  /// as the servers table keeps it; null when the core named none.
  final String? country;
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

/// The plugin's reason when the Windows service that carried the session is
/// gone.
const _serviceStoppedReason = 'service stopped';

bool isServiceStopped(VpnStatusUpdate update) =>
    update.status == VpnStatus.error &&
    update.reason?.trim() == _serviceStoppedReason;

/// Why always-on declines a proxy, in the log.
const alwaysOnRequiresTunnelReason = 'Android always-on requires a VPN tunnel';

/// The plugin's code when always-on holds the VPN against a proxy. A fresh
/// start sets the status to `error` with the code inside its reason; a replace
/// leaves the status where it was.
const _alwaysOnRefusal = 'ALWAYS_ON_REQUIRES_VPN';

/// A start the core refused after accepting it, or a session it ended: a status
/// `error` that carries a reason of the engine's. The always-on refusal is told
/// from the connect ([AlwaysOnRequiresTunnel]), so it is not one.
bool isEngineRefusal(VpnStatusUpdate update) {
  final reason = update.reason?.trim() ?? '';
  return update.status == VpnStatus.error &&
      reason.isNotEmpty &&
      !isServiceStopped(update) &&
      !reason.contains(_alwaysOnRefusal);
}

typedef LinkedEngineReader = Future<Set<VpnEngine>> Function();

Future<Set<VpnEngine>> _linkedEngines() async =>
    (await GlitchVpnCore.availableEngines()).toSet();

typedef CoreVersionsReader = Future<CoreVersions> Function();

class VpnService {
  /// How many log lines the plugin's ring keeps, and so how many Logs shows.
  static const logCapacity = 2000;

  VpnService({
    GlitchVpnCore? core,
    LinkedEngineReader? readLinkedEngines,
    CoreVersionsReader? readCoreVersions,
    RoutingPlatform? platform,
    bool? isWindows,
    InstalledAppsSource? installedAppsSource,
    bool useWindowsService = true,
    WindowsServicePresenceSource? installedServicePresence,
    SystemProxy? systemProxy,
    Duration serviceStartTimeout = const Duration(seconds: 15),
    Duration trafficBlockReportTimeout = const Duration(seconds: 2),
    Future<void> Function()? initializeCore,
    Future<void> Function(int level)? setLogsVerbosity,
    Future<void> Function(int lines)? setLogRingLength,
    Future<void> Function(bool on)? setConnectionInspector,
    Future<void> Function()? drainCoreEvents,
  }) : _drainCoreEvents = drainCoreEvents ?? _drainPostedEvents,
       _core = core ?? GlitchVpnCore.instance,
       _initializeCore =
           initializeCore ??
           (() =>
               GlitchVpnCore.initialize(useWindowsService: useWindowsService)),
       _setLogsVerbosity = setLogsVerbosity ?? GlitchVpnCore.setLogsVerbosity,
       _setLogRingLength =
           setLogRingLength ??
           ((lines) => (core ?? GlitchVpnCore.instance).configureLogging(
             maxLogLines: lines,
           )),
       _setConnectionInspector =
           setConnectionInspector ?? GlitchVpnCore.setConnectionInspector,
       _installedServicePresence = installedServicePresence,
       _systemProxy = systemProxy,
       _serviceStartTimeout = serviceStartTimeout,
       _trafficBlockReportTimeout = trafficBlockReportTimeout,
       _readLinkedEngines = readLinkedEngines ?? _linkedEngines,
       _readCoreVersions = readCoreVersions ?? GlitchVpnCore.getCoreVersions,
       _platform = platform ?? defaultRoutingPlatform(),
       _isWindows =
           isWindows ?? defaultTargetPlatform == TargetPlatform.windows,
       _installedAppsSource =
           installedAppsSource ??
           InstalledAppsSource(core: core, platform: platform);

  final GlitchVpnCore _core;
  final Future<void> Function() _drainCoreEvents;

  /// Set only where the core runs in the installed service: an installed
  /// release copy on Windows. A portable copy and a debug build run the core in
  /// their own process, which needs the administrator whatever the service is.
  final WindowsServicePresenceSource? _installedServicePresence;

  /// Set only on Windows, the one system whose proxy setting the app changes.
  final SystemProxy? _systemProxy;
  late final SystemProxySession? _systemProxySession = switch (_systemProxy) {
    null => null,
    final setting => SystemProxySession(
      setting: setting,
      coreStatuses: _core.onStatusChanged,
      coreStatus: () => _core.status,
      stopCore: () async {
        await _core.disconnect();
        await _waitForStop(() => _core.status, _core.onStatusChanged);
      },
    ),
  };

  /// How long a connect waits for the service to start.
  final Duration _serviceStartTimeout;

  /// How long a proxy start waits for the service's first word on the block.
  /// The replay follows registration of the status port; a service that says
  /// nothing in this time is not known to be holding.
  final Duration _trafficBlockReportTimeout;
  final Future<void> Function() _initializeCore;
  final Future<void> Function(int level) _setLogsVerbosity;
  final Future<void> Function(int lines) _setLogRingLength;
  final Future<void> Function(bool on) _setConnectionInspector;
  final LinkedEngineReader _readLinkedEngines;
  final CoreVersionsReader _readCoreVersions;
  final RoutingPlatform _platform;
  final bool _isWindows;

  bool get proxyCanOutliveInterface => _platform == RoutingPlatform.android;
  final InstalledAppsSource _installedAppsSource;
  Set<VpnEngine>? _available;
  late final Future<Result<void, ConnectFailure>> _initialization =
      _initialize();
  bool _unavailable = false;
  bool _initialized = false;
  bool _stoppingOnPurpose = false;
  bool _endingWindowsSession = false;

  /// Quit and Windows ending the session. A killed process does not set this,
  /// so a disconnect during the handshake ends the recorded session.
  bool get stoppingOnPurpose => _stoppingOnPurpose;

  bool get _refusesConnect => _stoppingOnPurpose || _endingWindowsSession;

  /// Bumped when the user disconnects, so a connect still waiting on verdicts
  /// does not start the tunnel after the stop has returned.
  int _connectGeneration = 0;
  late final _verdictCache = LinkVerdictCache(checkLinks);

  /// True after [initialize] failed, for the rest of the process.
  bool get coreUnavailable => _unavailable;

  LinkVerdicts get linkVerdicts => _verdictCache.snapshot;

  Stream<void> get onLinkVerdicts => _verdictCache.onCached;

  /// The core's status, except that a System proxy session is connected only
  /// once Windows points at it ([SystemProxySession]).
  Stream<VpnStatusUpdate> get onStatusChanged =>
      _systemProxySession?.onStatusChanged ?? _core.onStatusChanged;

  /// Event 601, including the replay when a status port is registered. A
  /// disconnect does not end it: the block outlives the session.
  Stream<TrafficBlockReport> get onTrafficBlockChanged =>
      _core.onTrafficBlockChanged.map(TrafficBlockReport.fromPlugin);

  /// The last 601, null until the service has reported one.
  TrafficBlockReport? get trafficBlock {
    final event = _core.trafficBlock;
    return event == null ? null : TrafficBlockReport.fromPlugin(event);
  }

  /// Windows kill switch. [keepWithinSeconds] makes a turn-on wait to be kept;
  /// [keepTrial] is that keep. The two are never sent together.
  Future<TrafficBlockAnswer> setTrafficBlock({
    required bool on,
    int? keepWithinSeconds,
    int? keepTrial,
  }) async {
    try {
      final result = await GlitchVpnCore.setTrafficBlock(
        on: on,
        keepWithinSeconds: keepWithinSeconds,
        keepTrial: keepTrial,
      );
      return TrafficBlockAnswer.fromPlugin(result);
    } on PlatformException {
      return TrafficBlockAnswer.failed;
    }
  }

  Stream<VpnStats> get onStatsChanged => _core.onStatsChanged;

  /// Every [isEngineRefusal] the plugin reports.
  Stream<ReportedConnectFailure> get onEngineRefused {
    // Before the first event only a connected session is known to be up: a
    // listener that attaches over anything else cannot tell a failed start
    // from a lost session.
    var sessionWasUp = status.status == VpnStatus.connected;
    return onStatusChanged.expand((update) {
      if (update.status == VpnStatus.connected) sessionWasUp = true;
      if (update.status == VpnStatus.connecting) sessionWasUp = false;
      return [
        if (isEngineRefusal(update))
          _reportedFailure(update.reason!.trim(), sessionWasUp: sessionWasUp),
      ];
    });
  }

  ReportedConnectFailure _reportedFailure(
    String reason, {
    required bool sessionWasUp,
  }) {
    if (reason == systemProxyRefusedReason) return const SystemProxyRefused();
    if (_proxyPortFromReason(reason) case final port?) {
      return ProxyPortInUse(port);
    }
    return EngineRefused(
      kind: engineRefusalKindOf(reason, sessionWasUp: sessionWasUp),
      detail: recordRedactor.text(reason),
      pinnedEngine: _pinRefusingLastConnect,
    );
  }

  /// Unknown to a process that attaches to a start it did not make.
  VpnEngine? _pinRefusingLastConnect;

  // What is stored (told by [rememberStored]) and what the last connect handed
  // the core. A session outlives the process, so a relaunch knows the stored
  // records and no connect; a name or host too many is safe. What leaves either
  // is kept apart, so a large refresh pushes no name of a session out.
  var _storedNames = const ServerNames();
  var _subscriptionHosts = const <String>{};
  var _sessionNames = const ServerNames();
  final _departedStoredNames = DepartedServerNames();
  final _departedSessionNames = DepartedServerNames();
  var _sessionPoolNames = const <String>{};
  var _redactedHosts = const <String>{};
  var _redactedPaths = const <String>{};
  var _redactedNames = const <String>{};
  var _redactedPoolNames = const <String>{};
  var _proxyCredentials = const <ProxyCredentials>{};
  var _redactedProxyCredentials = const <ProxyCredentials>{};
  List<ProviderWithServers>? _rememberedProviders;
  Future<void>? _rememberingStored;
  var _storedRecordsVersion = 0;
  var _waitingForStoredRecords = false;
  var _redactor = RecordRedactor(
    serverHosts: {},
    subscriptionHosts: {},
    proxyNames: {},
    poolProxyNames: {},
  );

  /// Tells the service the proxy modes' login and password. A pair stays cut
  /// after the settings replace it, for as long as the process holds records,
  /// which may still carry it.
  void rememberProxyCredentials(ProxyCredentials? credential) {
    if (credential == null || _proxyCredentials.contains(credential)) return;
    _proxyCredentials = {..._proxyCredentials, credential};
    _rebuildRedactor();
  }

  /// Tells the service every stored server and the hosts every stored
  /// subscription is fetched from. A hop error quotes `host:port`, and mihomo
  /// names a proxy by its link's remark, so what a refusal or a shared record
  /// may carry is every stored one, not only what the last connect used.
  void rememberStored({
    required List<ProviderWithServers> providers,
    required Set<String> subscriptionHosts,
  }) {
    _waitingForStoredRecords = false;
    final last = _rememberedProviders;
    if (last != null &&
        const SetEquality<String>().equals(
          subscriptionHosts,
          _subscriptionHosts,
        ) &&
        last.length == providers.length &&
        last.indexed.every(
          (entry) => identical(entry.$2.servers, providers[entry.$1].servers),
        )) {
      return;
    }
    _rememberedProviders = providers;
    _departedStoredNames.keepWhatLeft(
      ServerNames(hosts: _subscriptionHosts),
      ServerNames(hosts: subscriptionHosts),
    );
    _subscriptionHosts = subscriptionHosts;
    final version = ++_storedRecordsVersion;
    final count = providers.fold<int>(
      0,
      (sum, group) => sum + group.servers.length,
    );
    if (count > storedConfigPortion) {
      _rememberingStored = _rememberLargeStore(providers, version);
      return;
    }
    _rememberingStored = null;
    final servers = [for (final provider in providers) ...provider.servers];
    final found = ServerHostsAndPaths();
    for (final saved in servers) {
      found.add(host: saved.host, rawLink: saved.rawLink);
    }
    _replaceStoredNames(
      ServerNames(
        hosts: found.hosts,
        paths: found.paths,
        proxyNames: mihomoProxyNames([
          for (final saved in servers)
            (name: saved.name, rawLink: saved.rawLink),
        ]),
      ),
    );
  }

  void _replaceStoredNames(ServerNames names) {
    _departedStoredNames.keepWhatLeft(_storedNames, names);
    _storedNames = names;
    _rebuildRedactor();
  }

  Future<void> _rememberLargeStore(
    List<ProviderWithServers> providers,
    int version,
  ) async {
    try {
      final found = ServerHostsAndPaths();
      final names = <ProxyLink>[];
      for (final group in providers) {
        for (final portion in group.servers.slices(storedConfigPortion)) {
          if (_storedRecordsVersion != version) return;
          for (final row in portion) {
            found.add(host: row.host, rawLink: row.rawLink);
            names.add((name: row.name, rawLink: row.rawLink));
          }
          await nextStoredConfigPortion();
        }
      }
      final proxyNames = await mihomoProxyNamesInPortions(names);
      if (_storedRecordsVersion != version) return;
      _replaceStoredNames(
        ServerNames(
          hosts: found.hosts,
          paths: found.paths,
          proxyNames: proxyNames,
        ),
      );
      _rememberingStored = null;
    } on Object {
      // Keep the conservative redactor until another snapshot is prepared.
      if (_storedRecordsVersion == version) _rememberedProviders = null;
    }
  }

  @visibleForTesting
  Future<void> get storedRecordsReady =>
      _rememberingStored ?? Future<void>.value();

  void waitForStoredRecords() => _waitingForStoredRecords = true;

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
    final found = ServerHostsAndPaths();
    for (final server in servers) {
      found.add(host: server.host, rawLink: server.rawLink);
    }
    final names = ServerNames(
      hosts: found.hosts,
      paths: found.paths,
      proxyNames: mihomoProxyNames(servers.map(linkOf)),
    );
    _departedSessionNames.keepWhatLeft(_sessionNames, names);
    _sessionNames = names;
    _sessionPoolNames = mihomoPoolNames(pool.map(linkOf));
    _rebuildRedactor();
  }

  void _rebuildRedactor() {
    final ServerNames(:hosts, :paths, :proxyNames) = _storedNames
        .union(_sessionNames)
        .union(_departedStoredNames.names)
        .union(_departedSessionNames.names);
    final allHosts = {...hosts, ..._subscriptionHosts};
    const equality = SetEquality<String>();
    if (equality.equals(_redactedHosts, allHosts) &&
        equality.equals(_redactedPaths, paths) &&
        equality.equals(_redactedNames, proxyNames) &&
        equality.equals(_redactedPoolNames, _sessionPoolNames) &&
        const SetEquality<ProxyCredentials>().equals(
          _redactedProxyCredentials,
          _proxyCredentials,
        )) {
      return;
    }
    _redactedProxyCredentials = _proxyCredentials;
    _redactedHosts = allHosts;
    _redactedPaths = paths;
    _redactedNames = proxyNames;
    _redactedPoolNames = _sessionPoolNames;
    _redactor = RecordRedactor(
      serverHosts: hosts,
      subscriptionHosts: _subscriptionHosts,
      serverPaths: paths,
      proxyNames: proxyNames,
      poolProxyNames: _sessionPoolNames,
      proxyCredentials: _proxyCredentials,
    );
  }

  /// What mihomo calls the last connect's own pool, for `routeOutcomeOf`, which
  /// applies it to mihomo's events alone. A stored link outside that pool is
  /// cut from text but never reads as the pool.
  Set<String> get sessionPoolNames => _sessionPoolNames;

  /// The redactor for anything shared or copied, with the hosts and names above.
  RecordRedactor get recordRedactor =>
      _waitingForStoredRecords || _rememberingStored != null
          ? RecordRedactor.pendingStore
          : _redactor;

  /// The core's lines, scrubbed by the core.
  Stream<VpnLog> get onLog => _core.onLogsChanged;

  /// The last lines the plugin kept ([logCapacity]). Held in memory only: the
  /// plugin's file logging is never turned on.
  List<VpnLog> get recentLogs => _core.recentLogs;

  Stream<VpnLog> get onSessionLog => onLog.where(_visibleInSession);

  List<VpnLog> get recentSessionLogs =>
      recentLogs.where(_belongsToSession).toList();

  LogLevelChoice _logLevel = LogLevelChoice.off;
  int _runsHoldingDebugLevel = 0;
  // Filtering lasts through the final restore request, while the core can
  // still emit Debug lines.
  int _runsFilteringSessionLines = 0;
  // The plugin ring and the stream share each line. The mark must not keep
  // a line alive after the ring evicts it.
  final _diagnosticOnly = Expando<bool>();

  /// Off at every launch: nothing persists a level.
  LogLevelChoice get logLevel => _logLevel;

  bool _belongsToSession(VpnLog line) => _diagnosticOnly[line] != true;

  bool _visibleInSession(VpnLog line) =>
      _belongsToSession(line) &&
      (_runsFilteringSessionLines == 0 || _logLevel.admits(line.level));

  Future<void> setLogLevel(LogLevelChoice level) async {
    _logLevel = level;
    if (await initialize() case Err()) return;
    if (_runsHoldingDebugLevel == 0) {
      await _setLogsVerbosity(_logLevel.verbosity);
    }
  }

  /// The core posts its lines to this isolate's message queue, which keeps
  /// their order: once a message posted now arrives, every line posted before
  /// it has been handled.
  static Future<void> _drainPostedEvents() async {
    final port = ReceivePort();
    port.sendPort.send(null);
    await port.first;
  }

  Future<void> withDiagnosticLogging(Future<void> Function() collect) async {
    if (await initialize() case Err()) return collect();
    final logs = onLog.listen((line) {
      if (!_logLevel.admits(line.level)) _diagnosticOnly[line] = true;
    });
    _runsHoldingDebugLevel++;
    _runsFilteringSessionLines++;
    try {
      await _setLogsVerbosity(LogLevelChoice.debug.verbosity);
      await collect();
    } finally {
      try {
        if (--_runsHoldingDebugLevel == 0) {
          await _setLogsVerbosity(_logLevel.verbosity);
          await _drainCoreEvents();
        }
      } finally {
        _runsFilteringSessionLines--;
        unawaited(logs.cancel());
      }
    }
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

  VpnStatusUpdate get status => _systemProxySession?.status ?? _core.status;

  /// Whether the running System proxy session lost Windows' setting to another
  /// program or the person ([SystemProxySession.settingTaken]).
  bool get systemProxyTaken => _systemProxySession?.settingTaken ?? false;

  Stream<bool> get onSystemProxyTakenChanged =>
      _systemProxySession?.onSettingTakenChanged ?? const Stream.empty();

  bool get systemProxyEndAsked => _systemProxySession?.endAsked ?? false;

  void dispose() => _systemProxySession?.dispose();

  /// The session the Android service holds, including across a relaunch.
  /// Null off Android, while none is held, or when the read fails.
  Future<VpnSessionKind?> sessionKind() => GlitchVpnCore.sessionKind();

  /// Whether the Android system start this runs in still stands. False once a
  /// disconnect has cancelled it. True outside such a start.
  Future<bool> systemStartStands() => GlitchVpnCore.systemStartStands();

  /// Credentials reported by the plugin for a proxy started in this isolate.
  ProxyCredentials? get proxyCredentials {
    final reported = _core.proxyCredentials;
    return reported == null
        ? null
        : ProxyCredentials(login: reported.user, password: reported.pass);
  }

  /// The pool the engine was handed, as the core reports it. Unlike anything
  /// the app records for itself, this survives process death while the tunnel
  /// stays up on Android.
  VpnServerSelection? get serverSelection => _core.serverSelection;

  Stream<VpnServerSelection> get onServerSelectionChanged =>
      _core.onServerSelectionChanged;

  /// The geo lists the session runs without since its engine cannot read them,
  /// as the rules name them. Null until the core says, and with no session.
  Set<String>? get unreadGeoLists => _core.unreadGeoLists;

  Stream<Set<String>> get onUnreadGeoListsChanged =>
      _core.onUnreadGeoListsChanged;

  Stream<VpnSessionChange> get onSessionChange => _core.onSessionChange;

  /// Names the running session for [connect]'s `inPlaceOf`. The core tells it
  /// just after `connected`, and it is null until then, while a change is open
  /// and for a proxy.
  VpnSessionMark? get sessionMark => _core.sessionMark;

  Stream<VpnSessionMark> get onSessionMarkChanged => _core.onSessionMarkChanged;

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
  Future<Result<void, ConnectFailure>> initialize() => _initialization;

  Future<Result<void, ConnectFailure>> _initialize() async {
    try {
      await _initializeCore();
    } catch (_) {
      _unavailable = true;
      return const Err(CoreUnavailable());
    }
    await _silenceCore();
    _initialized = true;
    return const Ok(null);
  }

  /// The core keeps its log level and the inspector as globals across an
  /// isolate restart, and the Windows service keeps them for its next client,
  /// so a launch asks for both off instead of trusting what it finds. The ring
  /// length is set here too, once, since the plugin starts at its own default.
  Future<void> _silenceCore() async {
    try {
      await _setLogRingLength(logCapacity);
    } catch (_) {
      // The ring keeps its own length; Logs still bounds its list.
    }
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
    if (await initialize() case Err()) return const {};

    final engines = await _readLinkedEngines();
    if (engines.isEmpty) return engines;
    return _available = engines;
  }

  /// The whole group goes to the core in one call: it splits links per line and
  /// balances across them, so the engine has to accept every link present.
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
  /// [preferences] selects the connection mode and supplies the engine and
  /// routing settings. [groups] are every stored one, planned on [scope] for the
  /// chosen engine. Split tunneling applies to Android VPN sessions.
  ///
  /// For a VPN connection, [allowElevation] false skips the administrator prompt. With no
  /// running service the answer is [ServiceNotRunning]. An installed copy
  /// starts a stopped service itself; a service that does not start in time is
  /// [ServiceNotRunning] too. It raises the prompt only with [enablesService],
  /// for a press on Connect: once, to enable a service that is disabled.
  ///
  /// [replace] puts this session in the place of the running one
  /// (`docs/map/vpn.md`, *A reconnect is one replace*).
  ///
  /// [inPlaceOf], which needs [replace], names the one session this may take the
  /// place of, under its standing tunnel, on the same servers, route targets and
  /// engine ([confirmStart] sees to that). Where that cannot be done nothing is
  /// stopped, started or asked of the person: [ReplaceRefused] while a session
  /// is up, else [StartCancelled].
  ///
  /// [confirmStart] is asked last, with nothing left to wait for before the
  /// core but Windows' proxy setting, where the running session has to give it
  /// back. False starts nothing, which is [Ok]. A traffic block that came on
  /// while it was asked still refuses a proxy.
  ///
  /// [onAssembled] is told before that where the session sends the traffic no
  /// rule takes, the engine it runs and the targets its `route` rules go to.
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
    // Before any line of this connect can be logged, and whether or not the
    // interface watches the settings.
    final storedProxy = preferences?.proxy;
    rememberProxyCredentials(storedProxy?.credentials);
    final proxy = preferences?.sessionProxy;
    final proxyAuth =
        proxy?.mode == ConnectionMode.proxy && storedProxy?.auth == true;
    final credentials = proxyAuth ? storedProxy?.credentials : null;
    if (proxyAuth && credentials == null) return const Err(ConfigsUnreadable());
    bool killSwitchBlocksProxy() =>
        proxy != null && _isWindows && trafficBlock?.on == true;

    final generation = _connectGeneration;
    if (servers.isEmpty) return const Err(NothingSelected());
    if (_unavailable) return const Err(CoreUnavailable());
    if (_refusesConnect) return const Err(TunnelSetupFailed());

    // A quit, or Windows ending the session, refuses the start. A disconnect
    // while this call waited does not start the tunnel after the stop has
    // returned.
    Result<void, ConnectFailure>? abandoned() {
      if (_refusesConnect) return const Err(TunnelSetupFailed());
      if (generation != _connectGeneration) return const Ok(null);
      return null;
    }

    Future<Result<void, ConnectFailure>?> declined() async {
      if (abandoned() case final answer?) return answer;
      if (confirmStart != null && !await confirmStart()) return const Ok(null);
      return abandoned();
    }

    var elevationAllowed = proxy == null && allowElevation;
    if (_installedServicePresence case final presenceSource?
        when proxy == null) {
      final presence = await _readServicePresence(presenceSource);
      if (abandoned() case final failure?) return failure;
      if (presence != WindowsServicePresence.absent) {
        elevationAllowed = false;
        if (allowElevation) {
          var running = await _startService(presenceSource);
          if (abandoned() case final failure?) return failure;
          if (!running &&
              enablesService &&
              await _enableDisabledService(presenceSource)) {
            if (abandoned() case final failure?) return failure;
            running = await _startService(presenceSource);
          }
          if (abandoned() case final failure?) return failure;
          if (!running) return const Err(ServiceNotRunning());
        }
      }
    }

    final initialization = await initialize();
    if (abandoned() case final failure?) return failure;
    if (initialization case final Err<void, ConnectFailure> failure) {
      return failure;
    }
    if (proxy != null && _isWindows) await _awaitTrafficBlock();
    if (abandoned() case final failure?) return failure;
    if (killSwitchBlocksProxy()) return const Err(KillSwitchBlocksProxy());
    final available = await availableEngines();
    if (abandoned() case final failure?) return failure;
    final mode = preferences?.engineMode ?? EngineMode.auto;
    final wantedFingerprint = fingerprint ?? preferences?.tlsFingerprint;
    // The engine also has to carry the servers a rule names one by one; when no
    // engine does, the pool decides and those rules are marked not carried.
    final inForce =
        preferences == null
            ? const <RuleGroupWithRules>[]
            : groupsInForce(groups: groups, scope: scope);
    final targets = routeTargetLinks(inForce, providers);

    if (abandoned() case final failure?) return failure;
    final checked = await ensureLinkVerdictBatches(
      verdictBatchesForConnect(
        pool: servers,
        routeTargets: [
          ...targets.named,
          ...targets.firstHops,
          ...targets.laterHops,
          ...targets.groupMembers,
        ],
        wantedFingerprint: wantedFingerprint,
      ),
    );
    if (abandoned() case final failure?) return failure;
    final LinkVerdicts verdicts;
    switch (checked) {
      case Ok(:final value):
        verdicts = value;
      case Err():
        return const Err(LinkCheckFailed());
    }

    final engine = sessionEngine(
      pool: servers,
      named: targets.named,
      firstHops: targets.firstHops,
      laterHops: targets.laterHops,
      available: available,
      mode: mode,
      verdicts: verdicts,
      fingerprint: wantedFingerprint,
    );
    final refusingPin = pinRefusing(
      servers,
      available,
      mode,
      verdicts: verdicts,
      fingerprint: wantedFingerprint,
    );
    if (engine == null) {
      return Err(NoEngineCarriesGroup(pinnedEngine: refusingPin));
    }
    _pinRefusingLastConnect = refusingPin;

    // A change in place keeps what the running session is known by, and one that
    // is given up leaves that session running.
    void knowSession() => _knowSession(
      pool: servers,
      named: [
        ...targets.named,
        ...targets.firstHops,
        ...targets.laterHops,
        ...targets.groupMembers,
      ],
    );
    if (inPlaceOf == null) knowSession();
    if (providers.isNotEmpty && _rememberedProviders == null) {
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

    final acceptedFingerprint = effectiveFingerprintFor(
      engine,
      wantedFingerprint,
    );

    final config = servers.map((s) => s.rawLink).join('\n');
    final effectiveStrategy = servers.length > 1 ? strategy : '';

    final systemProxy = _systemProxySession;
    int? handover;
    var accepted = false;
    try {
      var assembled = const AssembledRouting();
      if (preferences != null) {
        final plan = planRouting(
          groups: groups,
          scope: scope,
          depth: routingDepthOf(preferences),
          preferences: preferences,
          engine: engine,
        );
        final need =
            proxy == null
                ? RoutingRulesService.installedAppsNeed(
                  plan.groups,
                  plan.catchAll,
                )
                : InstalledAppsNeed.none;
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
          verdicts: verdicts,
        );
        assembled = const RoutingRulesService().assemble(
          engine: engine,
          platform: _platform,
          plan: plan,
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
        onAssembled?.call(assembled.catchAll, engine, routes);
      }
      if (await declined() case final answer?) return answer;
      if (systemProxy != null) {
        handover = await systemProxy.handOver(
          port: proxy?.mode == ConnectionMode.systemProxy ? proxy?.port : null,
        );
        if (abandoned() case final answer?) return answer;
      }
      if (killSwitchBlocksProxy()) return const Err(KillSwitchBlocksProxy());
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
        splitTunnelingApps:
            preferences == null ? null : assembled.splitTunnelingApps,
        geoAssetsDir: preferences == null ? '' : geoAssetsDir,
        probeUrl: preferences?.effectiveProbeAddress ?? defaultProbeAddress,
        proxyPort: proxy?.port,
        proxyAuth: proxy == null || proxyAuth,
        proxyUser: credentials?.login,
        proxyPass: credentials?.password,
        allowElevation: elevationAllowed,
        replace: replace,
        inPlaceOf: inPlaceOf,
        mayLack: mayLack,
      );
      accepted = true;
      if (inPlaceOf != null) knowSession();
    } on PlatformException catch (error) {
      switch (error.code) {
        case 'REPLACE_CANCELLED':
          return const Err(StartCancelled());
        // Over a running session Android refuses the proxy before it stops
        // anything and sets no error status. The person is told from this
        // result, once.
        case _alwaysOnRefusal:
          return const Err(AlwaysOnRequiresTunnel());
        case 'SWAP_LOSES_RULES':
          return Err(
            RulesWouldBeLost(unreadLists: _geoListsNamedIn(error.message)),
          );
        case 'SWAP_FAILED':
          return const Err(SwitchFailed());
        case 'SWAP_RESTORE_FAILED':
        case 'SWAP_INTERFACE_CHANGED':
          return const Err(SwitchSessionEnded());
        case 'SWAP_UNANSWERED':
          final requestId = error.details;
          return Err(
            SwitchUnconfirmed(
              requestId: requestId is String ? requestId : null,
            ),
          );
        case 'SWAP_SUPERSEDED':
          return const Err(SwitchSuperseded());
      }
      if (replace &&
          (status.status == VpnStatus.connected ||
              status.status == VpnStatus.connecting)) {
        return Err(
          mayLack != null && error.code == 'SWAP_NOT_POSSIBLE'
              ? const RulesWouldBeLost()
              : const ReplaceRefused(),
        );
      }
      if (inPlaceOf != null) return const Err(StartCancelled());
      return Err(_connectFailureOf(error));
    } catch (error) {
      return Err(TunnelSetupFailed(cause: error.runtimeType.toString()));
    } finally {
      if (handover != null) {
        systemProxy?.startAnswered(handover, accepted: accepted);
      }
    }
    return const Ok(null);
  }

  /// The installed service replays event 601 when the status port is
  /// registered, which [initialize] has just done. A proxy start that reads
  /// the block before that replay would come up under it.
  Future<void> _awaitTrafficBlock() async {
    if (trafficBlock != null || _installedServicePresence == null) return;
    final presence = await _readServicePresence(_installedServicePresence);
    // A stopped service reports nothing.
    if (presence != WindowsServicePresence.running || trafficBlock != null) {
      return;
    }
    await _hearTrafficBlock();
  }

  /// Waits for the next event 601, once [after] has said that one is to come.
  Future<void> _hearTrafficBlock({Future<bool> Function()? after}) async {
    final reported = Completer<void>();
    final subscription = onTrafficBlockChanged.listen((_) {
      if (!reported.isCompleted) reported.complete();
    });
    try {
      if (after != null && !await after()) return;
      await reported.future.timeout(_trafficBlockReportTimeout);
    } on TimeoutException {
      // The service said nothing. The block is not known to be on.
    } finally {
      await subscription.cancel();
    }
  }

  /// Starts a stopped service behind a block that holds, as [openFetchPass]
  /// does, and waits for its first word on the block.
  Future<void> startServiceBehindBlock() async {
    final service = _installedServicePresence;
    if (service == null) return;
    await _hearTrafficBlock(after: () => _startService(service));
  }

  /// Whether this process is Windows' administrator, or runs where there is
  /// none to be.
  @visibleForTesting
  Future<bool> isAdministrator() => GlitchVpnCore.isAdmin();

  /// Whether a VPN connect from this process would raise the administrator
  /// prompt: the core runs in the app, and the app is not elevated.
  Future<bool> connectNeedsAdministrator() async {
    if (!_isWindows) return false;
    if (_installedServicePresence case final source?) {
      final presence = await _readServicePresence(source);
      if (presence != WindowsServicePresence.absent) return false;
    }
    return !await isAdministrator();
  }

  Future<bool>? _serviceEnabling;

  /// Windows' question outlives a cancelled connect, so the next press waits
  /// for the answer to the one that stands.
  Future<bool> _enableDisabledService(WindowsServicePresenceSource service) =>
      _serviceEnabling ??= service.enableDisabled().whenComplete(
        () => _serviceEnabling = null,
      );

  /// Whether [service] runs once a stopped one has been given time to start.
  Future<bool> _startService(WindowsServicePresenceSource service) => service
      .ensureRunning()
      .timeout(_serviceStartTimeout, onTimeout: () => false);

  Future<WindowsServicePresence> _readServicePresence(
    WindowsServicePresenceSource source,
  ) => source.read().timeout(
    _serviceStartTimeout,
    onTimeout: () => WindowsServicePresence.stopped,
  );

  Future<void> disconnect() async {
    _connectGeneration++;
    if (_systemProxySession case final systemProxy?) await systemProxy.end();
    await _core.disconnect();
  }

  /// The stop call is acknowledged before the engine and tunnel come down.
  Future<void> waitForStop() => _waitForStop(() => status, onStatusChanged);

  Future<void> _waitForStop(
    VpnStatusUpdate Function() currentStatus,
    Stream<VpnStatusUpdate> changes,
  ) async {
    if (currentStatus().status != VpnStatus.disconnecting) return;
    try {
      await changes
          .where((update) => update.status != VpnStatus.disconnecting)
          .timeout(GlitchVpnCore.stopReportLimit)
          .first;
    } on TimeoutException {
      // The plugin checks a stop that outlived its report window.
      if (currentStatus().status == VpnStatus.disconnecting) {
        await _core.disconnect();
      }
    }
  }

  /// Waits for the stop report, within the runner's end-session budget.
  Future<void> stopForQuit(Future<Result<void, ConnectFailure>> ready) {
    _stoppingOnPurpose = true;
    return _stopForExit(ready);
  }

  /// Windows ending the session stops the app on purpose, as Quit does.
  Future<void> stopForEndSession(Future<Result<void, ConnectFailure>> ready) =>
      stopForQuit(ready);

  Future<void> _stopForExit(Future<Result<void, ConnectFailure>> ready) async {
    _endingWindowsSession = true;
    final stopped = Completer<void>();
    StreamSubscription<VpnStatusUpdate>? reports;
    var quitBudgetExpired = false;
    Future<void> requestAndWait() async {
      if (_systemProxySession case final systemProxy?) {
        await systemProxy.close();
      }
      // The replay selects the core transport and registers the status
      // callback before telling us whether the service already has a tunnel.
      if (await ready case Err()) return;
      if (quitBudgetExpired) return;
      final phase = status.status;
      if (phase == VpnStatus.disconnected) return;
      reports = onStatusChanged.listen((update) {
        if ((update.status == VpnStatus.disconnected ||
                update.status == VpnStatus.error) &&
            !stopped.isCompleted) {
          stopped.complete();
        }
      });
      if (phase != VpnStatus.disconnecting) await disconnect();
      await stopped.future;
    }

    try {
      await requestAndWait().timeout(const Duration(seconds: 3));
    } finally {
      quitBudgetExpired = true;
      await reports?.cancel();
      if (!stopped.isCompleted) stopped.complete();
    }
  }

  /// The notification follows the session and never decides it, so a refusal
  /// here (no tunnel up, a platform without the notification) is not an error.
  Future<void> updateNotificationTexts(VpnNotificationTexts texts) async {
    try {
      await _core.updateNotification(texts: texts);
    } catch (_) {}
  }

  /// Per link, whether each engine can build it under [fingerprint]. A check
  /// the core refuses as a whole is [LinkCheckRefused].
  Future<Result<List<LinkCheckResult>, LinkCheckRefused>> checkLinks(
    List<String> links, {
    String fingerprint = '',
  }) async {
    try {
      return Ok(
        await GlitchVpnCore.checkLinks(links, fingerprint: fingerprint),
      );
    } catch (_) {
      return const Err(LinkCheckRefused());
    }
  }

  Future<Result<LinkVerdicts, LinkCheckRefused>> ensureLinkVerdicts(
    Iterable<String> links, {
    Iterable<String?> fingerprints = const [null],
  }) => _verdictCache.ensure(links, fingerprints: fingerprints);

  Future<Result<LinkVerdicts, LinkCheckRefused>> ensureLinkVerdictBatches(
    Map<String, Set<String>> linksByFingerprint,
  ) => _verdictCache.ensureBatches(linksByFingerprint);

  /// The engine that carries each of [links] on its own under [mode], chosen as
  /// for a connect. A link that no engine allowed here carries is left out, one
  /// that the pinned engine does not carry among them, and so is every link
  /// where the core refuses the check.
  Future<Map<String, VpnEngine>> enginesCarrying(
    Iterable<String> links,
    EngineMode mode,
  ) async {
    final poolLinks = {for (final link in links) link: poolLinkOf(link)};
    if (poolLinks.isEmpty) return const {};
    final available = candidateEngines(await availableEngines());
    switch (await ensureLinkVerdicts(poolLinks.values)) {
      case Err():
        return const {};
      case Ok(value: final verdicts):
        final engines = <String, VpnEngine>{};
        for (final MapEntry(key: link, value: poolLink) in poolLinks.entries) {
          final engine = selectEngine(
            available: available,
            carriesAll: (engine) => verdicts.carries(engine, poolLink) ?? false,
            mode: mode,
          );
          if (engine != null && (verdicts.carries(engine, poolLink) ?? false)) {
            engines[link] = engine;
          }
        }
        return engines;
    }
  }

  /// Each link's result arrives as it is measured. A link that fails carries
  /// its own error, and one that says nothing of its server is not
  /// [PingMeasured.wasMeasured]. A run the core refuses as a whole is a
  /// [PingRunFailed] error on the stream, and cancelling the subscription stops the run in
  /// the core. No concurrency or timeout is sent: the core picks both. With
  /// a pinned [engine] a link it cannot carry arrives not alive, never
  /// measured on another engine. The latency is the time of [probeUrl]
  /// through the server. With [checkCut] a server that answered fails when the
  /// network drops its connections after their first kilobytes. That takes some
  /// thirty times the traffic, so only a ping the user pressed and a
  /// diagnostics run ask for it.
  ///
  /// The core knows a server of the running session by its link alone, so each
  /// goes to it as [poolLinkOf] gives it.
  Stream<PingResult> measurePings(
    List<String> links, {
    required String probeUrl,
    VpnEngine? engine,
    bool checkCut = false,
  }) => _pingRunRefused(
    GlitchVpnCore.measurePings(
      [for (final link in links) poolLinkOf(link)],
      engine: engine,
      probeUrl: probeUrl,
      checkCut: checkCut,
    ),
  );

  /// [measurePings] with every server on its own engine, as one run. A result's
  /// index is the server's place in [servers].
  Stream<PingResult> measurePingsOnEngines(
    List<(String link, VpnEngine engine)> servers, {
    required String probeUrl,
    bool checkCut = false,
  }) {
    final runs = [
      for (final MapEntry(key: engine, value: places)
          in groupBy(
            Iterable<int>.generate(servers.length),
            (place) => servers[place].$2,
          ).entries)
        measurePings(
          [for (final place in places) servers[place].$1],
          engine: engine,
          probeUrl: probeUrl,
          checkCut: checkCut,
        ).map(
          (ping) => PingResult(
            index: places.elementAtOrNull(ping.index) ?? -1,
            engine: ping.engine,
            alive: ping.alive,
            delayMs: ping.delayMs,
            error: ping.error,
          ),
        ),
    ];
    if (runs.length < 2) return runs.firstOrNull ?? const Stream.empty();

    final started = <StreamSubscription<PingResult>>[];
    late final StreamController<PingResult> all;
    all = StreamController(
      onListen: () {
        var running = runs.length;
        for (final run in runs) {
          started.add(
            run.listen(
              all.add,
              onError: all.addError,
              onDone: () {
                if (--running == 0) all.close();
              },
            ),
          );
        }
      },
      onCancel: () => Future.wait([for (final run in started) run.cancel()]),
    );
    return all.stream;
  }

  /// Opens a relay whose connections leave through [link], on the pinned
  /// [engine] alone when one is given. It starts no tunnel and changes no
  /// status, so it is safe beside a connection, a proxy-mode session or none.
  /// A server of the running session is reached through the session, and the
  /// core knows it by the link [poolLinkOf] gives.
  Future<Result<ServerRelay, RelayFailure>> openRelay(
    String link, {
    VpnEngine? engine,
  }) async {
    try {
      final relay = await GlitchVpnCore.openLinkRelay(
        poolLinkOf(link),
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

  /// Whether this core can ask the Windows service for a connection past the
  /// kill switch. An installed service older than the core says so only when it
  /// is asked.
  Future<bool> fetchPassSupported() => GlitchVpnCore.fetchPassSupported();

  /// [GlitchVpnCore.openFetchPass]. An installed copy starts a stopped service
  /// for it, as [connect] does.
  Future<FetchPass> openFetchPass(
    String host,
    int port, {
    required List<String> servers,
  }) async {
    Future<FetchPass> open() =>
        GlitchVpnCore.openFetchPass(host, port, servers: servers);
    try {
      return await open();
    } on PlatformException catch (error) {
      final service = _installedServicePresence;
      if (error.code != 'FETCH_PASS_NO_SERVICE' ||
          service == null ||
          !await _startService(service)) {
        rethrow;
      }
      return open();
    }
  }
}

extension PingMeasured on PingResult {
  /// False where the core could not take the measurement: Windows let no
  /// connection out, no resolver answered, the link has the keys of the
  /// session's tunnel and is not its server, or a start or a change of the Kill
  /// switch ended the run.
  bool get wasMeasured => error != 'not_measured';

  /// The server answered, and the network then dropped its connections after
  /// their first kilobytes. The words are the core's `pinger.ErrCut`. The
  /// Windows service says of such a server only that it is unreachable.
  bool get wasCut =>
      error ==
      'the server stops carrying a connection after its first kilobytes';
}

/// The core refused the whole ping run, so no server has a fresh latency.
/// It is the error on [VpnService.measurePings].
final class PingRunFailed {
  const PingRunFailed();
}

/// A whole-run refusal is [PingRunFailed]. Any other error passes through,
/// and cancelling the returned stream cancels [source].
Stream<PingResult> _pingRunRefused(Stream<PingResult> source) =>
    source.transform(
      StreamTransformer<PingResult, PingResult>.fromHandlers(
        handleError: (
          Object error,
          StackTrace stack,
          EventSink<PingResult> sink,
        ) {
          if (error is PlatformException && error.code == 'PING_FAILED') {
            sink.addError(const PingRunFailed(), stack);
            return;
          }
          sink.addError(error, stack);
        },
      ),
    );

/// `DENIED` is the consent dialog declined. `CONSENT_CLOSED_AT_ONCE` is
/// Android closing it before drawing it, which is another app set as
/// always-on. `ELEVATION_REQUIRED` is Windows' administrator prompt
/// declined. `SERVICE_NOT_RUNNING` is a connect that was not let raise that
/// prompt, and the reason alone is the service gone during any other start.
/// `BUSY` is a session that keeps its status, so it alone is told by the
/// connect. Any other code is a refusal the status tells ([CoreRefusedStart]).
ConnectFailure _connectFailureOf(PlatformException error) => switch (error
    .code) {
  'SERVICE_NOT_RUNNING' => const ServiceNotRunning(),
  _ when error.message == _serviceStoppedReason => const ServiceNotRunning(),
  'DENIED' => const VpnPermissionDenied(),
  'CONSENT_CLOSED_AT_ONCE' => const ConsentClosedAtOnce(),
  'ELEVATION_REQUIRED' => const AdministratorRightsNeeded(),
  'ROUTE_TARGETS_NOT_IN_BUILD' => const RouteTargetsNotInBuild(),
  'XRAY_START_FAILED' || 'MIHOMO_START_FAILED' => const EngineStartFailed(),
  'BUSY' => const TunnelSetupFailed(),
  'SYSTEM_START_CANCELLED' => const StartCancelled(),
  'ANOTHER_VPN_ACTIVE' => const AnotherVpnActive(),
  _ => const CoreRefusedStart(),
};

/// The geo lists a refusal of the core names in its text.
Set<String> _geoListsNamedIn(String? message) => {
  for (final name in RegExp(
    r'geo(?:ip|site):[^\s,]+',
  ).allMatches(message ?? ''))
    name[0]!,
};

final _proxyPortInUseReason = RegExp(
  r'^\[[^\]]+\] Port in use: 127\.0\.0\.1:(\d+)$',
  caseSensitive: false,
);

int? _proxyPortFromReason(String reason) =>
    int.tryParse(_proxyPortInUseReason.firstMatch(reason)?.group(1) ?? '');
