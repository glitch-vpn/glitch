// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';

/// The same name is `CHANNEL` in `HandDisconnectPlugin`.
const handDisconnectChannel = MethodChannel(
  'io.github.glitchvpn/hand_disconnect',
);

/// Whether the user disconnected in this process. Android keeps it in the
/// process, so a new isolate reads what an earlier one wrote. Where the
/// channel is absent the copy in this isolate is the process, and a new
/// process starts clear.
class HandDisconnectMemory {
  var value = false;

  Future<void> load() async {
    final stored = await _read();
    if (stored != null) value = stored;
  }

  Future<void> write(bool disconnected) async {
    value = disconnected;
    try {
      await handDisconnectChannel.invokeMethod<void>('write', disconnected);
    } on MissingPluginException {
      // This isolate's [value] is the process.
    } on PlatformException {
      // A write the host does not answer leaves this isolate's copy.
    }
  }

  Future<bool?> _read() async {
    try {
      return await handDisconnectChannel.invokeMethod<bool>('read');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
