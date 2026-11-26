// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';

import 'glitch_container_motion.dart';

/// Whether a panel has just been opened or filled by a link from outside, and
/// so takes no input yet. [start] holds it until the panel's transition has
/// ended ([transitionEnded], which the container reports), for
/// `GlitchContainerMotion.externalInputGuard` after that, and until the
/// platform thread has answered one message sent after the guard ran out.
/// The callback it is made with runs when the hold starts and when it ends.
///
/// The round trip is an ordering barrier, not a clock: a key or a pointer the
/// platform delivered before the message waits on the UI thread ahead of its
/// answer, so it is dispatched while the hold still stands, however late the
/// guard's timer fired. No timestamp is compared. On Android a key event's
/// `timeStamp` is milliseconds read as microseconds, so it can only be
/// compared with itself.
class ExternalInputHold {
  ExternalInputHold(this._onChanged, {BinaryMessenger? messenger})
    : _messenger = messenger;

  /// A channel nobody handles: the platform answers it empty.
  static const barrierChannel = 'io.github.glitchvpn/input_barrier';

  final VoidCallback _onChanged;
  final BinaryMessenger? _messenger;
  bool _awaitingTransition = false;
  bool _awaitingBarrier = false;
  bool _disposed = false;
  Timer? _timer;
  Timer? _barrierTimeout;

  bool get held =>
      _awaitingTransition || _awaitingBarrier || (_timer?.isActive ?? false);

  void start() {
    _timer?.cancel();
    _endBarrier(notify: false);
    _awaitingTransition = true;
    _onChanged();
  }

  /// The transition the panel opened or changed with is over; the guard starts.
  /// A call with no hold waiting for it does nothing.
  void transitionEnded() {
    if (!_awaitingTransition) return;
    _awaitingTransition = false;
    _timer = Timer(GlitchContainerMotion.externalInputGuard, _sendBarrier);
  }

  void _sendBarrier() {
    if (_disposed) return;
    _awaitingBarrier = true;
    _barrierTimeout = Timer(
      GlitchContainerMotion.externalInputBarrierTimeout,
      () => _endBarrier(notify: true),
    );
    final messenger =
        _messenger ?? ServicesBinding.instance.defaultBinaryMessenger;
    final barrier = _barrierTimeout;
    final reply = messenger.send(barrierChannel, null) ?? Future.value();
    unawaited(
      reply.catchError((Object _) => null).then((_) {
        if (identical(barrier, _barrierTimeout)) _endBarrier(notify: true);
      }),
    );
  }

  void _endBarrier({required bool notify}) {
    _barrierTimeout?.cancel();
    _barrierTimeout = null;
    if (!_awaitingBarrier) return;
    _awaitingBarrier = false;
    if (notify && !_disposed) _onChanged();
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _barrierTimeout?.cancel();
  }
}
