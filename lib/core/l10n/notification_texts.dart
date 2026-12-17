// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../i18n/translations.g.dart';

/// The words of the tunnel notification in the language slang currently holds.
VpnNotificationTexts notificationTexts(
  Translations t, {
  bool switching = false,
}) {
  final changing = t.home.status.switching;
  return VpnNotificationTexts(
    title: t.notification.title,
    channel: t.notification.channel,
    connecting: switching ? changing : t.notification.connecting,
    reconnecting: t.connectionInfo.state.reconnecting,
    connected: switching ? changing : t.notification.connected,
    disconnecting: t.notification.disconnecting,
    disconnectAction: t.notification.disconnectAction,
    byteUnits: VpnByteUnits(
      bytes: t.notification.units.bytes,
      kilobytes: t.notification.units.kilobytes,
      megabytes: t.notification.units.megabytes,
      gigabytes: t.notification.units.gigabytes,
      terabytes: t.notification.units.terabytes,
    ),
  );
}
