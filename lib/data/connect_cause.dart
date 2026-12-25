// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/result.dart';
import 'data_providers.dart';
import 'live_session.dart';
import 'vpn/service_resume.dart';
import 'vpn/session_records.dart' show EngineRefusalKind;
import 'vpn/vpn_service.dart';

part 'connect_cause.g.dart';

/// The one way on from a cause that another Connect does not help (K9).
enum ConnectStep {
  changeServer,
  updateSubscription,
  addConfiguration,
  vpnSettings,
  openInstalledCopy(leavesHome: true),
  changePort(leavesHome: true),
  vpnMode,
  proxyMode,
  openRule(leavesHome: true);

  const ConnectStep({this.leavesHome = false});

  /// Whether the app wires it, and only where the device can take it.
  final bool leavesHome;
}

/// Why there is no VPN, as K9 groups it. A cause [ofTheDevice] stands in the
/// way whether or not there is a network, so it is said before «No internet».
enum FailedConnectCause {
  permission(ofTheDevice: true),
  administratorRights(ofTheDevice: true),
  service(ofTheDevice: true),
  anotherVpn(ofTheDevice: true),
  stoppedBySystem(ofTheDevice: true),
  alwaysOnElsewhere(ofTheDevice: true, step: ConnectStep.vpnSettings),
  installedCopy(ofTheDevice: true, step: ConnectStep.openInstalledCopy),
  port(ofTheDevice: true, step: ConnectStep.changePort),
  proxyBlocked(ofTheDevice: true, step: ConnectStep.vpnMode),
  systemProxy(ofTheDevice: true, step: ConnectStep.proxyMode),
  server(step: ConnectStep.changeServer),
  rule(step: ConnectStep.openRule),
  other();

  const FailedConnectCause({this.ofTheDevice = false, this.step});

  final bool ofTheDevice;
  final ConnectStep? step;
}

extension ConnectFailureCause on ConnectFailure {
  /// Null for what is not a failed connect: a change the running session
  /// outlives, a choice, and a start the person took back.
  FailedConnectCause? get cause => switch (this) {
    VpnPermissionDenied() ||
    VpnConsentMissing() => FailedConnectCause.permission,
    AdministratorRightsNeeded() => FailedConnectCause.administratorRights,
    ServiceNotRunning() => FailedConnectCause.service,
    AnotherVpnActive() => FailedConnectCause.anotherVpn,
    ConsentClosedAtOnce() => FailedConnectCause.alwaysOnElsewhere,
    ProxyPortInUse() => FailedConnectCause.port,
    KillSwitchBlocksProxy() ||
    AlwaysOnRequiresTunnel() => FailedConnectCause.proxyBlocked,
    SystemProxyRefused() => FailedConnectCause.systemProxy,
    NoEngineCarriesGroup() => FailedConnectCause.server,
    RuleUnbuildable() || RouteTargetsNotInBuild() => FailedConnectCause.rule,
    EngineRefused(:final kind) => switch (kind) {
      EngineRefusalKind.invalidOptions ||
      EngineRefusalKind.invalidConfig => FailedConnectCause.server,
      EngineRefusalKind.coreConflict ||
      EngineRefusalKind.anotherVpnActive => FailedConnectCause.anotherVpn,
      EngineRefusalKind.adapterHeld => FailedConnectCause.installedCopy,
      EngineRefusalKind.administratorRightsNeeded =>
        FailedConnectCause.administratorRights,
      EngineRefusalKind.tunnelLost => FailedConnectCause.stoppedBySystem,
      EngineRefusalKind.startFailed ||
      EngineRefusalKind.tunnelNotPrepared ||
      EngineRefusalKind.other => FailedConnectCause.other,
    },
    TunnelSetupFailed() ||
    EngineStartFailed() ||
    CoreRefusedStart() ||
    SwitchSessionEnded() ||
    LinkCheckFailed() ||
    CoreUnavailable() ||
    ConfigsUnreadable() => FailedConnectCause.other,
    NothingSelected() ||
    StartCancelled() ||
    ReplaceRefused() ||
    RulesWouldBeLost() ||
    SwitchFailed() ||
    SwitchRecordNotSaved() ||
    SwitchUnconfirmed() ||
    SwitchSuperseded() ||
    SelectionNotSaved() => null,
  };
}

/// What Home says in the place of the server's name, under the state (K9).
sealed class ConnectCause {
  const ConnectCause();
}

/// The device has no network. The core brings a running session back once there
/// is one.
final class NoNetwork extends ConnectCause {
  const NoNetwork();
}

final class FailedConnect extends ConnectCause {
  const FailedConnect(this.failure);

