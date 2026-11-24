// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'glitch_container_motion.dart';

/// Whether a panel has just been opened or filled by a link from outside, and
/// so takes no input yet: [start] holds it for
/// `GlitchContainerMotion.externalInputHold`. The callback it is made with runs
/// when the hold starts and when it ends.
class ExternalInputHold {
  ExternalInputHold(this._onChanged);

  final VoidCallback _onChanged;
  Timer? _timer;

  bool get held => _timer?.isActive ?? false;

  void start() {
    _timer?.cancel();
    _timer = Timer(GlitchContainerMotion.externalInputHold, _onChanged);
    _onChanged();
  }

  void dispose() => _timer?.cancel();
}
