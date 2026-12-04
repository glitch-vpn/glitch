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

/// Reconnects when [wasConnected] is true and no tunnel is already coming up
/// (such as Android's always-on VPN system start). Returns true when no retry
/// is needed (nothing to do, already connected, or connect started), and false
/// when the connect attempt failed and the worker should retry.
Future<bool> runPostUpdateReconnect({
  required bool wasConnected,
  required Future<bool> Function() connect,
  Future<bool> Function()? isAlreadyOn,
}) async {
  if (!wasConnected) return true;
  if (isAlreadyOn != null && await isAlreadyOn()) return true;
  return connect();
}

/// Android's `PostUpdateReconnectWorker` runs this headless entry point after
/// `MY_PACKAGE_REPLACED` when the receiver's persisted flag said the VPN was on
/// before the update. The receiver already cleared the flag synchronously.
@pragma('vm:entry-point')
Future<void> onPackageReplaced(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  const platform = MethodChannelSelfUpdatePlatform();
  final wasConnected = args.isNotEmpty && args.first == 'true';
  var succeeded = false;
  try {
    succeeded = await runPostUpdateReconnect(
      wasConnected: wasConnected,
      connect:
          () => withSystemStartContainer((container) async {
            final initialized = await container.read(
              vpnInitializationProvider.future,
            );
            if (initialized case Err(:final failure)) {
              debugPrint(
                'Post-update reconnect init failed: ${failure.runtimeType}',
              );
              return false;
            }
            final current = container.read(reportedStatusProvider)?.status;
            if (current != null && vpnWasOnForUpdate(current)) {
              debugPrint('Post-update reconnect skipped: already on');
              return true;
            }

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
              return false;
            }
            debugPrint('Post-update reconnect started');
            return true;
          }),
    );
  } on Object catch (error) {
    debugPrint('Post-update reconnect error: ${error.runtimeType}');
  } finally {
    await platform.markReconnectDone(succeeded: succeeded);
  }
}
