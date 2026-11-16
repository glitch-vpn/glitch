// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';

/// Whether a download nobody asked for may run now.
typedef BackgroundDownloadGate = Future<bool> Function();

/// Whether the network the device is on carries a limit.
abstract interface class NetworkMeter {
  Future<bool> isMetered();
}

/// The phone's answer, from Android's connectivity service. Every other
/// platform counts as unmetered: the desktop has no setting for it, and a
/// background download there runs on any network.
class PlatformNetworkMeter implements NetworkMeter {
  PlatformNetworkMeter({bool? isAndroid})
    : _isAndroid = isAndroid ?? Platform.isAndroid;

  // The same name is `NETWORK_CHANNEL` in `MainActivity.kt`.
  static const _channel = MethodChannel('io.github.glitchvpn/network');

  final bool _isAndroid;

  /// A platform that cannot answer reads as unmetered: the user's wish to wait
  /// is a preference, and a download that waits on a question nobody answers
  /// would never run.
  @override
  Future<bool> isMetered() async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('isMetered') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

/// The gate for the user's choice: open whenever the choice is off, and
/// otherwise open only on a network with no limit.
BackgroundDownloadGate backgroundDownloadGate({
  required Future<bool> Function() wifiOnly,
  required NetworkMeter meter,
}) => () async => !await wifiOnly() || !await meter.isMetered();
