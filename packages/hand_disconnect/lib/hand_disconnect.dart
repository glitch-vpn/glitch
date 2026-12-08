// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';

/// The same name is `CHANNEL` in `HandDisconnectPlugin`.
const handDisconnectChannel = MethodChannel(
  'io.github.glitchvpn/hand_disconnect',
);

/// Whether the user disconnected in this process. Android keeps it in the
/// process, so a new isolate reads what an earlier one wrote. Where the
/// channel cannot be asked — another platform, a host that does not answer,
/// or a binding that is not up — the copy in this isolate is the process, and
/// a new process starts clear.
class HandDisconnectMemory {
  bool _value = false;

  /// This isolate has written. A read that started earlier must not put the
  /// old answer back over that write.
  var _writtenHere = false;

  bool get value => _value;

  set value(bool disconnected) {
    _writtenHere = true;
    _value = disconnected;
  }

  Future<void> load() async {
    if (_writtenHere) return;
    final stored = await _invoke<bool>('read', null, _loadWait);
    if (_writtenHere || stored == null) return;
    _value = stored;
  }

  Future<void> write(bool disconnected) async {
    value = disconnected;
    await _invoke<void>('write', disconnected);
  }

  /// How long a write waits for the host. A delete waits on this call before
  /// it writes, and the list is read again within the frames that follow the
  /// confirmation, so a silent host has to give up inside them.
  static const _hostWait = Duration(milliseconds: 200);

  /// How long the read at a launch waits. Connect on launch decides on it, and
  /// a busy platform thread, as on the TV stick, answers later than a delete
  /// can wait.
  static const _loadWait = Duration(seconds: 2);

  /// Null when no host can answer. This isolate's [value] then stands. The
  /// wait ending does not cancel the call: a later answer or failure is
  /// dropped here, so it never surfaces after the caller has moved on.
  Future<T?> _invoke<T>(
    String method, [
    Object? arguments,
    Duration wait = _hostWait,
  ]) async {
    final call = handDisconnectChannel.invokeMethod<T>(method, arguments);
    unawaited(call.then<void>((_) {}, onError: (Object _) {}));
    try {
      return await call.timeout(wait);
    } on Object {
      return null;
    }
  }
}
