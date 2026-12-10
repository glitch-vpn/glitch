// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../data/vpn/process_end.dart';
import '../features/home/application/home_notifier.dart';
import 'app_container.dart';

/// The notification's Disconnect, a revoke, and another VPN taking the tunnel.
/// The first two are the user's own stop, the same as Home's, so a later start
/// in this process does not connect over it. A takeover ends the session
/// without that record and leaves the toast for the next open. The note is
/// stored before the disconnect, so a disconnect that throws, or the plugin's
/// limit on this function, does not lose it. The plugin keeps this function's
/// handle and runs it when no isolate is up, on a container of that isolate's
/// own when the interface has none.
@pragma('vm:entry-point')
Future<void> onNotificationDisconnect(VpnDisconnectSource source) {
  return withSystemStartContainer((container) async {
    final home = container.read(homeControllerProvider.notifier);
    switch (source) {
      case VpnDisconnectSource.takenOver:
        await noteTunnelTaken();
        await home.takenByAnotherVpn();
      case VpnDisconnectSource.notification:
      case VpnDisconnectSource.revoked:
        await home.disconnect();
    }
  });
}

/// Tells the plugin which function answers a disconnect. A failure is logged
/// and swallowed: the plugin then disconnects on its own, and the failure must
/// not take the launch or a system start down.
Future<void> registerNotificationDisconnect() async {
  try {
    await GlitchVpnCore.registerDisconnectPressedHandler(
      onNotificationDisconnect,
    );
  } on Object catch (error) {
    debugPrint('Disconnect handler was not registered: ${error.runtimeType}');
  }
}
