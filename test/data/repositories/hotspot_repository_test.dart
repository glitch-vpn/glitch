// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/hotspot_repository.dart';

void main() {
  late AppDatabase db;
  late HotspotRepository repository;

  setUp(() {
    db = AppDatabase.inMemory();
    repository = HotspotRepository(db);
  });

  tearDown(() => db.close());

  test('starts off, blocking while the VPN is off, with no network', () async {
    final settings = await repository.read();

    expect(settings.enabled, isFalse);
    expect(settings.blockWhileVpnOff, isTrue);
    expect(settings.name, isNull);
    expect(settings.passphrase, isNull);
    expect(settings.band, HotspotBandChoice.auto);
    expect(settings.blockedDevices, isEmpty);
  });

  test('the first switch-on mints a name and a passphrase, once', () async {
    await repository.setEnabled(true);
    final first = await repository.read();

    expect(first.enabled, isTrue);
    expect(first.name, matches(RegExp(r'^Glitch [0-9A-F]{4}$')));
    expect(
      first.passphrase,
      matches(RegExp('^[a-z2-9]{$hotspotPassphraseLength}\$')),
    );

    await repository.setEnabled(false);
    await repository.setEnabled(true);
    final again = await repository.read();
    expect(again.name, first.name);
    expect(again.passphrase, first.passphrase);
  });

  test('switching off mints nothing', () async {
    await repository.setEnabled(false);

    expect((await repository.read()).name, isNull);
  });

  test(
    'a saved network keeps its band, and the switch is left alone',
    () async {
      await repository.setNetwork(
        name: 'Living room',
        passphrase: 'correct horse',
        band: HotspotBandChoice.ghz5,
      );

      final settings = await repository.read();
      expect(settings.name, 'Living room');
      expect(settings.passphrase, 'correct horse');
      expect(settings.band, HotspotBandChoice.ghz5);
      expect(settings.enabled, isFalse);
    },
  );

  test('the block while the VPN is off is stored', () async {
    await repository.setBlockWhileVpnOff(false);

    expect((await repository.read()).blockWhileVpnOff, isFalse);
  });

  group('blocked devices', () {
    const mac = 'AA:BB:CC:DD:EE:FF';

    test('are kept with their last name, and unblocked', () async {
      await repository.block(mac, lastName: 'TV');
      expect((await repository.read()).blockedDevices, [
        const BlockedDevice(mac: mac, lastName: 'TV'),
      ]);

      await repository.unblock(mac);
      expect((await repository.read()).blockedDevices, isEmpty);
    });

    test('a device blocked twice is one row and keeps a name it had', () async {
      await repository.block(mac, lastName: 'TV');
      await repository.block(mac);
      expect((await repository.read()).blockedDevices, [
        const BlockedDevice(mac: mac, lastName: 'TV'),
      ]);

      await repository.block(mac, lastName: 'Living room TV');
      expect(
        (await repository.read()).blockedDevices.single.lastName,
        'Living room TV',
      );
    });

    test('a remembered name is written only for a blocked device', () async {
      await repository.rememberName(mac, 'TV');
      expect((await repository.read()).blockedDevices, isEmpty);

      await repository.block(mac);
      await repository.rememberName(mac, 'TV');
      expect((await repository.read()).blockedDevices.single.lastName, 'TV');
    });
  });

  test('the stream reports a change of either table', () async {
    final seen = <HotspotSettings>[];
    final subscription = repository.watch().listen(seen.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    await repository.setBlockWhileVpnOff(false);
    await pumpEventQueue();
    await repository.block('AA:BB:CC:DD:EE:FF');
    await pumpEventQueue();

    expect(seen.last.blockWhileVpnOff, isFalse);
    expect(seen.last.blockedDevices, hasLength(1));
  });
}
