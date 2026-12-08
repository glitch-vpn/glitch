// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../features/home/application/home_notifier.dart';
import 'app_container.dart';

/// The notification's Disconnect, and Android revoking the VPN. The same stop
/// as Home's: the fact that a tunnel was left up is cleared, and a later start
/// in this process does not connect over it. The plugin keeps this function's
/// handle and runs it when no isolate is up, on a container of that isolate's
/// own when the interface has none.
@pragma('vm:entry-point')
Future<void> onNotificationDisconnect() {
  return withSystemStartContainer((container) async {
    await container.read(homeControllerProvider.notifier).disconnect();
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
