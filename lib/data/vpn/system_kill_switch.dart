// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

/// What the phone's system does with traffic while no VPN is up: Android holds
/// it only through «Always-on VPN» with «Block connections without VPN», which
/// the user alone turns on in the system's VPN settings.
abstract interface class SystemKillSwitch {
  /// Whether the system holds traffic for this app; null where that cannot be
  /// read. Android tells the app only while its tunnel is up and from Android
  /// 10, so a disconnected phone, Android 9 and any other platform give null.
  Future<bool?> isOn();

  /// Whether the last answer that could be read had lockdown on. An answer
  /// that cannot be read leaves this as it was: a proxy has no tunnel, and
  /// Android only answers while one is up.
  bool get sawLockdown;

  /// Fires when the tunnel comes up or goes down, which is when an answer
  /// appears or goes.
  Stream<void> get onTunnelChanged;

  /// Whether the system currently blocks the app's default network.
  Stream<bool> get onNetworkBlocked;

  /// Opens the system's VPN settings.
  Future<void> openSettings();
}

/// The channel of the platform's system settings, which also answers the OS
/// release. The same name is `SYSTEM_SETTINGS_CHANNEL` in `MainActivity.kt`.
const systemSettingsChannel = MethodChannel(
  'io.github.glitchvpn/system_settings',
);

class PlatformSystemKillSwitch implements SystemKillSwitch {
  PlatformSystemKillSwitch({
    bool? isAndroid,
    Future<VpnAlwaysOn?> Function()? readAlwaysOn,
    this.onTunnelChanged = const Stream.empty(),
    Stream<bool>? networkBlocked,
  }) : _isAndroid = isAndroid ?? Platform.isAndroid,
       _readAlwaysOn = readAlwaysOn ?? GlitchVpnCore.alwaysOn,
       onNetworkBlocked =
           networkBlocked ??
           GlitchVpnCore.onNetworkBlocked.handleError(
             (Object _) {},
             test: (error) => error is PlatformException,
           );

  final bool _isAndroid;
  final Future<VpnAlwaysOn?> Function() _readAlwaysOn;
  var _sawLockdown = false;

  @override
  final Stream<void> onTunnelChanged;

  @override
  final Stream<bool> onNetworkBlocked;

  @override
  bool get sawLockdown => _sawLockdown;

  @override
  Future<bool?> isOn() async {
    if (!_isAndroid) return null;
    final state = await _readAlwaysOn();
    if (state == null) return null;
    final on = state.enabled && state.lockdown;
    _sawLockdown = on;
    return on;
  }

  @override
  Future<void> openSettings() async {
    if (!_isAndroid) return;
    try {
      await systemSettingsChannel.invokeMethod<void>('openVpnSettings');
    } on PlatformException {
      // No settings page to show: the row stays as it was.
    } on MissingPluginException {
      // The same.
    }
  }
}
