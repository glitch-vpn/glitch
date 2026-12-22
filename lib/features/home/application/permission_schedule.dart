// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';

part 'permission_schedule.g.dart';

/// The VPN disclosure stands before Android's consent while that consent is
/// not granted.
bool vpnDisclosureDue({required bool asksConsent, required bool granted}) =>
    asksConsent && !granted;

/// The VPN consent's question, one at a time. Holds whether it has stood in
/// this process.
@Riverpod(keepAlive: true)
class VpnConsentQuestion extends _$VpnConsentQuestion {
  var _open = false;

  @override
  bool build() => false;

  /// What [question] answers, or false at once while another one stands.
  Future<bool> ask(Future<bool> Function() question) async {
    if (_open) return false;
    _open = true;
    state = true;
    try {
      return await question();
    } finally {
      _open = false;
    }
  }
}

/// Which screen the notifications' rationale is, or that there is none.
enum NotificationRationale {
  none,

  /// At the first Connected, with Not now as its way out.
  first,

  /// Once more, at the first Connected of a later session, with Don't ask
  /// again as its way out.
  again,
}

/// The rationale's schedule: the first Connected, one more ask in a later
/// session, then never. Nothing is asked where the system asks no permission
/// (before Android 13, the television, the desktop), where it is already
/// given, or after Don't ask again.
NotificationRationale notificationRationaleDue({
  required int shownCount,
  required bool declined,
  required bool askedInThisProcess,
  required bool permissionIsAsked,
  required bool allowed,
  required bool television,
}) {
  if (television ||
      declined ||
      askedInThisProcess ||
      !permissionIsAsked ||
      allowed) {
    return NotificationRationale.none;
  }
  return switch (shownCount) {
    0 => NotificationRationale.first,
    1 => NotificationRationale.again,
    _ => NotificationRationale.none,
  };
}

/// Which rationale the first Connected of this process shows, and what the
/// answer writes. Holds that this process has asked, so the second ask waits
/// for a later session.
@Riverpod(keepAlive: true)
class NotificationRationaleAsk extends _$NotificationRationaleAsk {
  @override
  bool build() => false;

  /// The rationale due now, and the process counted as having asked when one
  /// is.
  Future<NotificationRationale> due({required bool television}) async {
    final consents = ref.read(systemConsentsProvider);
    if (!consents.offersStatusNotification) return NotificationRationale.none;
    final preferences = await ref.read(settingsRepositoryProvider).read();
    final due = notificationRationaleDue(
      shownCount: preferences.notificationRationaleShownCount,
      declined: preferences.notificationRationaleDeclined,
      askedInThisProcess: state,
      permissionIsAsked: await consents.notificationPermissionIsAsked(),
      allowed: await consents.notificationsAllowed(),
      television: television,
    );
    if (due != NotificationRationale.none) state = true;
    return due;
  }

  /// Continue raises Android's prompt; the other way out writes nothing but
  /// the count, and Don't ask again the end of the asks.
  Future<void> answered(
    NotificationRationale shown, {
    required bool continued,
  }) async {
    final settings = ref.read(settingsRepositoryProvider);
    if (continued) {
      await ref.read(systemConsentsProvider).askNotificationPermission();
    }
    await settings.countNotificationRationaleShown();
    if (!continued && shown == NotificationRationale.again) {
      await settings.declineNotificationRationale();
    }
  }
}
