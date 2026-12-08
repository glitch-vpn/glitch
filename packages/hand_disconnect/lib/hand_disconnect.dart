// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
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
    final stored = await _read();
    if (_writtenHere || stored == null) return;
    _value = stored;
  }

  Future<void> write(bool disconnected) async {
    value = disconnected;
    await _invoke<void>('write', disconnected);
  }

  Future<bool?> _read() => _invoke<bool>('read');

  /// Null when no host can answer. This isolate's [value] then stands.
  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await handDisconnectChannel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on FlutterError {
      return null;
    }
  }
}
