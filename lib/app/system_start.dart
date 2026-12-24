// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../core/l10n/stored_locale.dart';
import '../core/result.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/store_failure.dart';
import '../data/vpn/autostart_permissions.dart';
import '../data/vpn/session_records.dart';
import '../data/vpn/system_proxy_session.dart';
import '../data/vpn/vpn_service.dart';
import '../features/home/application/home_notifier.dart';
import 'app_container.dart';
import 'connect_failure_notice.dart';
import 'notification_disconnect.dart';
import 'start_with_system.dart';

/// The connect an automatic start runs once it has decided to. The home's
/// stored selection is the one the app uses.
typedef AutomaticConnect =
    Future<Result<void, ConnectFailure>> Function(ProviderContainer container);

/// Why an automatic start does not connect, in the order the log names when
/// more than one is true. Null when it connects. [systemStart] null is an
/// interface launch, where Connect on launch decides. Always-on, a service
/// restart and a press on the tile or the shortcut connect whatever that
/// switch says. [vpnConsentMissing] is [needsVpnConsent]'s answer, last so that
/// a start that would not connect with the consent is not logged for it.
/// [needsAdministrator] is true only of a launch at sign-in, which raises no
/// Windows prompt.
String? automaticDecline({
  VpnSystemStart? systemStart,
  required bool hasServer,
  required bool tunnelAlreadyUp,
  required bool disconnectedByHand,
  required bool connectOnLaunch,
  ConnectionMode connectionMode = ConnectionMode.vpn,
  bool vpnConsentMissing = false,
  bool needsAdministrator = false,
}) {
  if (systemStart == VpnSystemStart.alwaysOn &&
      connectionMode != ConnectionMode.vpn) {
    return alwaysOnRequiresTunnelReason;
  }
  final connectOnLaunchDecides = switch (systemStart) {
    null || VpnSystemStart.boot || VpnSystemStart.update => true,
    VpnSystemStart.alwaysOn ||
    VpnSystemStart.restart ||
    VpnSystemStart.quickAction => false,
  };
  if (!hasServer) return 'no server';
  if (tunnelAlreadyUp) return 'a tunnel already up';
  if (connectOnLaunchDecides) {
    if (disconnectedByHand) return 'disconnected by hand';
    if (!connectOnLaunch) return 'Connect on launch is off';
  }
  if (vpnConsentMissing) return noVpnConsentReason;
  return needsAdministrator ? noAdministratorRightsReason : null;
}

const noVpnConsentReason = 'no VPN consent';
const noAdministratorRightsReason = 'no administrator rights';

/// Whether a start with nobody in front of it lacks Android's VPN consent. A
/// read that did not answer counts as missing. Android grants the consent of
/// the app it always starts itself.
Future<bool> needsVpnConsent(
  ProviderContainer container,
  ConnectionMode mode, {
  VpnSystemStart? systemStart,
}) async =>
    mode == ConnectionMode.vpn &&
    systemStart != VpnSystemStart.alwaysOn &&
    await container.read(systemPermissionReadsProvider).vpnConsent() != true;

String connectFailedReason(ConnectFailure failure) => switch (failure) {
  StartCancelled() => 'cancelled',
  AlwaysOnRequiresTunnel() => alwaysOnRequiresTunnelReason,
  _ => _connectFailed('${failure.runtimeType}'),
};

String _connectFailed([String? kind]) =>
    kind == null ? 'the connect failed' : 'the connect failed: $kind';

/// One automatic connect at a time. A system start and a launch can both
/// decide to connect in the same process; the second looks again once the
/// first has finished, and finds the tunnel already up.
Future<void>? _automaticConnect;

Future<void> runOneAutomaticConnect(Future<void> Function() connect) async {
  while (true) {
    final running = _automaticConnect;
    if (running == null) break;
    await running;
  }
  final gate = Completer<void>();
  _automaticConnect = gate.future;
  try {
    await connect();
  } finally {
    _automaticConnect = null;
    gate.complete();
  }
}

