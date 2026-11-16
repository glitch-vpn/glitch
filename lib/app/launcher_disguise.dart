// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/launcher_identity.dart';

/// Android's persisted launcher identity; widgets receive these actions as callbacks.
class LauncherDisguise {
  const LauncherDisguise();

  // The channel and identity values also live in Android's LauncherDisguise.kt.
  static const _channel = MethodChannel('io.github.glitchvpn/launcher');

  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<LauncherIdentity> read() async {
    if (!supported) return LauncherIdentity.glitch;
    return _identity(await _channel.invokeMethod<String>('getIdentity'));
  }

  Future<LauncherIdentity> select(LauncherIdentity identity) async {
    if (!supported) return LauncherIdentity.glitch;
    return _identity(
      await _channel.invokeMethod<String>('setIdentity', identity.name),
    );
  }

  LauncherIdentity _identity(String? value) =>
      LauncherIdentity.values.firstWhere(
        (identity) => identity.name == value,
        orElse: () => throw PlatformException(code: 'invalid_identity'),
      );
}
