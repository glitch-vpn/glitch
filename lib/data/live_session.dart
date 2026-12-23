// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/utils/untrusted_input.dart';
import 'data_providers.dart';
import 'db/app_database.dart';
import 'db/tables.dart' show ConnectionMode;
import 'repositories/active_connection.dart';
import 'repositories/config_repository.dart' show ProviderWithServers;
import 'repositories/proxy_settings.dart';
import 'server_display_name.dart';
import 'sources/parsed_server.dart';
import 'vpn/service_resume.dart';
import 'vpn/session_records.dart' show EngineRefusalKind;
import 'vpn/vpn_service.dart';

part 'live_session.g.dart';

/// Where the tunnel is in its life, as the app shows it.
enum ConnectionPhase {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,

  /// From the server pick until the plugin answers, including a replacement
  /// that brings up a new tunnel. The word and loader wait under a standing
  /// tunnel ([switchQuiet]).
  switching;

  /// The visor holds the loader: coming up, going down, or changing server.
  bool get busy =>
      this == connecting || this == disconnecting || this == switching;

  /// Keeps the session visible while its server changes, including a fallback.
  bool get carriesSession => this == connected || this == switching;
}

/// How long a server change stays on Connected, and how long «Switching»
/// stays once it is shown. One wait, so a short change does not flash and an
/// answer just after the word appears does not flash it away.
const switchQuiet = Duration(milliseconds: 400);

/// The newest status the core reported, null until it has said one. Held as
/// state, not relayed as a stream (`docs/map/data.md`, *A live stream is held
/// as state, never relayed to a screen*).
@Riverpod(keepAlive: true)
class ReportedStatus extends _$ReportedStatus {
  @override
  VpnStatusUpdate? build() {
    final service = ref.watch(vpnServiceProvider);
    var heard = false;
    final subscription = service.onStatusChanged.listen((update) {
      heard = true;
      state = update;
    });
    ref.onDispose(subscription.cancel);
    // The status stream does not replay, and `initialize()` replays a live
    // session once: a home that first listens after that (a relaunch over a
    // live tunnel, where opening the database delays it) would never hear it.
    // When the core has answered and said nothing, what it holds is the answer.
    ref.watch(vpnInitializationProvider.future).whenComplete(() {
      if (!heard && ref.mounted) state = service.status;
    });
    return null;
  }
}

/// The newest session figures the core reported, null until its first report.
@Riverpod(keepAlive: true)
class ReportedStats extends _$ReportedStats {
  @override
  VpnStats? build() {
    final service = ref.watch(vpnServiceProvider);
    final subscription = service.onStatsChanged.listen(
      (stats) => state = stats,
    );
    ref.listen(reportedStatusProvider, (_, update) {
      if (update?.status != VpnStatus.connected) state = null;
    });
    final changes = service.onSessionChange.listen((change) {
      switch (change) {
        case VpnSessionChangeSwitched():
          if (!change.replayed) state = null;
        case VpnSessionChangeSwitching() || VpnSessionChangeFailed():
          break;
      }
    });
    ref.listen(handedOverServersProvider, (_, servers) {
      if (servers == null &&
          ref.read(activeConnectionProvider).switchOutcomeUnconfirmed) {
        state = null;
      }
    });
    ref.onDispose(subscription.cancel);
    ref.onDispose(changes.cancel);
    return null;
  }
}

/// The core pushes the live pool as an event — on every balancer re-pick, and
/// again when `initialize()` re-registers the status port — and reports nothing
/// once a session ends. A standing swap may report its new pool on either
/// side of the success event.
@Riverpod(keepAlive: true)
class ReportedSelectionController extends _$ReportedSelectionController {
  @override
  VpnServerSelection? build() {
    final service = ref.watch(vpnServiceProvider);

    final selections = service.onServerSelectionChanged.listen(
      (report) => state = report,
    );
    final statuses = service.onStatusChanged.listen((update) {
      // A replace that was refused leaves the session up, and the core does not
      // report its pool again.
      state =
          update.status == VpnStatus.connected
              ? state ?? service.serverSelection
              : null;
    });
    final changes = service.onSessionChange.listen((change) {
      switch (change) {
        case VpnSessionChangeSwitched():
          state = service.serverSelection;
        case VpnSessionChangeSwitching() || VpnSessionChangeFailed():
          break;
      }
    });
    ref.onDispose(selections.cancel);
    ref.onDispose(statuses.cancel);
    ref.onDispose(changes.cancel);

    return service.serverSelection;
  }
}