/// A tunnel the core already holds. The selection counts before the status
/// stream has reported it, which is how a relaunch meets a live session.
bool tunnelAlreadyUp(VpnService vpn) =>
    switch (vpn.status.status) {
      VpnStatus.connected || VpnStatus.connecting => true,
      VpnStatus.disconnecting ||
      VpnStatus.disconnected ||
      VpnStatus.error => false,
    } ||
    vpn.serverSelection != null;

/// A saved server is what «a server is chosen» means here: with none, Home
/// has nothing to settle a selection onto.
Future<bool> anySavedServer(ProviderContainer container) async {
  try {
    final groups =
        await container.read(configRepositoryProvider).loadProviders();
    return groups.any((group) => group.servers.isNotEmpty);
  } on StoreFailure {
    return false;
  }
}

/// Android calls this when it starts the tunnel with no app session behind it.
/// It runs in the UI's isolate when one is up, on the UI's own container so
/// the home shows the connection, and otherwise in a fresh one. Returning
/// with no engine running declines the start.
@pragma('vm:entry-point')
Future<void> onVpnSystemStart(
  VpnSystemStart start, {
  AutomaticConnect? connect,
}) {
  return runOneAutomaticConnect(
    () => _onVpnSystemStart(start, connect: connect),
  );
}

Future<void> _onVpnSystemStart(
  VpnSystemStart start, {
  AutomaticConnect? connect,
}) async {
  await registerNotificationDisconnect();
  return withSystemStartContainer((container) async {
    await container.read(startWithSystemSyncProvider.future);
    final initialized = await container.read(vpnInitializationProvider.future);
    final AppPreferences preferences;
    try {
      preferences = await container.read(settingsRepositoryProvider).read();
    } on StoreFailure {
      // Nothing of the store is readable, so the start is declined unrecorded.
      return;
    }
    final active = container.read(activeConnectionProvider);
    // The host's disconnected-by-hand answer arrives here, including when
    // the core did not start.
    await active.restored;
    await applyStoredLocale(preferences.localeCode);
    container.read(connectFailureNoticeProvider);
    final hasServer = await anySavedServer(container);
    final vpnConsentMissing =
        initialized is Ok &&
        await needsVpnConsent(
          container,
          preferences.connectionMode,
          systemStart: start,
        );
    // Nothing is awaited from here to the start.
    final tunnelUp = switch (initialized) {
      Ok() => tunnelAlreadyUp(container.read(vpnServiceProvider)),
      Err() => false,
    };
    final trigger = triggerFor(start);
    final reason = automaticDecline(
      systemStart: start,
      hasServer: hasServer,
      tunnelAlreadyUp: tunnelUp,
      disconnectedByHand: active.disconnectedByHand,
      connectOnLaunch: preferences.connectOnLaunch,
      connectionMode: preferences.connectionMode,
      vpnConsentMissing: vpnConsentMissing,
    );
    if (reason != null) {
      await recordAutomaticStart(container, trigger: trigger, reason: reason);
      return;
    }
    if (initialized case Err(:final failure)) {
      if (start == VpnSystemStart.quickAction) {
        await showConnectFailureNotice(container, failure);
      }
      await recordAutomaticStart(
        container,
        trigger: trigger,
        reason: connectFailedReason(failure),
      );
      return;
    }

    await connectAndRecordAutomaticStart(
      container,
      trigger: trigger,
      connect: connect,
      connectionMode: preferences.connectionMode,
      systemStart: start,
    );
  });
}

AutomaticStartTrigger triggerFor(VpnSystemStart start) => switch (start) {
  VpnSystemStart.alwaysOn => AutomaticStartTrigger.alwaysOn,
  VpnSystemStart.restart => AutomaticStartTrigger.serviceRestart,
  VpnSystemStart.boot => AutomaticStartTrigger.boot,
  VpnSystemStart.update => AutomaticStartTrigger.appUpdate,
  VpnSystemStart.quickAction => AutomaticStartTrigger.quickAction,
};

