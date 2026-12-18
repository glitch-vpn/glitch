// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/system_start.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/repositories/automatic_start_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:hand_disconnect/hand_disconnect.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('always-on declines a proxy and lets a VPN through', () {
    for (final mode in [ConnectionMode.proxy, ConnectionMode.systemProxy]) {
      expect(
        automaticDecline(
          systemStart: VpnSystemStart.alwaysOn,
          connectOnLaunch: false,
          hasServer: true,
          tunnelAlreadyUp: false,
          disconnectedByHand: true,
          connectionMode: mode,
        ),
        alwaysOnRequiresTunnelReason,
      );
    }
    expect(
      automaticDecline(
        systemStart: VpnSystemStart.alwaysOn,
        connectOnLaunch: false,
        hasServer: true,
        tunnelAlreadyUp: false,
        disconnectedByHand: true,
        connectionMode: ConnectionMode.vpn,
      ),
      isNull,
    );
  });

  test('boot and an update follow Connect on launch', () {
    for (final start in [VpnSystemStart.boot, VpnSystemStart.update]) {
      expect(
        automaticDecline(
          systemStart: start,
          connectOnLaunch: false,
          hasServer: true,
          tunnelAlreadyUp: false,
          disconnectedByHand: false,
        ),
        'Connect on launch is off',
      );
      expect(
        automaticDecline(
          systemStart: start,
          connectOnLaunch: true,
          hasServer: true,
          tunnelAlreadyUp: false,
          disconnectedByHand: false,
        ),
        isNull,
      );
      expect(
        automaticDecline(
          systemStart: start,
          connectOnLaunch: true,
          hasServer: true,
          tunnelAlreadyUp: false,
          disconnectedByHand: true,
        ),
        'disconnected by hand',
      );
    }
  });

  test('a restart and a quick action connect when a server exists and the '
      'tunnel is down', () {
    for (final start in [VpnSystemStart.restart, VpnSystemStart.quickAction]) {
      expect(
        automaticDecline(
          systemStart: start,
          connectOnLaunch: false,
          hasServer: true,
          tunnelAlreadyUp: false,
          disconnectedByHand: true,
        ),
        isNull,
      );
    }
  });

  test('no server, and a tunnel that is already up, decline', () {
    expect(
      automaticDecline(
        systemStart: VpnSystemStart.boot,
        connectOnLaunch: true,
        hasServer: false,
        tunnelAlreadyUp: false,
        disconnectedByHand: false,
      ),
      'no server',
    );
    expect(
      automaticDecline(
        systemStart: VpnSystemStart.restart,
        connectOnLaunch: true,
        hasServer: true,
        tunnelAlreadyUp: true,
        disconnectedByHand: false,
      ),
      'a tunnel already up',
    );
  });

  test('a launch from the interface follows Connect on launch', () {
    expect(
      automaticDecline(
        systemStart: null,
        connectOnLaunch: false,
        hasServer: true,
        tunnelAlreadyUp: false,
        disconnectedByHand: false,
      ),
      'Connect on launch is off',
    );
    expect(
      automaticDecline(
        systemStart: null,
        connectOnLaunch: true,
        hasServer: true,
        tunnelAlreadyUp: false,
        disconnectedByHand: false,
      ),
      isNull,
    );
  });

  group('onVpnSystemStart', () {
    late AppDatabase db;
    late FakeVpnService vpn;
    late ProviderContainer container;
    late bool vpnConsent;
    late int consentReads;

    setUp(() {
      db = AppDatabase.inMemory();
      vpn = FakeVpnService();
      vpnConsent = false;
      consentReads = 0;
      container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          systemPermissionReadsProvider.overrideWithValue(
            SystemPermissionReads(
              vpnConsent: () async {
                consentReads++;
                return vpnConsent;
              },
            ),
          ),
        ],
      );
      adoptUiContainer(container);
      addTearDown(() => adoptUiContainer(null));
    });

    Future<void> seedServer() async {
      final added = await container
          .read(configRepositoryProvider)
          .addConfigs(oneServerLink);
      expect(added.added, isNotEmpty);
    }

    Future<int> connectFor(VpnSystemStart reason) async {
      var calls = 0;
      await onVpnSystemStart(
        reason,
        connect: (_) async {
          calls++;
          return const Ok(null);
        },
      );
      return calls;
    }

    Future<List<String>> recorded() async {
      final starts =
          await container.read(automaticStartRepositoryProvider).watch().first;
      return [for (final start in starts) start.message];
    }

    test('records an always-on proxy decline and starts no engine', () async {
      await seedServer();
      await container
          .read(settingsRepositoryProvider)
          .setConnectionMode(ConnectionMode.proxy);
      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
      expect(await recorded(), [
        'did not connect by itself (always-on): Android always-on requires a VPN tunnel',
      ]);
    });

    test('a background quick action declines a VPN without consent', () async {
      await seedServer();
      await onVpnSystemStart(VpnSystemStart.quickAction);

      expect(consentReads, 1);
      expect(vpn.connected, isNull);
      expect(await recorded(), [
        'did not connect by itself (tile or shortcut): cancelled',
      ]);
    });

    test(
      'a background quick action starts a proxy without reading consent',
      () async {
        await seedServer();
        await container
            .read(settingsRepositoryProvider)
            .setConnectionMode(ConnectionMode.proxy);
        await onVpnSystemStart(VpnSystemStart.quickAction);

        expect(consentReads, 0);
        expect(vpn.preferences?.connectionMode, ConnectionMode.proxy);
        expect(await recorded(), ['connected by itself: tile or shortcut']);
      },
    );

    test(
      'a background quick action starts VPN with an existing grant',
      () async {
        await seedServer();
        vpnConsent = true;
        await onVpnSystemStart(VpnSystemStart.quickAction);

        expect(consentReads, 1);
        expect(vpn.preferences?.connectionMode, ConnectionMode.vpn);
        expect(await recorded(), ['connected by itself: tile or shortcut']);
      },
    );

    test(
      'connects always-on when a server is saved and the tunnel is down',
      () async {
        await seedServer();

        expect(await connectFor(VpnSystemStart.alwaysOn), 1);
        expect(await recorded(), ['connected by itself: always-on']);
      },
    );

    test('declines when no server is saved', () async {
      expect(await connectFor(VpnSystemStart.restart), 0);
      expect(await recorded(), [
        'did not connect by itself (service restart): no server',
      ]);
    });

    test('names no server ahead of a tunnel already up', () async {
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);

      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
      expect(await recorded(), [
        'did not connect by itself (always-on): no server',
      ]);
    });

    test('declines over a tunnel that is already up', () async {
      await seedServer();
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);

      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
      expect(await recorded(), [
        'did not connect by itself (always-on): a tunnel already up',
      ]);
    });

    test('a boot does not connect when Connect on launch is off', () async {
      await seedServer();
      final settings = container.read(settingsRepositoryProvider);
      await settings.setStartWithSystem(true);
      final serverId = (await db.select(db.servers).get()).single.id;
      final active = container.read(activeConnectionProvider);
      await active.restored;
      await active.started([serverId]);

      final rebooted =
          FakeVpnService()
            ..reportedStatus = VpnStatusUpdate.now(VpnStatus.disconnected);
      adoptUiContainer(
        makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(rebooted)],
        ),
      );

      expect(await connectFor(VpnSystemStart.boot), 0);
      expect(await connectFor(VpnSystemStart.update), 0);
      expect(await recorded(), [
        'did not connect by itself (boot): Connect on launch is off',
        'did not connect by itself (app update): Connect on launch is off',
      ]);
    });

    test('connects a boot when Connect on launch is on', () async {
      await seedServer();
      await container.read(settingsRepositoryProvider).setConnectOnLaunch(true);

      expect(await connectFor(VpnSystemStart.boot), 1);
      expect(await recorded(), ['connected by itself: boot']);
    });

    test('connects an update when Connect on launch is on', () async {
      await seedServer();
      await container.read(settingsRepositoryProvider).setConnectOnLaunch(true);

      expect(await connectFor(VpnSystemStart.update), 1);
      expect(await recorded(), ['connected by itself: app update']);
    });

    test(
      'a boot does not connect after the user disconnected in this process',
      () async {
        await seedServer();
        await container
            .read(settingsRepositoryProvider)
            .setConnectOnLaunch(true);
        final active = container.read(activeConnectionProvider);
        await active.restored;
        active.stoppedByUser();

        expect(await connectFor(VpnSystemStart.boot), 0);
        expect(active.disconnectedByHand, isTrue);
        expect(await recorded(), [
          'did not connect by itself (boot): disconnected by hand',
        ]);
      },
    );

    test(
      'always-on still connects after the user disconnected in this process',
      () async {
        await seedServer();
        final active = container.read(activeConnectionProvider);
        await active.restored;
        active.stoppedByUser();

        expect(await connectFor(VpnSystemStart.alwaysOn), 1);
        expect(await recorded(), ['connected by itself: always-on']);
      },
    );

    test('Start automatically does not change the decision', () async {
      await seedServer();
      final settings = container.read(settingsRepositoryProvider);
      await settings.setConnectOnLaunch(true);

      await settings.setStartWithSystem(false);
      expect(await connectFor(VpnSystemStart.boot), 1);

      await settings.setStartWithSystem(true);
      expect(await connectFor(VpnSystemStart.update), 1);
    });

    test('a sticky restart connects with both switches off', () async {
      await seedServer();

      expect(await connectFor(VpnSystemStart.restart), 1);
      expect(await recorded(), ['connected by itself: service restart']);
    });

    test(
      'a boot waits for disconnected by hand when the core does not start',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(handDisconnectChannel, (call) async {
              if (call.method != 'read') return null;
              await Future<void>.delayed(const Duration(milliseconds: 300));
              return true;
            });
        vpn.unavailable = true;
        await seedServer();
        await container
            .read(settingsRepositoryProvider)
            .setConnectOnLaunch(true);

        expect(await connectFor(VpnSystemStart.boot), 0);
        expect(await recorded(), [
          'did not connect by itself (boot): disconnected by hand',
        ]);
      },
    );

    test('declines when the core does not start', () async {
      vpn.unavailable = true;
      await seedServer();

      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
      expect(await recorded(), [
        'did not connect by itself (always-on): the connect failed: CoreUnavailable',
      ]);
    });

    test('records a failed connect by its kind', () async {
      await seedServer();

      var calls = 0;
      await onVpnSystemStart(
        VpnSystemStart.restart,
        connect: (_) async {
          calls++;
          return const Err(VpnPermissionDenied());
        },
      );

      expect(calls, 1);
      expect(await recorded(), [
        'did not connect by itself (service restart): '
            'the connect failed: VpnPermissionDenied',
      ]);
    });

    test('records a start the person cancelled as no failure', () async {
      await seedServer();

      await onVpnSystemStart(
        VpnSystemStart.quickAction,
        connect: (_) async => const Err(StartCancelled()),
      );

      expect(await recorded(), [
        'did not connect by itself (tile or shortcut): cancelled',
      ]);
    });
  });

  test('a system start with no interface writes its record', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final vpn = FakeVpnService();
    adoptUiContainer(null);
    headlessContainerForTesting =
        () async => ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appVersionProvider.overrideWithValue('0.0.0-test'),
            vpnServiceProvider.overrideWithValue(vpn),
          ],
        );
    addTearDown(() {
      headlessContainerForTesting = null;
      adoptUiContainer(null);
    });

    await onVpnSystemStart(VpnSystemStart.restart);

    final starts = await AutomaticStartRepository(db).watch().first;
    expect(
      [for (final start in starts) start.message],
      ['did not connect by itself (service restart): no server'],
    );
  });

  for (final start in [
    VpnSystemStart.boot,
    VpnSystemStart.update,
    VpnSystemStart.quickAction,
  ]) {
    test(
      'a headless ${start.name} starts with the proxy notification',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final vpn = FakeVpnService();
        final seed = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(vpn)],
        );
        final settings = SettingsRepository(db);
        await seed.read(configRepositoryProvider).addConfigs(oneServerLink);
        await settings.setConnectionMode(ConnectionMode.proxy);
        await settings.setProxyPort(15808);
        await settings.setConnectOnLaunch(true);
        await settings.setLocaleCode('en');

        adoptUiContainer(null);
        headlessContainerForTesting =
            () async => ProviderContainer(
              overrides: [
                appDatabaseProvider.overrideWithValue(db),
                appVersionProvider.overrideWithValue('0.0.0-test'),
                vpnServiceProvider.overrideWithValue(vpn),
              ],
            );
        addTearDown(() => headlessContainerForTesting = null);

        await onVpnSystemStart(start);

        final words = AppLocale.en.buildSync();
        expect(
          vpn.notification?.title,
          words.notification.proxy(address: '127.0.0.1:15808'),
        );
      },
    );
  }
}
