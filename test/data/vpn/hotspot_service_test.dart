// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/hotspot_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/store_failure.dart';
import 'package:glitch_vpn/data/vpn/hotspot_service.dart';
import 'package:glitch_vpn_core/vpn_hotspot_channel.dart';

import '../../support/fake_hotspot.dart';

void main() {
  late AppDatabase db;
  late HotspotRepository repository;
  late FakeHotspotNative native;
  late FakeHotspotCore core;
  late VpnHotspotChannel channel;
  late HotspotService service;

  HotspotService build({
    bool supported = true,
    HotspotRepository? withRepository,
  }) {
    channel = VpnHotspotChannel.withNative(native, core: core);
    return HotspotService(
      repository: withRepository ?? repository,
      isSupportedPlatform: supported,
      channel: channel,
    );
  }

  setUp(() {
    db = AppDatabase.inMemory();
    repository = HotspotRepository(db);
    native = FakeHotspotNative();
    core = FakeHotspotCore();
    service = build();
  });

  tearDown(() async {
    service.dispose();
    await db.close();
  });

  HotspotSnapshot snapshot() => service.snapshot.value;

  test(
    'switching on starts the stored network, minted the first time',
    () async {
      await service.setEnabled(true);

      final stored = await repository.read();
      expect(native.started.single, {
        'ssid': stored.name,
        'passphrase': stored.passphrase,
        'band': 'auto',
      });
      expect(snapshot().status.phase, HotspotPhase.on);
    },
  );

  test('switching off stops it and keeps the network', () async {
    await service.setEnabled(true);
    final before = await repository.read();

    await service.setEnabled(false);

    expect(native.calls, contains('hotspotStop'));
    expect(snapshot().status.phase, HotspotPhase.off);
    expect((await repository.read()).name, before.name);
  });

  group('at app start', () {
    test('reconciles, then starts, when the switch is on', () async {
      await repository.setEnabled(true);

      await service.start();

      expect(native.calls.indexOf('hotspotStatus'), isNonNegative);
      expect(
        native.calls.indexOf('hotspotStatus'),
        lessThan(native.calls.indexOf('hotspotStart')),
      );
      expect(snapshot().status.phase, HotspotPhase.on);
    });

    test('starts nothing when the switch is off', () async {
      await service.start();

      expect(native.calls, isNot(contains('hotspotStart')));
      expect(snapshot().status.phase, HotspotPhase.off);
      expect(snapshot().availability?.supported, isTrue);
    });

    test(
      'stops a hotspot a previous run left while the switch is off',
      () async {
        native.status = {'ours': true, 'state': 'on'};

        await service.start();

        expect(native.calls, contains('hotspotStop'));
        expect(snapshot().status.phase, HotspotPhase.off);
      },
    );

    test('puts the stored block and blocked devices on the channel', () async {
      await repository.setEnabled(true);
      await repository.setBlockWhileVpnOff(false);
      await repository.block('AA:BB:CC:DD:EE:FF', lastName: 'TV');

      await service.start();
      await pumpEventQueue();

      expect(channel.blockWhileTunnelDown, isFalse);
      expect(channel.blockedMacs, {'AA:BB:CC:DD:EE:FF'});
      expect(core.sent.last['blockWhileTunnelDown'], isFalse);
      expect(snapshot().devices.map((d) => (d.mac, d.name, d.blocked)), [
        ('AA:BB:CC:DD:EE:FF', 'TV', true),
      ]);
    });
  });

  test('quitting stops the hotspot and leaves the switch on', () async {
    await service.setEnabled(true);

    await service.stopForQuit();

    expect(native.calls.last, 'hotspotStop');
    expect((await repository.read()).enabled, isTrue);
  });

  group('devices', () {
    test('a blocked device is kept, and listed while away', () async {
      native.clients = [
        {'mac': 'aa-bb-cc-dd-ee-ff', 'name': 'Phone', 'ipv4': '192.168.137.2'},
        {'mac': '11-22-33-44-55-66', 'name': 'TV', 'ipv4': '192.168.137.3'},
      ];
      await service.setEnabled(true);

      await service.block('11:22:33:44:55:66');
      expect(channel.blockedMacs, {'11:22:33:44:55:66'});
      await pumpEventQueue();
      expect(core.sent.last['blockedClients'], ['192.168.137.3']);
      native.clients = [native.clients.first];
      await service.refreshDevices();

      final devices = snapshot().devices;
      expect(devices.map((d) => d.mac), [
        'AA:BB:CC:DD:EE:FF',
        '11:22:33:44:55:66',
      ]);
      expect(devices.map((d) => d.blocked), [false, true]);
      expect(devices.last.name, 'TV');
      expect((await repository.read()).blockedDevices.single.lastName, 'TV');
    });

    test('unblocking drops it from the list and the store', () async {
      await service.setEnabled(true);
      await service.block('11:22:33:44:55:66');

      await service.unblock('11:22:33:44:55:66');

      expect(channel.blockedMacs, isEmpty);
      expect(snapshot().devices, isEmpty);
      expect((await repository.read()).blockedDevices, isEmpty);
    });
  });

  test('a saved network restarts a running hotspot with it', () async {
    await service.setEnabled(true);

    await service.saveNetwork(
      name: 'Living room',
      passphrase: 'correct horse',
      band: HotspotBandChoice.ghz5,
    );

    expect(native.started.last, {
      'ssid': 'Living room',
      'passphrase': 'correct horse',
      'band': '5',
    });
    expect((await repository.read()).band, HotspotBandChoice.ghz5);
  });

  test('a network the adapter cannot take is refused before it is stored', () {
    expect(
      () => service.saveNetwork(
        name: 'Living room',
        passphrase: 'short',
        band: HotspotBandChoice.auto,
      ),
      throwsArgumentError,
    );
  });

  test('the capability reaches the screens as app types', () async {
    native.capability = {
      'supported': true,
      'bands': ['auto', '5'],
    };
    await service.refreshCapability();

    expect(snapshot().availability?.bands, [
      HotspotBandChoice.auto,
      HotspotBandChoice.ghz5,
    ]);

    native.capability = {'supported': false, 'reason': 'noAdapter'};
    await service.refreshCapability();

    expect(
      snapshot().availability?.unavailableReason,
      HotspotUnavailableReason.noAdapter,
    );
  });

  group('failures', () {
    Future<HotspotStatus> failedWith(String reason) async {
      native.startAnswer = {'reason': reason};
      await service.setEnabled(true);
      return snapshot().status;
    }

    test('map the plugin reasons to the app\'s', () async {
      final expected = {
        'noConnection': HotspotReason.noConnection,
        'wifiOff': HotspotReason.wifiOff,
        'operationInProgress': HotspotReason.busy,
        'bandUnsupported': HotspotReason.bandUnavailable,
        'sharingFailed': HotspotReason.sharingBroken,
        'sharingRepairFailed': HotspotReason.sharingBroken,
        'coreUnreachable': HotspotReason.serviceUnavailable,
        'sharingNeedsElevation': HotspotReason.needsAdmin,
        'startFailed': null,
        'configureFailed': null,
        'stopFailed': null,
        'invalidCredentials': null,
        'nothing the plugin knows': null,
      };
      for (final entry in expected.entries) {
        service.dispose();
        native = FakeHotspotNative();
        service = build();
        final status = await failedWith(entry.key);
        expect(status.phase, HotspotPhase.failed, reason: entry.key);
        expect(status.reason, entry.value, reason: entry.key);
      }
    });

    test('unsupported names the capability\'s own code', () async {
      native.capability = {'supported': false, 'reason': 'noAdapter'};
      await service.refreshCapability();
      expect((await failedWith('unsupported')).reason, HotspotReason.noAdapter);

      service.dispose();
      native =
          FakeHotspotNative()
            ..capability = {'supported': false, 'reason': 'cannotHost'};
      service = build();
      await service.refreshCapability();
      expect(
        (await failedWith('unsupported')).reason,
        HotspotReason.cannotHost,
      );
    });

    test('Retry starts again with what is stored', () async {
      await failedWith('wifiOff');
      native.startAnswer = {'running': true};

      await service.retry();

      expect(snapshot().status.phase, HotspotPhase.on);
    });
  });

  group('where there is no hotspot', () {
    test('every call does nothing and the snapshot stays idle', () async {
      service.dispose();
      service = build(supported: false);

      await service.start();
      final stored = await service.setEnabled(true);
      await service.block('11:22:33:44:55:66');
      await service.stopForQuit();

      expect(stored, isA<Ok<void, Object?>>());
      expect(native.calls, isEmpty);
      expect(snapshot().status.phase, HotspotPhase.off);
      expect(snapshot().availability, isNull);
    });
  });

  group('a hotspot that is not ours', () {
    setUp(() => native.status = {'ours': false, 'state': 'on'});

    test('is left running when the app quits', () async {
      await service.start();

      await service.stopForQuit();

      expect(native.calls, isNot(contains('hotspotStop')));
    });

    test('is left running when the switch goes off', () async {
      await service.start();

      await service.setEnabled(false);

      expect(native.calls, isNot(contains('hotspotStop')));
    });
  });

  group('the limit of blocked devices', () {
    String mac(int i) =>
        'AA:BB:CC:DD:EE:${i.toRadixString(16).padLeft(2, '0')}';

    test('refuses a ninth, in the store and on the channel', () async {
      await service.setEnabled(true);
      for (var i = 0; i < HotspotService.maxBlockedDevices; i++) {
        expect(
          await service.block(mac(i)),
          isA<Ok<void, HotspotBlockFailure>>(),
        );
      }
      expect(snapshot().canBlockMore, isFalse);

      final ninth = await service.block(mac(9));

      expect(ninth, isA<Err<void, HotspotBlockFailure>>());
      expect(
        (ninth as Err<void, HotspotBlockFailure>).failure,
        isA<BlockLimitReached>(),
      );
      expect((await repository.read()).blockedDevices, hasLength(8));
      expect(channel.blockedMacs, hasLength(8));
      expect(snapshot().devices, hasLength(8));
    });

    test('still takes a device that is already blocked', () async {
      await service.setEnabled(true);
      for (var i = 0; i < HotspotService.maxBlockedDevices; i++) {
        await service.block(mac(i));
      }

      expect(await service.block(mac(0)), isA<Ok<void, HotspotBlockFailure>>());
    });

    test('allows another once one is unblocked', () async {
      await service.setEnabled(true);
      for (var i = 0; i < HotspotService.maxBlockedDevices; i++) {
        await service.block(mac(i));
      }
      await service.unblock(mac(0));

      expect(snapshot().canBlockMore, isTrue);
      expect(await service.block(mac(9)), isA<Ok<void, HotspotBlockFailure>>());
    });
  });

  group('a store that cannot be read', () {
    late _UnreadableRepository unreadable;

    setUp(() {
      service.dispose();
      unreadable = _UnreadableRepository(db);
      service = build(withRepository: unreadable);
    });

    test('is a failure from setEnabled, and nothing starts', () async {
      final result = await service.setEnabled(true);

      expect(result, isA<Err<void, RepositoryFailure>>());
      expect(native.calls, isNot(contains('hotspotStart')));
    });

    test('is a failure from start and from retry', () async {
      expect(await service.start(), isA<Err<void, RepositoryFailure>>());
      expect(await service.retry(), isA<Err<void, RepositoryFailure>>());
    });

    test('blocks a device in neither the store nor the channel', () async {
      final result = await service.block('11:22:33:44:55:66');

      expect(result, isA<Err<void, HotspotBlockFailure>>());
      expect(channel.blockedMacs, isEmpty);
      unreadable.fails = false;
      expect((await repository.read()).blockedDevices, isEmpty);
    });

    test('a store that refuses the write leaves the channel alone', () async {
      unreadable.fails = false;
      unreadable.failsWrites = true;

      final result = await service.block('11:22:33:44:55:66');

      expect(result, isA<Err<void, HotspotBlockFailure>>());
      expect(channel.blockedMacs, isEmpty);
    });
  });

  test('a poll that changes nothing does not notify the screens', () async {
    await service.setEnabled(true);
    var notified = 0;
    service.snapshot.addListener(() => notified++);

    await service.refreshDevices();
    await service.refreshDevices();

    expect(notified, 0);
  });
}

class _UnreadableRepository extends HotspotRepository {
  _UnreadableRepository(super.db);

  bool fails = true;
  bool failsWrites = false;

  @override
  Future<HotspotSettings> read() async {
    if (fails) throw const StoreUnreadable();
    return super.read();
  }

  @override
  Future<Result<void, RepositoryFailure>> block(
    String mac, {
    String? lastName,
  }) async {
    if (failsWrites) {
      return const Err(StoreUnavailable(StoreUnreadable()));
    }
    return super.block(mac, lastName: lastName);
  }
}
