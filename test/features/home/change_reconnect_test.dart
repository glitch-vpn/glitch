// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/engine_support.dart' show EngineMode;
import 'package:glitch/data/vpn/service_resume.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_device_network.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/geo_downloads.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';
import '../../support/seed_servers.dart';

class _Host implements HeldRoutingHost {
  final failures = <ConnectFailure>[];

  @override
  bool handAtWork = false;

  @override
  void report(ConnectFailure failure) => failures.add(failure);
}

// A change made while connected, from the write to the session that runs it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const rest = Duration(milliseconds: 60);

  late AppDatabase db;
  late FakeVpnService vpn;
  late SessionGeoFiles files;
  late FakeDeviceNetwork network;
  late ProviderContainer container;
  late HomeController home;
  late _Host host;
  late int subscription;
  late SavedServer theirs;
  late SavedServer own;

  SettingsRepository settings() => container.read(settingsRepositoryProvider);

  Future<void> launch() async {
    container = makeContainer(
      db,
      overrides: [
        ...files.dataOverrides,
        vpnServiceProvider.overrideWithValue(vpn),
        deviceNetworkProvider.overrideWithValue(network),
        changesRestProvider.overrideWithValue(rest),
        routingReconnectProvider.overrideWith(reconnectHome),
        unattendedConnectProvider.overrideWith(connectHomeUnattended),
      ],
    );
    home = container.read(homeControllerProvider.notifier);
    await home.selectionRestored;
    host = _Host();
    container.read(heldRoutingChangeProvider.notifier).attach(host);
    await pumpEventQueue();
  }

  Future<void> settle() async {
    await Future<void>.delayed(rest * 2);
    await pumpEventQueue();
  }

  Future<void> connect(SavedServer server) async {
    await home.selectServer(server.id);
    valueOf(await home.connect());
    await settle();
    expect(vpn.replacements, isEmpty);
  }

  Future<void> block(String site) async => valueOf(
    await files.rules.addRule(
      groupId: await files.rules.defaultGroupId(),
      kind: RuleKind.domain,
      value: site,
      outcome: RuleOutcome.reject,
    ),
  );

  ChangeStanding standing() => container.read(heldRoutingChangeProvider);

  /// What Home gives as the reason there is no VPN.
  ConnectFailure? failedConnect() => switch (container.read(
    connectCauseProvider,
  )) {
    FailedConnect(:final failure) => failure,
    NoNetwork() || null => null,
  };

  Iterable<String> sentRules() =>
      vpn.groups.expand((group) => group.rules).map((rule) => rule.value);

  setUp(() async {
    db = AppDatabase.inMemory();
    addTearDown(db.close);
    vpn = FakeVpnService()..reportsSteps = true;
    network = FakeDeviceNetwork();
    files = SessionGeoFiles(db);
    subscription = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'theirs',
            kind: ProviderKind.subscription,
          ),
        );
    theirs = (await seedServers(db, subscription, [('a', null)])).single;
    await launch();
    await home.addConfigs('vless://uuid@own.example.com:443?security=tls#Own');
    own = (await db.select(db.servers).get()).last;
  });

  test('a rule is in force once the store has rested, with nothing '
      'told', () async {
    await connect(theirs);

    await block('example.org');
    container.read(heldRoutingChangeProvider.notifier).handLifted();
    await pumpEventQueue();
    expect(vpn.replacements, isEmpty);
    expect(standing(), ChangeStanding.pending);
    await settle();

    expect(vpn.replacements, hasLength(1));
    expect(sentRules(), ['example.org']);
    expect(standing(), ChangeStanding.inForce);
    expect(vpn.disconnects, 0);
    expect(host.failures, isEmpty);
    await settle();
    expect(vpn.replacements, hasLength(1));
  });

  final changes = <String, Future<Result<void, RepositoryFailure>> Function()>{
    'DNS': () => settings().setStandardDns(StandardDns.quad9),
    'the routing mode': () => settings().setCatchAll(CatchAll.directAll),
    'the engine': () => settings().setEngineMode(EngineMode.mihomo),
    'Disable IPv6': () => settings().setDisableIpv6(true),
    'Disable UDP': () => settings().setDisableUdp(true),
    'the TLS fingerprint': () => settings().setTlsFingerprint('firefox'),
    'the ping address':
        () => settings().setProbeAddress('https://probe.example/204'),
    'the provider\'s own fingerprint':
        () => container
            .read(configRepositoryProvider)
            .setFingerprint(subscription, 'firefox'),
  };
  for (final MapEntry(key: name, value: change) in changes.entries) {
    test('$name is in force by itself', () async {
      await connect(theirs);

      valueOf(await change());
      await settle();

      expect(vpn.replacements, hasLength(1));
      expect(host.failures, isEmpty);
    });
  }

  test('a change made with no network waits for one', () async {
    await connect(theirs);
    network.leave();

    await block('example.org');
    await settle();
    expect(vpn.replacements, isEmpty);
    expect(standing(), ChangeStanding.pending);

    network.arrive();
    await settle();
    expect(vpn.replacements, hasLength(1));
    expect(sentRules(), ['example.org']);
  });

  test('several changes cost one reconnect', () async {
    await connect(theirs);

    await block('one.example.org');
    await Future<void>.delayed(rest ~/ 3);
    await block('two.example.org');
    await Future<void>.delayed(rest ~/ 3);
    valueOf(await settings().setStandardDns(StandardDns.quad9));
    await settle();

    expect(vpn.replacements, hasLength(1));
    expect(sentRules(), hasLength(2));
  });

  test('a change taken back costs none', () async {
    await connect(theirs);

    valueOf(await settings().setStandardDns(StandardDns.quad9));
    await pumpEventQueue();
    valueOf(await settings().setStandardDns(StandardDns.automatic));
    await settle();

    expect(vpn.replacements, isEmpty);
  });

  test('the ticks of an open list wait for it to close, and cost one '
      'reconnect', () async {
    await connect(theirs);
    host.handAtWork = true;

    await block('one.example.org');
    await settle();
    await block('two.example.org');
    await settle();
    expect(vpn.replacements, isEmpty);

    host.handAtWork = false;
    container.read(heldRoutingChangeProvider.notifier).handLifted();
    await pumpEventQueue();

    expect(vpn.replacements, hasLength(1));
    expect(sentRules(), hasLength(2));
  });

  test('a change is taken up at once when the app is left', () async {
    await connect(theirs);

    await block('example.org');
    container.read(heldRoutingChangeProvider.notifier).appLeft();
    await pumpEventQueue();

    expect(vpn.replacements, hasLength(1));
  });

  test('a change the app closed over is taken up when it is opened '
      'again', () async {
    await connect(theirs);
    await block('example.org');
    await container.read(activeConnectionProvider).recorded;
    container.dispose();

    await launch();
    await settle();

    expect(vpn.replacements, hasLength(1));
    expect(sentRules(), ['example.org']);
  });

  test('an own server\'s new config is taken up, on the session it '
      'runs', () async {
    await connect(own);

    valueOf(
      await container
          .read(configRepositoryProvider)
          .replaceServerConfig(
            own.id,
            'vless://uuid@moved.example.com:443?security=tls#Own',
          ),
    );
    await settle();

    expect(vpn.replacements.single.single.host, 'moved.example.com');
  });

  test('an own server\'s new config costs nothing on another '
      'server', () async {
    await connect(theirs);

    valueOf(
      await container
          .read(configRepositoryProvider)
          .replaceServerConfig(
            own.id,
            'vless://uuid@moved.example.com:443?security=tls#Own',
          ),
    );
    await settle();

    expect(vpn.replacements, isEmpty);
  });

  test('an update of the subscription that brings other rules is taken '
      'up', () async {
    await connect(theirs);

    valueOf(
      await files.rules.replaceProviderGroup(
        subscription,
        const RuleGroupContent(
          rules: [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'theirs.example.org',
              outcome: RuleOutcome.direct,
            ),
          ],
        ),
      ),
    );
    await settle();

    expect(vpn.replacements, hasLength(1));
    expect(sentRules(), ['theirs.example.org']);
  });

  test('an update that brings the same rules and another link leaves the '
      'session alone', () async {
    const content = RuleGroupContent(
      rules: [
        RuleSpec(
          kind: RuleKind.domain,
          value: 'theirs.example.org',
          outcome: RuleOutcome.direct,
        ),
      ],
    );
    valueOf(await files.rules.replaceProviderGroup(subscription, content));
    await connect(theirs);

    valueOf(await files.rules.replaceProviderGroup(subscription, content));
    await (db.update(db.servers)..where(
      (row) => row.id.equals(theirs.id),
    )).write(const ServersCompanion(rawLink: Value('vless://u@n.example:1')));
    await settle();

    expect(vpn.replacements, isEmpty);
  });

  test('a balancer strategy costs nothing on one server, and one reconnect on '
      'Auto', () async {
    await connect(theirs);
    valueOf(await settings().setXrayBalancerStrategy('random'));
    await settle();
    expect(vpn.replacements, isEmpty);

    valueOf(await home.selectAllProviders());
    await settle();
    final moved = vpn.replacements.length;
    valueOf(await settings().setXrayBalancerStrategy(null));
    await settle();

    expect(vpn.replacements, hasLength(moved + 1));
  });

  test('a session as a proxy takes a rule up too', () async {
    valueOf(await settings().setConnectionMode(ConnectionMode.proxy));
    await connect(theirs);

    await block('example.org');
    await settle();

    expect(vpn.replacements, hasLength(1));
    expect(container.read(activeConnectionProvider).proxy, isNotNull);
    expect(host.failures, isEmpty);
  });

  group('a proxy', () {
    setUp(() async {
      valueOf(await settings().setConnectionMode(ConnectionMode.proxy));
      valueOf(await settings().setProxyAuth(false));
      await connect(theirs);
    });

    for (final (name, change) in [
      ('a login turned on', () => settings().setProxyAuth(true)),
      ('another port', () => settings().setProxyPort(15808)),
    ]) {
      test('takes up $name, after the app died over the panel too', () async {
        host.handAtWork = true;
        valueOf(await change());
        await settle();
        expect(vpn.replacements, isEmpty);
        await container.read(activeConnectionProvider).recorded;
        container.dispose();

        await launch();
        await settle();

        expect(vpn.replacements, hasLength(1));
        final stored = (await settings().read()).proxy;
        expect(vpn.preferences?.proxy, stored);
        expect(standing(), ChangeStanding.inForce);
      });

      test('that cannot take up $name ends as a failed connect does', () async {
        vpn.refusalBeforeHandover = const RuleUnbuildable(1);

        valueOf(await change());
        final entered = (await settings().read()).proxy;
        await settle();
        await settle();

        expect((await settings().read()).proxy, entered);
        expect(failedConnect(), const RuleUnbuildable(1));
        expect(vpn.disconnects, 1);
        expect(container.read(activeConnectionProvider).proxy, isNull);
        expect(host.failures, hasLength(1));
        expect(standing(), ChangeStanding.inForce);
      });

      test('that the plugin refuses $name ends and says so', () async {
        vpn.replaceRefused = true;

        valueOf(await change());
        await settle();

        expect(vpn.disconnects, 1);
        expect(host.failures.single, isA<TunnelSetupFailed>());
        expect(failedConnect(), isA<TunnelSetupFailed>());
      });
    }

    test('is not started anew for a login it does not ask for', () async {
      valueOf(await settings().setProxyCredentials(password: 'another'));
      await settle();

      expect(vpn.replacements, isEmpty);
    });
  });

  test('a tunnel is not started anew for a proxy\'s settings', () async {
    await connect(theirs);

    valueOf(await settings().setProxyPort(15808));
    await settle();

    expect(vpn.replacements, isEmpty);
  });

  test('Auto with one server is not started anew for a strategy', () async {
    await db.delete(db.servers).delete(own);
    valueOf(await home.selectAllProviders());
    valueOf(await home.connect());
    await settle();

    valueOf(await settings().setXrayBalancerStrategy('random'));
    await settle();

    expect(vpn.replacements, isEmpty);
  });

  test('a strategy of the other engine costs nothing on Auto', () async {
    valueOf(await home.selectAllProviders());
    valueOf(await home.connect());
    await settle();

    valueOf(await settings().setMihomoBalancerStrategy('round-robin'));
    await settle();
    expect(vpn.replacements, isEmpty);

    valueOf(await settings().setXrayBalancerStrategy('random'));
    await settle();
    expect(vpn.replacements, hasLength(1));
  });

  test('nothing is started with no session', () async {
    await block('example.org');
    await settle();

    expect(vpn.connected, isNull);
  });

  test('a change made during a change of server goes with a second '
      'reconnect', () async {
    await connect(theirs);
    final gate = vpn.connectGate = Completer();
    final picked = home.selectServer(own.id);
    await pumpEventQueue();
    await block('example.org');
    await settle();
    vpn.connectGate = null;
    gate.complete();
    valueOf(await picked);
    await settle();

    expect(sentRules(), ['example.org']);
    expect(
      container.read(activeConnectionProvider).selection,
      SelectedServer(own.id),
    );
    expect(host.failures, isEmpty);
  });

  test('a tunnel Windows takes away while the core refuses the change is '
      'brought back with it', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    container
      ..invalidate(serviceResumeProvider)
      ..listen(standingConnectFailureProvider, (_, _) {});
    await connect(theirs);
    vpn
      ..replaceRefused = true
      ..refusalGate = Completer();
    await block('example.org');
    await settle();
    expect(standing(), ChangeStanding.pending);

    vpn.loseTunnel();
    await pumpEventQueue();
    vpn
      ..replaceRefused = false
      ..refusalGate!.complete();
    await settle();

    expect(vpn.status.status, VpnStatus.connected);
    expect(sentRules(), ['example.org']);
    expect(standing(), ChangeStanding.inForce);
    expect(host.failures, isEmpty);
    expect(container.read(standingConnectFailureProvider), isNull);
  });

  group('a new session that does not come up', () {
    Future<void> expectStands(int asked) async {
      expect(vpn.status.status, VpnStatus.connected);
      expect(vpn.disconnects, 0);
      final active = container.read(activeConnectionProvider);
      expect(active.confirmed, isTrue);
      expect(active.handedOver, [theirs.id]);
      expect(host.failures, hasLength(1));
      container.read(heldRoutingChangeProvider.notifier).handLifted();
      await settle();
      expect(host.failures, hasLength(1), reason: 'told and tried once');
      expect(vpn.connectsPrepared, asked);
    }

    test('leaves the one before it, which is named', () async {
      await connect(theirs);
      vpn.swapFailure = const SwitchFailed();
      final asked = vpn.connectsPrepared;

      await block('example.org');
      await settle();

      await expectStands(asked + 1);
      expect((host.failures.single as SwitchFailed).server, 'a');
      expect(standing(), ChangeStanding.refused);
    });

    test('refused by the plugin before it began is told too', () async {
      await connect(theirs);
      vpn.replaceRefused = true;
      final asked = vpn.connectsPrepared;

      await block('example.org');
      await settle();

      await expectStands(asked + 1);
      expect((host.failures.single as SwitchFailed).server, 'a');
    });

    test('that the core answers for late, going back to the one before it, is '
        'not tried again, nor by the next launch', () async {
      await connect(theirs);
      vpn.swapFailure = const SwitchUnconfirmed(requestId: 'late');
      final asked = vpn.connectsPrepared;
      await block('example.org');
      await settle();
      expect(host.failures, hasLength(1));
      expect(standing(), ChangeStanding.refused);

      vpn.emitSwitchFailure(VpnSessionChangeReason.start, id: 'late');
      await settle();

      expect(container.read(activeConnectionProvider).handedOver, [theirs.id]);
      await expectStands(asked + 1);
      expect(standing(), ChangeStanding.refused);

      await container.read(activeConnectionProvider).recorded;
      container.dispose();
      await launch();
      await settle();
      expect(vpn.connectsPrepared, asked + 1);
    });

    test('that the core never answers for is not tried again, and another '
        'change is', () async {
      await connect(theirs);
      vpn.swapFailure = const SwitchUnconfirmed();
      final asked = vpn.connectsPrepared;
      await block('example.org');
      await settle();
      container.read(heldRoutingChangeProvider.notifier).handLifted();
      await settle();
      expect(vpn.connectsPrepared, asked + 1);
      expect(standing(), ChangeStanding.refused);

      vpn.swapFailure = null;
      await block('two.example.org');
      await settle();
      expect(vpn.connectsPrepared, asked + 2);
      expect(standing(), ChangeStanding.inForce);
    });

    test('after the old one stopped leaves none, and is not tried '
        'again', () async {
      await connect(theirs);
      vpn.swapFailure = const SwitchSessionEnded();

      await block('example.org');
      await settle();
      await settle();

      expect(vpn.status.status, VpnStatus.error);
      expect(failedConnect(), const SwitchSessionEnded());
      expect(container.read(activeConnectionProvider).confirmed, isFalse);
      expect(vpn.connectsPrepared, 2);
      expect(standing(), ChangeStanding.inForce);
    });

    test('in the chosen mode leaves the one before it, and the settings are '
        'known not to be in force', () async {
      await connect(theirs);
      vpn.swapFailure = const SwitchFailed();
      final asked = vpn.connectsPrepared;

      valueOf(await settings().setConnectionMode(ConnectionMode.proxy));
      expect(await home.reconnect(), isA<Err<void, ConnectFailure>>());
      await settle();

      expect(vpn.status.status, VpnStatus.connected);
      expect(vpn.disconnects, 0);
      expect(vpn.connectsPrepared, asked + 1, reason: 'tried once');
      expect((await settings().read()).connectionMode, ConnectionMode.proxy);
      expect(standing(), ChangeStanding.refused);
    });

    test('accepted and then lost is not started again', () async {
      await connect(theirs);
      await block('example.org');
      await settle();
      final asked = vpn.connectsPrepared;

      vpn.emit(VpnStatus.error);
      await settle();
      await block('two.example.org');
      await settle();

      expect(vpn.connectsPrepared, asked);
      expect(container.read(activeConnectionProvider).confirmed, isFalse);
      expect(standing(), ChangeStanding.inForce);
    });

    test('is not tried again by the next launch', () async {
      await connect(theirs);
      vpn.swapFailure = const SwitchFailed();
      await block('example.org');
      await settle();
      final asked = vpn.connectsPrepared;
      await container.read(activeConnectionProvider).recorded;
      container.dispose();

      await launch();
      await settle();

      expect(vpn.connectsPrepared, asked);
      expect(host.failures, isEmpty);
      expect(standing(), ChangeStanding.refused);
    });

    test('is tried again where one of two changes is taken back and made once '
        'more within the rest', () async {
      await connect(theirs);
      vpn.swapFailure = const SwitchFailed();
      await block('example.org');
      valueOf(await settings().setDisableUdp(true));
      await settle();
      final asked = vpn.connectsPrepared;
      vpn.swapFailure = null;

      valueOf(await settings().setDisableUdp(false));
      await pumpEventQueue();
      valueOf(await settings().setDisableUdp(true));
      await settle();

      expect(vpn.connectsPrepared, asked + 1);
      expect(standing(), ChangeStanding.inForce);
    });

    test('for a passing reason is tried once more, and then by the next '
        'launch', () async {
      await connect(theirs);
      vpn.refusalBeforeHandover = const LinkCheckFailed();
      final asked = vpn.connectsPrepared;
      await block('example.org');
      await settle();
      container.read(heldRoutingChangeProvider.notifier).handLifted();
      await settle();
      expect(vpn.connectsPrepared, asked + 2);
      expect(host.failures, hasLength(1));
      vpn.refusalBeforeHandover = null;
      await container.read(activeConnectionProvider).recorded;
      container.dispose();

      await launch();
      await settle();

      expect(vpn.connectsPrepared, asked + 3);
      expect(standing(), ChangeStanding.inForce);
    });

    test('for a passing reason and then does is told to nobody', () async {
      await connect(theirs);
      vpn.refusalBeforeHandover = const LinkCheckFailed();
      await block('example.org');
      container.read(heldRoutingChangeProvider.notifier).appLeft();
      await pumpEventQueue();
      expect(standing(), ChangeStanding.pending);
      vpn.refusalBeforeHandover = null;
      await settle();

      expect(sentRules(), ['example.org']);
      expect(standing(), ChangeStanding.inForce);
      expect(host.failures, isEmpty);
    });

    test('since the network went is tried at each return of it, however '
        'often', () async {
      await connect(theirs);
      vpn
        ..swapFailure = const SwitchFailed()
        ..refusalGate = Completer<void>();
      final asked = vpn.connectsPrepared;
      await block('example.org');
      await settle();
      for (final drop in [1, 2, 3, 4, 5]) {
        network.leave();
        vpn.refusalGate!.complete();
        await settle();
        expect(vpn.connectsPrepared, asked + drop);
        expect(standing(), ChangeStanding.pending);
        expect(host.failures, isEmpty);

        vpn.refusalGate = Completer<void>();
        network.arrive();
        await settle();
      }
      expect(vpn.connectsPrepared, asked + 6);
      vpn.refusalGate!.complete();
      await settle();
      await settle();
      expect(vpn.connectsPrepared, asked + 6, reason: 'no network was missed');
      expect(standing(), ChangeStanding.refused);
      expect(host.failures, hasLength(1));
    });

    test('since the network was away for a moment only is tried '
        'again', () async {
      await connect(theirs);
      vpn
        ..swapFailure = const SwitchFailed()
        ..refusalGate = Completer<void>();
      final asked = vpn.connectsPrepared;
      await block('example.org');
      await settle();
      network
        ..leave()
        ..arrive();
      vpn.refusalGate!.complete();
      await pumpEventQueue();
      vpn.swapFailure = null;
      await settle();

      expect(vpn.connectsPrepared, asked + 2);
      expect(sentRules(), ['example.org']);
      expect(standing(), ChangeStanding.inForce);
    });

    test('is tried again where the change is made once more', () async {
      await connect(theirs);
      vpn.swapFailure = const SwitchFailed();
      valueOf(await settings().setStandardDns(StandardDns.quad9));
      await settle();
      valueOf(await settings().setStandardDns(StandardDns.automatic));
      await settle();
      expect(standing(), ChangeStanding.inForce);
      vpn.swapFailure = null;

      valueOf(await settings().setStandardDns(StandardDns.quad9));
      await settle();

      expect(vpn.replacements, hasLength(1));
      expect(standing(), ChangeStanding.inForce);
    });

    for (final refusal in const [
      NoEngineCarriesGroup(),
      LinkCheckFailed(),
      RouteTargetsNotInBuild(),
      RuleUnbuildable(1),
    ]) {
      test('for $refusal leaves the one before it', () async {
        await connect(theirs);
        vpn.refusalBeforeHandover = refusal;
        final asked = vpn.connectsPrepared;

        await block('example.org');
        await settle();
        await settle();

        await expectStands(asked + (refusal is LinkCheckFailed ? 2 : 1));
        expect(host.failures.single, refusal);
      });
    }

    test('is tried again with the next change', () async {
      await connect(theirs);
      vpn.swapFailure = const SwitchFailed();
      await block('example.org');
      await settle();
      vpn.swapFailure = null;

      await block('two.example.org');
      await settle();

      expect(sentRules(), hasLength(2));
      expect(host.failures, hasLength(1));
    });
  });
}
