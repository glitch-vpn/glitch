// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'system_consents.dart';

part 'autostart_permissions.g.dart';

/// MIUI and HyperOS Autostart, from the hidden app op. [unknown] is a read
/// that did not answer. Off MIUI and HyperOS there is no value.
enum XiaomiAutostart { on, off, unknown }

/// The same name is `AUTOSTART_CHANNEL` in `MainActivity`.
const xiaomiAutostartChannel = MethodChannel('io.github.glitchvpn/autostart');

/// The permission reads under Start automatically. Each is read again when
/// the app returns to the foreground.
class SystemPermissionReads {
  SystemPermissionReads({
    bool? isAndroid,
    Future<bool?> Function()? vpnConsent,
    Future<VpnBatteryState?> Function()? batteryState,
    Future<bool?> Function()? notificationsAllowed,
    Future<XiaomiAutostart?> Function()? xiaomiAutostart,
    Future<void> Function()? openXiaomiAutostart,
  }) : _isAndroid = isAndroid ?? Platform.isAndroid,
       _vpnConsent = vpnConsent ?? GlitchVpnCore.vpnPermissionGranted,
       _batteryState = batteryState ?? GlitchVpnCore.batteryState,
       _notificationsAllowed = notificationsAllowed,
       _xiaomiAutostart = xiaomiAutostart,
       _openXiaomiAutostart = openXiaomiAutostart;

  final bool _isAndroid;
  final Future<bool?> Function() _vpnConsent;
  final Future<VpnBatteryState?> Function() _batteryState;
  final Future<bool?> Function()? _notificationsAllowed;
  final Future<XiaomiAutostart?> Function()? _xiaomiAutostart;
  final Future<void> Function()? _openXiaomiAutostart;

  /// The plugin's consent read. Null means it cannot be checked. Off Android
  /// the plugin answers granted, because there is no consent to ask.
  Future<bool?> vpnConsent() => _vpnConsent();

  /// The plugin's battery read. Null means Android did not answer.
  Future<VpnBatteryState?> batteryState() => _batteryState();

  /// Whether the app's notifications are allowed. Null when the channel
  /// cannot answer. Off Android there is nothing to ask, so this is granted.
  Future<bool?> notificationsAllowed() async {
    final injected = _notificationsAllowed;
    if (injected != null) return injected();
    if (!_isAndroid) return true;
    return readNotificationsAllowed();
  }

  /// MIUI or HyperOS Autostart. Null where the row is not read.
  Future<XiaomiAutostart?> xiaomiAutostart() async {
    final injected = _xiaomiAutostart;
    if (injected != null) return injected();
    if (!_isAndroid) return null;
    try {
      final raw = await xiaomiAutostartChannel.invokeMethod<String>('read');
      return switch (raw) {
        'on' => XiaomiAutostart.on,
        'off' => XiaomiAutostart.off,
        'unknown' => XiaomiAutostart.unknown,
        _ => null,
      };
    } on PlatformException {
      return XiaomiAutostart.unknown;
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> openXiaomiAutostart() async {
    final injected = _openXiaomiAutostart;
    if (injected != null) return injected();
    if (!_isAndroid) return;
    if (!await _openXiaomiSettings('openList')) await openXiaomiAppPage();
  }

  Future<void> openXiaomiAppPage() async {
    if (!_isAndroid) return;
    await _openXiaomiSettings('openApp');
  }

  Future<bool> _openXiaomiSettings(String method) async {
    try {
      return await xiaomiAutostartChannel.invokeMethod<bool>(method) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
SystemPermissionReads systemPermissionReads(Ref ref) => SystemPermissionReads();

/// Bumps when the app returns to the foreground, which is when the permission
/// rows read the system again.
@Riverpod(keepAlive: true)
class PermissionRefresh extends _$PermissionRefresh {
  @override
  int build() {
    final observer = _ResumeObserver(() {
      if (ref.mounted) state++;
    });
    WidgetsBinding.instance.addObserver(observer);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(observer));
    return 0;
  }
}

class _ResumeObserver with WidgetsBindingObserver {
  _ResumeObserver(this._onResume);

  final void Function() _onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }
}

/// VPN consent. Null means it cannot be checked.
@Riverpod(keepAlive: true)
Future<bool?> vpnConsent(Ref ref) {
  ref.watch(permissionRefreshProvider);
  return ref.watch(systemPermissionReadsProvider).vpnConsent();
}

/// Battery usage. Null means it cannot be checked.
@Riverpod(keepAlive: true)
Future<VpnBatteryState?> batteryState(Ref ref) {
  ref.watch(permissionRefreshProvider);
  return ref.watch(systemPermissionReadsProvider).batteryState();
}

/// Notifications allowed. Null means it cannot be checked.
@Riverpod(keepAlive: true)
Future<bool?> notificationPermission(Ref ref) {
  ref.watch(permissionRefreshProvider);
  return ref.watch(systemPermissionReadsProvider).notificationsAllowed();
}

/// MIUI or HyperOS Autostart. Null where it is not read.
@Riverpod(keepAlive: true)
Future<XiaomiAutostart?> xiaomiAutostart(Ref ref) {
  ref.watch(permissionRefreshProvider);
  return ref.watch(systemPermissionReadsProvider).xiaomiAutostart();
}

/// Opens MIUI's autostart list, and the app's info page when that list
/// cannot be opened.
@Riverpod(keepAlive: true)
Future<void> Function() openXiaomiAutostart(Ref ref) =>
    ref.watch(systemPermissionReadsProvider).openXiaomiAutostart;
