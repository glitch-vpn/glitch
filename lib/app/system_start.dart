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
import '../data/repositories/store_failure.dart';
import '../data/vpn/vpn_service.dart';
import '../features/home/application/home_notifier.dart';
import 'app_container.dart';
import 'notification_disconnect.dart';
import 'start_with_system.dart';

/// The connect an automatic start runs once it has decided to. The home's
/// stored selection is the one the app uses.
typedef AutomaticConnect = Future<void> Function(ProviderContainer container);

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
/// as the system's own VPN starts. Boot and a replaced package connect when
/// Connect on launch is on, or when a tunnel was left up. Nothing connects
/// with no server, over a tunnel already up, or — for boot and update — after
/// the user disconnected in this process.
bool systemStartConnects({
  required VpnSystemStart reason,
  required bool connectOnLaunch,
  required bool tunnelLeftUp,
  required bool hasServer,
  required bool tunnelAlreadyUp,
  required bool disconnectedByHand,
}) {
  if (!hasServer || tunnelAlreadyUp) return false;
  switch (reason) {
    case VpnSystemStart.alwaysOn || VpnSystemStart.restart:
      return true;
    case VpnSystemStart.boot || VpnSystemStart.update:
      if (disconnectedByHand) return false;
      return connectOnLaunch || tunnelLeftUp;
  }
}

/// Connect on launch: the switch is on, a server is saved, the tunnel is
/// down, and the user has not disconnected in this process.
bool connectsOnLaunch({
  required bool connectOnLaunch,
  required bool hasServer,
  required bool tunnelAlreadyUp,
  required bool disconnectedByHand,
}) => connectOnLaunch && hasServer && !tunnelAlreadyUp && !disconnectedByHand;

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
}) {
  GlitchVpnCore.registerDisconnectPressedHandler(onNotificationDisconnect);
  return withSystemStartContainer((container) async {
    await container.read(startWithSystemSyncProvider.future);
    final initialized = await container.read(vpnInitializationProvider.future);
    if (initialized case Err()) return;

    final preferences = await container.read(settingsRepositoryProvider).read();
    await applyStoredLocale(preferences.localeCode);
    final hasServer = await anySavedServer(container);
    final active = container.read(activeConnectionProvider);
    await active.restored;
    final tunnelUp = tunnelAlreadyUp(container.read(vpnServiceProvider));
    final disconnectedByHand = active.disconnectedByHand;
    if (!systemStartConnects(
      reason: start,
      connectOnLaunch: preferences.connectOnLaunch,
      tunnelLeftUp: preferences.tunnelLeftUp,
      hasServer: hasServer,
      tunnelAlreadyUp: tunnelUp,
      disconnectedByHand: disconnectedByHand,
    )) {
      return;
    }

    final chosen = connect;
    if (chosen != null) {
      await chosen(container);
      return;
    }
    final result =
        await container
            .read(homeControllerProvider.notifier)
            .connectStoredSelection();
    if (result case Err(:final failure)) {
      // The kind alone: a failure's text can carry a link or an address.
      debugPrint('System start declined: ${failure.runtimeType}');
    }
  });
}
