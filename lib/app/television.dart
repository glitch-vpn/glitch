// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'television.g.dart';

// The same name is `TELEVISION_CHANNEL` in `MainActivity.kt`.
const _channel = MethodChannel('io.github.glitchvpn/television');

/// Whether the device is a television. Only Android can be one; a platform
/// that cannot answer reads as not a television, so the phone and desktop
/// shells stay as they are.
@Riverpod(keepAlive: true)
Future<bool> isTelevision(Ref ref) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    return await _channel.invokeMethod<bool>('isTelevision') ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