/// Which node the tunnel is on, which is not always the one it was started
/// from: a balancer moves its pick during a session, and a reconnect onto a new
/// selection lands before the app is told.
@riverpod
LiveConnection? liveConnection(Ref ref) {
  final reported = ref.watch(reportedSelectionControllerProvider);
  if (!ref.watch(connectionPhaseProvider).carriesSession) {
    return null;
  }

  final handedOver = ref.watch(handedOverServersProvider);
  if (ref.watch(activeConnectionProvider).lacksConfirmedReport(reported)) {
    return const LiveUnconfirmed();
  }
  return resolveLiveConnection(
    reported,
    handedOver,
    ref.watch(configGroupsProvider).value ?? const [],
  );
}

/// A server change names its requested selection until it settles.
@riverpod
LiveConnection? displayedLiveConnection(Ref ref) {
  final live = ref.watch(liveConnectionProvider);
  return ref.watch(connectionPhaseProvider) == ConnectionPhase.switching
      ? null
      : live;
}

/// The ids the connect handed the core, which the core's own position is read
/// against. They survive the process, so a relaunch over a live tunnel has them
/// once the store answers.
@Riverpod(keepAlive: true)
class HandedOverServers extends _$HandedOverServers {
  @override
  List<int>? build() {
    final active = ref.watch(activeConnectionProvider);

    final changes = active.changes.listen((ids) => state = ids);
    ref.onDispose(changes.cancel);

    return active.handedOver;
  }
}

/// The proxy handed to the core, including on reattach. Read
/// [connectionPhaseProvider] alongside it when the listener must be up. A System
/// proxy Windows no longer points at is a plain one here, so that nothing calls
/// it the system's; [ActiveConnection.proxy] keeps the mode it was started in.
@Riverpod(keepAlive: true)
class RunningProxy extends _$RunningProxy {
  @override
  SessionProxy? build() {
    final active = ref.watch(activeConnectionProvider);
    final service = ref.watch(vpnServiceProvider);
    final changes = active.changes.listen((_) => state = active.namedProxy);
    final takenChanges = service.onSystemProxyTakenChanged.listen(
      (_) => state = active.namedProxy,
    );
    ref.onDispose(changes.cancel);
    ref.onDispose(takenChanges.cancel);
    return active.namedProxy;
  }
}

/// The kind [ActiveConnection] learned from the plugin, or from a start in
/// this process. Listeners of the handover hear a kind that changed with it.
@Riverpod(keepAlive: true)
class HeldSessionKind extends _$HeldSessionKind {
  @override
  HeldSession build() {
    final active = ref.watch(activeConnectionProvider);
    final changes = active.changes.listen((_) {
      state = active.heldSession;
    });
    ref.onDispose(changes.cancel);
    return active.heldSession;
  }
}

@riverpod
bool connectedTunnel(Ref ref) {
  if (!ref.watch(reportedConnectedProvider)) return false;
  if (ref.watch(runningProxyProvider) != null) return false;
  return switch (ref.watch(heldSessionKindProvider)) {
    HeldSession.unknown || HeldSession.proxy => false,
    HeldSession.tunnel || HeldSession.unreported => true,
  };
}

/// The mode of the session that is up, or null while Android has not said and
/// no proxy is on record, and while a start has yet to hand its session over.
/// A change of mode compares this with the one chosen.
@riverpod
ConnectionMode? runningSessionMode(Ref ref) {
  final phase = ref.watch(connectionPhaseProvider);
  if (!phase.carriesSession && phase != ConnectionPhase.connecting) return null;
  final proxy = ref.watch(runningProxyProvider);
  if (proxy != null) return proxy.mode;
  if (phase == ConnectionPhase.connecting &&
      ref.watch(handedOverServersProvider) == null) {
    return null;
  }
  return ref.watch(heldSessionKindProvider).mode;
}

