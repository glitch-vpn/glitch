// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../features/home/application/home_notifier.dart';
import 'app_container.dart';

/// The notification's Disconnect. The same stop as Home's: the fact that a
/// tunnel was left up is cleared, and a later start in this process does not
/// connect over it. The UI isolate and the headless one both register it,
/// because the plugin delivers the press to whichever isolate holds the tunnel.
Future<void> onNotificationDisconnect() {
  return withSystemStartContainer((container) async {
    await container.read(homeControllerProvider.notifier).disconnect();
  });
}
