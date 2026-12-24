// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/connect_failure_notice.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_device_network.dart';
import '../support/fake_vpn_service.dart';
import '../support/provider_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeVpnService vpn;
  late FakeDeviceNetwork network;
  late List<MethodCall> calls;

  Future<StandingConnectFailure> start({required bool onScreen}) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    vpn = FakeVpnService();
    network = FakeDeviceNetwork();
    calls = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(connectFailureChannel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(connectFailureChannel, null),
    );
    final container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        deviceNetworkProvider.overrideWithValue(network),
        appOnScreenProvider.overrideWithValue(() => onScreen),
      ],
    )..listen(connectFailureNoticeProvider, (_, _) {});
    await pumpEventQueue();
    expect(calls, isEmpty);
    return container.read(standingConnectFailureProvider.notifier);
  }

  for (final onScreen in [false, true]) {
    test('a failed connect, the app on the screen: $onScreen', () async {
      final standing = await start(onScreen: onScreen);
      standing.tell(const ConsentClosedAtOnce());
      await pumpEventQueue();
      final words = AppLocale.en.translations;
      expect(
        [for (final call in calls) (call.method, '${call.arguments}')],
        [
          if (!onScreen)
            (
              'show',
              '${{'title': words.connectFailure.alwaysOnElsewhere, 'text': words.tray.status.failed}}',
            ),
        ],
      );

      standing.clear();
      await pumpEventQueue();
      expect(calls.last.method, 'cancel');
    });
  }

  test('a session takes away a notice of a process before this one', () async {
    await start(onScreen: false);
    vpn.emit(VpnStatus.connecting);
    await pumpEventQueue();
    expect(calls.single.method, 'cancel');
  });

  test(
    'returning to the network does not post the same failure again',
    () async {
      final standing = await start(onScreen: false);
      standing.tell(const NoEngineCarriesGroup());
      await pumpEventQueue();
      network.leave();
      await pumpEventQueue();
      network.arrive();
      await pumpEventQueue();
      expect(calls.where((call) => call.method == 'show'), hasLength(1));
    },
  );
}