/// The mode the words for the session take: the session's own until it has
/// stopped. With none up, or while its kind is not known, the chosen mode.
@riverpod
ConnectionMode statusMode(Ref ref) {
  final running = ref.watch(runningSessionModeProvider);
  // Both tell of a replacement: its record, and the stop of what it replaces.
  ref.watch(handedOverServersProvider);
  ref.watch(reportedStatusProvider);
  final replaced = ref.watch(activeConnectionProvider).replacedMode;
  if (replaced ?? running case final mode?) return mode;
  if (ref.watch(connectionPhaseProvider) == ConnectionPhase.disconnecting) {
    final proxy = ref.watch(runningProxyProvider);
    if (proxy != null) return proxy.mode;
    final held = ref.watch(heldSessionKindProvider);
    if (ref.watch(handedOverServersProvider) != null &&
        (held == HeldSession.tunnel || held == HeldSession.unreported)) {
      return ConnectionMode.vpn;
    }
  }
  return ref.watch(preferencesProvider).value?.connectionMode ??
      ConnectionMode.vpn;
}

/// Whether the words for the session say proxy.
@riverpod
bool sessionReadsAsProxy(Ref ref) =>
    ref.watch(statusModeProvider) != ConnectionMode.vpn;

/// Exit addresses belong to one session, including under a standing tunnel.
@Riverpod(keepAlive: true)
class ExternalAddressesController extends _$ExternalAddressesController {
  @override
  ExternalAddresses build() {
    final service = ref.watch(vpnServiceProvider);

    final addresses = service.onExternalIpChanged.listen(
      (report) => state = ExternalAddresses.from(report),
    );
    final statuses = service.onStatusChanged.listen((update) {
      if (update.status != VpnStatus.connected) {
        state = ExternalAddresses.pending;
      } else if (service.externalIp case final reported?
          when state == ExternalAddresses.pending) {
        state = ExternalAddresses.from(reported);
      }
    });
    final changes = service.onSessionChange.listen((change) {
      final refresh = switch (change) {
        VpnSessionChangeSwitched() => true,
        VpnSessionChangeFailed(:final reason) =>
          reason.leavesPreviousSessionRunning,
        VpnSessionChangeSwitching() => false,
      };
      if (!refresh) return;
      final reported = service.externalIp;
      state =
          reported == null
              ? ExternalAddresses.pending
              : ExternalAddresses.from(reported);
    });
    ref.listen(handedOverServersProvider, (_, servers) {
      if (servers == null &&
          ref.read(activeConnectionProvider).switchOutcomeUnconfirmed) {
        state = ExternalAddresses.pending;
      }
    });
    ref.onDispose(addresses.cancel);
    ref.onDispose(statuses.cancel);
    ref.onDispose(changes.cancel);

    final reported =
        ref.read(activeConnectionProvider).switchOutcomeUnconfirmed
            ? null
            : service.externalIp;
    return reported == null
        ? ExternalAddresses.pending
        : ExternalAddresses.from(reported);
  }
}

/// A start the app was asked for and has not finished.
enum PendingStart {
  none,

  /// A session where none runs.
  fresh,

  /// A session that takes the place of the running one.
  replacing,

  /// An unfinished start that a disconnect ended, until the core has stopped.
  cancelled,

  /// An established session that a disconnect is ending, until the core has
  /// stopped. Its tunnel can still stand.
  ending,

  /// A session pressed for while the one before it is still being stopped. It
  /// waits for that stop, so what the core reports can be the old session.
  afterStop;

  bool get stopping => this == cancelled || this == ending;

  bool get underway => this == fresh || this == replacing || this == afterStop;
}

/// The start under way, from the press or the pick to the core's answer. The
/// core has no status for the work before it is asked to start. Whatever
/// begins takes over from what was prepared before it, and a disconnect ends
/// all of it: the work that was taken over finds so through [cancelledSince]
/// and starts nothing.
@Riverpod(keepAlive: true)
class SessionStart extends _$SessionStart {
  int _generation = 0;

  /// What the stop behind an [PendingStart.afterStop] ends, for a press that
  /// takes that start back.
  PendingStart _stopBehind = PendingStart.cancelled;

  @override
  PendingStart build() => PendingStart.none;

  int get generation => _generation;

  bool get pending => state.underway;

  /// Returns the generation the start began in, which it hands back to
  /// [cancelledSince] and [end]. One that [replaces] takes the running
  /// session's place.
  int begin({required bool replaces}) {
    _generation++;
    state =
        replaces
            ? PendingStart.replacing
            : switch (state) {
              PendingStart.cancelled ||
              PendingStart.ending ||
              PendingStart.afterStop => PendingStart.afterStop,
              PendingStart.none ||
              PendingStart.fresh ||
              PendingStart.replacing => PendingStart.fresh,
            };
    return _generation;
  }

