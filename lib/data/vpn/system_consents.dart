// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

/// What the system holds of the app's consents, as far as the screens that
/// precede them need it: whether Android raises the VPN consent at all, and the
/// state of the notification permission.
abstract interface class SystemConsents {
  /// Android raises a consent of its own before a tunnel starts; the desktop
  /// has none, so the VPN disclosure that precedes it is not shown there.
  bool get asksVpnConsent;

  /// The status notification is something the system lets the user turn off,
  /// so Settings carries a row that reports it and opens the system's page.
  bool get offersStatusNotification;

  Future<bool> notificationsAllowed();

  /// Android 13 and later ask for a permission before the first notification;
  /// earlier releases and other platforms have none to ask for.
  Future<bool> notificationPermissionIsAsked();

  /// Raises Android's VPN consent dialog and answers whether it was given.
  Future<bool> requestVpnConsent();

  /// Raises Android's prompt. The answer arrives later through
  /// [notificationsAllowed], never through this call.
  Future<void> askNotificationPermission();

  Future<void> openNotificationSettings();
}

/// Android's answers, from the activity's channel; every other platform asks
/// for nothing.
class PlatformSystemConsents implements SystemConsents {
  PlatformSystemConsents({bool? isAndroid})
    : _isAndroid = isAndroid ?? Platform.isAndroid;

  // The same name is `NOTIFICATIONS_CHANNEL` in `MainActivity.kt`.
  static const _channel = MethodChannel('io.github.glitchvpn/notifications');

  final bool _isAndroid;

  @override
  bool get asksVpnConsent => _isAndroid;

  @override
  bool get offersStatusNotification => _isAndroid;

  @override
  Future<bool> notificationsAllowed() async {
    if (!_isAndroid) return true;
    return await _invoke<bool>('areAllowed') ?? true;
  }

  @override
  Future<bool> notificationPermissionIsAsked() async {
    if (!_isAndroid) return false;
    return await _invoke<bool>('permissionIsAsked') ?? false;
  }

  @override
  Future<bool> requestVpnConsent() => GlitchVpnCore.requestVpnPermission();

  @override
  Future<void> askNotificationPermission() async {
    await GlitchVpnCore.requestNotificationPermission();
  }

  @override
  Future<void> openNotificationSettings() async {
    if (!_isAndroid) return;
    await _invoke<void>('openSettings');
  }

  /// A system that cannot answer leaves the caller its fallback.
  Future<T?> _invoke<T>(String method) async {
    try {
      return await _channel.invokeMethod<T>(method);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
