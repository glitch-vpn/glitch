// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../data/repositories/proxy_settings.dart';
import '../../i18n/translations.g.dart';
import 'proxy_session.dart';

/// The words of the tunnel notification in the language slang currently holds.
/// A proxy's title gives its mode and any known address, and nothing under it
/// says «Connected» (K46). Android substitutes the live state for a disguised
/// tunnel's title, including when the app has closed (NM103).
VpnNotificationTexts notificationTexts(Translations t, {SessionProxy? proxy}) =>
    VpnNotificationTexts(
      title:
          proxy == null
              ? t.notification.title
              : proxySessionLine(
                t,
                mode: proxy.mode,
                port: proxy.port,
                notification: true,
              ),
      channel: t.notification.channel,
      connecting: t.notification.connecting,
      reconnecting: t.connectionInfo.state.reconnecting,
      switching: t.home.status.switching,
      connected: proxy == null ? t.notification.connected : '',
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