  void end(int generation) {
    if (!cancelledSince(generation)) state = PendingStart.none;
  }

  /// Whether a disconnect, or a start begun after [generation], took over from
  /// the work that began in it.
  bool cancelledSince(int generation) => generation != _generation;

  /// Returns the generation after the cancel, for what ends its session after
  /// a wait to tell with [cancelledSince] whether a later start took over, and
  /// to [end] the cancel with. A fresh start becomes [PendingStart.none]: the
  /// generation is what a later start checks, and no stop of its own is under
  /// way.
  int cancel() {
    _generation++;
    state = switch (state) {
      PendingStart.replacing ||
      PendingStart.cancelled => PendingStart.cancelled,
      PendingStart.ending => PendingStart.ending,
      PendingStart.fresh ||
      PendingStart.afterStop ||
      PendingStart.none => PendingStart.none,
    };
    return _generation;
  }

  /// Keeps what it ends until [end], so a Connect pressed while the stop runs
  /// is taken as a new start: [PendingStart.ending] for an established
  /// session, [PendingStart.cancelled] for a start still connecting.
  /// [reported] is the core's status as the stop is asked.
  int stop({required VpnStatus reported}) {
    _generation++;
    state = switch ((reported, state)) {
      (VpnStatus.connected, _) => PendingStart.ending,
      (VpnStatus.disconnecting, PendingStart.cancelled) =>
        PendingStart.cancelled,
      (VpnStatus.disconnecting, PendingStart.afterStop) => _stopBehind,
      // A stop this process did not ask for: the tunnel can still stand.
      (VpnStatus.disconnecting, _) => PendingStart.ending,
      (VpnStatus.connecting, _) => PendingStart.cancelled,
      (VpnStatus.disconnected || VpnStatus.error, PendingStart.none) =>
        PendingStart.none,
      (VpnStatus.disconnected || VpnStatus.error, _) => PendingStart.cancelled,
    };
    if (state.stopping) _stopBehind = state;
    return _generation;
  }
}

@riverpod
ConnectionPhase connectionPhase(Ref ref) {
  final reported = ref.watch(reportedStatusProvider);
  final status = reported?.status;
  final resume = ref.watch(serviceResumeProvider);
  final waiting = resume == ServiceResumeState.waiting;
  final start = ref.watch(sessionStartProvider);
  // The stop is its own phase, so a Connect pressed now is not read as a
  // second Disconnect.
  if (start.stopping) return ConnectionPhase.disconnecting;
  // The plugin can still report the old session while a new Connect awaits its
  // stop.
  if (start == PendingStart.afterStop) return ConnectionPhase.connecting;
  final preparing = start.underway || waiting;
  // From the pick, and for a change the plugin reports on its own (a client
  // that attached while one was open). A fallback to a stop and a start is
  // the same phase: the status goes to connecting while the start still
  // replaces.
  final changing =
      start == PendingStart.replacing ||
      (status == VpnStatus.connected && reported?.switching != null);
  if (changing &&
      (status == null ||
          status == VpnStatus.connected ||
          status == VpnStatus.connecting)) {
    return ConnectionPhase.switching;
  }
  return switch (status) {
    VpnStatus.connected => ConnectionPhase.connected,
    VpnStatus.connecting => ConnectionPhase.connecting,
    VpnStatus.disconnecting ||
    VpnStatus.disconnected ||
    VpnStatus.error ||
    null when preparing => ConnectionPhase.connecting,
    VpnStatus.disconnecting => ConnectionPhase.disconnecting,
    // A start from `error` passes through `disconnected` on its way.
    VpnStatus.disconnected when resume == ServiceResumeState.notBack =>
      ConnectionPhase.error,
    VpnStatus.error => ConnectionPhase.error,
    VpnStatus.disconnected || null => ConnectionPhase.disconnected,
  };
}

/// Whether the reported tunnel is up. A new status object with the same state
/// does not rebuild what watches this.
@riverpod
bool reportedConnected(Ref ref) =>
    ref.watch(reportedStatusProvider)?.status == VpnStatus.connected;

