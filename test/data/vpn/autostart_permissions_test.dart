// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

const _notifications = MethodChannel('io.github.glitchvpn/notifications');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_notifications, null);
    messenger.setMockMethodCallHandler(xiaomiAutostartChannel, null);
  });

  test(
    'notifications are granted off Android and null when the channel cannot answer',
    () async {
      expect(
        await SystemPermissionReads(isAndroid: false).notificationsAllowed(),
        isTrue,
      );

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(_notifications, (call) async {
        expect(call.method, 'areAllowed');
        return false;
      });
      expect(
        await SystemPermissionReads(isAndroid: true).notificationsAllowed(),
        isFalse,
      );

      messenger.setMockMethodCallHandler(_notifications, (call) async {
        throw PlatformException(code: 'unavailable');
      });
      expect(
        await SystemPermissionReads(isAndroid: true).notificationsAllowed(),
        isNull,
      );

      messenger.setMockMethodCallHandler(_notifications, null);
      expect(
        await SystemPermissionReads(isAndroid: true).notificationsAllowed(),
        isNull,
      );
    },
  );

  test('Xiaomi Autostart is on, off, unknown, or unread', () async {
    expect(
      await SystemPermissionReads(isAndroid: false).xiaomiAutostart(),
      isNull,
    );

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final pair in const [
      ('on', XiaomiAutostart.on),
      ('off', XiaomiAutostart.off),
      ('unknown', XiaomiAutostart.unknown),
    ]) {
      messenger.setMockMethodCallHandler(xiaomiAutostartChannel, (call) async {
        expect(call.method, 'read');
        return pair.$1;
      });
      expect(
        await SystemPermissionReads(isAndroid: true).xiaomiAutostart(),
        pair.$2,
      );
    }

    messenger.setMockMethodCallHandler(xiaomiAutostartChannel, (call) async {
      return 'absent';
    });
    expect(
      await SystemPermissionReads(isAndroid: true).xiaomiAutostart(),
      isNull,
    );

    messenger.setMockMethodCallHandler(xiaomiAutostartChannel, (call) async {
      throw PlatformException(code: 'unavailable');
    });
    expect(
      await SystemPermissionReads(isAndroid: true).xiaomiAutostart(),
      XiaomiAutostart.unknown,
    );
  });

  test('Autostart opens the MIUI list when Android can start it', () async {
    final methods = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(xiaomiAutostartChannel, (call) async {
          methods.add(call.method);
          return true;
        });

    await SystemPermissionReads(isAndroid: true).openXiaomiAutostart();
    expect(methods, ['openList']);

    methods.clear();
    await SystemPermissionReads(isAndroid: false).openXiaomiAutostart();
    expect(methods, isEmpty);
  });

  test('Autostart opens App info when Android cannot start the list', () async {
    final methods = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(xiaomiAutostartChannel, (call) async {
          methods.add(call.method);
          return call.method == 'openApp';
        });

    await SystemPermissionReads(isAndroid: true).openXiaomiAutostart();
    expect(methods, ['openList', 'openApp']);
  });

  test('the consent and battery reads are the ones handed in', () async {
    final reads = SystemPermissionReads(
      isAndroid: true,
      vpnConsent: () async => null,
      batteryState: () async => VpnBatteryState.restricted,
    );

    expect(await reads.vpnConsent(), isNull);
    expect(await reads.batteryState(), VpnBatteryState.restricted);
  });

  testWidgets('a permission is read again when the app returns', (
    tester,
  ) async {
    var reads = 0;
    final container = ProviderContainer(
      overrides: [
        systemPermissionReadsProvider.overrideWithValue(
          SystemPermissionReads(
            isAndroid: true,
            vpnConsent: () async {
              reads++;
              return reads > 1;
            },
          ),
        ),
      ],
    );
    expect(await container.read(vpnConsentProvider.future), isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(await container.read(vpnConsentProvider.future), isTrue);
    expect(reads, 2);
    container.dispose();
    await tester.pump();
  });
}
