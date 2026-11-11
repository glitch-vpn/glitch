// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/ui/connect_button.dart' show ConnectionPhase;
import 'data_providers.dart';
import 'repositories/active_connection.dart';
import 'vpn/vpn_service.dart';

part 'live_session.g.dart';

@Riverpod(keepAlive: true)
Stream<VpnStatusUpdate> vpnStatus(Ref ref) =>
    ref.watch(vpnServiceProvider).onStatusChanged;

@Riverpod(keepAlive: true)
Stream<VpnStats> vpnStats(Ref ref) =>
    ref.watch(vpnServiceProvider).onStatsChanged;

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

@riverpod
ConnectionPhase connectionPhase(Ref ref) {
  final status = ref.watch(vpnStatusProvider).value?.status;
  return switch (status) {
    VpnStatus.connected => ConnectionPhase.connected,
    VpnStatus.connecting => ConnectionPhase.connecting,
    VpnStatus.disconnecting => ConnectionPhase.disconnecting,
    VpnStatus.error => ConnectionPhase.error,
    VpnStatus.disconnected || null => ConnectionPhase.disconnected,
  };
}
