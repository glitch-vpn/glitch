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
  test('a system start connects with both switches and every permission', () {
    expect(ready().connectsOnSystemStart, isTrue);
    expect(ready(startWithSystem: false).connectsOnSystemStart, isFalse);
    expect(ready(connectOnLaunch: false).connectsOnSystemStart, isFalse);
    expect(ready(vpnConsent: null).connectsOnSystemStart, isFalse);
    expect(ready(vpnConsent: false).connectsOnSystemStart, isFalse);
    expect(ready(battery: null).connectsOnSystemStart, isFalse);
    expect(
      ready(battery: VpnBatteryState.optimized).connectsOnSystemStart,
      isFalse,
    );
    expect(ready(notifications: null).connectsOnSystemStart, isFalse);
    expect(ready(notifications: false).connectsOnSystemStart, isFalse);
    expect(
      ready(xiaomiAutostart: XiaomiAutostart.off).connectsOnSystemStart,
      isFalse,
    );
    expect(
      ready(xiaomiAutostart: XiaomiAutostart.unknown).connectsOnSystemStart,
      isFalse,
    );
    expect(
      ready(xiaomiAutostart: XiaomiAutostart.on).connectsOnSystemStart,
      isTrue,
    );
  });

  test('a television asks only for the VPN consent', () {
    final granted = ready(television: true, battery: null, notifications: null);

    expect(granted.connectsOnSystemStart, isTrue);
    expect(
      ready(television: true, vpnConsent: null).connectsOnSystemStart,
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

      expect(readiness.connectsOnSystemStart, isTrue);
    },
  );
}
