// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/result.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/store_failure.dart';
import 'quick_actions.dart';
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

/// Whether a session is on record. [ActiveConnection] reads the same record
/// at start and clears it when no tunnel is behind it, so a launch that
/// decides later has to take this answer first.
Future<bool> connectedSessionOnRecord(ProviderContainer container) async {
  try {
    return await container
            .read(settingsRepositoryProvider)
            .readConnectedServerIds() !=
        null;
  } on StoreFailure {
    return false;
  }
}

/// One launch of the interface. Connects once when Connect on launch is on.
/// [elevatedConnect] connects once whatever that switch says, and writes no
/// automatic-start record: the person already pressed Connect.
/// [afterUpdate] connects once when a session was on record, and does not
/// connect when that record is gone, whether or not Connect on launch is on.
/// With the switch on as well, that is still one connect, and it writes no
/// automatic-start record. [sessionOnRecord] was read before ActiveConnection
/// cleared the record; null reads it here. [atSignIn] is Windows' own launch,
/// which connects only where that asks for no administrator rights.
Future<void> onUiLaunch(
  ProviderContainer container, {
  UiLaunchGate? gate,
  AutomaticConnect? connect,
  bool elevatedConnect = false,
  bool afterUpdate = false,
  bool? sessionOnRecord,
  bool atSignIn = false,
}) {
  final launches = gate ?? uiLaunchGate;
  launches.note();
  return connectNotedLaunch(
    container,
    gate: launches,
    connect: connect,
    elevatedConnect: elevatedConnect,
    afterUpdate: afterUpdate,
    sessionOnRecord: sessionOnRecord,
    atSignIn: atSignIn,
  );
}

/// Connects for a launch already [UiLaunchGate.note]d, and only once. Connect
/// on launch without the VPN consent starts nothing and is logged for it, and
/// Home is left to ask: the person is in front of a launch. A launch at
/// sign-in that lacks administrator rights is logged and left to the tray.
Future<void> connectNotedLaunch(
  ProviderContainer container, {
  UiLaunchGate? gate,
  AutomaticConnect? connect,
  bool elevatedConnect = false,
  bool afterUpdate = false,
  bool? sessionOnRecord,
  bool atSignIn = false,
}) async {
  final launches = gate ?? uiLaunchGate;
  var lacksConsent = false;
  var lacksAdministratorRights = false;
  var signedInUnconnected = false;
  await runOneAutomaticConnect(() async {
    if (!launches.take()) return;
    // Before the core's replay: ActiveConnection clears the record once that
    // replay says no tunnel is behind it.
    final resumeSession =
        afterUpdate &&
        (sessionOnRecord ?? await connectedSessionOnRecord(container));
    await container.read(startWithSystemSyncProvider.future);
    final initialized = await container.read(vpnInitializationProvider.future);
    final AppPreferences preferences;
    try {
      preferences = await container.read(settingsRepositoryProvider).read();
    } on StoreFailure {
      // Home says so and offers the retry.
      return;
    }
    if (afterUpdate && !resumeSession && !elevatedConnect) return;
    if (!elevatedConnect && !resumeSession && !preferences.connectOnLaunch) {
      signedInUnconnected = atSignIn;
      return;
    }

    final active = container.read(activeConnectionProvider);
    // The host's disconnected-by-hand answer arrives here, including when
    // the core did not start.
    await active.restored;
    await container.read(configRepositoryProvider).settleUnseenSessionEnd();
    final hasServer = await anySavedServer(container);
    if (elevatedConnect || resumeSession) {
      // No automatic-start record. A disconnect in this process does not
      // decline a press the person already made.
      if (!hasServer || initialized is Err) return;
      if (tunnelAlreadyUp(container.read(vpnServiceProvider))) return;
      await automaticConnect(
        container,
        connect,
        connectionMode: preferences.connectionMode,
      );
      return;
    }
    final vpnConsentMissing =
        initialized is Ok &&
        await needsVpnConsent(container, preferences.connectionMode);
    final needsAdministrator =
        atSignIn &&
        initialized is Ok &&
        preferences.connectionMode == ConnectionMode.vpn &&
        await container.read(vpnServiceProvider).connectNeedsAdministrator();
    // Nothing is awaited from here to the start.
    final tunnelUp = switch (initialized) {
      Ok() => tunnelAlreadyUp(container.read(vpnServiceProvider)),
      Err() => false,
    };
    const trigger = AutomaticStartTrigger.connectOnLaunch;
    final reason = automaticDecline(
      hasServer: hasServer,
      tunnelAlreadyUp: tunnelUp,
      disconnectedByHand: active.disconnectedByHand,
      connectOnLaunch: true,
      vpnConsentMissing: vpnConsentMissing,
      needsAdministrator: needsAdministrator,
    );
    if (reason != null) {
      lacksConsent = reason == noVpnConsentReason;
      lacksAdministratorRights = reason == noAdministratorRightsReason;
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

    await connectAndRecordAutomaticStart(
      container,
      trigger: trigger,
      connect: connect,
      connectionMode: preferences.connectionMode,
    );
  });
  // Other automatic starts go on while the person answers.
  if (lacksConsent) _completeOnce(container.read(launchLacksConsentProvider));
  if (lacksAdministratorRights) {
    _completeOnce(container.read(launchNeedsAdministratorProvider));
  }
  if (signedInUnconnected) {
    _completeOnce(container.read(launchSignedInUnconnectedProvider));
  }
}

void _completeOnce(Completer<void> request) {
  if (!request.isCompleted) request.complete();
}
