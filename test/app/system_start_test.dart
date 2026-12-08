// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/app_container.dart';
import 'package:glitch_vpn/app/system_start.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'connects by reason, the switches, and what the process already holds',
    () {
      for (final reason in VpnSystemStart.values) {
        for (final connectOnLaunch in [false, true]) {
          for (final startWithSystem in [false, true]) {
            for (final hasServer in [false, true]) {
              for (final tunnelAlreadyUp in [false, true]) {
                for (final disconnectedByHand in [false, true]) {
                  final connects = systemStartConnects(
                    reason: reason,
                    connectOnLaunch: connectOnLaunch,
                    hasServer: hasServer,
                    tunnelAlreadyUp: tunnelAlreadyUp,
                    disconnectedByHand: disconnectedByHand,
                  );
                  final sticky =
                      reason == VpnSystemStart.alwaysOn ||
                      reason == VpnSystemStart.restart;
                  final expected =
                      hasServer &&
                      !tunnelAlreadyUp &&
                      (sticky || (!disconnectedByHand && connectOnLaunch));
                  expect(
                    connects,
                    expected,
                    reason:
                        '$reason launch=$connectOnLaunch '
                        'start=$startWithSystem server=$hasServer '
                        'up=$tunnelAlreadyUp hand=$disconnectedByHand',
                  );
                }
              }
            }
          }
        }
      }
    },
  );

  group('onVpnSystemStart', () {
    late AppDatabase db;
    late FakeVpnService vpn;
    late ProviderContainer container;

    setUp(() {
      db = AppDatabase.inMemory();
      vpn = FakeVpnService();
      container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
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
      await onVpnSystemStart(reason, connect: (_) async => calls++);
      return calls;
    }

    test(
      'connects always-on when a server is saved and the tunnel is down',
      () async {
        await seedServer();

        expect(await connectFor(VpnSystemStart.alwaysOn), 1);
      },
    );

    test('declines when no server is saved', () async {
      expect(await connectFor(VpnSystemStart.restart), 0);
    });

    test('declines over a tunnel that is already up', () async {
      await seedServer();
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);

      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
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
    });

    test('connects a boot when Connect on launch is on', () async {
      await seedServer();
      await container.read(settingsRepositoryProvider).setConnectOnLaunch(true);

      expect(await connectFor(VpnSystemStart.boot), 1);
    });

    test('connects an update when Connect on launch is on', () async {
      await seedServer();
      await container.read(settingsRepositoryProvider).setConnectOnLaunch(true);

      expect(await connectFor(VpnSystemStart.update), 1);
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
    });

    test('declines when the core does not start', () async {
      vpn.unavailable = true;
      await seedServer();

      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
    });
  });
}
