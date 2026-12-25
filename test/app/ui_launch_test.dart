// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show LazyDatabase, Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/quick_actions.dart';
import 'package:glitch/app/system_start.dart';
import 'package:glitch/app/ui_launch.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnSystemStart;
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:hand_disconnect/hand_disconnect.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeVpnService vpn;
  late ProviderContainer container;
  late UiLaunchGate gate;
  var calls = 0;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
    gate = UiLaunchGate();
    calls = 0;
    container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
  });

  AutomaticConnect countConnect() => (_) async {
    calls++;
    vpn.emit(VpnStatus.connected);
    return const Ok(null);
  };

  Future<List<String>> recorded() async {
    final starts =
        await container.read(automaticStartRepositoryProvider).watch().first;
    return [for (final start in starts) start.message];
  }

  Future<void> seedServer() async {
    final added = await container
        .read(configRepositoryProvider)
        .addConfigs(oneServerLink);
    expect(added.added, isNotEmpty);
  }

  Future<void> enableConnectOnLaunch() =>
      container.read(settingsRepositoryProvider).setConnectOnLaunch(true);

  bool saidNeedsAdministrator() =>
      container.read(launchNeedsAdministratorProvider).isCompleted;

  /// After ActiveConnection's first read, so a session stored now stays.
  Future<void> rememberConnectedSession() async {
    await container.read(activeConnectionProvider).restored;
    await container.read(settingsRepositoryProvider).setConnectedServerIds([1]);
  }

  test(
    'a cold start connects once, and the next launch connects again',
    () async {
      await seedServer();
      await enableConnectOnLaunch();

      await onUiLaunch(container, gate: gate, connect: countConnect());
      expect(calls, 1);
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.disconnected);

      await onUiLaunch(container, gate: gate, connect: countConnect());
      expect(calls, 2);
      expect(await recorded(), [
        'connected by itself: connect on launch',
        'connected by itself: connect on launch',
      ]);
    },
  );

  test(
    'a launch that connects leaves behind what the session before had kept',
    () async {
      await seedServer();
      await enableConnectOnLaunch();
      final [kept] = await db.select(db.servers).get();
      await db
          .into(db.servers)
          .insert(
            kept
                .toCompanion(true)
                .copyWith(
                  id: const Value.absent(),
                  rawLink: const Value('vless://u@left.example.com:443#Left'),
                  pendingRemoval: const Value(true),
                ),
          );
      List<int>? atConnect;

      await onUiLaunch(
        container,
        gate: gate,
        connect: (_) async {
          atConnect = [
            for (final row in await db.select(db.servers).get()) row.id,
          ];
          vpn.emit(VpnStatus.connected);
          return const Ok(null);
        },
      );

      expect(atConnect, [kept.id]);
    },
  );

  test('a launch at sign-in that would ask for administrator rights connects '
      'nothing and says why', () async {
    await seedServer();
    await enableConnectOnLaunch();
    vpn.needsAdministrator = true;

    await onUiLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      atSignIn: true,
    );

    expect(calls, 0);
    expect(await recorded(), [
      'did not connect by itself (connect on launch): no administrator rights',
    ]);
    expect(saidNeedsAdministrator(), isTrue);
  });

  test('a launch at sign-in held back by something else does not say it needs '
      'the administrator', () async {
    await enableConnectOnLaunch();
    vpn.needsAdministrator = true;

    await onUiLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      atSignIn: true,
    );

    expect(calls, 0);
    expect(saidNeedsAdministrator(), isFalse);
  });

  test(
    'a launch by hand connects though it asks for administrator rights',
    () async {
      await seedServer();
      await enableConnectOnLaunch();
      vpn.needsAdministrator = true;

      await onUiLaunch(container, gate: gate, connect: countConnect());

      expect(calls, 1);
      expect(saidNeedsAdministrator(), isFalse);
    },
  );

  for (final (atSignIn, connectOnLaunch) in [
    (true, false),
    (true, true),
    (false, false),
  ]) {
    test(
      'says a sign-in stayed unconnected only for one with Connect on launch '
      'off: sign-in $atSignIn, switch $connectOnLaunch',
      () async {
        await seedServer();
        await container
            .read(settingsRepositoryProvider)
            .setConnectOnLaunch(connectOnLaunch);

        await onUiLaunch(
          container,
          gate: gate,
          connect: countConnect(),
          atSignIn: atSignIn,
        );

        expect(
          container.read(launchSignedInUnconnectedProvider).isCompleted,
          atSignIn && !connectOnLaunch,
        );
      },
    );
  }

  test('a launch at sign-in in a proxy mode needs no administrator', () async {
    await seedServer();
    await enableConnectOnLaunch();
    await container
        .read(settingsRepositoryProvider)
        .setConnectionMode(ConnectionMode.systemProxy);
    vpn.needsAdministrator = true;

    await onUiLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      atSignIn: true,
    );

    expect(calls, 1);
    expect(saidNeedsAdministrator(), isFalse);
  });

  test('two notes before one connect are one launch', () async {
    await seedServer();
    await enableConnectOnLaunch();
    gate.note();
    gate.note();

    await connectNotedLaunch(container, gate: gate, connect: countConnect());
    expect(calls, 1);

    await connectNotedLaunch(container, gate: gate, connect: countConnect());
    expect(calls, 1);
  });

  test(
    'does not connect when Connect on launch is off, and that launch is spent',
    () async {
      await seedServer();

      await onUiLaunch(container, gate: gate, connect: countConnect());
      expect(calls, 0);
      expect(await recorded(), isEmpty);

      await enableConnectOnLaunch();
      await connectNotedLaunch(container, gate: gate, connect: countConnect());
      expect(calls, 0);
      expect(await recorded(), isEmpty);
    },
  );

  test('does not connect when no server is saved', () async {
    await enableConnectOnLaunch();

    await onUiLaunch(container, gate: gate, connect: countConnect());

    expect(calls, 0);
    expect(await recorded(), [
      'did not connect by itself (connect on launch): no server',
    ]);
  });

  test('does not connect over a tunnel that is already up', () async {
    await seedServer();
    await enableConnectOnLaunch();
    vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);

    await onUiLaunch(container, gate: gate, connect: countConnect());

    expect(calls, 0);
    expect(await recorded(), [
      'did not connect by itself (connect on launch): a tunnel already up',
    ]);
  });

  test(
    'does not connect after the user disconnected in this isolate',
    () async {
      await seedServer();
      await enableConnectOnLaunch();
      final active = container.read(activeConnectionProvider);
      await active.restored;
      active.stoppedByUser();

      await onUiLaunch(container, gate: gate, connect: countConnect());

      expect(calls, 0);
      expect(active.disconnectedByHand, isTrue);
      expect(await recorded(), [
        'did not connect by itself (connect on launch): disconnected by hand',
      ]);
    },
  );

  test('records a failed connect by its kind', () async {
    await seedServer();
    await enableConnectOnLaunch();

    await onUiLaunch(
      container,
      gate: gate,
      connect: (_) async => const Err(VpnPermissionDenied()),
    );

    expect(calls, 0);
    expect(await recorded(), [
      'did not connect by itself (connect on launch): '
          'the connect failed: VpnPermissionDenied',
    ]);
  });

  test('waits for disconnected by hand when the core does not start', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(handDisconnectChannel, (call) async {
          if (call.method != 'read') return null;
          await Future<void>.delayed(const Duration(milliseconds: 300));
          return true;
        });
    vpn.unavailable = true;
    await seedServer();
    await enableConnectOnLaunch();

    await onUiLaunch(container, gate: gate, connect: countConnect());

    expect(calls, 0);
    expect(await recorded(), [
      'did not connect by itself (connect on launch): disconnected by hand',
    ]);
  });

  group('the VPN consent', () {
    late Future<bool?> Function() vpnConsent;

    setUp(() {
      container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          systemPermissionReadsProvider.overrideWithValue(
            SystemPermissionReads(vpnConsent: () => vpnConsent()),
          ),
        ],
      );
    });

    for (final granted in [false, null]) {
      test('read as $granted declines a VPN launch', () async {
        vpnConsent = () async => granted;
        await seedServer();
        await enableConnectOnLaunch();

        await onUiLaunch(container, gate: gate, connect: countConnect());

        expect(calls, 0);
        expect(await recorded(), [
          'did not connect by itself (connect on launch): no VPN consent',
        ]);
      });
    }

    test('is not read for a launch that carries a connect over', () async {
      vpnConsent = () async => throw StateError('the consent was read');
      await seedServer();

      await onUiLaunch(
        container,
        gate: gate,
        connect: countConnect(),
        elevatedConnect: true,
      );
      expect(calls, 1);
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.disconnected);

      await onUiLaunch(
        container,
        gate: gate,
        connect: countConnect(),
        afterUpdate: true,
        sessionOnRecord: true,
      );
      expect(calls, 2);
    });

    test('is not read for a proxy', () async {
      vpnConsent = () async => throw StateError('the consent was read');
      await seedServer();
      await enableConnectOnLaunch();
      await container
          .read(settingsRepositoryProvider)
          .setConnectionMode(ConnectionMode.proxy);

      await onUiLaunch(container, gate: gate, connect: countConnect());

      expect(calls, 1);
    });

    for (final (launch, connectOnLaunch) in [
      ('Connect on launch', true),
      ('an elevated relaunch', false),
    ]) {
      test('$launch decided for a proxy starts no VPN on a mode that turned '
          'meanwhile', () async {
        vpnConsent = () async => false;
        await seedServer();
        final settings = container.read(settingsRepositoryProvider);
        await settings.setConnectOnLaunch(connectOnLaunch);
        await settings.setConnectionMode(ConnectionMode.proxy);
        container.listen(sessionStartProvider, (_, start) {
          if (start == PendingStart.fresh) {
            unawaited(settings.setConnectionMode(ConnectionMode.vpn));
          }
        });
        vpn.reportsSteps = true;

        await onUiLaunch(
          container,
          gate: gate,
          elevatedConnect: !connectOnLaunch,
        );

        expect((await settings.read()).connectionMode, ConnectionMode.vpn);
        expect(vpn.connected, isNull);
      });
    }

    test(
      'still being read, a Disconnect or a tunnel that came up wins',
      () async {
        await seedServer();
        await enableConnectOnLaunch();
        final active = container.read(activeConnectionProvider);
        for (final (event, reason) in [
          (active.stoppedByUser, 'disconnected by hand'),
          (() => vpn.emit(VpnStatus.connected), 'a tunnel already up'),
        ]) {
          vpnConsent = () async {
            event();
            return true;
          };
          await onUiLaunch(container, gate: gate, connect: countConnect());
          expect(calls, 0);
          expect(
            await recorded(),
            contains('did not connect by itself (connect on launch): $reason'),
          );
        }
      },
    );
  });

  test('records that the core did not start', () async {
    vpn.unavailable = true;
    await seedServer();
    await enableConnectOnLaunch();

    await onUiLaunch(container, gate: gate, connect: countConnect());

    expect(calls, 0);
    expect(await recorded(), [
      'did not connect by itself (connect on launch): '
          'the connect failed: CoreUnavailable',
    ]);
  });

  test('an elevated relaunch connects with Connect on launch off', () async {
    await seedServer();

    await onUiLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      elevatedConnect: true,
    );

    expect(calls, 1);
    expect(await recorded(), isEmpty);
  });

  test(
    'an elevated relaunch connects once when Connect on launch is on',
    () async {
      await seedServer();
      await enableConnectOnLaunch();

      await onUiLaunch(
        container,
        gate: gate,
        connect: countConnect(),
        elevatedConnect: true,
      );
      await connectNotedLaunch(
        container,
        gate: gate,
        connect: countConnect(),
        elevatedConnect: true,
      );

      expect(calls, 1);
      expect(await recorded(), isEmpty);
    },
  );

  test(
    'an elevated relaunch does not connect when no server is saved',
    () async {
      await onUiLaunch(
        container,
        gate: gate,
        connect: countConnect(),
        elevatedConnect: true,
      );

      expect(calls, 0);
      expect(await recorded(), isEmpty);
    },
  );

  test(
    'an elevated relaunch does not connect over a tunnel that is already up',
    () async {
      await seedServer();
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);

      await onUiLaunch(
        container,
        gate: gate,
        connect: countConnect(),
        elevatedConnect: true,
      );

      expect(calls, 0);
      expect(await recorded(), isEmpty);
    },
  );

  test(
    'an elevated relaunch connects after a disconnect in this process',
    () async {
      await seedServer();
      final active = container.read(activeConnectionProvider);
      await active.restored;
      active.stoppedByUser();

      await onUiLaunch(
        container,
        gate: gate,
        connect: countConnect(),
        elevatedConnect: true,
      );

      expect(calls, 1);
      expect(await recorded(), isEmpty);
    },
  );

  test(
    'an elevated relaunch leaves no record when the core did not start',
    () async {
      vpn.unavailable = true;
      await seedServer();

      await onUiLaunch(
        container,
        gate: gate,
        connect: countConnect(),
        elevatedConnect: true,
      );

      expect(calls, 0);
      expect(await recorded(), isEmpty);
    },
  );

  test('an update connects once when a session is on record', () async {
    await seedServer();
    await rememberConnectedSession();

    await onUiLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      afterUpdate: true,
    );
    await connectNotedLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      afterUpdate: true,
    );

    expect(calls, 1);
    expect(await recorded(), isEmpty);
  });

  test('an update does not connect when no session is on record', () async {
    await seedServer();

    await onUiLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      afterUpdate: true,
    );

    expect(calls, 0);
    expect(await recorded(), isEmpty);
  });

  test('an update after a disconnect by hand does not connect', () async {
    await seedServer();
    await enableConnectOnLaunch();
    await rememberConnectedSession();
    await container
        .read(settingsRepositoryProvider)
        .setConnectedServerIds(null);

    await onUiLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      afterUpdate: true,
    );

    expect(calls, 0);
    expect(await recorded(), isEmpty);
  });

  test('an update connects once when Connect on launch is also on', () async {
    await seedServer();
    await enableConnectOnLaunch();
    await rememberConnectedSession();

    await onUiLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      afterUpdate: true,
    );
    await connectNotedLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      afterUpdate: true,
    );

    expect(calls, 1);
    expect(await recorded(), isEmpty);
  });

  test('an update does not connect when no server is left', () async {
    await container.read(settingsRepositoryProvider).setConnectedServerIds([1]);
    expect(
      await container.read(settingsRepositoryProvider).readConnectedServerIds(),
      [1],
    );

    await onUiLaunch(
      container,
      gate: gate,
      connect: countConnect(),
      afterUpdate: true,
    );

    expect(calls, 0);
    expect(await recorded(), isEmpty);
  });

  test(
    'an update uses the record read before ActiveConnection cleared it',
    () async {
      // Stored and read before anything builds ActiveConnection, as a new
      // process finds it: seeding the server builds it.
      await container.read(settingsRepositoryProvider).setConnectedServerIds([
        1,
      ]);
      final onRecord = await connectedSessionOnRecord(container);
      await seedServer();
      // No tunnel is behind the record, so building the connection clears it.
      await container.read(activeConnectionProvider).restored;
      // The clear is written behind the restore, so wait for it to land.
      List<int>? stored = const [1];
      for (var tries = 0; stored != null && tries < 50; tries++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        stored =
            await container
                .read(settingsRepositoryProvider)
                .readConnectedServerIds();
      }
      expect(stored, isNull);

      await onUiLaunch(
        container,
        gate: gate,
        connect: countConnect(),
        afterUpdate: true,
        sessionOnRecord: onRecord,
      );

      expect(onRecord, isTrue);
      expect(calls, 1);
    },
  );

  test('a launch on a store that does not answer connects nothing', () async {
    final dead = makeContainer(
      AppDatabase(LazyDatabase(() => throw const DatabaseKeyUnavailable())),
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );

    await onUiLaunch(
      dead,
      gate: gate,
      connect: countConnect(),
      elevatedConnect: true,
    );
    adoptUiContainer(dead);
    addTearDown(() => adoptUiContainer(null));
    await onVpnSystemStart(VpnSystemStart.boot, connect: countConnect());

    expect(calls, 0);
  });
}
