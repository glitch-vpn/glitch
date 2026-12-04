// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;

import '../core/l10n/stored_locale.dart';
import '../core/result.dart';
import '../data/data_providers.dart';
import '../data/live_session.dart';
import '../data/updates/self_update_platform.dart';
import '../features/home/application/home_notifier.dart';
import 'app_container.dart';

/// Whether a tunnel in [status] counts as «on» before an in-app update, so the
/// app should reconnect it after Android replaces the package.
bool vpnWasOnForUpdate(VpnStatus status) =>
    status == VpnStatus.connected || status == VpnStatus.connecting;

/// Reads and clears whether the VPN was on before the update, and reconnects
/// when it was and no tunnel is already coming up (such as Android's always-on
/// VPN system start). Returns true when a reconnect was attempted.
Future<bool> runPostUpdateReconnect({
  required PostUpdateReconnectStore store,
  required Future<void> Function() connect,
  Future<bool> Function()? isAlreadyOn,
}) async {
  final wasConnected = await store.takeWasConnected();
  if (!wasConnected) return false;
  if (isAlreadyOn != null && await isAlreadyOn()) return false;
  await connect();
  return true;
}

/// Android's `PostUpdateReconnectWorker` runs this headless entry point after
/// `MY_PACKAGE_REPLACED` when the VPN was on before an in-app update.
@pragma('vm:entry-point')
Future<void> onPackageReplaced() async {
  WidgetsFlutterBinding.ensureInitialized();
  const platform = MethodChannelSelfUpdatePlatform();
  try {
    await runPostUpdateReconnect(
      store: platform,
      connect:
          () => withSystemStartContainer((container) async {
            final initialized = await container.read(
              vpnInitializationProvider.future,
            );
            if (initialized case Err()) return;
            final current = container.read(reportedStatusProvider)?.status;
            if (current != null && vpnWasOnForUpdate(current)) return;

            final preferences =
                await container.read(settingsRepositoryProvider).read();
            await applyStoredLocale(preferences.localeCode);
            final result =
                await container
                    .read(homeControllerProvider.notifier)
                    .connectStoredSelection();
            if (result case Err(:final failure)) {
              debugPrint(
                'Post-update reconnect failed: ${failure.runtimeType}',
              );
            }
          }),
    );
  } on Object catch (error) {
    debugPrint('Post-update reconnect error: ${error.runtimeType}');
  } finally {
    await platform.markReconnectDone();
  }
}
