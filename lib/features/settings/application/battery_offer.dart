// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../../data/data_providers.dart';
import '../../../data/vpn/autostart_permissions.dart';

/// Where a Battery usage action leads, from the limit Android holds.
enum BatteryOffer {
  /// Android's exemption dialog. A start that fails opens [page].
  exemption,

  /// The app's battery page. A restriction is lifted only there.
  page,

  /// The app's info page, where MIUI draws its Battery saver.
  appInfo,

  /// Unrestricted on stock Android: nothing further to open.
  none,
}

/// [xiaomi] is a device that reads MIUI or HyperOS Autostart. An unreadable
/// limit opens nothing: the toast would name a stop the app cannot answer.
BatteryOffer batteryOfferFor({
  required VpnBatteryState? state,
  required bool xiaomi,
}) {
  return switch (state) {
    VpnBatteryState.optimized => BatteryOffer.exemption,
    VpnBatteryState.restricted => BatteryOffer.page,
    VpnBatteryState.unrestricted when xiaomi => BatteryOffer.appInfo,
    VpnBatteryState.unrestricted || null => BatteryOffer.none,
  };
}

/// Opens [offer]. The exemption dialog is Android's only when the permission
/// is held and the app is not already exempt: the request intent starts
/// either way and then shows nothing. Otherwise, and when the dialog cannot
/// be started, the app's battery page opens.
Future<void> openBatteryOffer(WidgetRef ref, BatteryOffer offer) async {
  final consents = ref.read(systemConsentsProvider);
  switch (offer) {
    case BatteryOffer.exemption:
      final dialog = await consents.canRequestBatteryExemption();
      if (!dialog || !await consents.requestBatteryUnrestricted()) {
        await consents.openAppBatterySettings();
      }
    case BatteryOffer.page:
      await consents.openAppBatterySettings();
    case BatteryOffer.appInfo:
      await ref.read(systemPermissionReadsProvider).openXiaomiAppPage();
    case BatteryOffer.none:
      break;
  }
}
