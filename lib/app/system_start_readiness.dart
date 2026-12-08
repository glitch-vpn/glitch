// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/data_providers.dart';
import '../data/vpn/autostart_permissions.dart';
import 'television.dart';

part 'system_start_readiness.g.dart';

/// What the update window says about a start that comes back by itself.
class SystemStartReadiness {
  const SystemStartReadiness({
    required this.startRestoresTunnel,
    required this.everyStartConnects,
  });

  /// Start automatically is on and every permission this platform asks is
  /// granted.
  final bool startRestoresTunnel;

  /// Both switches are on and every permission is granted.
  final bool everyStartConnects;
}

/// The readiness the update window draws.
///
/// A read that is running again keeps the readiness already drawn. A read
/// with no value, the first one or one that failed, is not ready.
SystemStartReadiness? shownStartReadiness(
  AsyncValue<SystemStartReadiness> read,
) {
  if (read.isLoading) return read.value;
  return read.asData?.value;
}

/// A permission that cannot be read counts as not granted. A television asks
/// only for the VPN consent; Xiaomi's Autostart counts only where it is read.
SystemStartReadiness readinessFor({
  required bool startWithSystem,
  required bool connectOnLaunch,
  required bool? vpnConsent,
  required VpnBatteryState? battery,
  required bool? notifications,
  required XiaomiAutostart? xiaomiAutostart,
  required bool television,
}) {
  final granted = _everyPermissionGranted(
    vpnConsent: vpnConsent,
    battery: battery,
    notifications: notifications,
    xiaomiAutostart: xiaomiAutostart,
    television: television,
  );
  return SystemStartReadiness(
    startRestoresTunnel: startWithSystem && granted,
    everyStartConnects: startWithSystem && connectOnLaunch && granted,
  );
}

bool _everyPermissionGranted({
  required bool? vpnConsent,
  required VpnBatteryState? battery,
  required bool? notifications,
  required XiaomiAutostart? xiaomiAutostart,
  required bool television,
}) {
  if (vpnConsent != true) return false;
  if (television) return true;
  if (battery != VpnBatteryState.unrestricted) return false;
  if (notifications != true) return false;
  if (xiaomiAutostart != null && xiaomiAutostart != XiaomiAutostart.on) {
    return false;
  }
  return true;
}

@Riverpod(keepAlive: true)
Future<SystemStartReadiness> systemStartReadiness(Ref ref) async {
  final preferences = await ref.watch(preferencesProvider.future);
  final television = await ref.watch(isTelevisionProvider.future);
  final consent = await ref.watch(vpnConsentProvider.future);
  final battery = await ref.watch(batteryStateProvider.future);
  final notifications = await ref.watch(notificationPermissionProvider.future);
  final xiaomi = await ref.watch(xiaomiAutostartProvider.future);
  return readinessFor(
    startWithSystem: preferences.startWithSystem,
    connectOnLaunch: preferences.connectOnLaunch,
    vpnConsent: consent,
    battery: battery,
    notifications: notifications,
    xiaomiAutostart: xiaomi,
    television: television,
  );
}
