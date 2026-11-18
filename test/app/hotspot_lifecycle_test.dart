// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show AppExitResponse;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/hotspot_lifecycle.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/hotspot_repository.dart';
import 'package:glitch_vpn/data/vpn/hotspot_service.dart';
import 'package:glitch_vpn_core/vpn_hotspot_channel.dart';

import '../support/fake_hotspot.dart';
import '../support/fake_vpn_service.dart';
import '../support/provider_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeHotspotNative native;

  HotspotService serviceOn({
    required bool supported,
    HotspotRepository? repository,
  }) => HotspotService(
    repository: repository ?? HotspotRepository(db),
    isSupportedPlatform: supported,
    channel: VpnHotspotChannel.withNative(native, core: FakeHotspotCore()),
  );

  setUp(() {
    db = AppDatabase.inMemory();
    native = FakeHotspotNative();
  });

  tearDown(() => db.close());

  test(
    'starts the hotspot once the core is up, and stops it on quit',
    () async {
      await HotspotRepository(db).setEnabled(true);
      final container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(FakeVpnService()),
          hotspotServiceProvider.overrideWith(
            (ref) => serviceOn(supported: true),
          ),
        ],
      );

      container.read(hotspotLifecycleProvider);
      await pumpEventQueue();

      expect(native.calls, contains('hotspotStart'));
      expect(
        container.read(reportedHotspotProvider).status.phase,
        HotspotPhase.on,
      );

      await WidgetsBinding.instance.handleRequestAppExit();

      expect(native.calls.last, 'hotspotStop');
    },
  );

  test('a quit hides the window before the hotspot stop completes', () async {
    await HotspotRepository(db).setEnabled(true);
    final events = <String>[];
    final container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        hotspotServiceProvider.overrideWith(
          (ref) => serviceOn(supported: true),
        ),
        quitWindowHiderProvider.overrideWithValue(() async {
          events.add('hide');
        }),
      ],
    );
    container.read(hotspotLifecycleProvider);
    await pumpEventQueue();
    native.onInvoke = (method) {
      if (method == 'hotspotStop') events.add('stop');
    };

    await WidgetsBinding.instance.handleRequestAppExit();

    expect(events, ['hide', 'stop']);
  });

  test('a quit with the hotspot off leaves the window alone', () async {
    var hidden = false;
    final container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        hotspotServiceProvider.overrideWith(
          (ref) => serviceOn(supported: true),
        ),
        quitWindowHiderProvider.overrideWithValue(() async => hidden = true),
      ],
    );
    container.read(hotspotLifecycleProvider);
    await pumpEventQueue();

    await WidgetsBinding.instance.handleRequestAppExit();

    expect(hidden, isFalse);
  });

  test('does nothing where there is no hotspot', () async {
    final container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        hotspotServiceProvider.overrideWith(
          (ref) => serviceOn(supported: false),
        ),
      ],
    );

    container.read(hotspotLifecycleProvider);
    await pumpEventQueue();
    await WidgetsBinding.instance.handleRequestAppExit();

    expect(native.calls, isEmpty);
  });

  test(
    'a start that fails leaves no unhandled error, and quit goes on',
    () async {
      final container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(FakeVpnService()),
          hotspotServiceProvider.overrideWith(
            (ref) => serviceOn(
              supported: true,
              repository: FailingHotspotRepository(db),
            ),
          ),
        ],
      );

      container.read(hotspotLifecycleProvider);
      await pumpEventQueue();

      final response = await WidgetsBinding.instance.handleRequestAppExit();

      expect(response, AppExitResponse.exit);
    },
  );

  test(
    'a core that does not load leaves the hotspot failed, not starting',
    () async {
      await HotspotRepository(db).setEnabled(true);
      final container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(
            FakeVpnService()..unavailable = true,
          ),
          hotspotServiceProvider.overrideWith(
            (ref) => serviceOn(supported: true),
          ),
        ],
      );

      container.read(hotspotLifecycleProvider);
      await pumpEventQueue();

      expect(
        container.read(reportedHotspotProvider).status,
        const HotspotStatus(
          HotspotPhase.failed,
          HotspotReason.serviceUnavailable,
        ),
      );
      expect(native.calls, isNot(contains('hotspotStart')));
    },
  );
}
