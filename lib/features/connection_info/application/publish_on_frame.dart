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
  int? _callbackId;

  void schedule() {
    _dirty = true;
    if (_callbackId != null) return;
    _callbackId = SchedulerBinding.instance.scheduleFrameCallback((_) {
      _callbackId = null;
      if (!_dirty) return;
      _dirty = false;
      _publish();
    });
  }

  /// Left registered, the callback publishes after dispose or over a list
  /// written in the same turn.
  void cancel() {
    _dirty = false;
    final id = _callbackId;
    if (id == null) return;
    _callbackId = null;
    SchedulerBinding.instance.cancelFrameCallbackWithId(id);
  }
}
