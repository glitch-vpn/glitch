// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/system_kill_switch.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnAlwaysOn;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<bool?> read(VpnAlwaysOn? state, {bool isAndroid = true}) =>
      PlatformSystemKillSwitch(
        isAndroid: isAndroid,
        readAlwaysOn: () async => state,
      ).isOn();

  test('is on only for always-on with lockdown', () async {
    expect(
      await read(const VpnAlwaysOn(enabled: true, lockdown: true)),
      isTrue,
    );
    expect(
      await read(const VpnAlwaysOn(enabled: true, lockdown: false)),
      isFalse,
    );
    expect(
      await read(const VpnAlwaysOn(enabled: false, lockdown: false)),
      isFalse,
    );
  });

  test('says nothing while the system does not tell the app', () async {
    expect(await read(null), isNull);
  });

  test('keeps the last lockdown when the system stops answering', () async {
    VpnAlwaysOn? answer = const VpnAlwaysOn(enabled: true, lockdown: true);
    final killSwitch = PlatformSystemKillSwitch(
      isAndroid: true,
      readAlwaysOn: () async => answer,
    );
    expect(await killSwitch.isOn(), isTrue);
    expect(killSwitch.sawLockdown, isTrue);

    answer = null;
    expect(await killSwitch.isOn(), isNull);
    expect(killSwitch.sawLockdown, isTrue);

    answer = const VpnAlwaysOn(enabled: true, lockdown: false);
    expect(await killSwitch.isOn(), isFalse);
    expect(killSwitch.sawLockdown, isFalse);
  });

  test('says nothing off Android', () async {
    expect(
      await read(
        const VpnAlwaysOn(enabled: true, lockdown: true),
        isAndroid: false,
      ),
      isNull,
    );
  });

  group('opening the system settings', () {
    const channel = MethodChannel('io.github.glitchvpn/system_settings');
    final calls = <String>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return null;
          });
    });
    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    test('asks the activity on Android only', () async {
      await PlatformSystemKillSwitch(isAndroid: false).openSettings();
      expect(calls, isEmpty);

      await PlatformSystemKillSwitch(isAndroid: true).openSettings();
      expect(calls, ['openVpnSettings']);
    });
  });
}
