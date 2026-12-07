// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/system_start_readiness.dart';
import 'package:glitch_vpn/app/television.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/vpn/autostart_permissions.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../support/provider_container.dart';

SystemStartReadiness ready({
  bool startWithSystem = true,
  bool connectOnLaunch = true,
  bool? vpnConsent = true,
  VpnBatteryState? battery = VpnBatteryState.unrestricted,
  bool? notifications = true,
  XiaomiAutostart? xiaomiAutostart,
  bool television = false,
}) => readinessFor(
  startWithSystem: startWithSystem,
  connectOnLaunch: connectOnLaunch,
  vpnConsent: vpnConsent,
  battery: battery,
  notifications: notifications,
  xiaomiAutostart: xiaomiAutostart,
  television: television,
);

void main() {
  test('both lines need every permission a phone can read', () {
    final granted = ready();

    expect(granted.startRestoresTunnel, isTrue);
    expect(granted.everyStartConnects, isTrue);
    expect(ready(startWithSystem: false).startRestoresTunnel, isFalse);
    expect(ready(connectOnLaunch: false).everyStartConnects, isFalse);
    expect(ready(vpnConsent: null).startRestoresTunnel, isFalse);
    expect(ready(vpnConsent: false).startRestoresTunnel, isFalse);
    expect(ready(battery: null).startRestoresTunnel, isFalse);
    expect(
      ready(battery: VpnBatteryState.optimized).startRestoresTunnel,
      isFalse,
    );
    expect(ready(notifications: null).startRestoresTunnel, isFalse);
    expect(ready(notifications: false).startRestoresTunnel, isFalse);
    expect(
      ready(xiaomiAutostart: XiaomiAutostart.off).startRestoresTunnel,
      isFalse,
    );
    expect(
      ready(xiaomiAutostart: XiaomiAutostart.unknown).startRestoresTunnel,
      isFalse,
    );
    expect(
      ready(xiaomiAutostart: XiaomiAutostart.on).startRestoresTunnel,
      isTrue,
    );
  });

  test('a television asks only for the VPN consent', () {
    final granted = ready(television: true, battery: null, notifications: null);

    expect(granted.startRestoresTunnel, isTrue);
    expect(granted.everyStartConnects, isTrue);
    expect(
      ready(television: true, vpnConsent: null).startRestoresTunnel,
      isFalse,
    );
  });

  testWidgets(
    'the provider reads the stored switches and the permission reads',
    (tester) async {
      final db = AppDatabase.inMemory();
      final container = makeContainer(
        db,
        overrides: [
          isTelevisionProvider.overrideWith((ref) async => false),
          systemPermissionReadsProvider.overrideWithValue(
            SystemPermissionReads(
              isAndroid: true,
              vpnConsent: () async => true,
              batteryState: () async => VpnBatteryState.unrestricted,
              notificationsAllowed: () async => true,
              xiaomiAutostart: () async => null,
            ),
          ),
        ],
      );
      final settings = container.read(settingsRepositoryProvider);
      await settings.setStartWithSystem(true);
      await settings.setConnectOnLaunch(true);
      container.listen(preferencesProvider, (_, _) {});
      container.listen(systemStartReadinessProvider, (_, _) {});
      await tester.pump();

      final readiness =
          container.read(systemStartReadinessProvider).requireValue;

      expect(readiness.startRestoresTunnel, isTrue);
      expect(readiness.everyStartConnects, isTrue);
    },
  );
}
