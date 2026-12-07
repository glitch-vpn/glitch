// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/result.dart';
import '../data/data_providers.dart';
import '../features/home/application/home_notifier.dart';
import 'start_with_system.dart';
import 'system_start.dart';

/// Counts interface launches in one isolate. Each [note] is one launch of that
/// isolate's engine, and [take] accepts one connect for it. A new activity
/// starts a new engine, so `main` runs again and that launch is a new gate.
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

    final active = container.read(activeConnectionProvider);
    await active.restored;
    final preferences = await container.read(settingsRepositoryProvider).read();
    final hasServer = await anySavedServer(container);
    final tunnelUp = tunnelAlreadyUp(container.read(vpnServiceProvider));
    final disconnectedByHand = active.disconnectedByHand;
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
