// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/result.dart';
import '../connect_cause.dart';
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

enum ServiceResumeState {
  none,

  /// The session was lost with its service or its tunnel and is on its way back.
  waiting,

  /// The session stayed away for long. The app still connects when it can.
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

  /// Runs out once in a wait, [_notBackAfter] into it.
  Timer? _limit;

  /// Runs while a tunnel lost again is left alone: somebody keeps taking it away.
  Timer? _tunnelBroughtBack;

  /// Moves on when a wait ends, so what it left under way changes nothing.
  int _wait = 0;

  Future<Result<void, ConnectFailure>>? _attempt;

  /// Set while it is a lost tunnel that is brought back, not a lost service.
  EngineRefused? _loss;

  bool get ongoing => state != ServiceResumeState.none;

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
      ref.listen(sessionStartProvider, (_, _) {
        if (_loss != null && _attempt == null) unawaited(_bringTunnelBack());
      });
    }
    return ServiceResumeState.none;
  }

  /// Ends the resume for whatever decides the session instead. Completes once
  /// an attempt under way has returned, and answers whether there was one.
  Future<bool> end() async {
    if (!ongoing) return false;
    final attempt = _attempt;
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

  /// Whether a tunnel that was taken away is left untold: it is brought back,
  /// or the user has disconnected. One lost again soon after is for the user to
  /// decide.
  bool leavesUntold(EngineRefused loss) {
    if (ref.read(activeConnectionProvider).disconnectedByHand ||
        ref.read(vpnServiceProvider).stoppingOnPurpose) {
      return true;
    }
    if (ongoing) return _loss != null;
    if (defaultTargetPlatform != TargetPlatform.windows ||
        _sessionIsUp ||
        !_mayConnectAgain ||
        (_tunnelBroughtBack?.isActive ?? false)) {
      return false;
    }
    _tunnelBroughtBack = Timer(_tunnelLostAgainWithin, () {});
    _loss = loss;
    _beginWait();
    unawaited(_bringTunnelBack());
    return true;
  }

  void _follow(VpnStatusUpdate update) {
    // What an attempt comes to is read off its result.
    if (_attempt != null) return;
    if (isServiceStopped(update)) {
      _loss = null;
      if (!ongoing && _mayConnectAgain) {
        _beginWait();
        _askLater();
      }
    } else if (_loss == null || _sessionIsUp) {
      // The user or the core moved the session.
      _end();
    }
  }

  void _beginWait() {
    state = ServiceResumeState.waiting;
    _limit = Timer(_notBackAfter, () {
      state = ServiceResumeState.notBack;
      // A start with no answer yet can still bring the session back.
      if (_attempt == null && _loss == null) _tell(const ServiceNotRunning());
    });
  }

  void _end() {
    _cancelWait();
    _attempt = null;
    _loss = null;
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

  /// A start under way goes first. The app follows only where it ended with no
  /// session and no reason of its own.
  Future<void> _bringTunnelBack() async {
    if (ref.read(sessionStartProvider).underway) return;
    if (_isDecided) return _end();
    await _attemptOnce(_wait);
  }

  bool get _isDecided =>
      _sessionIsUp || ref.read(standingConnectFailureProvider) != null;

  Future<void> _ask(int wait) async {
    final presence = await ref
        .read(windowsServicePresenceProvider)
        .read()
        .timeout(_answerWithin)
        .onError((_, _) => WindowsServicePresence.absent);
    if (wait != _wait) return;
    if (presence != WindowsServicePresence.running) return _askLater();
    await _attemptOnce(wait);
  }

  Future<void> _attemptOnce(int wait) async {
    final result = await (_attempt = _connect());
    if (wait != _wait) return;
    _attempt = null;

    final loss = _loss;
    final serviceStopped = isServiceStopped(
      ref.read(vpnServiceProvider).status,
    );
    final serviceGoneAgain = switch (result) {
      Ok() => serviceStopped,
      Err(failure: ServiceNotRunning()) => serviceStopped || loss == null,
      Err() => false,
    };
    if (serviceGoneAgain) {
      _loss = null;
      if (state == ServiceResumeState.notBack) _tell(const ServiceNotRunning());
      return _askLater();
    }
    // A pick took the attempt over.
    if (loss != null && ref.read(sessionStartProvider).underway) return;
    _end();
    if (_isDecided) return;
    if (result case Err(:final failure) when _tell(failure)) return;
    if (loss != null) _tell(loss);
  }

  bool get _sessionIsUp => switch (ref.read(vpnServiceProvider).status.status) {
    VpnStatus.connected || VpnStatus.connecting => true,
    _ => false,
  };

  Future<Result<void, ConnectFailure>> _connect() async {
    try {
      return await ref.read(unattendedConnectProvider)();
    } on Object catch (error) {
      return Err(TunnelSetupFailed(cause: error.runtimeType.toString()));
    }
  }

  bool _tell(ConnectFailure failure) =>
      ref.read(standingConnectFailureProvider.notifier).tell(failure);
}
