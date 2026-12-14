// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../../../data/vpn/traffic_block.dart';
import '../../../data/vpn/windows_service_presence.dart';

part 'windows_kill_switch.g.dart';

/// How long the service holds a turn-on before it puts the block back, the
/// same window Windows gives a display change.
const killSwitchKeepSeconds = 15;

@riverpod
bool windowsKillSwitchHolds(Ref ref) {
  if (defaultTargetPlatform != TargetPlatform.windows) return false;
  if (!ref.watch(windowsKillSwitchProvider).on) return false;
  return switch (ref.watch(connectionPhaseProvider)) {
    ConnectionPhase.disconnected || ConnectionPhase.error => true,
    _ => false,
  };
}

/// The kill switch as event 601 reports it, and whether the service is there
/// to hold it. The row and the dialog read this, never the request just sent.
class WindowsKillSwitchState {
  const WindowsKillSwitchState({
    this.service = WindowsServicePresence.absent,
    this.on = false,
    this.localNetworks = false,
    this.error,
    this.awaitingKeep,
    this.trial,
    this.notKept = false,
    this.reported = false,
  });

  final WindowsServicePresence service;
  final bool on;
  final bool localNetworks;
  final String? error;
  final int? awaitingKeep;
  final int? trial;
  final bool notKept;

  /// A 601 has arrived, so the service is running whatever the service manager
  /// last said.
  final bool reported;

  bool get shown =>
      service == WindowsServicePresence.stopped ||
      service == WindowsServicePresence.running;

  /// Waiting for the user to keep a turn-on the service is already holding.
  bool get awaitingKeepDecision => on && awaitingKeep != null && trial != null;

  @override
  bool operator ==(Object other) =>
      other is WindowsKillSwitchState &&
      other.service == service &&
      other.on == on &&
      other.localNetworks == localNetworks &&
      other.error == error &&
      other.awaitingKeep == awaitingKeep &&
      other.trial == trial &&
      other.notKept == notKept &&
      other.reported == reported;

  @override
  int get hashCode => Object.hash(
    service,
    on,
    localNetworks,
    error,
    awaitingKeep,
    trial,
    notKept,
    reported,
  );
}

/// Turns «Launch at sign-in» on with the kill switch, so the row in General
/// reads on. The stored switch is what the sign-in registration follows.
@Riverpod(keepAlive: true)
Future<void> Function() killSwitchLaunchAtSignIn(Ref ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return () async {
    await repository.setStartWithSystem(true);
  };
}

@Riverpod(keepAlive: true)
class WindowsKillSwitch extends _$WindowsKillSwitch {
  /// A turn-off the user asked for. The service's not-kept mark on the same
  /// moment is the deadline landing, not a revert the user has to be told
  /// about: they turned it off.
  var _turnedOffByUser = false;

  @override
  WindowsKillSwitchState build() {
    final vpn = ref.watch(vpnServiceProvider);
    final subscription = vpn.onTrafficBlockChanged.listen(_applyReport);
    ref.onDispose(subscription.cancel);
    final current = vpn.trafficBlock;
    if (current != null) {
      if (!current.notKept) return _reportedState(current, notKept: false);
      // The broadcast stream does not replay. The toast attaches after this
      // build, so the report lands as a later state.
      Future<void>(() {
        if (ref.mounted && !state.reported) _applyReport(current);
      });
    }
    final presence = ref.read(windowsServicePresenceProvider);
    unawaited(
      presence.read().then((value) {
        if (!ref.mounted) return;
        final held = state;
        // A 601 already proved the service is running. A slower read must not
        // put the row back to stopped over it.
        if (held.reported) return;
        state = WindowsKillSwitchState(
          service: value,
          on: held.on,
          localNetworks: held.localNetworks,
          error: held.error,
          awaitingKeep: held.awaitingKeep,
          trial: held.trial,
          notKept: held.notKept,
          reported: held.reported,
        );
      }),
    );
    return const WindowsKillSwitchState();
  }

  Future<TrafficBlockAnswer> turnOn() async {
    final answer = await ref
        .read(vpnServiceProvider)
        .setTrafficBlock(on: true, keepWithinSeconds: killSwitchKeepSeconds);
    if (answer == TrafficBlockAnswer.applied) {
      await ref.read(killSwitchLaunchAtSignInProvider)();
    }
    if (answer == TrafficBlockAnswer.noService) _serviceGone();
    return answer;
  }

  Future<TrafficBlockAnswer> keep() async {
    final trial = state.trial;
    if (trial == null) return TrafficBlockAnswer.badRequest;
    final answer = await ref
        .read(vpnServiceProvider)
        .setTrafficBlock(on: true, keepTrial: trial);
    if (answer == TrafficBlockAnswer.noService) _serviceGone();
    return answer;
  }

  Future<TrafficBlockAnswer> turnOff() async {
    _turnedOffByUser = true;
    final answer = await ref
        .read(vpnServiceProvider)
        .setTrafficBlock(on: false);
    if (answer == TrafficBlockAnswer.noService) _serviceGone();
    return answer;
  }

  void _applyReport(TrafficBlockReport report) {
    final notKept = report.notKept && !_turnedOffByUser;
    if (report.on) _turnedOffByUser = false;
    state = _reportedState(report, notKept: notKept);
  }

  WindowsKillSwitchState _reportedState(
    TrafficBlockReport report, {
    required bool notKept,
  }) => WindowsKillSwitchState(
    service: WindowsServicePresence.running,
    on: report.on,
    localNetworks: report.localNetworks,
    error: report.error,
    awaitingKeep: report.awaitingKeep,
    trial: report.trial,
    notKept: notKept,
    reported: true,
  );

  void _serviceGone() {
    state = const WindowsKillSwitchState(
      service: WindowsServicePresence.stopped,
      reported: true,
    );
  }
}