/// Whether the error that stands now is a session that lost its tunnel.
@Riverpod(keepAlive: true)
class TunnelLost extends _$TunnelLost {
  @override
  bool build() {
    ref.listen(engineRefusalsProvider, (_, next) {
      state = switch (next.value) {
        EngineRefused(:final kind) => kind == EngineRefusalKind.tunnelLost,
        ProxyPortInUse() || SystemProxyRefused() || null => false,
      };
    });
    // The refusal follows the status it is read from, so an error alone does
    // not say yet which one it is.
    ref.listen(reportedStatusProvider, (_, update) {
      if (update == null || !isEngineRefusal(update)) state = false;
    });
    // A start that fails before the core leaves the status as it was.
    ref.listen(sessionStartProvider, (_, next) {
      if (next.underway) state = false;
    });
    return false;
  }
}

/// Whether Home says «Switching» and the visor holds the loader. A change
/// under a standing tunnel waits [switchQuiet] first, and once shown the word
/// stays for [switchQuiet] after a successful change. A fallback says it as
/// soon as the tunnel goes down.
@Riverpod(keepAlive: true)
class SwitchChrome extends _$SwitchChrome {
  Timer? _timer;
  var _shown = false;
  var _wasSwitching = false;

  @override
  bool build() {
    final phase = ref.watch(connectionPhaseProvider);
    final switching = phase == ConnectionPhase.switching;
    final standing = ref.watch(reportedConnectedProvider);
    ref.listen(sessionStartProvider, (_, next) {
      if (next.stopping ||
          next == PendingStart.afterStop ||
          next == PendingStart.fresh) {
        dismiss();
      }
    });
    final changes = ref.watch(vpnServiceProvider).onSessionChange.listen((
      event,
    ) {
      switch (event) {
        case VpnSessionChangeFailed():
          if (!ref.read(sessionStartProvider).underway) dismiss();
        case VpnSessionChangeSwitching() || VpnSessionChangeSwitched():
          break;
      }
    });
    ref.onDispose(changes.cancel);
    ref.onDispose(() => _timer?.cancel());
    _timer?.cancel();
    if (switching && !_wasSwitching) _shown = false;
    _wasSwitching = switching;
    if (switching && !standing) {
      _shown = true;
      return true;
    }
    if (switching) {
      if (_shown) return true;
      _timer = Timer(switchQuiet, () {
        _shown = true;
        if (ref.mounted) state = true;
      });
      return false;
    }
    if (_shown && phase == ConnectionPhase.connected) {
      _timer = Timer(switchQuiet, () {
        _shown = false;
        if (ref.mounted) state = false;
      });
      return true;
    }
    _shown = false;
    return false;
  }

  void dismiss() {
    _timer?.cancel();
    _shown = false;
    state = false;
  }
}

/// The phase Home's status line reads. A quiet change still reads Connected;
/// a cancel of a start that has not finished reads Not connected.
@riverpod
ConnectionPhase statusPhase(Ref ref) {
  final chrome = ref.watch(switchChromeProvider);
  if (ref.watch(sessionStartProvider) == PendingStart.cancelled) {
    return ConnectionPhase.disconnected;
  }
  final phase = ref.watch(connectionPhaseProvider);
  // Quiet for the first [switchQuiet]: the line still reads Connected.
  if (phase == ConnectionPhase.switching && !chrome) {
    return ConnectionPhase.connected;
  }
  // Once the word is up it stays for [switchQuiet] after the change ends.
  if (chrome && phase == ConnectionPhase.connected) {
    return ConnectionPhase.switching;
  }
  return phase;
}

/// The phase Connect's look draws. A fallback's tunnel is down, so the look
/// is Connecting while the status line still says Switching.
@riverpod
ConnectionPhase connectControlPhase(Ref ref) {
  final drawn = ref.watch(statusPhaseProvider);
  if (drawn == ConnectionPhase.switching &&
      ref.watch(reportedStatusProvider)?.status != VpnStatus.connected) {
    return ConnectionPhase.connecting;
  }
  return drawn;
}

/// The pool and node still carried while a session change is under way.
@riverpod
({List<int>? servers, LiveConnection live}) carriedConnection(Ref ref) {
  ref.watch(handedOverServersProvider);
  final active = ref.watch(activeConnectionProvider);
  final (:servers, :report) = active.carriedBeforeStart(
    ref.watch(reportedSelectionControllerProvider),
  );
  return (
    servers: servers,
    live:
        active.lacksConfirmedReport(report)
            ? const LiveUnconfirmed()
            : resolveLiveConnection(
              report,
              servers,
              ref.watch(configGroupsProvider).value ?? const [],
            ),
  );
}

