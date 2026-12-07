// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/result.dart';
import '../data/data_providers.dart';
import '../features/home/application/home_notifier.dart';
import 'start_with_system.dart';
import 'system_start.dart';

/// The channel `MainActivity` uses when a new activity is created against an
/// engine that is already running. The same name is `UI_LAUNCH_CHANNEL`.
const uiLaunchChannel = MethodChannel('io.github.glitchvpn/ui_launch');

/// Counts interface launches in this process. Each [note] is one launch — a
/// cold start, or the activity created again — and [take] accepts one connect
/// for it.
class UiLaunchGate {
  var _seen = 0;
  var _acted = 0;

  void note() => _seen++;

  bool take() {
    if (_acted >= _seen) return false;
    _acted = _seen;
    return true;
  }
}

/// The gate for the running interface. A test passes its own.
final uiLaunchGate = UiLaunchGate();

/// A later activity in this process. The first launch is [onUiLaunch] from
/// `main`, because this handler is not set until the engine is up.
void listenForLaterUiLaunches(
  ProviderContainer container, {
  UiLaunchGate? gate,
  bool? isAndroid,
  AutomaticConnect? connect,
}) {
  if (!(isAndroid ?? Platform.isAndroid)) return;
  uiLaunchChannel.setMethodCallHandler((call) async {
    if (call.method == 'launched') {
      await onUiLaunch(container, gate: gate, connect: connect);
    }
  });
}

/// One launch of the interface. Connects when Connect on launch is on, once
/// for this launch.
Future<void> onUiLaunch(
  ProviderContainer container, {
  UiLaunchGate? gate,
  AutomaticConnect? connect,
}) {
  final launches = gate ?? uiLaunchGate;
  launches.note();
  return connectNotedLaunch(container, gate: launches, connect: connect);
}

/// Connects for a launch already [UiLaunchGate.note]d, and only once.
Future<void> connectNotedLaunch(
  ProviderContainer container, {
  UiLaunchGate? gate,
  AutomaticConnect? connect,
}) {
  final launches = gate ?? uiLaunchGate;
  return runOneAutomaticConnect(() async {
    if (!launches.take()) return;
    await container.read(startWithSystemSyncProvider.future);
    final initialized = await container.read(vpnInitializationProvider.future);
    if (initialized case Err()) return;

    final preferences = await container.read(settingsRepositoryProvider).read();
    final hasServer = await anySavedServer(container);
    final tunnelUp = tunnelAlreadyUp(container.read(vpnServiceProvider));
    final disconnectedByHand =
        container.read(activeConnectionProvider).disconnectedByHand;
    if (!connectsOnLaunch(
      connectOnLaunch: preferences.connectOnLaunch,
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
    await container
        .read(homeControllerProvider.notifier)
        .connectStoredSelection();
  });
}