  final ConnectFailure failure;

  ConnectStep? get step => failure.cause?.step;

  @override
  bool operator ==(Object other) =>
      other is FailedConnect && identical(other.failure, failure);

  @override
  int get hashCode => identityHashCode(failure);
}

/// Whether the system says that the device has no network.
@Riverpod(keepAlive: true)
class DeviceOffline extends _$DeviceOffline {
  @override
  bool build() {
    final network = ref.watch(deviceNetworkProvider);
    var heard = false;
    final changes = network.offlineChanges.listen((offline) {
      heard = true;
      state = offline;
    });
    ref.onDispose(changes.cancel);
    unawaited(
      network.isOffline().then((offline) {
        if (!heard && ref.mounted) state = offline;
      }),
    );
    return false;
  }
}

/// The failed connect that Home, the tray and the notification tell of. It
/// stands until the next start, a change of the connection's mode or
/// port, a disconnect or a choice of another server ([clear]).
@Riverpod(keepAlive: true)
class StandingConnectFailure extends _$StandingConnectFailure {
  @override
  ConnectFailure? build() {
    ref.listen(engineRefusalsProvider, (_, next) {
      final refusal = next.value;
      if (refusal == null) return;
      if (refusal case EngineRefused(
        kind: EngineRefusalKind.tunnelLost,
      ) when ref.read(serviceResumeProvider.notifier).leavesUntold(refusal)) {
        return;
      }
      tell(refusal);
    });
    ref.listen(vpnInitializationProvider, (_, next) {
      if (next.value case Err(:final failure)) tell(failure);
    });
    ref.listen(reportedStatusProvider, (_, update) {
      if (_isUp(update?.status)) clear();
    });
    // A start that fails before the core leaves the status as it was.
    ref.listen(sessionStartProvider, (_, next) {
      if (next.underway) clear();
    });
    // Weak, so a failure told where nothing shows it holds no read of the store
    // open: whatever changes these reads them itself.
    ref.listen(
      weak: true,
      preferencesProvider.select(
        (preferences) => (
          preferences.value?.connectionMode,
          preferences.value?.proxy.port,
        ),
      ),
      (previous, _) {
        if (previous?.$1 != null) clear();
      },
    );
    return switch (ref.read(vpnInitializationProvider).value) {
      Err(:final failure) => failure,
      Ok() || null => null,
    };
  }

  /// Keeps [told] as the reason there is no VPN. False when it is no such
  /// reason, or a session is up.
  bool tell(ConnectFailure told) {
    // Android refuses a proxy for its always-on VPN, with the kill switch or not.
    final failure =
        told is AlwaysOnRequiresTunnel &&
                ref.read(systemKillSwitchProvider).sawLockdown
            ? const KillSwitchBlocksProxy()
            : told;
    if (failure.cause == null ||
        _isUp(ref.read(vpnServiceProvider).status.status)) {
      return false;
    }
    // The status names the reason of these more closely.
    if (failure.toldByStatus && state != null) return true;
    // The resume goes on from these, or tells why it ended.
    if ((failure.toldByStatus || failure is ServiceNotRunning) &&
        ref.read(serviceResumeProvider) == ServiceResumeState.waiting) {
      return true;
    }
    state = failure;
    return true;
  }

  void clear() => state = null;
}

bool _isUp(VpnStatus? status) =>
    status == VpnStatus.connected || status == VpnStatus.connecting;

/// Why there is no VPN, or no traffic in it; null when there is nothing to say.
/// Of a server that does not answer nothing is known. Over a session no network
/// is said once its link is down, since a server on the local network needs no
/// way out of it.
@riverpod
ConnectCause? connectCause(Ref ref) {
  final phase = ref.watch(statusPhaseProvider);
  // Watched in every phase: the reason can come before the phase does.
  final standing = ref.watch(standingConnectFailureProvider);
  final failure = phase == ConnectionPhase.error ? standing : null;
  if (failure?.cause?.ofTheDevice ?? false) return FailedConnect(failure!);
  final offline = switch (phase) {
    ConnectionPhase.disconnected ||
    ConnectionPhase.error => ref.watch(deviceOfflineProvider),
    ConnectionPhase.connected =>
      ref.watch(deviceOfflineProvider) &&
          ref.watch(
            reportedStatsProvider.select((stats) => stats?.linkUp == false),
          ),
    ConnectionPhase.connecting ||
    ConnectionPhase.disconnecting ||
    ConnectionPhase.switching => false,
  };
  if (offline) return const NoNetwork();
  return failure == null ? null : FailedConnect(failure);
}
