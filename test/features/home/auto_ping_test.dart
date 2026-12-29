// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/vpn_service.dart' show SwitchFailed;
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/link_lost.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show PingResult, VpnEngine;
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_device_network.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/geo_downloads.dart';
import '../../support/link_verdicts.dart';
import '../../support/results.dart';

class _Pinger extends FakeVpnService {
  _Pinger() : super(engines: {VpnEngine.xray, VpnEngine.mihomo});

  bool throwsOnPing = false;

  @override
  Stream<PingResult> measurePings(
    List<String> links, {
    required String probeUrl,
    VpnEngine? engine,
    bool checkCut = false,
  }) {
    if (throwsOnPing) {
      pingedLinks.add(links);
      throw StateError('ping refused');
    }
    return super.measurePings(
      links,
      probeUrl: probeUrl,
      engine: engine,
      checkCut: checkCut,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late ProviderContainer container;
  late _Pinger vpn;
  late HomeController home;
  late FakeAsync time;
  late List<SavedServer> servers;
  late FakeDeviceNetwork network;
  late SessionGeoFiles files;
  final now = DateTime.utc(2026, 12, 29);
  const asksDns =
      'vless://uuid@a.example.com:443?security=tls'
      '&ech=a.example.com%2Budp%3A%2F%2F192.0.2.1%3A53#A';

  void pass([int seconds = 0]) => time.elapse(Duration(seconds: seconds));
  void connect() {
    unawaited(home.connect());
    pass();
  }

  void scenario(
    String description,
    void Function() body, {
    int count = 51,
    Duration age = const Duration(hours: 7),
    bool holds = false,
    bool withRule = false,
    bool scoped = false,
    bool subscription = false,
  }) => test(description, () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    db = AppDatabase.inMemory();
    addTearDown(db.close);
    vpn = _Pinger()..reportsSteps = true;
    network = FakeDeviceNetwork();
    files = SessionGeoFiles(db);
    if (withRule) {
      await typeGeoAddresses(files.rules);
      const tag = 'category-ads-all';
      await holdGeoFile(db, typedGeositeUrl, GeoTagKind.site, [tag]);
      valueOf(
        await files.rules.addRule(
          groupId: await files.rules.defaultGroupId(),
          kind: RuleKind.geosite,
          value: tag,
          outcome: RuleOutcome.reject,
        ),
      );
    }
    final seed = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        appVersionProvider.overrideWithValue('0.0.0-test'),
      ],
    );
    await seed
        .read(configRepositoryProvider)
        .addConfigs(
          [
            if (holds) asksDns,
            for (var index = 0; index < count; index++)
              'vless://uuid@s$index.example.com:443#S$index',
          ].join('\n'),
        );
    seed.dispose();
    await db
        .update(db.servers)
        .write(
          ServersCompanion(
            alive: const Value(true),
            lastPingMs: const Value(20),
            lastPingAt: Value(now.subtract(age)),
          ),
        );
    servers = await db.select(db.servers).get();
    if (subscription || scoped) {
      final provider = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      final rows = db.update(db.servers);
      if (scoped) {
        rows.where((row) => row.id.equals(servers.last.id));
        final group = await files.rules.defaultGroupId();
        valueOf(
          await files.rules.addRule(
            groupId: group,
            kind: RuleKind.domain,
            value: 'blocked.example.org',
            outcome: RuleOutcome.reject,
          ),
        );
        valueOf(
          await files.rules.setGroupAppliesToServerGroups(group, {
            servers.first.providerId,
          }),
        );
      }
      await rows.write(ServersCompanion(providerId: Value(provider)));
      servers = await db.select(db.servers).get();
    }
    fakeAsync((async) {
      time = async;
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appVersionProvider.overrideWithValue('0.0.0-test'),
          vpnServiceProvider.overrideWithValue(vpn),
          deviceNetworkProvider.overrideWithValue(network),
          geoPipelineProvider.overrideWithValue(files),
          clockProvider.overrideWithValue(() => now.add(time.elapsed)),
          windowsKillSwitchProvider.overrideWithValue(
            WindowsKillSwitchState(on: holds, reported: true),
          ),
        ],
      );
      try {
        container.listen(linkLostProvider, (_, _) {});
        container.listen(silentPoolProvider, (_, _) {});
        home = container.read(homeControllerProvider.notifier);
        pass();
        unawaited(
          scoped
              ? home.selectAllProviders()
              : home.selectGroupAuto(
                ProviderGroupKey(servers.first.providerId),
              ),
        );
        pass();
        body();
      } finally {
        container.dispose();
        async.flushTimers();
      }
    });
  });

  void splitEngines(int xrayCount) {
    final xray =
        servers.take(xrayCount).map((server) => server.rawLink).toSet();
    vpn.verdictAnswer =
        (link, _) => linkVerdictResult(
          xray: xray.contains(link),
          mihomo: !xray.contains(link),
        );
  }

  void pinXray() {
    unawaited(
      container.read(settingsRepositoryProvider).setEngineMode(EngineMode.xray),
    );
    pass();
  }

  scenario(
    'six fresh answers suffice on a split list of six',
    () {
      splitEngines(4);
      connect();
      expect(vpn.pingedLinks, isEmpty);
      expect(vpn.connected, hasLength(4));
    },
    count: 6,
    age: Duration.zero,
  );

  scenario(
    'a link no engine carries cannot force a ping',
    () {
      unawaited(
        (db.update(db.servers)..where(
          (row) => row.id.equals(servers.last.id),
        )).write(const ServersCompanion(alive: Value(false))),
      );
      pass();
      vpn.verdictAnswer = (link, _) {
        final carried = link != servers.last.rawLink;
        return linkVerdictResult(xray: carried, mihomo: carried);
      };
      connect();
      expect(vpn.pingedLinks, isEmpty);
      expect(vpn.connected, hasLength(5));
    },
    count: 6,
    age: Duration.zero,
  );

  scenario(
    'one hand check leaves fifty servers on a settings change',
    () {
      splitEngines(51);
      connect();
      expect(vpn.connected, hasLength(50));
      pass(120);
      vpn.pingDelays = {servers.last.rawLink: 100};
      unawaited(home.measureServerPing(servers.last));
      pass(1);
      expect(vpn.pingedLinks.single, [servers.last.rawLink]);
      unawaited(home.reconnectForChange());
      pass(1);
      expect(vpn.replacements.single, hasLength(50));
    },
    count: 52,
    age: const Duration(hours: 5, minutes: 59),
  );

  scenario('one reply to the whole check can choose the other engine', () {
    splitEngines(51);
    vpn.pingDelays = {servers.last.rawLink: 100};
    vpn.unmeasuredLinks =
        servers.take(51).map((server) => server.rawLink).toSet();
    connect();
    pass(4);
    expect(vpn.connected!.single.rawLink, servers.last.rawLink);
  }, count: 52);

  scenario('a pin needs no ping when all its servers fit', () {
    splitEngines(4);
    pinXray();
    connect();
    expect(vpn.pingedLinks, isEmpty);
    expect(vpn.connected, hasLength(4));
  }, count: 6);

  scenario('a capped pinned pool asks only servers its engine carries', () {
    splitEngines(51);
    pinXray();
    connect();
    expect(
      vpn.pingedLinks.single,
      unorderedEquals(servers.take(51).map((server) => server.rawLink)),
    );
  }, count: 53);

  scenario(
    '5 h 59 skips the run until Disconnect leaves a silent link',
    () {
      connect();
      expect(vpn.connected, hasLength(50));
      expect(vpn.pingedLinks, isEmpty);
      vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: false));
      pass();
      unawaited(home.disconnect());
      pass();
      connect();
      expect(vpn.pingedLinks.single, hasLength(51));
    },
    age: const Duration(hours: 5, minutes: 59),
  );

  for (final cancel in [true, false]) {
    scenario(
      'Connect retries a ${cancel ? 'cancelled' : 'silent'} ping after link loss',
      () {
        connect();
        vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: false));
        pass();
        unawaited(home.disconnect());
        pass();
        vpn.holdPingRun = true;
        connect();
        expect(vpn.pingedLinks, hasLength(1));
        pass(cancel ? 1 : 8);
        unawaited(home.disconnect());
        pass(3);
        connect();
        expect(vpn.pingedLinks, hasLength(2));
        vpn.emitPing(index: 0, alive: true, delayMs: 900);
        pass(4);
        expect(vpn.connected!.first.rawLink, vpn.pingedLinks.last.first);
        unawaited(home.disconnect());
        pass();
        connect();
        expect(vpn.pingedLinks, hasLength(2));
      },
      age: Duration.zero,
    );
  }

  scenario(
    '6 h 01 asks all and starts after two seconds with a reply',
    () {
      vpn.holdPingRun = true;
      connect();
      expect(vpn.pingedLinks.single, hasLength(51));
      vpn.emitPing(index: 0, alive: true, delayMs: 900);
      pass(1);
      expect(vpn.connected, isNull);
      pass(1);
      expect(vpn.pingCancelCount, 1);
      time.elapse(home.pingCancelGrace);
      expect(vpn.connected!.first.rawLink, vpn.pingedLinks.single.first);
    },
    age: const Duration(hours: 6, minutes: 1),
  );

  scenario('fifty answers end the wait before two seconds', () {
    vpn.holdPingRun = true;
    connect();
    for (var index = 0; index < 50; index++) {
      vpn.emitPing(index: index, alive: true, delayMs: 20);
    }
    pass();
    expect(vpn.pingCancelCount, 1);
    pass(3);
    expect(vpn.connected, hasLength(50));
  });

  scenario('an unanswered Auto ping never shows failed rows', () {
    vpn.holdPingRun = true;
    connect();
    for (var index = 0; index < servers.length; index++) {
      vpn.emitPing(index: index, alive: false);
    }
    pass(1);
    expect(container.read(unstoredPingsProvider).isEmpty, isTrue);
    pass(7);
    expect(vpn.connected, hasLength(50));
  });

  scenario('six silent seconds leave the stored answers alone', () {
    vpn.holdPingRun = true;
    connect();
    expect(vpn.pingedLinks, hasLength(1));
    vpn.emitPing(index: 0, alive: false);
    pass(5);
    expect(vpn.connected, isNull);
    expect(vpn.pingCancelCount, 0);
    pass(1);
    expect(vpn.pingCancelCount, 1);
    time.elapse(home.pingCancelGrace);
    expect(vpn.connected, hasLength(50));
    List<SavedServer>? stored;
    unawaited(
      container.read(configRepositoryProvider).loadProviders().then((groups) {
        stored = groups.single.servers;
      }),
    );
    pass();
    expect(stored, unorderedEquals(servers));
  });

  scenario('a ping throwing during a switch leaves the tunnel up', () {
    unawaited(home.selectServer(servers.first.id));
    pass();
    connect();
    expect(vpn.pingedLinks, isEmpty);
    vpn.throwsOnPing = true;
    unawaited(home.selectGroupAuto(ProviderGroupKey(servers.first.providerId)));
    pass();
    expect(vpn.pingedLinks, hasLength(1));
    expect(vpn.disconnects, 0);
    expect(vpn.replacements.single, hasLength(50));
  });

  scenario('Disconnect cancels both the ping and the start', () {
    vpn.holdPingRun = true;
    connect();
    unawaited(home.disconnect());
    pass();
    expect(vpn.pingCancelCount, 1);
    pass(8);
    expect(vpn.connected, isNull);
  });

  scenario('Connect stops Ping all and takes its ten answers', () {
    vpn.holdPingRun = true;
    unawaited(home.measureEveryProviderPings());
    pass();
    for (var index = 41; index < 51; index++) {
      vpn.emitPing(index: index, alive: true, delayMs: 900);
    }
    pass();
    connect();
    expect(vpn.pingCancelCount, 1);
    expect(vpn.pingedLinks, hasLength(1));
    time.elapse(home.pingCancelGrace);
    expect(vpn.connected!.first.rawLink, vpn.pingedLinks.single[41]);
  });

  scenario('a whole pool needs no ping', () {
    connect();
    expect(vpn.connected, hasLength(50));
    expect(vpn.pingedLinks, isEmpty);
  }, count: 50);

  scenario('the Kill switch allows only harmless links and no cut check', () {
    connect();
    expect(vpn.pingedLinks.single, hasLength(51));
    expect(vpn.pingedLinks.single, isNot(contains(asksDns)));
    expect(vpn.pingedForCut, [false]);
  }, holds: true);

  void link(bool up) {
    vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: up));
    pass();
  }

  void silent() {
    connect();
    expect(vpn.connected, hasLength(50));
    expect(vpn.pingedLinks, isEmpty);
    vpn.holdPingRun = true;
    link(false);
    pass(9);
    expect(vpn.pingedLinks, isEmpty);
    pass(1);
    expect(vpn.pingedLinks.single, [servers.last.rawLink]);
  }

  void answer() {
    vpn.pingCancelHangs = true;
    vpn.emitPing(index: 0, alive: true, delayMs: 900);
    pass(2);
    time.elapse(home.pingCancelGrace);
    expect(vpn.pingCancelCount, 1);
  }

  scenario(
    'a reply from outside the silent pool moves the session once',
    () {
      silent();
      expect(vpn.replacements, isEmpty);
      answer();
      expect(vpn.connectsPrepared, 2);
      expect(vpn.replacements.single.first.rawLink, servers.last.rawLink);
      link(false);
      pass(299);
      expect(vpn.pingedLinks, hasLength(1));
      pass(1);
      expect(vpn.pingedLinks, hasLength(2));
    },
    age: Duration.zero,
  );

  scenario(
    'recovery follows the other engine despite recent answers',
    () {
      splitEngines(30);
      connect();
      expect(vpn.connected, hasLength(30));
      vpn.holdPingRun = true;
      link(false);
      pass(10);
      final others = servers.skip(30).map((server) => server.rawLink);
      expect(vpn.pingedLinks.single, unorderedEquals(others));
      for (var index = 0; index < 5; index++) {
        vpn.emitPing(index: index, alive: true, delayMs: 100);
      }
      pass(5);
      expect(
        vpn.replacements.single.map((server) => server.rawLink),
        unorderedEquals(others),
      );
    },
    count: 35,
    age: const Duration(hours: 1),
  );

  scenario('recovery yields to Ping all', () {
    connect();
    vpn.holdPingRun = true;
    unawaited(home.measureEveryProviderPings());
    pass();
    link(false);
    pass(12);
    expect(vpn.pingedLinks.single, hasLength(51));
    expect(vpn.pingCancelCount, 0);
    vpn.endPingRun();
    pass();
  }, age: Duration.zero);

  scenario(
    'recovery cannot drop a group scoped to the first provider',
    () {
      silent();
      expect(vpn.groups.expand((group) => group.rules), isNotEmpty);
      answer();
      expect(vpn.replacements, isEmpty);
      expect(vpn.disconnects, 0);
    },
    age: Duration.zero,
    scoped: true,
  );

  scenario(
    'a new subscription pool can keep the same routing digest',
    () {
      silent();
      answer();
      expect(vpn.replacements.single.first.rawLink, servers.last.rawLink);
      expect(vpn.inPlace, isEmpty);
    },
    age: Duration.zero,
    subscription: true,
  );

  scenario('a refused recovery keeps the proxy running', () {
    unawaited(
      container
          .read(settingsRepositoryProvider)
          .setConnectionMode(ConnectionMode.proxy),
    );
    pass();
    silent();
    expect(container.read(activeConnectionProvider).proxy, isNotNull);
    vpn.swapFailure = const SwitchFailed();
    answer();
    expect(vpn.connectsPrepared, 2);
    expect(vpn.disconnects, 0);
    expect(container.read(activeConnectionProvider).confirmed, isTrue);
  }, age: Duration.zero);

  for (final offline in [true, false]) {
    scenario(
      'recovery stops at handover when the ${offline ? 'network' : 'session'} is gone',
      () {
        silent();
        final gate = vpn.startStandsGate = Completer<void>();
        answer();
        expect(vpn.connectsPrepared, 2);
        if (offline) {
          network.leave();
        } else {
          vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.disconnected);
        }
        pass();
        gate.complete();
        pass();
        expect(vpn.connected!.first.rawLink, servers.first.rawLink);
        expect(vpn.replacements, isEmpty);
        expect(vpn.disconnects, 0);
      },
      age: Duration.zero,
    );
  }

  scenario('Disconnect stops the recovery ping and its retries', () {
    silent();
    vpn.emitPing(index: 0, alive: true, delayMs: 900);
    pass();
    unawaited(home.disconnect());
    pass(400);
    expect(vpn.pingCancelCount, 1);
    expect(vpn.replacements, isEmpty);
    expect(vpn.pingedLinks, hasLength(1));
    expect(vpn.disconnects, 1);
    expect(vpn.connectsPrepared, 1);
  }, age: Duration.zero);

  scenario(
    'a pinned engine skips incompatible servers during recovery',
    () {
      splitEngines(50);
      pinXray();
      connect();
      expect(vpn.connected, hasLength(50));
      link(false);
      pass(10);
      expect(vpn.pingedLinks, isEmpty);
    },
    age: Duration.zero,
  );

  scenario('the link recovers during the ping and the session stays', () {
    silent();
    vpn.emitPing(index: 0, alive: true, delayMs: 900);
    pass();
    link(true);
    pass(30);
    expect(vpn.pingCancelCount, 1);
    expect(vpn.replacements, isEmpty);
  }, age: Duration.zero);

  scenario(
    'thirty silent seconds keep the session and wait five minutes',
    () {
      silent();
      vpn.pingCancelHangs = true;
      pass(29);
      expect(vpn.pingCancelCount, 0);
      pass(1);
      expect(vpn.pingCancelCount, 1);
      expect(vpn.replacements, isEmpty);
      time.elapse(home.pingCancelGrace);
      pass(299);
      expect(vpn.pingedLinks, hasLength(1));
      pass(1);
      expect(vpn.pingedLinks, hasLength(2));
      network.leave();
      pass(310);
      expect(vpn.pingedLinks, hasLength(2));
      network.arrive();
      pass(9);
      expect(vpn.pingedLinks, hasLength(2));
      pass(1);
      expect(vpn.pingedLinks, hasLength(3));
    },
    age: Duration.zero,
  );

  scenario(
    'a reply cannot cost a rule whose geo file went missing',
    () {
      silent();
      expect(vpn.groups.expand((group) => group.rules), isNotEmpty);
      files.withoutBytes.add(typedGeositeUrl);
      answer();
      expect(vpn.replacements, isEmpty);
      expect(vpn.disconnects, 0);
      expect(vpn.connected!.first.rawLink, servers.first.rawLink);
    },
    age: Duration.zero,
    withRule: true,
  );

  scenario('a pick cancels recovery before another server answers', () {
    silent();
    unawaited(home.selectServer(servers[1].id));
    pass(31);
    expect(vpn.pingCancelCount, 1);
    expect(vpn.replacements.single.single.rawLink, servers[1].rawLink);
  }, age: Duration.zero);

  scenario(
    'a link back during preparation cancels the replacement',
    () {
      silent();
      final gate = files.buildGate = Completer<void>();
      answer();
      link(true);
      gate.complete();
      pass(1);
      expect(vpn.replacements, isEmpty);
      expect(vpn.disconnects, 0);
    },
    age: Duration.zero,
    withRule: true,
  );

  scenario(
    'ten replacements for fifty withdrawn servers are found',
    () {
      connect();
      final configs = container.read(configRepositoryProvider);
      final replacement = parseConfigBlob(
        [
          for (var index = 0; index < 10; index++)
            'vless://uuid@new$index.example.com:443#New$index',
        ].join('\n'),
      );
      unawaited(
        configs.refreshServers(
          servers.first.providerId,
          replacement.servers,
          isConnected: (_) => true,
        ),
      );
      pass();
      vpn.holdPingRun = true;
      link(false);
      pass(10);
      expect(vpn.pingedLinks.single, hasLength(10));
      answer();
      expect(vpn.replacements.single, hasLength(10));
      expect(vpn.connected!.first.name, startsWith('New'));
    },
    count: 50,
    age: Duration.zero,
  );
}
