// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'glitch_container_motion.dart';

/// Whether a panel has just been opened or filled by a link from outside, and
/// so takes no input yet. [start] holds it until the panel's transition has
/// ended ([transitionEnded], which the container reports) and for
/// `GlitchContainerMotion.externalInputGuard` after that. The callback it is
/// made with runs when the hold starts and when it ends.
class ExternalInputHold {
  ExternalInputHold(this._onChanged);

  final VoidCallback _onChanged;
  bool _awaitingTransition = false;
  Timer? _timer;

  bool get held => _awaitingTransition || (_timer?.isActive ?? false);

  void start() {
    _timer?.cancel();
    _awaitingTransition = true;
    _onChanged();
  }

  /// The transition the panel opened or changed with is over; the guard starts.
  /// A call with no hold waiting for it does nothing.
  void transitionEnded() {
    if (!_awaitingTransition) return;
    _awaitingTransition = false;
    _timer = Timer(GlitchContainerMotion.externalInputGuard, _onChanged);
  }

  void dispose() => _timer?.cancel();
}
