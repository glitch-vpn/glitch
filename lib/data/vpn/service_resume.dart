// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/result.dart';
import '../data_providers.dart';
import '../live_session.dart';
import 'vpn_service.dart';
import 'windows_service_presence.dart';

part 'service_resume.g.dart';

/// Resumes the stored selection in VPN mode with no administrator prompt.
/// The composition root wires this to Home
/// (`lib/app/app_container.dart`), and where nothing is wired it does nothing.
@Riverpod(keepAlive: true)
Future<Result<void, ConnectFailure>> Function() unattendedConnect(Ref ref) =>
    () async => const Ok(null);

/// The failure of a resume that the service's status does not carry.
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

  /// The session was lost with its service or its tunnel and is on its way back.
  waiting,

  /// The service stayed away. The app still connects when it returns.
  notBack,
}

/// Connects again when the Windows service that carried the session is back,
/// and at once when only its tunnel was taken away
/// (`docs/map/vpn.md`, *Reattach, and what the core owns*).
@Riverpod(keepAlive: true)
class ServiceResume extends _$ServiceResume {
  static const _askEvery = Duration(seconds: 1);
  static const _notBackAfter = Duration(seconds: 45);
  static const _askEveryOnceNotBack = Duration(seconds: 5);
  static const _answerWithin = Duration(seconds: 2);
  static const _tunnelLostAgainWithin = Duration(minutes: 1);

  Timer? _nextAsk;

  /// Runs out once, 45 seconds into a wait.
  Timer? _limit;

  /// Runs while a tunnel lost again is left alone: somebody keeps taking it away.
  Timer? _tunnelBroughtBack;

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
      ref.onDispose(() => _tunnelBroughtBack?.cancel());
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

  /// Nothing connects by itself after a disconnect, however late the loss is
  /// heard, nor for a session that another copy of the app started.
  bool get _mayConnectAgain {
    final active = ref.read(activeConnectionProvider);
    return active.sessionIsOwn &&
        !active.disconnectedByHand &&
        !ref.read(sessionStartProvider).stopping &&
        !ref.read(vpnServiceProvider).stoppingOnPurpose;
  }

  /// Connects again over a tunnel that was taken away, and answers whether it
  /// does. A tunnel lost again soon after is for the user to decide. [loss] is
  /// told when the attempt has nothing to start.
  bool bringBackTunnel(EngineRefused loss) {
    if (defaultTargetPlatform != TargetPlatform.windows ||
        ongoing ||
        !_mayConnectAgain ||
        (_tunnelBroughtBack?.isActive ?? false)) {
      return false;
    }
    _tunnelBroughtBack = Timer(_tunnelLostAgainWithin, () {});
    _beginWait();
    unawaited(_attemptOnce(_wait, loss: loss));
    return true;
  }

  void _follow(VpnStatusUpdate update) {
    // What an attempt comes to is read off its result.
    if (_attempt != null) return;
    if (!isServiceStopped(update)) {
      // The user or the core moved the session.
      _end();
    } else if (state == ServiceResumeState.none && _mayConnectAgain) {
      _beginWait();
      _askLater();
    }
  }

  void _beginWait() {
    state = ServiceResumeState.waiting;
    _limit = Timer(_notBackAfter, () {});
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
      await _attemptOnce(wait);
    } else {
      _waitOn();
    }
  }

  Future<void> _attemptOnce(int wait, {EngineRefused? loss}) async {
    final before = ref.read(vpnServiceProvider).status;
    final attempt = _attempt = _connect(wait);
    final result = await attempt;
    if (identical(_attempt, attempt)) _attempt = null;
    if (wait != _wait) return;

    final status = ref.read(vpnServiceProvider).status;
    final goneAgain = switch (result) {
      Ok() => isServiceStopped(status),
      Err(:final failure) => failure is ServiceNotRunning,
    };
    if (goneAgain) return _waitOn();
    _end();
    // An engine's refusal of this attempt is told off its status. Anything
    // else refused while a session is up means the service carries it after
    // all.
    if (_sessionIsUp ||
        (!identical(status, before) && isEngineRefusal(status))) {
      return;
    }
    switch (result) {
      case Ok() || Err(failure: StartCancelled()):
        if (loss != null) _tell(loss);
      case Err(failure: NothingSelected()) when loss != null:
        _tell(loss);
      case Err(:final failure):
        _tell(failure);
    }
  }

  void _waitOn() {
    if (state == ServiceResumeState.waiting && !_limit!.isActive) {
      state = ServiceResumeState.notBack;
      _tell(const ServiceNotRunning());
    }
    _askLater();
  }

  bool get _sessionIsUp => switch (ref.read(vpnServiceProvider).status.status) {
    VpnStatus.connected || VpnStatus.connecting => true,
    _ => false,
  };

  /// A start already under way is waited out first. It was made with the lost
  /// session still there and can end with none, and then one of its own follows.
  Future<Result<void, ConnectFailure>> _connect(int wait) async {
    try {
      while (true) {
        final joins = ref.read(sessionStartProvider).underway;
        final result = await ref.read(unattendedConnectProvider)();
        if (!joins || wait != _wait || _sessionIsUp) return result;
      }
    } on Object catch (error) {
      return Err(TunnelSetupFailed(cause: error.runtimeType.toString()));
    }
  }

  void _tell(ConnectFailure failure) =>
      ref.read(serviceResumeFailureProvider.notifier).tell(failure);
}