/// [connectionMode] is the mode the start was decided on. One decided for a
/// proxy asked nothing about the VPN consent, so it never starts a VPN. The tile
/// or the shortcut with the app open is a press like Connect; with it closed the
/// container goes with the start, and nothing would be left to fetch files.
Future<Result<void, ConnectFailure>> automaticConnect(
  ProviderContainer container,
  AutomaticConnect? connect, {
  required ConnectionMode connectionMode,
  VpnSystemStart? systemStart,
}) {
  if (connect != null) return connect(container);
  return container
      .read(homeControllerProvider.notifier)
      .connectStoredSelection(
        proxyRefusal:
            systemStart == VpnSystemStart.alwaysOn
                ? const AlwaysOnRequiresTunnel()
                : null,
        vpnRefusal:
            connectionMode == ConnectionMode.vpn
                ? null
                : const StartCancelled(),
        pressed:
            systemStart == VpnSystemStart.quickAction &&
            isUiContainer(container),
      );
}

/// Writes one automatic start. A store error is the kind only: the text of a
/// write failure can carry a statement.
Future<void> recordAutomaticStart(
  ProviderContainer container, {
  required AutomaticStartTrigger trigger,
  String? reason,
}) async {
  final repository = container.read(automaticStartRepositoryProvider);
  final result =
      reason == null
          ? await repository.recordConnected(trigger)
          : await repository.recordDeclined(trigger, reason);
  if (result case Err(:final failure)) {
    debugPrint('Automatic start not recorded: ${failure.runtimeType}');
  }
}

Future<void> connectAndRecordAutomaticStart(
  ProviderContainer container, {
  required AutomaticStartTrigger trigger,
  required AutomaticConnect? connect,
  required ConnectionMode connectionMode,
  VpnSystemStart? systemStart,
}) async {
  final vpn = container.read(vpnServiceProvider);
  var outcome = Completer<VpnStatusUpdate>();
  var started = false;
  // Connect can report its outcome before it returns acceptance.
  final reports = vpn.onStatusChanged.listen((update) {
    if (update.status == VpnStatus.connecting) started = true;
    if (started && _settled(update.status) && !outcome.isCompleted) {
      outcome.complete(update);
    }
  });
  Future<VpnStatusUpdate> settled() async {
    final latest = vpn.status;
    return outcome.isCompleted || !_settled(latest.status)
        ? await outcome.future
        : latest;
  }

  try {
    var result = await automaticConnect(
      container,
      connect,
      connectionMode: connectionMode,
      systemStart: systemStart,
    );
    // A start the engine refuses over a geo file is made again without it.
    while (result is Ok &&
        vpn.geoFileRefusedIn((await settled()).reason) != null) {
      final again =
          container.read(homeControllerProvider.notifier).startUnderway;
      if (again == null) break;
      started = false;
      outcome = Completer();
      result = await again;
    }
    final String? reason;
    switch (result) {
      case Err(:final failure):
        debugPrint('Automatic start declined: ${failure.runtimeType}');
        reason = connectFailedReason(failure);
      case Ok():
        final end = await settled();
        reason = switch (end.status) {
          VpnStatus.connected => null,
          VpnStatus.error => _failureAfterAcceptance(end),
          VpnStatus.disconnected ||
          VpnStatus.connecting ||
          VpnStatus
              .disconnecting => connectFailedReason(const StartCancelled()),
        };
    }
    await recordAutomaticStart(container, trigger: trigger, reason: reason);
  } finally {
    await reports.cancel();
  }
}

bool _settled(VpnStatus status) => switch (status) {
  VpnStatus.connected || VpnStatus.disconnected || VpnStatus.error => true,
  VpnStatus.connecting || VpnStatus.disconnecting => false,
};

String _failureAfterAcceptance(VpnStatusUpdate update) {
  if (isServiceStopped(update)) return _connectFailed('service stopped');
  // The core's reason can quote a link.
  final reason = update.reason?.trim();
  if (reason == null || reason.isEmpty) return _connectFailed();
  if (reason == systemProxyRefusedReason) return _connectFailed(reason);
  return _connectFailed(engineRefusalKindOf(reason, sessionWasUp: false).name);
}
