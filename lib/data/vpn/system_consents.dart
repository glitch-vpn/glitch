// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

export 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnConsentAnswer;

import '../../core/utils/platform_channels.dart';
import 'system_kill_switch.dart';

/// The app's Android notification channels, by what Settings › Notifications
/// calls them.
enum NoticeChannel {
  vpnStatus('glitch_vpn_core'),
  announcements('announcements'),
  subscriptionEnding('subscription_ending'),
  appUpdates('app_updates');

  const NoticeChannel(this.systemId);

  /// The channel's id in Android. The same ids are `Notices` in `Notices.kt`'s.
  final String systemId;
}

/// What the system makes of a channel's notices.
enum ChannelSound { sound, silent, off }

/// What the system holds of the app's consents, as far as the screens that
/// precede them need it: whether Android raises the VPN consent at all, and the
/// state of the notification permission.
abstract interface class SystemConsents {
  /// Android raises a consent of its own before a tunnel starts; the desktop
  /// has none, so the VPN disclosure that precedes it is not shown there.
  bool get asksVpnConsent;

  /// The app's notifications are channels the system lets the user change, so
  /// Settings carries a row for each that reports it and opens its page.
  bool get offersStatusNotification;

  Future<bool> notificationsAllowed();

  /// Android 13 and later ask for a permission before the first notification;
  /// earlier releases and other platforms have none to ask for.
  Future<bool> notificationPermissionIsAsked();

  /// Raises Android's VPN consent dialog and answers what it did.
  Future<VpnConsentAnswer> requestVpnConsent();

  /// Whether Android will show the exemption dialog. False when the permission
  /// is not held or the app is already exempt: the request intent starts
  /// either way and then shows nothing.
  Future<bool> canRequestBatteryExemption();

  /// Raises Android's request to leave battery use unrestricted, and answers
  /// whether the request was started. False when it could not be, which is
  /// when the caller opens the app's battery page instead.
  Future<bool> requestBatteryUnrestricted();

  /// Opens the app's battery page.
  Future<void> openAppBatterySettings();

  /// Raises Android's prompt. The answer arrives later through
  /// [notificationsAllowed], never through this call.
  Future<void> askNotificationPermission();

  Future<void> openNotificationSettings();

  /// Each channel's setting. While the app's notifications are blocked as a
  /// whole every channel is off; otherwise a channel the system does not hold
  /// yet, or any channel below Android 8, is left out.
  Future<Map<NoticeChannel, ChannelSound>> channelSounds();

  /// Opens Android's page for one channel, or the app's notification settings
  /// where there is no such page to open: the notifications blocked as a whole,
  /// the channel not made yet, or a release without channels.
  Future<void> openChannelSettings(NoticeChannel channel);
}

/// The same name is `NOTIFICATIONS_CHANNEL` in `MainActivity.kt`.
const notificationsChannel = MethodChannel('io.github.glitchvpn/notifications');

/// Whether the app's notifications are allowed. Null when Android does not
/// answer.
Future<bool?> readNotificationsAllowed() async {
  try {
    return await notificationsChannel.invokeMethod<bool>('areAllowed');
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}

/// Android's answers, from the activity's channel; every other platform asks
/// for nothing.
class PlatformSystemConsents implements SystemConsents {
  PlatformSystemConsents({bool? isAndroid})
    : _isAndroid = isAndroid ?? Platform.isAndroid;

  final bool _isAndroid;

  @override
  bool get asksVpnConsent => _isAndroid;

  @override
  bool get offersStatusNotification => _isAndroid;

  @override
  Future<bool> notificationsAllowed() async {
    if (!_isAndroid) return true;
    return await readNotificationsAllowed() ?? true;
  }

  @override
  Future<bool> notificationPermissionIsAsked() async {
    if (!_isAndroid) return false;
    return await _invoke<bool>('permissionIsAsked') ?? false;
  }

  @override
  Future<VpnConsentAnswer> requestVpnConsent() =>
      GlitchVpnCore.requestVpnPermission();

  @override
  Future<bool> canRequestBatteryExemption() async {
    if (!_isAndroid) return false;
    return await _invoke<bool>(
          'canRequestBatteryExemption',
          null,
          systemSettingsChannel,
        ) ??
        false;
  }

  @override
  Future<bool> requestBatteryUnrestricted() =>
      GlitchVpnCore.requestIgnoreBatteryOptimization();

  @override
  Future<void> openAppBatterySettings() async {
    if (!_isAndroid) return;
    await _invoke<void>('openAppBattery', null, systemSettingsChannel);
  }

  @override
  Future<void> askNotificationPermission() async {
    await GlitchVpnCore.requestNotificationPermission();
  }

  @override
  Future<void> openNotificationSettings() async {
    if (!_isAndroid) return;
    await _invoke<void>('openSettings');
  }

  @override
  Future<Map<NoticeChannel, ChannelSound>> channelSounds() async {
    if (!_isAndroid) return const {};
    if (!await notificationsAllowed()) {
      return {
        for (final channel in NoticeChannel.values) channel: ChannelSound.off,
      };
    }
    return _heldChannels();
  }

  @override
  Future<void> openChannelSettings(NoticeChannel channel) async {
    if (!_isAndroid) return;
    if (!await notificationsAllowed() ||
        !(await _heldChannels()).containsKey(channel)) {
      return openNotificationSettings();
    }
    await _invoke<void>('openChannel', {
      'id': channel.systemId,
    }, noticesChannel);
  }

  /// The channels the system holds, as it says they are set.
  Future<Map<NoticeChannel, ChannelSound>> _heldChannels() async {
    final answer = await _invoke<Map<Object?, Object?>>(
      'channelStates',
      null,
      noticesChannel,
    );
    if (answer == null) return const {};
    return {
      for (final channel in NoticeChannel.values)
        if (ChannelSound.values.asNameMap()[answer[channel.systemId]]
            case final sound?)
          channel: sound,
    };
  }

  /// A system that cannot answer leaves the caller its fallback.
  Future<T?> _invoke<T>(
    String method, [
    Object? arguments,
    MethodChannel channel = notificationsChannel,
  ]) async {
    try {
      return await channel.invokeMethod<T>(method, arguments);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
