// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../core/l10n/stored_locale.dart';
import '../core/result.dart';
import '../data/data_providers.dart';
import '../features/home/application/home_notifier.dart';
import 'app_container.dart';

/// Android calls this when it starts the tunnel with no app session behind it:
/// always-on, or a restart after the process died with the tunnel up. It runs
/// in the UI's isolate when one is up, on the UI's own container so the home
/// shows the connection, and otherwise in a fresh one that holds none of the
/// UI's state, on a container of its own. It connects the last selection.
/// Returning with no engine running declines the start.
@pragma('vm:entry-point')
Future<void> onVpnSystemStart(VpnSystemStart start) {
  return withSystemStartContainer((container) async {
    final preferences = await container.read(settingsRepositoryProvider).read();
    await applyStoredLocale(preferences.localeCode);
    final result =
        await container
            .read(homeControllerProvider.notifier)
            .connectStoredSelection();
    if (result case Err(:final failure)) {
      // The kind alone: a failure's text can carry a link or an address.
      debugPrint('System start declined: ${failure.runtimeType}');
    }
  });
}
