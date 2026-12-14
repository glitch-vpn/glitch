// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/scheduler.dart';

/// Runs [publish] at the start of the next frame, once, however many times
/// [schedule] was called. The core hands each line over on its own call, on
/// the UI isolate, and publishing there is what copies the buffer.
class PublishOnFrame {
  PublishOnFrame(this._publish);

  final void Function() _publish;
  var _dirty = false;
  var _armed = false;

  void schedule() {
    _dirty = true;
    if (_armed) return;
    _armed = true;
    final binding = SchedulerBinding.instance;
    binding.scheduleFrameCallback((_) {
      _armed = false;
      if (!_dirty) return;
      _dirty = false;
      _publish();
    });
    binding.scheduleFrame();
  }

  /// Drops a publish already covered by a state written in this turn.
  void cancel() => _dirty = false;
}
