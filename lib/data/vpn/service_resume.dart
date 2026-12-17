// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/result.dart';
import '../data_providers.dart';
import '../db/tables.dart' show ConnectionMode;
import '../live_session.dart';
import '../repositories/store_failure.dart';
import 'vpn_service.dart';
import 'windows_service_presence.dart';

part 'service_resume.g.dart';

/// Connects the stored selection with no administrator prompt. The data layer
/// never imports the home: the composition root wires this to it
/// (`lib/app/app_container.dart`), and where nothing is wired it does nothing.
@Riverpod(keepAlive: true)
Future<Result<void, ConnectFailure>> Function() unattendedConnect(Ref ref) =>
    () async => const Ok(null);

/// The failure of a resume that no status carries, for the shell to toast.
@Riverpod(keepAlive: true)
class ServiceResumeFailure extends _$ServiceResumeFailure {
  @override
  ConnectFailure? build() => null;

  void tell(ConnectFailure failure) => state = failure;

  /// The same failure of a later resume is told again.
  @override
  bool updateShouldNotify(ConnectFailure? previous, ConnectFailure? next) =>
      true;
}

enum ServiceResumeState {
  none,

  /// The session was lost with its service and is on its way back.
  waiting,

  /// The service stayed away. The app still connects when it returns.
  notBack,
}

/// Connects again when the Windows service that carried the session is back
/// (`docs/map/vpn.md`, *Reattach, and what the core owns*).
@Riverpod(keepAlive: true)
class ServiceResume extends _$ServiceResume {
  static const _askEvery = Duration(seconds: 1);
  static const _notBackAfter = Duration(seconds: 45);
  static const _askEveryOnceNotBack = Duration(seconds: 5);
  static const _answerWithin = Duration(seconds: 2);

  Timer? _nextAsk;

  /// Runs out once, 45 seconds into a wait.
  Timer? _limit;

  /// Moves on when a wait ends, so what it left under way changes nothing.
  int _wait = 0;

  Future<Result<void, ConnectFailure>>? _attempt;

  bool get ongoing => state != ServiceResumeState.none || _attempt != null;

  @override
  ServiceResumeState build() {
    if (defaultTargetPlatform == TargetPlatform.windows) {
      final statuses = ref
          .watch(vpnServiceProvider)
          .onStatusChanged
          .listen(_follow);
      ref.onDispose(statuses.cancel);
      ref.onDispose(_cancelWait);
    }
    return ServiceResumeState.none;
  }

  /// Ends the resume for whatever decides the session instead. Completes once
  /// an attempt under way has returned, and answers whether there was one.
  Future<bool> end() async {
    final attempt = _attempt;
    if (state == ServiceResumeState.none) {
      // An attempt cancelled before has not returned yet, and has no say in
      // what is decided now.
      _attempt = null;
      return false;
    }
    _end();
    ref.read(sessionStartProvider.notifier).cancel();
    await attempt;
    return attempt != null;
  }

  void _follow(VpnStatusUpdate update) {
    // What an attempt comes to is read off its result.
    if (_attempt != null) return;
    if (!isServiceStopped(update)) {
      // The user or the core moved the session.
      _end();
    } else if (state == ServiceResumeState.none &&
        !ref.read(vpnServiceProvider).stoppingOnPurpose) {
      state = ServiceResumeState.waiting;
      _limit = Timer(_notBackAfter, () {});
      _askLater();
    }
  }

  void _end() {
    _cancelWait();
    state = ServiceResumeState.none;
  }

  void _cancelWait() {
    _wait++;
    _nextAsk?.cancel();
    _limit?.cancel();
  }

  /// The mode the person chose. The watched preferences answer when the shell
  /// is up; a resume that asks first reads the store. Null when that read
  /// has not answered.
  Future<ConnectionMode?> _chosenMode() async {
    final watched = ref.read(preferencesProvider).value?.connectionMode;
    if (watched != null) return watched;
    try {
      return (await ref.read(settingsRepositoryProvider).read()).connectionMode;
    } on StoreFailure {
      return null;
    }
  }

  void _askLater() {
    final wait = _wait;
    _nextAsk = Timer(
      state == ServiceResumeState.waiting ? _askEvery : _askEveryOnceNotBack,
      () => unawaited(_ask(wait)),
    );
  }

  Future<void> _ask(int wait) async {
    final presence = await ref
        .read(windowsServicePresenceProvider)
        .read()
        .timeout(_answerWithin)
        .onError((_, _) => WindowsServicePresence.absent);
    if (wait != _wait) return;

    if (presence == WindowsServicePresence.running) {
      // The service carries a VPN. A proxy runs in the app, and a mode the
      // person chose after the tunnel was lost is not started from here.
      final mode = await _chosenMode();
      if (wait != _wait) return;
      if (mode != ConnectionMode.vpn) {
        if (mode != null) {
          _end();
        } else {
          _askLater();
        }
        return;
      }
      final attempt = _attempt = _connect();
      final result = await attempt;
      if (identical(_attempt, attempt)) _attempt = null;
      if (wait != _wait) return;

      final status = ref.read(vpnServiceProvider).status;
      final goneAgain = switch (result) {
        Ok() => isServiceStopped(status),
        Err(:final failure) => failure is ServiceNotRunning,
      };
      if (!goneAgain) {
        _end();
        // An engine's refusal is told off its status. Anything else refused
        // while a session is up means the service carries it after all.
        final sessionUp =
            status.status == VpnStatus.connected ||
            status.status == VpnStatus.connecting;
        if (result case Err(
          :final failure,
        ) when !sessionUp && !isEngineRefusal(status)) {
          _tell(failure);
        }
        return;
      }
    }

    if (state == ServiceResumeState.waiting && !_limit!.isActive) {
      state = ServiceResumeState.notBack;
      _tell(const ServiceNotRunning());
    }
    _askLater();
  }

  Future<Result<void, ConnectFailure>> _connect() async {
    try {
      return await ref.read(unattendedConnectProvider)();
    } on Object catch (error) {
      return Err(TunnelSetupFailed(cause: error.runtimeType.toString()));
    }
  }

  void _tell(ConnectFailure failure) =>
      ref.read(serviceResumeFailureProvider.notifier).tell(failure);
}
