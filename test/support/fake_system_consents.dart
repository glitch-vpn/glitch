// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch/data/vpn/system_consents.dart';

/// Android's consents with fixed answers, counting what the app asked of the
/// system.
class FakeSystemConsents implements SystemConsents {
  FakeSystemConsents({
    this.asksVpnConsent = true,
    this.offersStatusNotification = true,
    this.allowed = false,
    this.permissionIsAsked = true,
    this.vpnConsentAnswer = true,
    this.channels = const {},
  });

  @override
  bool asksVpnConsent;

  @override
  bool offersStatusNotification;

  bool allowed;
  bool permissionIsAsked;
  bool vpnConsentAnswer;

  /// Runs after the request is counted and before it answers, so a test can
  /// take the window away the way Android's consent activity does.
  Future<void> Function()? onVpnConsent;

  int vpnConsentsRequested = 0;
  int batteryRequests = 0;
  int batteryPagesOpened = 0;
  bool batteryUnrestricted = true;

  /// The permission is held and the app is not already exempt.
  bool batteryExemptionAvailable = true;
  int promptsRaised = 0;
  int settingsOpened = 0;
  Map<NoticeChannel, ChannelSound> channels;
  final channelsOpened = <NoticeChannel>[];

  @override
  Future<bool> notificationsAllowed() async => allowed;

  @override
  Future<bool> notificationPermissionIsAsked() async => permissionIsAsked;

  @override
  Future<bool> requestVpnConsent() async {
    vpnConsentsRequested++;
    await onVpnConsent?.call();
    return vpnConsentAnswer;
  }

  @override
  Future<bool> canRequestBatteryExemption() async => batteryExemptionAvailable;

  @override
  Future<bool> requestBatteryUnrestricted() async {
    batteryRequests++;
    return batteryUnrestricted;
  }

  @override
  Future<void> openAppBatterySettings() async => batteryPagesOpened++;

  @override
  Future<void> askNotificationPermission() async => promptsRaised++;

  @override
  Future<void> openNotificationSettings() async => settingsOpened++;

  @override
  Future<Map<NoticeChannel, ChannelSound>> channelSounds() async => channels;

  @override
  Future<void> openChannelSettings(NoticeChannel channel) async =>
      channelsOpened.add(channel);
}