/// The server the session was on when a change began. Later reports name the
/// server being asked for; this one stays, so the old row keeps Connected.
@Riverpod(keepAlive: true)
class CarriedServer extends _$CarriedServer {
  int? _latched;

  @override
  int? build() {
    if (ref.watch(connectionPhaseProvider) != ConnectionPhase.switching) {
      _latched = null;
      return null;
    }
    if (_latched case final server?) return server;

    final (:servers, :live) = ref.watch(carriedConnectionProvider);
    return _latched = switch (live) {
      LiveSavedServer(:final server) => server.id,
      _ => servers?.singleOrNull,
    };
  }
}

/// What the session a stop is ending runs on, held until the stop is done: the
/// selection can move on meanwhile, and the core's report goes before it.
@Riverpod(keepAlive: true)
class EndingConnection extends _$EndingConnection {
  LiveConnection? _latched;

  @override
  LiveConnection? build() {
    if (ref.watch(connectionPhaseProvider) != ConnectionPhase.disconnecting) {
      return _latched = null;
    }
    if (_latched case final ending?) return ending;

    final (:servers, :live) = ref.watch(carriedConnectionProvider);
    final groups = ref.watch(configGroupsProvider).value ?? const [];
    return _latched =
        live is LiveUnreported ? _handedOverConnection(servers, groups) : live;
  }
}

LiveConnection? _handedOverConnection(
  List<int>? servers,
  List<ProviderWithServers> groups,
) {
  if (servers == null || servers.isEmpty) return null;
  if (servers.length > 1) return LiveBalancedPool(servers.length);
  for (final group in groups) {
    for (final server in group.servers) {
      if (server.id == servers.single) {
        return LiveSavedServer(provider: group.provider, server: server);
      }
    }
  }
  return null;
}

/// The node the tunnel is on, or the one the selection points at while it is
/// not: a live tunnel names its own node rather than the one the button was
/// pressed over, since a balancer moves its pick and a reconnect onto a new
/// selection lands before the app is told. Until the session's first report
/// arrives the selection is the better answer, being what the core was handed.
class LiveNode {
  const LiveNode({
    required this.name,
    this.countryCode,
    this.protocol,
    this.rawLink,
    this.transport,
    this.provider,
  }) : balancer = false,
       poolSize = null;

  /// A balancer: [poolSize] is how many servers it spreads over, once the core
  /// has reported them.
  const LiveNode.balancer({this.poolSize, this.provider})
    : name = null,
      countryCode = null,
      protocol = null,
      rawLink = null,
      transport = null,
      balancer = true;

  final String? name;
  final String? countryCode;
  final ServerProtocol? protocol;

  /// The saved link; null for a node the core reported with no row behind it.
  final String? rawLink;
  final String? transport;
  final ConfigProvider? provider;
  final bool balancer;
  final int? poolSize;
}

LiveNode? liveNode({
  required LiveConnection? live,
  required ConfigProvider? selectedProvider,
  required SavedServer? selectedServer,
  required bool balancerSelected,
}) => switch (live) {
  LiveSavedServer(:final provider, :final server) => _saved(provider, server),
  LiveUnsavedServer(:final name, :final protocol, :final countryCode) =>
    LiveNode(
      name: displayedText(name),
      protocol: protocol,
      countryCode: countryCode,
    ),
  // The provider is the running pool's, which a quiet switch leaves behind
  // the selection. A selection that names no provider shows none.
  LiveBalancedPool(:final count, :final provider) => LiveNode.balancer(
    poolSize: count,
    provider: selectedProvider == null ? null : provider,
  ),
  LiveUnconfirmed() => const LiveNode(name: null),
  LiveUnreported() || null => switch (selectedServer) {
    final server? => _saved(selectedProvider, server),
    null when balancerSelected => LiveNode.balancer(provider: selectedProvider),
    null => null,
  },
};

LiveNode _saved(ConfigProvider? provider, SavedServer server) => LiveNode(
  name: serverDisplayName(server),
  countryCode: server.countryCode,
  protocol: server.protocol,
  rawLink: server.rawLink,
  transport: server.transport,
  provider: provider,
);
