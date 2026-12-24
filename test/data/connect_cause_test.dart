// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_device_network.dart';
import '../support/fake_system_kill_switch.dart';
import '../support/fake_vpn_service.dart';
import '../support/provider_container.dart';

void main() {
  late AppDatabase db;
  late FakeVpnService vpn;
  late FakeDeviceNetwork network;
  late FakeSystemKillSwitch killSwitch;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
    network = FakeDeviceNetwork();
    killSwitch = FakeSystemKillSwitch(false);
    container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        deviceNetworkProvider.overrideWithValue(network),
        systemKillSwitchProvider.overrideWithValue(killSwitch),
      ],
    );
    container.listen(connectCauseProvider, (_, _) {});
    await pumpEventQueue();
  });
  tearDown(() => db.close());

  ConnectCause? cause() => container.read(connectCauseProvider);
  HomeController home() => container.read(homeControllerProvider.notifier);
  ConnectionPhase phase() => container.read(connectionPhaseProvider);
  bool tell(ConnectFailure failure) =>
      container.read(standingConnectFailureProvider.notifier).tell(failure);

  test('a failure before the core reads as an error until the next start', () {
    expect(tell(const VpnPermissionDenied()), isTrue);
    expect(phase(), ConnectionPhase.error);
    expect(cause(), const FailedConnect(VpnPermissionDenied()));

    final starts = container.read(sessionStartProvider.notifier);
    final start = starts.begin(replaces: false);
    expect(cause(), isNull);
    starts.end(start);
    expect(phase(), ConnectionPhase.disconnected);
  });

  test(
    'the reason on the status wins over a start that points at it',
    () async {
      vpn.emitEngineRefused(const SystemProxyRefused());
      await pumpEventQueue();
      expect(tell(const CoreRefusedStart()), isTrue);
      expect(cause(), const FailedConnect(SystemProxyRefused()));
    },
  );

  test('a lost tunnel is said until a session is up again', () async {
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();
    vpn.loseTunnel();
    await pumpEventQueue();
    expect(
      (cause()! as FailedConnect).failure.cause,
      FailedConnectCause.stoppedBySystem,
    );

    vpn.emit(VpnStatus.connecting);
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();
    expect(cause(), isNull);
  });

  test('a change the running session outlives is no cause', () async {
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();

    expect(tell(const SwitchFailed('A')), isFalse);
    expect(tell(const KillSwitchBlocksProxy()), isFalse);
    expect(cause(), isNull);
  });

  test('the kill switch is named for a proxy only where it is on', () {
    tell(const AlwaysOnRequiresTunnel());
    expect(cause(), const FailedConnect(AlwaysOnRequiresTunnel()));
    killSwitch.on = true;
    tell(const AlwaysOnRequiresTunnel());
    expect(cause(), const FailedConnect(KillSwitchBlocksProxy()));
  });

  test('a disconnect and another mode take the cause away', () async {
    container.listen(preferencesProvider, (_, _) {});
    await container.read(preferencesProvider.future);
    tell(const ProxyPortInUse(10808));
    await container
        .read(settingsRepositoryProvider)
        .setConnectionMode(ConnectionMode.proxy);
    await pumpEventQueue();
    expect(cause(), isNull);

    tell(const ProxyPortInUse(10808));
    await home().disconnect();
    await pumpEventQueue();
    expect(cause(), isNull);
  });

  test('another choice takes the cause away', () async {
    await home().addConfigs('vless://uuid@a.example.com:443#A');
    await home().selectServer((await db.select(db.servers).get()).single.id);
    tell(const NoEngineCarriesGroup());
    expect(cause(), isNotNull);

    await home().selectAllProviders();
    await pumpEventQueue();

    expect(
      container.read(homeControllerProvider).selection,
      const SelectedAllProviders(),
    );
    expect(cause(), isNull);
  });

  group('no network', () {
    test('is said over a session only once its link is down', () async {
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();
      network.leave();
      expect(cause(), isNull);

      vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: true));
      await pumpEventQueue();
      expect(cause(), isNull);

      vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: false));
      await pumpEventQueue();
      expect(cause(), const NoNetwork());
      expect(phase(), ConnectionPhase.connected);
    });

    test('outranks a server, and what the device forbids outranks it', () {
      const server = NoEngineCarriesGroup();
      tell(server);
      network.leave();
      expect(cause(), const NoNetwork());

      tell(const VpnPermissionDenied());
      expect(cause(), const FailedConnect(VpnPermissionDenied()));
    });

    test('leaves a start that is on its way its own word', () async {
      network.leave();
      vpn.emit(VpnStatus.connecting);
      await pumpEventQueue();
      expect(cause(), isNull);
    });

    test('lets a press start a session, which then waits', () async {
      await home().addConfigs('vless://uuid@a.example.com:443#A');
      await home().selectServer((await db.select(db.servers).get()).single.id);
      await home().disconnect();
      vpn.elevationAllowed.clear();
      network.leave();

      await home().connect();
      await pumpEventQueue();
      expect(vpn.elevationAllowed, hasLength(1));
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();
      vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: false));
      await pumpEventQueue();
      expect(phase(), ConnectionPhase.connected);
      expect(cause(), const NoNetwork());
    });

    test('makes no start again once one has failed', () async {
      await home().addConfigs('vless://uuid@a.example.com:443#A');
      await home().selectServer((await db.select(db.servers).get()).single.id);
      await home().disconnect();
      vpn
        ..elevationAllowed.clear()
        ..failure = const TunnelSetupFailed();
      network.leave();

      await home().connect();
      expect(phase(), ConnectionPhase.error);
      expect(cause(), const NoNetwork());
      network.arrive();
      await pumpEventQueue();
      expect(cause(), const FailedConnect(TunnelSetupFailed()));
      expect(vpn.elevationAllowed, hasLength(1));
    });
  });
}
