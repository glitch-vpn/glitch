// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/utils/untrusted_input.dart';
import 'data_providers.dart';
import 'db/app_database.dart';
import 'db/tables.dart' show ConnectionMode;
import 'repositories/active_connection.dart';
import 'repositories/proxy_settings.dart';
import 'server_display_name.dart';
import 'sources/parsed_server.dart';
import 'vpn/service_resume.dart';
import 'vpn/vpn_service.dart';

part 'live_session.g.dart';

/// Where the tunnel is in its life, as the app shows it.
enum ConnectionPhase {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error;

  /// The tunnel is coming up or going down.
  bool get busy => this == connecting || this == disconnecting;
}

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
    final subscription = ref
        .watch(vpnServiceProvider)
        .onStatsChanged
        .listen((stats) => state = stats);
    ref.onDispose(subscription.cancel);
    return null;
  }
}

/// The core pushes the live pool as an event — on every balancer re-pick, and
/// again when `initialize()` re-registers the status port — and reports nothing
/// once a session ends, so the status stream is what clears the last report.
@Riverpod(keepAlive: true)
class ReportedSelectionController extends _$ReportedSelectionController {
  @override
  VpnServerSelection? build() {
    final service = ref.watch(vpnServiceProvider);

    final selections = service.onServerSelectionChanged.listen(
      (report) => state = report,
    );
    final statuses = service.onStatusChanged.listen((update) {
      if (update.status != VpnStatus.connected) state = null;
    });
    ref.onDispose(selections.cancel);
    ref.onDispose(statuses.cancel);

    return service.serverSelection;
  }
}

/// Which node the tunnel is on, which is not always the one it was started
/// from: a balancer moves its pick during a session, and a reconnect onto a new
/// selection lands before the app is told.
@riverpod
LiveConnection? liveConnection(Ref ref) {
  if (ref.watch(connectionPhaseProvider) != ConnectionPhase.connected) {
    return null;
  }

  return resolveLiveConnection(
    ref.watch(reportedSelectionControllerProvider),
    ref.watch(handedOverServersProvider),
    ref.watch(configGroupsProvider).value ?? const [],
  );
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
/// [connectionPhaseProvider] alongside it when the listener must be up.
@Riverpod(keepAlive: true)
class RunningProxy extends _$RunningProxy {
  @override
  SessionProxy? build() {
    final active = ref.watch(activeConnectionProvider);
    final changes = active.changes.listen((_) => state = active.proxy);
    ref.onDispose(changes.cancel);
    return active.proxy;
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
  if (ref.watch(connectionPhaseProvider) != ConnectionPhase.connected) {
    return false;
  }
  if (ref.watch(runningProxyProvider) != null) return false;
  return switch (ref.watch(heldSessionKindProvider)) {
    HeldSession.unknown || HeldSession.proxy => false,
    HeldSession.tunnel || HeldSession.unreported => true,
  };
}

/// The mode of the session that is up, or null while Android has not said and
/// no proxy is on record. A change of mode compares this with the one chosen.
@riverpod
ConnectionMode? runningSessionMode(Ref ref) {
  final phase = ref.watch(connectionPhaseProvider);
  if (phase != ConnectionPhase.connected &&
      phase != ConnectionPhase.connecting) {
    return null;
  }
  final proxy = ref.watch(runningProxyProvider);
  if (proxy != null) return proxy.mode;
  return switch (ref.watch(heldSessionKindProvider)) {
    HeldSession.proxy => ConnectionMode.proxy,
    HeldSession.unknown => null,
    HeldSession.tunnel || HeldSession.unreported => ConnectionMode.vpn,
  };
}

/// The core reports the exit addresses only while a session is up and goes
/// silent when one ends, so the status stream is what clears the last report.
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
      }
    });
    ref.onDispose(addresses.cancel);
    ref.onDispose(statuses.cancel);

    final reported = service.externalIp;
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

  /// A replace a disconnect ended, until the core has been told to stop.
  cancelled;

  bool get underway => this == fresh || this == replacing;
}

/// The start under way, from the press or the pick to the core's answer. The
/// core has no status for the work before it is asked to start. Whatever
/// begins takes over from what was prepared before it, and a disconnect ends
/// all of it: the work that was taken over finds so through [cancelledSince]
/// and starts nothing.
@Riverpod(keepAlive: true)
class SessionStart extends _$SessionStart {
  int _generation = 0;

  @override
  PendingStart build() => PendingStart.none;

  int get generation => _generation;

  bool get pending => state.underway;

  /// Returns the generation the start began in, which it hands back to
  /// [cancelledSince] and [end]. One that [replaces] takes the running
  /// session's place.
  int begin({required bool replaces}) {
    _generation++;
    state = replaces ? PendingStart.replacing : PendingStart.fresh;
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
  /// to [end] the cancel with.
  int cancel() {
    _generation++;
    state = switch (state) {
      PendingStart.replacing ||
      PendingStart.cancelled => PendingStart.cancelled,
      PendingStart.fresh || PendingStart.none => PendingStart.none,
    };
    return _generation;
  }
}

@riverpod
ConnectionPhase connectionPhase(Ref ref) {
  final status = ref.watch(reportedStatusProvider)?.status;
  final resume = ref.watch(serviceResumeProvider);
  final waiting = resume == ServiceResumeState.waiting;
  final start = ref.watch(sessionStartProvider);
  final preparing = start.underway || waiting;
  return switch (status) {
    // Until the core takes the replace or the stop, what it reports is the
    // session about to go.
    VpnStatus.connected => switch (start) {
      PendingStart.replacing => ConnectionPhase.connecting,
      PendingStart.cancelled => ConnectionPhase.disconnecting,
      PendingStart.fresh || PendingStart.none => ConnectionPhase.connected,
    },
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
  LiveBalancedPool(:final count) => LiveNode.balancer(poolSize: count),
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
