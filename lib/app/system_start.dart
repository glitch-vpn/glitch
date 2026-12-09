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
import '../data/repositories/store_failure.dart';
import '../data/vpn/vpn_service.dart';
import '../features/home/application/home_notifier.dart';
import 'app_container.dart';
import 'notification_disconnect.dart';
import 'start_with_system.dart';

/// The connect an automatic start runs once it has decided to. The home's
/// stored selection is the one the app uses.
typedef AutomaticConnect =
    Future<Result<void, ConnectFailure>> Function(ProviderContainer container);

/// Why an automatic start does not connect, in the order the log names when
/// more than one is true. Null when it connects. [connectOnLaunchDecides] is
/// false for always-on and a service restart.
String? automaticDecline({
  required bool hasServer,
  required bool tunnelAlreadyUp,
  required bool disconnectedByHand,
  required bool connectOnLaunch,
  required bool connectOnLaunchDecides,
}) {
  if (!hasServer) return 'no server';
  if (tunnelAlreadyUp) return 'a tunnel already up';
  if (!connectOnLaunchDecides) return null;
  if (disconnectedByHand) return 'disconnected by hand';
  if (!connectOnLaunch) return 'Connect on launch is off';
  return null;
}

String connectFailedReason(Object failure) =>
    'the connect failed: ${failure.runtimeType}';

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

/// Whether [reason] should connect. Always-on and a sticky restart connect
/// as the system's own VPN starts, whatever the switches say. Boot and a
/// replaced package connect when Connect on launch is on. Nothing connects
/// with no server, over a tunnel already up, or — for boot and update — after
/// the user disconnected in this process.
bool systemStartConnects({
  required VpnSystemStart reason,
  required bool connectOnLaunch,
  required bool hasServer,
  required bool tunnelAlreadyUp,
  required bool disconnectedByHand,
}) =>
    automaticDecline(
      hasServer: hasServer,
      tunnelAlreadyUp: tunnelAlreadyUp,
      disconnectedByHand: disconnectedByHand,
      connectOnLaunch: connectOnLaunch,
      connectOnLaunchDecides: switch (reason) {
        VpnSystemStart.alwaysOn || VpnSystemStart.restart => false,
        VpnSystemStart.boot || VpnSystemStart.update => true,
      },
    ) ==
    null;

/// Connect on launch: the switch is on, a server is saved, the tunnel is
/// down, and the user has not disconnected in this process.
bool connectsOnLaunch({
  required bool connectOnLaunch,
  required bool hasServer,
  required bool tunnelAlreadyUp,
  required bool disconnectedByHand,
}) =>
    automaticDecline(
      hasServer: hasServer,
      tunnelAlreadyUp: tunnelAlreadyUp,
      disconnectedByHand: disconnectedByHand,
      connectOnLaunch: connectOnLaunch,
      connectOnLaunchDecides: true,
    ) ==
    null;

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
    final preferences = await container.read(settingsRepositoryProvider).read();
    final active = container.read(activeConnectionProvider);
    // The host's disconnected-by-hand answer arrives here, including when
    // the core did not start.
    await active.restored;
    if (initialized case Ok()) {
      await applyStoredLocale(preferences.localeCode);
    }
    final hasServer = await anySavedServer(container);
    final tunnelUp = switch (initialized) {
      Ok() => tunnelAlreadyUp(container.read(vpnServiceProvider)),
      Err() => false,
    };
    final trigger = triggerFor(start);
    final reason = automaticDecline(
      hasServer: hasServer,
      tunnelAlreadyUp: tunnelUp,
      disconnectedByHand: active.disconnectedByHand,
      connectOnLaunch: preferences.connectOnLaunch,
      connectOnLaunchDecides: switch (start) {
        VpnSystemStart.alwaysOn || VpnSystemStart.restart => false,
        VpnSystemStart.boot || VpnSystemStart.update => true,
      },
    );
    if (reason != null) {
      await recordAutomaticStart(container, trigger: trigger, reason: reason);
      return;
    }
    if (initialized case Err(:final failure)) {
      await recordAutomaticStart(
        container,
        trigger: trigger,
        reason: connectFailedReason(failure),
      );
      return;
    }

    final result = await automaticConnect(container, connect);
    if (result case Err(:final failure)) {
      // The kind alone: a failure's text can carry a link or an address.
      debugPrint('System start declined: ${failure.runtimeType}');
    }
    await recordConnectResult(container, trigger: trigger, result: result);
  });
}

AutomaticStartTrigger triggerFor(VpnSystemStart start) => switch (start) {
  VpnSystemStart.alwaysOn => AutomaticStartTrigger.alwaysOn,
  VpnSystemStart.restart => AutomaticStartTrigger.serviceRestart,
  VpnSystemStart.boot => AutomaticStartTrigger.boot,
  VpnSystemStart.update => AutomaticStartTrigger.appUpdate,
};

Future<Result<void, ConnectFailure>> automaticConnect(
  ProviderContainer container,
  AutomaticConnect? connect,
) {
  if (connect != null) return connect(container);
  return container
      .read(homeControllerProvider.notifier)
      .connectStoredSelection();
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

Future<void> recordConnectResult(
  ProviderContainer container, {
  required AutomaticStartTrigger trigger,
  required Result<void, ConnectFailure> result,
}) => recordAutomaticStart(
  container,
  trigger: trigger,
  reason: switch (result) {
    Ok() => null,
    Err(:final failure) => connectFailedReason(failure),
  },
);
