// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/result.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart';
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

/// One launch of the interface. Connects once when Connect on launch is on.
/// [elevatedConnect] connects once whatever that switch says, and writes no
/// automatic-start record: the person already pressed Connect.
Future<void> onUiLaunch(
  ProviderContainer container, {
  UiLaunchGate? gate,
  AutomaticConnect? connect,
  bool elevatedConnect = false,
}) {
  final launches = gate ?? uiLaunchGate;
  launches.note();
  return connectNotedLaunch(
    container,
    gate: launches,
    connect: connect,
    elevatedConnect: elevatedConnect,
  );
}

/// Connects for a launch already [UiLaunchGate.note]d, and only once.
Future<void> connectNotedLaunch(
  ProviderContainer container, {
  UiLaunchGate? gate,
  AutomaticConnect? connect,
  bool elevatedConnect = false,
}) {
  final launches = gate ?? uiLaunchGate;
  return runOneAutomaticConnect(() async {
    if (!launches.take()) return;
    await container.read(startWithSystemSyncProvider.future);
    final initialized = await container.read(vpnInitializationProvider.future);
    final preferences = await container.read(settingsRepositoryProvider).read();
    if (!elevatedConnect && !preferences.connectOnLaunch) return;

    final active = container.read(activeConnectionProvider);
    // The host's disconnected-by-hand answer arrives here, including when
    // the core did not start.
    await active.restored;
    final hasServer = await anySavedServer(container);
    final tunnelUp = switch (initialized) {
      Ok() => tunnelAlreadyUp(container.read(vpnServiceProvider)),
      Err() => false,
    };
    if (elevatedConnect) {
      // The person pressed Connect. No automatic-start record, and a
      // disconnect in this process does not decline it.
      if (!hasServer || tunnelUp) return;
      if (initialized case Err()) return;
      await automaticConnect(container, connect);
      return;
    }
    const trigger = AutomaticStartTrigger.connectOnLaunch;
    final reason = automaticDecline(
      hasServer: hasServer,
      tunnelAlreadyUp: tunnelUp,
      disconnectedByHand: active.disconnectedByHand,
      connectOnLaunch: true,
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

    await recordConnectResult(
      container,
      trigger: trigger,
      result: await automaticConnect(container, connect),
    );
  });
}
