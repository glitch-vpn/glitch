// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/utils/platform_channels.dart';

part 'television.g.dart';

/// Whether the device is a television. Only Android can be one; a platform
/// that cannot answer reads as not a television, so the phone and desktop
/// shells stay as they are.
@Riverpod(keepAlive: true)
Future<bool> isTelevision(Ref ref) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    return await televisionChannel.invokeMethod<bool>('isTelevision') ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
