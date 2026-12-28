// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/windows_tray.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/ping_runs.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/check_addresses.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/net/background_download_gate.dart';
import 'package:glitch/data/net/subscription_client.dart' show FetchResponse;
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/net/response_policy.dart'
    show
        FetchFailureKind,
        TransportFailed,
        TransportFailure,
        firstFetchDefaultWait,
        firstFetchRetries;
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/carried_servers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/vpn/engine_support.dart' show EngineMode;
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/session_routing.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/session_geo.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/no_servers_step.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show LinkCheckCode, VpnEngine, VpnSessionKind, VpnSessionMark;
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/fixtures.dart';
import '../../support/gated_settings.dart';
import '../../support/link_verdicts.dart';
import '../../support/provider_container.dart';
import '../../support/routing_fixtures.dart';
import '../../support/results.dart';

/// The read path raises its typed failure rather than returning one, which is
/// the shape a store that will not answer reaches the notifier in.
class _UnreadableConfigs extends ConfigRepository {
  _UnreadableConfigs(super.db, super.active);

  @override
  Future<ProviderWithServers?> loadProvider(int providerId) async =>
      throw const StoreUnreadable();

  @override
  Future<List<ProviderWithServers>> loadProviders() async =>
      throw const StoreUnreadable();
}

class _RefusesStamps extends ConfigRepository {
  _RefusesStamps(super.db, super.active);

  @override
  Future<Result<void, RepositoryFailure>> markSelectionUsed(
    ServerSelection selection,
  ) async => const Err(StoreUnavailable(StoreUnwritable()));
}

class _PingWrites extends ConfigRepository {
  _PingWrites(super.db, super.active, this.batches);

  final List<List<int>> batches;

  @override
  Future<Result<void, RepositoryFailure>> savePings(
    Iterable<ServerPing> pings,
  ) async {
    batches.add([for (final ping in pings) ping.serverId]);
    return super.savePings(pings);
  }
}

/// The store refuses the run's write.
class _RefusesPings extends ConfigRepository {
  _RefusesPings(super.db, super.active);

  @override
  Future<Result<void, RepositoryFailure>> savePings(
    Iterable<ServerPing> pings,
  ) async => const Err(StoreUnavailable(StoreUnwritable()));
}

/// The store throws while writing the run.
class _ThrowsPings extends ConfigRepository {
  _ThrowsPings(super.db, super.active);

  @override
  Future<Result<void, RepositoryFailure>> savePings(
    Iterable<ServerPing> pings,
  ) async => throw StateError('disk');
}

/// Writes the run, then clears every stored ping before the caller returns,
/// so the emission the badge sees does not carry the run's numbers.
class _ClearsPing extends ConfigRepository {
  _ClearsPing(super.db, super.active) : _database = db;

  final AppDatabase _database;

  @override
  Future<Result<void, RepositoryFailure>> savePings(
    Iterable<ServerPing> pings,
  ) async {
    final result = await super.savePings(pings);
    await _database
        .update(_database.servers)
        .write(
          const ServersCompanion(lastPingMs: Value(null), alive: Value(null)),
        );
    return result;
  }
}

enum _PingStore { writes, refuses, throwsOnWrite, clears }

class _UnwritableSettings extends SettingsRepository {
  _UnwritableSettings(super.db);

  @override
  Future<ServerSelection?> readSelection() async =>
      throw const StoreUnreadable();

  @override
  Future<Result<void, RepositoryFailure>> setSelection(
    ServerSelection? selection,
  ) async => const Err(StoreUnavailable(StoreUnwritable()));
}

class _RefusesSelectionWrite extends SettingsRepository {
  _RefusesSelectionWrite(super.db);

  ServerSelection? refused;

  @override
  Future<Result<void, RepositoryFailure>> setSelection(
    ServerSelection? selection,
  ) async {
    if (refused != null && selection == refused) {
      return const Err(StoreUnavailable(StoreUnwritable()));
    }
    return super.setSelection(selection);
  }
}

class _RefusesConnectedClear extends SettingsRepository {
  _RefusesConnectedClear(super.db);

  var refuseClear = false;
  Completer<void>? clearStarted;
  Future<void>? clearGate;
  Future<void>? selectionGate;

  @override
  Future<Result<void, RepositoryFailure>> setSelection(
    ServerSelection? selection,
  ) async {
    await selectionGate;
    return super.setSelection(selection);
  }

  @override
  Future<Result<void, RepositoryFailure>> setConnectedServerIds(
    List<int>? serverIds, {
    ServerSelection? selection,
    SessionProxy? proxy,
    SessionRouting? routing,
    VpnSessionMark? mark,
  }) async {
    if (serverIds == null) {
      clearStarted?.complete();
      clearStarted = null;
      await clearGate;
      if (refuseClear) return const Err(StoreUnavailable(StoreUnwritable()));
    }
    return super.setConnectedServerIds(
      serverIds,
      selection: selection,
      proxy: proxy,
      routing: routing,
      mark: mark,
    );
  }
}

/// A store whose first read of the selection fails, as one that is still
/// opening does.
class _FailsFirstSelectionRead extends SettingsRepository {
  _FailsFirstSelectionRead(super.db);

  var _reads = 0;

  @override
  Future<ServerSelection?> readSelection() async {
    if (_reads++ == 0) throw const StoreUnreadable();
    return super.readSelection();
  }
}

class _GatedSessionWrite extends GatedPreferenceRead {
  _GatedSessionWrite(super.db);

  Future<void>? nextSessionWrite;

  @override
  Future<Result<void, RepositoryFailure>> setConnectedServerIds(
    List<int>? serverIds, {
    ServerSelection? selection,
    SessionProxy? proxy,
    SessionRouting? routing,
    VpnSessionMark? mark,
  }) async {
    final gate = nextSessionWrite;
    nextSessionWrite = null;
    if (gate != null) await gate;
    return super.setConnectedServerIds(
      serverIds,
      selection: selection,
      proxy: proxy,
      routing: routing,
      mark: mark,
    );
  }
}

/// A geo pipeline that answers `buildAssets` with a fixed result and records
/// nothing else, so a connect can be driven past geo preparation without the
/// fetch, blob store and slice the real one needs.
class _FakeGeoPipeline implements GeoPipeline {
  _FakeGeoPipeline(this.result, {this.gate});

  Result<GeoAssets, GeoPipelineFailure> result;

  /// Holds the build open until it completes.
  final Completer<void>? gate;

  @override
  Future<Result<GeoAssets, GeoPipelineFailure>> buildAssets({
    List<GeoFileTags> geoipFiles = const [],
    List<GeoFileTags> geositeFiles = const [],
  }) async {
    await gate?.future;
    return result;
  }

  @override
  Future<void> pruneStale({String? keep, bool Function()? stillCurrent}) async {
    keptVersions.add(keep);
    pruneIsCurrent = stillCurrent;
  }

  /// Whether the start behind the last prune still stands.
  bool Function()? pruneIsCurrent;

  /// The folder each prune of the versions spared, in order.
  final keptVersions = <String?>[];

  @override
  Future<String?> namespaceServed(GeoFileTags file, GeoTagKind kind) =>
      throw UnimplementedError();

  @override
  Future<GeoSource?> heldSource(String url) => throw UnimplementedError();

  @override
  Future<GeoHold> settleHeld(
    String url,
    GeoTagKind kind, {
    required List<RuleGroupWithRules> groups,
  }) => throw UnimplementedError();

  @override
  Future<void> pruneUnreferencedSources() async => sweeps++;

  int sweeps = 0;

  @override
  Future<Result<GeoFetchResult, GeoStoringFailure>> refreshSource(
    String url,
    GeoTagKind kind, {
    required UpdateOwner owner,
    DownloadPermission? mayBegin,
  }) => throw UnimplementedError();

  @override
  final GeoDownloads downloads = GeoDownloads();
}

/// A [_FakeGeoPipeline] that notes each address a download was asked of.
class _DownloadingGeoPipeline extends _FakeGeoPipeline {
  _DownloadingGeoPipeline() : super(const Err(GeoSourceNotFetched(1)));

  final downloaded = <String>[];

  @override
  Future<Result<GeoFetchResult, GeoStoringFailure>> refreshSource(
    String url,
    GeoTagKind kind, {
    required UpdateOwner owner,
    DownloadPermission? mayBegin,
  }) async {
    downloaded.add(url);
    return const Err(GeoDatUnparseable(1));
  }
}

class _MeteredNetwork implements NetworkMeter {
  @override
  Future<bool> isMetered() async => true;
}

GeoWarning? _warningOf(ProviderContainer container) =>
    container.read(sessionGeoWarningProvider)?.warning;

/// Gives the user group a rule to a named server that makes no matcher, as only
/// a store written by hand can hold.
Future<void> _seedUnmatchableRoute(AppDatabase db) async {
  final own =
      await (db.select(db.ruleGroups)
        ..where((group) => group.providerId.isNull())).getSingle();
  await db
      .into(db.rules)
      .insert(
        RulesCompanion.insert(
          groupId: own.id,
          kind: RuleKind.keyword,
          value: 'domain:x',
          outcome: RuleOutcome.route,
        ),
      );
}

/// Gives the user group one geoip rule per outcome, each with a tag of its own
/// (`tag0`, `tag1`), and a geoip URL so a connect resolves geo inputs and
/// reaches the pipeline. Written straight to the store to skip the
/// repository's tag validation, which a fixed test file cannot satisfy.
Future<void> _seedUserGeoRules(
  AppDatabase db, {
  List<RuleOutcome> outcomes = const [RuleOutcome.reject],
}) async {
  final userGroup =
      await (db.select(db.ruleGroups)
        ..where((g) => g.providerId.isNull())).getSingle();
  for (final (index, outcome) in outcomes.indexed) {
    await db
        .into(db.rules)
        .insert(
          RulesCompanion.insert(
            groupId: userGroup.id,
            kind: RuleKind.geoip,
            value: 'tag$index',
            outcome: outcome,
            sortIndex: Value(index),
          ),
        );
  }
  await (db.update(db.ruleGroups)
    ..where((g) => g.id.equals(userGroup.id))).write(
    const RuleGroupsCompanion(
      enabled: Value(true),
      geoipUrl: Value('https://example.test/geoip.dat'),
    ),
  );
}

Future<ConfigProvider> _insertSubscription(
  AppDatabase db, {
  String name = 'Remote',
  DateTime? lastUsedAt,
}) => db
    .into(db.providers)
    .insertReturning(
      ProvidersCompanion.insert(
        name: name,
        kind: ProviderKind.subscription,
        lastUsedAt: Value(lastUsedAt),
      ),
    );

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late FakeVpnService vpn;
  late _GatedSessionWrite preferenceRead;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
    preferenceRead = _GatedSessionWrite(db);
    container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        settingsRepositoryProvider.overrideWithValue(preferenceRead),
      ],
    );
  });

  tearDown(() => db.close());

  HomeController controller() =>
      container.read(homeControllerProvider.notifier);

  /// Adds [links] with their pings over and no verdict of the core kept, so the
  /// next start asks for them.
  Future<void> addUncheckedConfigs(String links) async {
    vpn.linkCheckFailed = true;
    await controller().addConfigs(links);
    await pumpEventQueue();
    vpn.linkCheckFailed = false;
  }

  SettingsRepository settings() => container.read(settingsRepositoryProvider);

  /// What the first fetch waited between its tries, instead of waiting.
  final firstFetchWaits = <Duration>[];

  setUp(firstFetchWaits.clear);

  ProviderContainer overTransport(
    FakeSubscriptionTransport transport, {
    FakeVpnService? vpnService,
  }) => makeContainer(
    db,
    overrides: [
      vpnServiceProvider.overrideWithValue(vpnService ?? FakeVpnService()),
      subscriptionTransportProvider.overrideWithValue(transport),
      firstFetchWaitProvider.overrideWithValue(
        (delay) async => firstFetchWaits.add(delay),
      ),
    ],
  );

  test(
    'a held Windows kill switch leaves subscriptions alone and lets a press ping',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final transport = FakeSubscriptionTransport([
        fetchResponse(200, body: oneServerLink),
      ]);
      final blocked = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          subscriptionTransportProvider.overrideWithValue(transport),
          windowsKillSwitchProvider.overrideWithValue(
            const WindowsKillSwitchState(on: true, reported: true),
          ),
        ],
      );
      final subscriptions = blocked.read(subscriptionRepositoryProvider);
      final id =
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/sub',
            ),
          ).providerId;
      final home = blocked.read(homeControllerProvider.notifier);

      await blocked.read(refreshSchedulerProvider).refreshDueNow();
      expect(transport.calls, isEmpty);
      expect((await subscriptions.read(id))!.lastFetchAt, isNull);
      expect(
        failureOf(await home.refreshSubscription(id)),
        isA<KillSwitchHolding>(),
      );
      expect(
        failureOf(await home.refreshEverySubscription()),
        isA<KillSwitchHolding>(),
      );
      expect(
        failureOf(await home.addSubscription('https://second.example.com/sub')),
        isA<KillSwitchHolding>(),
      );
      expect(transport.calls, isEmpty);

      await home.addConfigs(oneServerLink);
      await pumpEventQueue();
      final groups =
          await blocked.read(configRepositoryProvider).loadProviders();
      final server = groups.expand((group) => group.servers).single;
      expect(vpn.pingedLinks, isEmpty);
      expect(server.lastPingMs, isNull);
      vpn.pingDelays = {server.rawLink: 41};
      await home.measureServerPing(server);
      await home.measureGroupPings(ProviderGroupKey(server.providerId));
      await home.measureEveryProviderPings();
      expect(vpn.pingedLinks, hasLength(greaterThanOrEqualTo(3)));
      final measured =
          await blocked.read(configRepositoryProvider).loadProviders();
      expect(measured.expand((group) => group.servers).single.lastPingMs, 41);
    },
  );

  group('a pressed ping of a server whose link names a DNS server', () {
    const asksDns =
        'vless://uuid@a.example.com:443?security=tls'
        '&ech=a.example.com%2Budp%3A%2F%2F192.0.2.1%3A53#A';
    const others = [
      'vless://uuid@b.example.com:443?security=tls#B',
      'vless://uuid@c.example.com:443#C',
      'socks5://user:password@d.example.com:1080#D',
      'http://user:password@e.example.com:8080#E',
    ];

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      vpn = FakeVpnService();
    });
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    /// Home over all the servers, the one that names a DNS server first.
    Future<(ProviderContainer, List<SavedServer>)> homeWith({
      required bool isOn,
      bool isConnected = false,
      List<String> links = const [asksDns, ...others],
    }) async {
      final container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          windowsKillSwitchProvider.overrideWithValue(
            WindowsKillSwitchState(on: isOn, reported: true),
          ),
        ],
      );
      final configs = container.read(configRepositoryProvider);
      await configs.addConfigs(links.join('\n'));
      container.read(homeControllerProvider);
      if (isConnected) vpn.emit(VpnStatus.connected);
      await pumpEventQueue();
      final groups = await configs.loadProviders();
      final servers =
          groups.expand((group) => group.servers).toList()
            ..sort((a, b) => a.host.compareTo(b.host));
      return (container, servers);
    }

    Future<List<SavedServer>> stored(ProviderContainer container) async =>
        (await container.read(configRepositoryProvider).loadProviders())
            .expand((group) => group.servers)
            .toList()
          ..sort((a, b) => a.host.compareTo(b.host));

    test('is not made past the kill switch, and the row keeps what it '
        'had', () async {
      final (container, servers) = await homeWith(isOn: true);
      final home = container.read(homeControllerProvider.notifier);
      vpn.pingDelays = {for (final server in servers) server.rawLink: 41};

      expect(
        failureOf(await home.measureServerPing(servers.first)),
        isA<KillSwitchHolding>(),
      );
      expect(vpn.pingedLinks, isEmpty);
      expect(container.read(homeControllerProvider).pingingServers, isEmpty);
      expect((await stored(container)).first.alive, isNull);

      valueOf(
        await container.read(configRepositoryProvider).savePings([
          ServerPing(serverId: servers.first.id, alive: true, delayMs: 70),
        ]),
      );
      valueOf(
        await home.measureGroupPings(
          ProviderGroupKey(servers.first.providerId),
        ),
      );
      valueOf(await home.measureEveryProviderPings());

      final rest = {for (final server in servers.skip(1)) server.rawLink};
      expect(vpn.pingedLinks, isNotEmpty);
      for (final links in vpn.pingedLinks) {
        expect(links.toSet(), rest);
      }
      expect(
        [for (final server in await stored(container)) server.lastPingMs],
        [70, 41, 41, 41, 41],
      );
    });

    test('is refused in a press on a group or on all where no other server '
        'is', () async {
      final (container, servers) = await homeWith(isOn: true, links: [asksDns]);
      final home = container.read(homeControllerProvider.notifier);

      for (final press in [
        () =>
            home.measureGroupPings(ProviderGroupKey(servers.single.providerId)),
        home.measureEveryProviderPings,
      ]) {
        expect(failureOf(await press()), isA<KillSwitchHolding>());
      }
      expect(vpn.pingedLinks, isEmpty);
    });

    test('leaves the servers of the next group to a press on all', () async {
      final (container, servers) = await homeWith(isOn: true, links: [asksDns]);
      final configs = container.read(configRepositoryProvider);
      final other = valueOf(
        await container
            .read(subscriptionRepositoryProvider)
            .createSubscription('https://panel.example.com/sub'),
      );
      await configs.addConfigs(others.first, providerId: other.providerId);
      expect(
        (await configs.loadProviders()).map((group) => group.provider.id),
        [servers.single.providerId, other.providerId],
      );

      valueOf(
        await container
            .read(homeControllerProvider.notifier)
            .measureEveryProviderPings(),
      );
      expect(vpn.pingedLinks, [
        [others.first],
      ]);
    });

    for (final linkUp in [true, false]) {
      test(
        'is not told to connect over a session whose link is '
        '${linkUp ? 'up, though the core does not measure it' : 'lost'}',
        () async {
          final (container, servers) = await homeWith(
            isOn: true,
            isConnected: true,
            links: [asksDns],
          );
          container.listen(reportedStatsProvider, (_, _) {});
          vpn
            ..unmeasuredLinks = {servers.single.rawLink}
            ..emitStats(VpnStats.now(0, 0, 0, linkUp: linkUp));
          await pumpEventQueue();
          final home = container.read(homeControllerProvider.notifier);

          for (final press in [
            () => home.measureServerPing(servers.single),
            home.measureEveryProviderPings,
          ]) {
            valueOf(await press());
          }
          expect(vpn.pingedLinks, linkUp ? hasLength(2) : isEmpty);
          expect((await stored(container)).single.alive, isNull);
        },
      );
    }

    test('is refused though a press on another server waits with it, and its '
        'row stops waiting at once', () async {
      final (container, servers) = await homeWith(isOn: true);
      final home = container.read(homeControllerProvider.notifier);
      vpn.holdPingRun = true;
      final open = home.measureServerPing(servers[1]);
      await pumpEventQueue();
      final refused = home.measureServerPing(servers.first);
      final made = home.measureServerPing(servers[2]);
      vpn.endPingRun();
      valueOf(await open);
      await pumpEventQueue();
      expect(container.read(homeControllerProvider).pingingServers, {
        servers[2].id,
      });
      vpn.endPingRun();

      expect(failureOf(await refused), isA<KillSwitchHolding>());
      valueOf(await made);
    });

    test('has its row wait for nothing while the rest of its group is '
        'measured', () async {
      final (container, servers) = await homeWith(isOn: true);
      vpn.holdPingRun = true;
      final run = container
          .read(homeControllerProvider.notifier)
          .measureGroupPings(ProviderGroupKey(servers.first.providerId));
      await pumpEventQueue();
      expect(container.read(pingRunsProvider).waiting, {
        for (final server in servers.skip(1)) server.id,
      });
      vpn.endPingRun();
      await run;
    });

    for (final (name, isOn, isConnected) in [
      ('the switch off', false, false),
      ('a VPN up', true, true),
    ]) {
      test('is made with $name', () async {
        final (container, servers) = await homeWith(
          isOn: isOn,
          isConnected: isConnected,
        );
        await container
            .read(homeControllerProvider.notifier)
            .measureGroupPings(ProviderGroupKey(servers.first.providerId));

        expect(vpn.pingedLinks.single.toSet(), {
          for (final server in servers) server.rawLink,
        });
      });
    }

    for (final isAmong in [true, false]) {
      test('${isAmong ? 'ends' : 'leaves'} its run as the VPN goes'
          '${isAmong ? '' : ' where it is not among them'}', () async {
        final (container, servers) = await homeWith(
          isOn: true,
          isConnected: true,
        );
        vpn.holdPingRun = true;
        final run = container
            .read(homeControllerProvider.notifier)
            .measureServersPings(isAmong ? servers : servers.sublist(1));
        await pumpEventQueue();
        expect(vpn.pingedLinks, hasLength(1));

        vpn.emit(VpnStatus.disconnected);
        await pumpEventQueue();
        expect(vpn.pingSubscriptionCancelled, isAmong);
        vpn.endPingRun();
        await run;
      });
    }
  });

  test('a server that was not measured keeps the latency it had', () async {
    await controller().addConfigs(
      'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
    );
    await pumpEventQueue();
    Future<List<SavedServer>> servers() async =>
        (await container.read(configRepositoryProvider).loadProviders())
            .single
            .servers;
    final [first, second] = await servers();
    vpn.pingDelays = {first.rawLink: 41, second.rawLink: 77};
    await controller().measureServersPings([first, second]);

    vpn
      ..pingDelays = {first.rawLink: 50}
      ..unmeasuredLinks = {second.rawLink};
    await controller().measureServersPings([first, second]);

    expect([for (final server in await servers()) server.lastPingMs], [50, 77]);
    expect(container.read(homeControllerProvider).pingingServers, isEmpty);
  });

  test(
    'a ping run the core refuses ends quietly and keeps the badges',
    () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      await pumpEventQueue();
      final providerId =
          (await container.read(configRepositoryProvider).loadProviders())
              .single
              .provider
              .id;
      vpn.pingRunFailed = true;

      expect(
        await controller().measureGroupPings(ProviderGroupKey(providerId)),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(container.read(homeControllerProvider).pinging, isEmpty);
    },
  );

  test('a server just added is measured without a tap on the pulse', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    await pumpEventQueue();

    expect(vpn.pingedEngines, [VpnEngine.xray]);
    expect(vpn.pingedForCut, [false]);
  });

  test('every press on Ping looks for cut servers', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    await pumpEventQueue();
    final server =
        (await container.read(configRepositoryProvider).loadProviders())
            .single
            .servers
            .single;
    vpn.pingedForCut.clear();

    await controller().measureServerPing(server);
    await controller().measureGroupPings(ProviderGroupKey(server.providerId));
    await controller().measureEveryProviderPings();

    expect(vpn.pingedForCut, [true, true, true]);
  });

  test('a changed address is measured for the latency alone, until a press '
      'asks for the same server', () async {
    final before = savedServer(1, 'Old').copyWith(host: 'old.example.com');
    final after = savedServer(1, 'New').copyWith(host: 'new.example.com');
    final gate = vpn.pingGate = Completer<void>();
    final open = controller().measureServerPing(savedServer(2, 'Open'));
    await pumpEventQueue();
    controller().measureServerWhenAddressMoved(before, after);
    gate.complete();
    await open;
    await pumpEventQueue();
    expect(vpn.pingedForCut, [true, false]);

    final second = vpn.pingGate = Completer<void>();
    final again = controller().measureServerPing(savedServer(2, 'Open'));
    await pumpEventQueue();
    controller().measureServerWhenAddressMoved(before, after);
    unawaited(controller().measureServerPing(after));
    second.complete();
    await again;
    await pumpEventQueue();
    expect(vpn.pingedForCut, [true, false, true, true]);
  });

  test('«Check ping» of a server whose changed address is being measured gets '
      'a run of its own after it', () async {
    final before = savedServer(1, 'Old').copyWith(host: 'old.example.com');
    final after = savedServer(1, 'New').copyWith(host: 'new.example.com');
    vpn.holdPingRun = true;
    controller().measureServerWhenAddressMoved(before, after);
    await pumpEventQueue();
    final pressed = controller().measureServerPing(after);
    await pumpEventQueue();
    expect(vpn.pingedForCut, [false]);

    vpn.endPingRun();
    await pumpEventQueue();
    expect(vpn.pingedForCut, [false, true]);
    expect(container.read(homeControllerProvider).pingingServers, {after.id});

    vpn.endPingRun();
    await pressed;
    expect(container.read(homeControllerProvider).pingingServers, isEmpty);
  });

  test('«Check ping» before the run a new server brought has read its list '
      'still gets a run of its own', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    await pumpEventQueue();
    final server =
        (await container.read(configRepositoryProvider).loadProviders())
            .single
            .servers
            .single;
    vpn.pingedForCut.clear();
    Future<void>? pressed;
    var pressing = false;
    container.listen(homeControllerProvider, (_, state) {
      if (state.pinging.isEmpty || pressing) return;
      pressing = true;
      expect(container.read(pingRunsProvider).waiting, isEmpty);
      pressed = controller().measureServerPing(server);
    });
    await controller().addConfigs('vless://uuid@b.example.com:443#B');
    await pumpEventQueue();
    await pressed;

    expect(vpn.pingedForCut, [false, true]);
    expect(vpn.pingedLinks.last, [server.rawLink]);
    expect(container.read(homeControllerProvider).pingingServers, isEmpty);
  });

  test('«Check ping» during the run a new server brought is measured after '
      'it', () async {
    final gate = vpn.pingGate = Completer<void>();
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    await pumpEventQueue();
    final server =
        (await container.read(configRepositoryProvider).loadProviders())
            .single
            .servers
            .single;
    final pressed = controller().measureServerPing(server);
    await pumpEventQueue();
    expect(vpn.pingedForCut, [false]);
    expect(vpn.pingSubscriptionCancelled, isFalse);

    gate.complete();
    await pressed;
    expect(vpn.pingedForCut, [false, true]);
    expect(container.read(homeControllerProvider).pingingServers, isEmpty);
  });

  test(
    'several servers are measured in one run and each badge is stored',
    () async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      await pumpEventQueue();
      final servers =
          (await container.read(configRepositoryProvider).loadProviders())
              .single
              .servers;
      vpn.pingedLinks.clear();
      vpn.pingDelays = {servers.first.rawLink: 41, servers.last.rawLink: 77};
      final gate = vpn.pingGate = Completer<void>();

      final measuring = controller().measureServersPings(servers);
      await pumpEventQueue();
      expect(container.read(homeControllerProvider).pingingServers, {
        for (final server in servers) server.id,
      });
      gate.complete();
      await measuring;

      expect(vpn.pingedLinks, [
        [for (final server in servers) server.rawLink],
      ]);
      expect(container.read(homeControllerProvider).pingingServers, isEmpty);
      final stored =
          (await container.read(configRepositoryProvider).loadProviders())
              .single
              .servers;
      expect(stored.firstWhere((s) => s.id == servers.first.id).lastPingMs, 41);
      expect(stored.firstWhere((s) => s.id == servers.last.id).lastPingMs, 77);
    },
  );

  test(
    'a group is measured in one run over its members and is pinging until it ends',
    () async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      await pumpEventQueue();
      final servers =
          (await container.read(configRepositoryProvider).loadProviders())
              .single
              .servers;
      await container
          .read(configRepositoryProvider)
          .toggleServerFavourite(servers.last.id);
      vpn.pingedLinks.clear();
      final gate = vpn.pingGate = Completer<void>();

      final measuring = controller().measureGroupPings(GroupKey.favourites);
      await pumpEventQueue();
      expect(container.read(homeControllerProvider).pinging, {
        GroupKey.favourites,
      });
      expect(container.read(homeControllerProvider).pingingServers, isEmpty);
      gate.complete();
      await measuring;

      expect(vpn.pingedLinks, [
        [servers.last.rawLink],
      ]);
      expect(container.read(homeControllerProvider).pinging, isEmpty);
    },
  );

  test('one server is measured on its own and its badge is stored', () async {
    await controller().addConfigs(
      'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
    );
    await pumpEventQueue();
    final servers =
        (await container.read(configRepositoryProvider).loadProviders())
            .single
            .servers;
    final second = servers.last;
    vpn.pingedLinks.clear();
    vpn.pingDelays = {second.rawLink: 77};
    final gate = vpn.pingGate = Completer<void>();

    final measuring = controller().measureServerPing(second);
    await pumpEventQueue();
    expect(container.read(homeControllerProvider).pingingServers, {second.id});
    gate.complete();
    await measuring;

    expect(vpn.pingedLinks, [
      [second.rawLink],
    ]);
    expect(container.read(homeControllerProvider).pingingServers, isEmpty);
    final stored =
        (await container.read(configRepositoryProvider).loadProviders())
            .single
            .servers;
    expect(stored.firstWhere((s) => s.id == second.id).lastPingMs, 77);
    expect(stored.firstWhere((s) => s.id != second.id).lastPingMs, isNull);
  });

  Future<
    ({
      HomeController home,
      ProviderContainer other,
      List<List<int>> batches,
      List<SavedServer> servers,
    })
  >
  heldGroup({int count = 3, _PingStore store = _PingStore.writes}) async {
    vpn.holdPingRun = false;
    vpn.endPingRun();
    final batches = <List<int>>[];
    final other = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        configRepositoryProvider.overrideWith((ref) {
          final database = ref.watch(appDatabaseProvider);
          final active = ref.watch(carriedServersProvider);
          return switch (store) {
            _PingStore.writes => _PingWrites(database, active, batches),
            _PingStore.refuses => _RefusesPings(database, active),
            _PingStore.throwsOnWrite => _ThrowsPings(database, active),
            _PingStore.clears => _ClearsPing(database, active),
          };
        }),
      ],
    );
    final home = other.read(homeControllerProvider.notifier);
    await home.addConfigs(
      count == 3
          ? 'vless://uuid@a.example.com:443#A\n'
              'vless://uuid@b.example.com:443#B\n'
              'vless://uuid@c.example.com:443#C'
          : [
            for (var index = 0; index < count; index++)
              'vless://uuid@h$index.example.com:443#H$index',
          ].join('\n'),
    );
    await pumpEventQueue();
    expect(other.read(homeControllerProvider).pinging, isEmpty);
    batches.clear();
    vpn.holdPingRun = true;
    final servers =
        (await other.read(configRepositoryProvider).loadProviders())
            .single
            .servers;
    return (home: home, other: other, batches: batches, servers: servers);
  }

  test('results that arrive together are stored in one write when the run '
      'ends', () async {
    final held = await heldGroup();
    held.home.pingShowWindow = const Duration(seconds: 30);
    final measuring = held.home.measureGroupPings(
      ProviderGroupKey(held.servers.first.providerId),
    );
    await pumpEventQueue();

    vpn.emitPing(index: 0, alive: true, delayMs: 10);
    vpn.emitPing(index: 1, alive: true, delayMs: 20);
    vpn.emitPing(index: 2, alive: false);
    await pumpEventQueue();
    expect(held.batches, isEmpty);

    vpn.endPingRun();
    await measuring;

    expect(held.batches, [
      [for (final server in held.servers) server.id],
    ]);
    final stored =
        (await held.other.read(configRepositoryProvider).loadProviders())
            .single
            .servers;
    expect(stored.firstWhere((s) => s.id == held.servers[0].id).lastPingMs, 10);
    expect(stored.firstWhere((s) => s.id == held.servers[1].id).lastPingMs, 20);
    expect(
      stored.firstWhere((s) => s.id == held.servers[2].id).lastPingMs,
      isNull,
    );
  });

  int? shownPing(ProviderContainer container, int serverId) {
    final groups = container.read(serverGroupsProvider()).value ?? const [];
    return groups
        .expand((group) => group.servers)
        .firstWhere((server) => server.id == serverId)
        .lastPingMs;
  }

  test('the groups stay stored while a run delivers results, and change once '
      'when it is written', () async {
    final held = await heldGroup();
    held.home.pingShowWindow = const Duration(milliseconds: 40);
    var groupUpdates = 0;
    final shown = held.other.listen(serverGroupsProvider(), (_, _) {
      groupUpdates++;
    });
    addTearDown(shown.close);
    await pumpEventQueue();
    expect(held.other.read(serverGroupsProvider()).hasValue, isTrue);
    // The first value is the groups loading, before the run.
    groupUpdates = 0;
    final measuring = held.home.measureGroupPings(
      ProviderGroupKey(held.servers.first.providerId),
    );
    await pumpEventQueue();
    expect(groupUpdates, 0);
    expect(shownPing(held.other, held.servers[0].id), isNull);

    vpn.emitPing(index: 0, alive: true, delayMs: 11);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await pumpEventQueue();

    expect(groupUpdates, 0);
    expect(shownPing(held.other, held.servers[0].id), isNull);
    expect(held.other.read(unstoredPingsProvider).of(held.servers[0].id), (
      milliseconds: 11,
    ));
    expect(held.batches, isEmpty);
    final stored =
        (await held.other.read(configRepositoryProvider).loadProviders())
            .single
            .servers;
    expect(
      stored.firstWhere((s) => s.id == held.servers[0].id).lastPingMs,
      isNull,
    );
    expect(held.other.read(homeControllerProvider).pinging, isNotEmpty);

    vpn.emitPing(index: 1, alive: true, delayMs: 22);
    vpn.emitPing(index: 2, alive: false);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await pumpEventQueue();
    expect(groupUpdates, 0);
    expect(held.other.read(unstoredPingsProvider).of(held.servers[1].id), (
      milliseconds: 22,
    ));
    expect(held.other.read(unstoredPingsProvider).of(held.servers[2].id), (
      milliseconds: null,
    ));
    expect(held.batches, isEmpty);

    vpn.endPingRun();
    await measuring;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await pumpEventQueue();
    expect(groupUpdates, 1);
    expect(shownPing(held.other, held.servers[0].id), 11);
    expect(shownPing(held.other, held.servers[1].id), 22);
    expect(shownPing(held.other, held.servers[2].id), isNull);
    expect(held.batches, [
      [held.servers[0].id, held.servers[1].id, held.servers[2].id],
    ]);
  });

  test('the results are dropped once the store shows them, and the rows keep '
      'their numbers', () async {
    final held = await heldGroup();
    final shown = held.other.listen(serverGroupsProvider(), (_, _) {});
    addTearDown(shown.close);
    final unstored = held.other.listen(unstoredPingsProvider, (_, _) {});
    addTearDown(unstored.close);
    final measuring = held.home.measureGroupPings(
      ProviderGroupKey(held.servers.first.providerId),
    );
    await pumpEventQueue();
    vpn.emitPing(index: 0, alive: true, delayMs: 31);
    vpn.emitPing(index: 1, alive: false);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await pumpEventQueue();
    expect(held.other.read(unstoredPingsProvider).isEmpty, isFalse);

    vpn.endPingRun();
    await measuring;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await pumpEventQueue();

    expect(held.other.read(unstoredPingsProvider).isEmpty, isTrue);
    expect(shownPing(held.other, held.servers[0].id), 31);
    expect(shownPing(held.other, held.servers[1].id), isNull);
  });

  Future<void> watchStore(
    ProviderContainer other,
    Future<void> Function() body,
  ) async {
    final groups = other.listen(serverGroupsProvider(), (_, _) {});
    final unstored = other.listen(unstoredPingsProvider, (_, _) {});
    addTearDown(groups.close);
    addTearDown(unstored.close);
    await body();
  }

  test('a stop drops the results once the store has shown the write', () async {
    final held = await heldGroup();
    await watchStore(held.other, () async {
      held.home.pingShowWindow = const Duration(milliseconds: 20);
      final key = ProviderGroupKey(held.servers.first.providerId);
      final measuring = held.home.measureGroupPings(key);
      await pumpEventQueue();
      vpn.emitPing(index: 0, alive: true, delayMs: 12);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await pumpEventQueue();
      expect(held.other.read(unstoredPingsProvider).isEmpty, isFalse);

      final stopping = held.home.measureGroupPings(key);
      await stopping;
      await measuring;
      await pumpEventQueue();
      expect(held.other.read(unstoredPingsProvider).isEmpty, isTrue);
      expect(
        held.other.read(unstoredPingsProvider.notifier).isWatching,
        isFalse,
      );
    });
  });

  test('a run that fails after results still drops them once stored', () async {
    final held = await heldGroup();
    await watchStore(held.other, () async {
      held.home.pingShowWindow = const Duration(milliseconds: 20);
      final measuring = held.home.measureGroupPings(
        ProviderGroupKey(held.servers.first.providerId),
      );
      await pumpEventQueue();
      vpn.emitPing(index: 0, alive: true, delayMs: 8);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      vpn.failPingRun();
      await measuring;
      await pumpEventQueue();
      expect(held.other.read(unstoredPingsProvider).isEmpty, isTrue);
      expect(
        held.other.read(unstoredPingsProvider.notifier).isWatching,
        isFalse,
      );
    });
  });

  test('a refused write drops the results it could not store', () async {
    final held = await heldGroup(store: _PingStore.refuses);
    held.home.pingShowWindow = const Duration(milliseconds: 20);
    final measuring = held.home.measureGroupPings(
      ProviderGroupKey(held.servers.first.providerId),
    );
    await pumpEventQueue();
    vpn.emitPing(index: 0, alive: true, delayMs: 8);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    vpn.endPingRun();
    await measuring;
    await pumpEventQueue();
    expect(held.other.read(unstoredPingsProvider).isEmpty, isTrue);
    expect(held.other.read(unstoredPingsProvider.notifier).isWatching, isFalse);
  });

  test('a write that throws drops the results it could not store', () async {
    final held = await heldGroup(store: _PingStore.throwsOnWrite);
    held.home.pingShowWindow = const Duration(milliseconds: 20);
    final measuring = held.home.measureGroupPings(
      ProviderGroupKey(held.servers.first.providerId),
    );
    await pumpEventQueue();
    vpn.emitPing(index: 0, alive: true, delayMs: 8);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    vpn.endPingRun();
    await expectLater(measuring, throwsA(isA<StateError>()));
    await pumpEventQueue();
    expect(held.other.read(unstoredPingsProvider).isEmpty, isTrue);
    expect(held.other.read(unstoredPingsProvider.notifier).isWatching, isFalse);
  });

  test('rebuilding the controller mid-run still drops what arrived', () async {
    final held = await heldGroup();
    await watchStore(held.other, () async {
      held.home.pingShowWindow = const Duration(milliseconds: 20);
      final measuring = held.home.measureGroupPings(
        ProviderGroupKey(held.servers.first.providerId),
      );
      await pumpEventQueue();
      vpn.emitPing(index: 0, alive: true, delayMs: 15);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await pumpEventQueue();
      expect(held.other.read(unstoredPingsProvider).isEmpty, isFalse);

      held.other.invalidate(homeControllerProvider);
      await measuring;
      await pumpEventQueue();
      expect(held.other.read(unstoredPingsProvider).isEmpty, isTrue);
    });
  });

  test(
    'a later write that clears the ping leaves the store\'s value',
    () async {
      final held = await heldGroup(store: _PingStore.clears);
      await watchStore(held.other, () async {
        held.home.pingShowWindow = const Duration(milliseconds: 20);
        final measuring = held.home.measureGroupPings(
          ProviderGroupKey(held.servers.first.providerId),
        );
        await pumpEventQueue();
        vpn.emitPing(index: 0, alive: true, delayMs: 40);
        vpn.endPingRun();
        await measuring;
        await pumpEventQueue();

        expect(
          held.other.read(unstoredPingsProvider).of(held.servers[0].id),
          isNull,
        );
        final stored = (await held.other
                .read(configRepositoryProvider)
                .loadProviders())
            .single
            .servers
            .firstWhere((server) => server.id == held.servers[0].id);
        expect(stored.lastPingMs, isNull);
        expect(
          held.other.read(unstoredPingsProvider.notifier).isWatching,
          isFalse,
        );
      });
    },
  );

  test('a burst of results is one update of the screens per window, not one '
      'per result', () async {
    final held = await heldGroup(count: 300);
    held.home.pingShowWindow = const Duration(milliseconds: 150);
    final measuring = held.home.measureGroupPings(
      ProviderGroupKey(held.servers.first.providerId),
    );
    await pumpEventQueue();
    var homeUpdates = 0;
    var runUpdates = 0;
    var shownUpdates = 0;
    final homeListener = held.other.listen(
      homeControllerProvider,
      (_, _) => homeUpdates++,
    );
    final runListener = held.other.listen(
      pingRunsProvider,
      (_, _) => runUpdates++,
    );
    final unstoredListener = held.other.listen(
      unstoredPingsProvider,
      (_, _) => shownUpdates++,
    );
    addTearDown(homeListener.close);
    addTearDown(runListener.close);
    addTearDown(unstoredListener.close);

    for (var index = 0; index < 300; index++) {
      vpn.emitPing(index: index, alive: true, delayMs: 10 + index);
    }
    await pumpEventQueue();
    expect(homeUpdates, 0);
    expect(runUpdates, 0);
    expect(shownUpdates, 0);

    await Future<void>.delayed(const Duration(milliseconds: 400));
    await pumpEventQueue();
    expect(homeUpdates, 0);
    expect(runUpdates, 1);
    expect(shownUpdates, 1);

    vpn.endPingRun();
    await measuring;
    expect(held.batches, hasLength(1));
    expect(held.batches.single, hasLength(300));
  });

  test(
    'a second ping of the group stops the run and keeps what arrived',
    () async {
      final held = await heldGroup();
      held.home.pingShowWindow = const Duration(seconds: 30);
      final key = ProviderGroupKey(held.servers.first.providerId);
      final measuring = held.home.measureGroupPings(key);
      await pumpEventQueue();

      vpn.emitPing(index: 0, alive: true, delayMs: 9);
      await pumpEventQueue();

      await held.home.measureGroupPings(key);
      await measuring;

      expect(vpn.pingSubscriptionCancelled, isTrue);
      expect(held.other.read(homeControllerProvider).pinging, isEmpty);
      expect(held.batches, [
        [held.servers[0].id],
      ]);

      vpn.emitPing(index: 1, alive: true, delayMs: 40);
      await pumpEventQueue();
      expect(held.batches, [
        [held.servers[0].id],
      ]);
      final stored =
          (await held.other.read(configRepositoryProvider).loadProviders())
              .single
              .servers;
      expect(
        stored
            .firstWhere((server) => server.id == held.servers[0].id)
            .lastPingMs,
        9,
      );
      expect(
        stored
            .firstWhere((server) => server.id == held.servers[1].id)
            .lastPingMs,
        isNull,
      );
    },
  );

  test(
    'a row waits until its result is shown, and a stop clears the rest',
    () async {
      final held = await heldGroup();
      held.home.pingShowWindow = const Duration(milliseconds: 40);
      final key = ProviderGroupKey(held.servers.first.providerId);
      final measuring = held.home.measureGroupPings(key);
      await pumpEventQueue();

      bool awaits(int index) =>
          held.other.read(pingRunsProvider).awaits(held.servers[index].id);

      expect(
        [for (var index = 0; index < 3; index++) awaits(index)],
        [true, true, true],
      );

      var updates = 0;
      final subscription = held.other.listen(
        pingRunsProvider,
        (_, _) => updates++,
      );
      vpn.emitPing(index: 0, alive: true, delayMs: 9);
      vpn.emitPing(index: 2, alive: false);
      await pumpEventQueue();
      expect(awaits(0), isTrue);
      expect(updates, 0);

      await Future<void>.delayed(const Duration(milliseconds: 120));
      await pumpEventQueue();
      expect(
        [for (var index = 0; index < 3; index++) awaits(index)],
        [false, true, false],
      );
      expect(updates, 1);
      subscription.close();

      await held.home.measureGroupPings(key);
      await measuring;
      expect(vpn.pingSubscriptionCancelled, isTrue);
      expect(held.other.read(pingRunsProvider).progress, isEmpty);
      expect(
        held.other.read(pingRunsProvider).awaits(held.servers[1].id),
        isFalse,
      );
    },
  );

  group('the store is written once per run', () {
    Future<void> endings(
      String ending,
      Future<void> Function(
        ({
          HomeController home,
          ProviderContainer other,
          List<List<int>> batches,
          List<SavedServer> servers,
        })
        held,
        Future<Object?> measuring,
        ProviderGroupKey key,
      )
      end,
    ) async {
      final held = await heldGroup();
      held.home.pingShowWindow = const Duration(milliseconds: 30);
      final key = ProviderGroupKey(held.servers.first.providerId);
      final measuring = held.home.measureGroupPings(key);
      await pumpEventQueue();
      vpn.emitPing(index: 0, alive: true, delayMs: 5);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      vpn.emitPing(index: 1, alive: true, delayMs: 6);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await pumpEventQueue();
      expect(held.batches, isEmpty, reason: ending);

      await end(held, measuring, key);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(held.batches, [
        [held.servers[0].id, held.servers[1].id],
      ], reason: ending);
    }

    test('when it completes', () async {
      await endings('complete', (held, measuring, key) async {
        vpn.endPingRun();
        await measuring;
      });
    });

    test('when it is stopped', () async {
      await endings('stop', (held, measuring, key) async {
        await held.home.measureGroupPings(key);
        await measuring;
      });
    });

    test('when it fails after results', () async {
      await endings('failure', (held, measuring, key) async {
        vpn.failPingRun();
        await measuring;
      });
    });

    test('when the controller is disposed', () async {
      await endings('dispose', (held, measuring, key) async {
        held.other.dispose();
        await measuring;
      });
    });

    test('and never when the run delivered nothing', () async {
      final held = await heldGroup();
      final measuring = held.home.measureGroupPings(
        ProviderGroupKey(held.servers.first.providerId),
      );
      await pumpEventQueue();
      vpn.failPingRun();
      await measuring;
      expect(held.batches, isEmpty);
    });
  });

  test('a run that fails after results stores what arrived', () async {
    final held = await heldGroup();
    held.home.pingShowWindow = const Duration(seconds: 30);
    final measuring = held.home.measureGroupPings(
      ProviderGroupKey(held.servers.first.providerId),
    );
    await pumpEventQueue();

    vpn.emitPing(index: 0, alive: true, delayMs: 12);
    vpn.failPingRun();
    await measuring;

    expect(held.batches, [
      [held.servers[0].id],
    ]);
    final stored =
        (await held.other.read(configRepositoryProvider).loadProviders())
            .single
            .servers;
    expect(
      stored.firstWhere((server) => server.id == held.servers[0].id).lastPingMs,
      12,
    );
    expect(
      stored.firstWhere((server) => server.id == held.servers[1].id).lastPingMs,
      isNull,
    );
  });

  test(
    'ping all on another group stops the open run instead of running beside it',
    () async {
      vpn.holdPingRun = false;
      final other = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          subscriptionTransportProvider.overrideWithValue(
            FakeSubscriptionTransport([
              fetchResponse(200, body: oneServerLink),
            ]),
          ),
        ],
      );
      final subscriptions = other.read(subscriptionRepositoryProvider);
      final notifier = other.read(homeControllerProvider.notifier);
      final firstId =
          valueOf(
            await subscriptions.createSubscription(
              'https://one.example.com/sub',
            ),
          ).providerId;
      final secondId =
          valueOf(
            await subscriptions.createSubscription(
              'https://two.example.com/sub',
            ),
          ).providerId;
      await notifier.refreshSubscription(firstId);
      await notifier.refreshSubscription(secondId);
      await pumpEventQueue();
      expect(other.read(homeControllerProvider).pinging, isEmpty);
      vpn.pingedLinks.clear();
      vpn.pingCancelCount = 0;
      vpn.holdPingRun = true;

      final firstKey = ProviderGroupKey(firstId);
      final secondKey = ProviderGroupKey(secondId);
      final first = notifier.measureGroupPings(firstKey);
      await pumpEventQueue();
      expect(vpn.pingedLinks, hasLength(1));

      final second = notifier.measureGroupPings(secondKey);
      await pumpEventQueue();

      expect(vpn.pingCancelCount, 1);
      expect(other.read(homeControllerProvider).pinging, {secondKey});
      expect(other.read(pingRunsProvider).progress.keys, {secondKey});

      vpn.endPingRun();
      await second;
      await first;
      expect(vpn.pingedLinks, hasLength(2));
    },
  );

  test(
    'ping all while every provider is pinging stops that run and keeps its own',
    () async {
      vpn.holdPingRun = false;
      final other = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          subscriptionTransportProvider.overrideWithValue(
            FakeSubscriptionTransport([
              fetchResponse(200, body: oneServerLink),
            ]),
          ),
        ],
      );
      final subscriptions = other.read(subscriptionRepositoryProvider);
      final notifier = other.read(homeControllerProvider.notifier);
      final firstId =
          valueOf(
            await subscriptions.createSubscription(
              'https://one.example.com/sub',
            ),
          ).providerId;
      final secondId =
          valueOf(
            await subscriptions.createSubscription(
              'https://two.example.com/sub',
            ),
          ).providerId;
      await notifier.refreshSubscription(firstId);
      await notifier.refreshSubscription(secondId);
      await pumpEventQueue();
      vpn.pingedLinks.clear();
      vpn.pingCancelCount = 0;
      vpn.holdPingRun = true;

      final every = notifier.measureEveryProviderPings();
      await pumpEventQueue();
      expect(other.read(homeControllerProvider).pingingEveryProvider, isTrue);
      final open = other.read(homeControllerProvider).pinging.single;
      final otherKey = ProviderGroupKey(
        open == ProviderGroupKey(firstId) ? secondId : firstId,
      );

      final own = notifier.measureGroupPings(otherKey);
      await pumpEventQueue();

      expect(vpn.pingCancelCount, 1);
      expect(other.read(homeControllerProvider).pingingEveryProvider, isFalse);
      expect(other.read(homeControllerProvider).pinging, {otherKey});

      vpn.endPingRun();
      await own;
      await every;
      expect(vpn.pingCancelCount, 1);
    },
  );

  test(
    'disposing mid-run stores what arrived and does not write again',
    () async {
      final held = await heldGroup();
      held.home.pingShowWindow = const Duration(milliseconds: 40);
      final measuring = held.home.measureGroupPings(
        ProviderGroupKey(held.servers.first.providerId),
      );
      await pumpEventQueue();
      vpn.emitPing(index: 0, alive: true, delayMs: 8);
      await pumpEventQueue();
      expect(held.batches, isEmpty);

      held.other.dispose();
      await measuring.timeout(const Duration(seconds: 2));
      expect(held.batches, [
        [held.servers[0].id],
      ]);

      await Future<void>.delayed(const Duration(milliseconds: 120));
      await pumpEventQueue();
      expect(held.batches, [
        [held.servers[0].id],
      ]);
    },
  );

  test('a cancel that fails still ends the run', () async {
    final held = await heldGroup();
    held.home.pingShowWindow = const Duration(seconds: 30);
    vpn.pingCancelThrows = true;
    final key = ProviderGroupKey(held.servers.first.providerId);
    final measuring = held.home.measureGroupPings(key);
    await pumpEventQueue();

    vpn.emitPing(index: 0, alive: true, delayMs: 4);
    await pumpEventQueue();
    await held.home.measureGroupPings(key);
    await measuring;

    expect(vpn.pingSubscriptionCancelled, isTrue);
    expect(held.other.read(homeControllerProvider).pinging, isEmpty);
    expect(held.batches, [
      [held.servers[0].id],
    ]);
  });

  Future<({ProviderContainer other, HomeController home, List<GroupKey> keys})>
  subscriptionGroups(int count) async {
    vpn.holdPingRun = false;
    final other = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        subscriptionTransportProvider.overrideWithValue(
          FakeSubscriptionTransport([fetchResponse(200, body: oneServerLink)]),
        ),
      ],
    );
    final subscriptions = other.read(subscriptionRepositoryProvider);
    final home = other.read(homeControllerProvider.notifier);
    final keys = <GroupKey>[];
    for (var index = 0; index < count; index++) {
      final id =
          valueOf(
            await subscriptions.createSubscription(
              'https://p$index.example.com/sub',
            ),
          ).providerId;
      await home.refreshSubscription(id);
      keys.add(ProviderGroupKey(id));
    }
    await pumpEventQueue();
    vpn.pingedLinks.clear();
    vpn.pingCancelCount = 0;
    vpn.holdPingRun = true;
    return (other: other, home: home, keys: keys);
  }

  Future<void> pass(Duration time) async {
    await Future<void>.delayed(time);
    await pumpEventQueue();
  }

  test(
    'two presses during a stop start one run of the group they asked for',
    () async {
      final groups = await subscriptionGroups(2);
      groups.home.pingCancelGrace = const Duration(milliseconds: 150);
      vpn.pingCancelHangs = true;
      final first = groups.home.measureGroupPings(groups.keys[0]);
      await pumpEventQueue();
      expect(vpn.pingedLinks, hasLength(1));

      final stopping = groups.home.measureGroupPings(groups.keys[0]);
      final second = groups.home.measureGroupPings(groups.keys[1]);
      final third = groups.home.measureGroupPings(groups.keys[1]);
      await pumpEventQueue();
      expect(vpn.pingedLinks, hasLength(1));
      expect(vpn.pingCancelCount, 1);

      vpn.pingCancelHangs = false;
      await pass(const Duration(milliseconds: 400));
      expect(vpn.pingedLinks, hasLength(2));
      expect(vpn.pingCancelCount, 1);
      expect(groups.other.read(homeControllerProvider).pinging, {
        groups.keys[1],
      });

      vpn.endPingRun();
      await Future.wait([first, stopping, second, third]);
      expect(vpn.pingedLinks, hasLength(2));
      expect(groups.other.read(homeControllerProvider).pinging, isEmpty);
    },
  );

  test('the last group asked for during a stop is the one that runs', () async {
    final groups = await subscriptionGroups(3);
    final first = groups.home.measureGroupPings(groups.keys[0]);
    await pumpEventQueue();
    final skipped = groups.home.measureGroupPings(groups.keys[1]);
    final last = groups.home.measureGroupPings(groups.keys[2]);
    await pumpEventQueue();

    expect(vpn.pingedLinks, hasLength(2));
    expect(groups.other.read(homeControllerProvider).pinging, {groups.keys[2]});

    vpn.endPingRun();
    await Future.wait([first, skipped, last]);
    expect(vpn.pingedLinks, hasLength(2));
  });

  test('every provider pressed while a group runs stops it and runs', () async {
    final groups = await subscriptionGroups(2);
    final group = groups.home.measureGroupPings(groups.keys[0]);
    await pumpEventQueue();
    expect(vpn.pingedLinks, hasLength(1));

    final every = groups.home.measureEveryProviderPings();
    await pumpEventQueue();

    expect(vpn.pingCancelCount, 1);
    expect(vpn.pingedLinks, hasLength(2));
    final state = groups.other.read(homeControllerProvider);
    expect(state.pingingEveryProvider, isTrue);
    expect(state.pinging, hasLength(1));

    vpn.endPingRun();
    await pumpEventQueue();
    vpn.endPingRun();
    await Future.wait([group, every]);
    expect(vpn.pingedLinks, hasLength(3));
    expect(vpn.pingCancelCount, 1);
    expect(
      groups.other.read(homeControllerProvider).pingingEveryProvider,
      isFalse,
    );
  });

  test('«Check ping» of a server a group run waits on starts no run, and '
      'another server waits for the run to end', () async {
    final held = await heldGroup();
    vpn.pingedLinks.clear();
    final key = ProviderGroupKey(held.servers.first.providerId);
    final group = held.home.measureGroupPings(key);
    await pumpEventQueue();
    expect(vpn.pingedLinks, hasLength(1));

    await held.home.measureServerPing(held.servers[0]);
    expect(vpn.pingedLinks, hasLength(1));
    expect(held.other.read(homeControllerProvider).pingingServers, isEmpty);

    await held.home.addConfigs('vless://uuid@d.example.com:443#D');
    await pumpEventQueue();
    final added = (await held.other
            .read(configRepositoryProvider)
            .loadProviders())
        .single
        .servers
        .firstWhere((server) => server.rawLink.contains('d.example.com'));
    final checked = held.home.measureServerPing(added);
    await pumpEventQueue();
    expect(vpn.pingedLinks, hasLength(1));
    expect(vpn.pingCancelCount, 0);
    expect(held.other.read(homeControllerProvider).pingingServers, {added.id});

    vpn.endPingRun();
    await pumpEventQueue();
    expect(vpn.pingedLinks, hasLength(2));
    expect(vpn.pingedLinks.last, [added.rawLink]);
    expect(held.other.read(homeControllerProvider).pinging, isEmpty);

    vpn.emitPing(index: 0, alive: true, delayMs: 31);
    vpn.endPingRun();
    await Future.wait([group, checked]);
    expect(held.other.read(homeControllerProvider).pingingServers, isEmpty);
    expect(vpn.pingCancelCount, 0);
  });

  test(
    'a stop asked twice ends the run once, when the cancel is done or the grace runs out',
    () async {
      final held = await heldGroup();
      held.home.pingShowWindow = const Duration(seconds: 30);
      held.home.pingCancelGrace = const Duration(milliseconds: 300);
      vpn.pingCancelHangs = true;
      final key = ProviderGroupKey(held.servers.first.providerId);
      final measuring = held.home.measureGroupPings(key);
      await pumpEventQueue();
      vpn.emitPing(index: 0, alive: true, delayMs: 5);
      await pumpEventQueue();

      final first = held.home.measureGroupPings(key);
      final second = held.home.measureGroupPings(key);
      await pass(const Duration(milliseconds: 100));
      expect(held.other.read(homeControllerProvider).pinging, {key});
      expect(held.batches, isEmpty);

      await Future.wait([measuring, first, second]);
      expect(held.other.read(homeControllerProvider).pinging, isEmpty);
      expect(vpn.pingCancelCount, 1);
      expect(held.batches, [
        [held.servers[0].id],
      ]);
    },
  );

  test('a cancel the core never confirms ends the run after the grace and '
      'stores what arrived', () async {
    final held = await heldGroup();
    held.home.pingShowWindow = const Duration(seconds: 30);
    held.home.pingCancelGrace = const Duration(milliseconds: 100);
    vpn.pingCancelHangs = true;
    final key = ProviderGroupKey(held.servers.first.providerId);
    final measuring = held.home.measureGroupPings(key);
    await pumpEventQueue();
    vpn.emitPing(index: 0, alive: true, delayMs: 14);
    vpn.emitPing(index: 1, alive: true, delayMs: 15);
    await pumpEventQueue();

    await held.home.measureGroupPings(key).timeout(const Duration(seconds: 3));
    await measuring;

    expect(held.other.read(homeControllerProvider).pinging, isEmpty);
    expect(held.batches, [
      [held.servers[0].id, held.servers[1].id],
    ]);
    vpn.emitPing(index: 2, alive: true, delayMs: 16);
    await pass(const Duration(milliseconds: 150));
    expect(held.batches, hasLength(1));
  });

  test('disposing in the middle of a stop stores what arrived once and '
      'writes nothing after', () async {
    final held = await heldGroup();
    held.home.pingShowWindow = const Duration(seconds: 30);
    held.home.pingCancelGrace = const Duration(milliseconds: 600);
    vpn.pingCancelHangs = true;
    final key = ProviderGroupKey(held.servers.first.providerId);
    final measuring = held.home.measureGroupPings(key);
    await pumpEventQueue();
    vpn.emitPing(index: 0, alive: true, delayMs: 5);
    await pumpEventQueue();
    final stopping = held.home.measureGroupPings(key);
    await pumpEventQueue();
    expect(held.batches, isEmpty);

    held.other.dispose();
    await pass(const Duration(milliseconds: 100));
    expect(held.batches, [
      [held.servers[0].id],
    ]);
    await Future.wait([measuring, stopping]);

    await pass(const Duration(milliseconds: 800));
    expect(held.batches, hasLength(1));
  });

  test('«Check ping» queued behind a run that then measures its server is '
      'not measured twice', () async {
    final groups = await subscriptionGroups(2);
    final secondGroup = (await groups.other
            .read(configRepositoryProvider)
            .loadProviders())
        .firstWhere(
          (group) => ProviderGroupKey(group.provider.id) == groups.keys[1],
        );
    final server = secondGroup.servers.single;
    final first = groups.home.measureGroupPings(groups.keys[0]);
    await pumpEventQueue();

    final check = groups.home.measureServerPing(server);
    await pumpEventQueue();
    expect(groups.other.read(homeControllerProvider).pingingServers, {
      server.id,
    });

    final second = groups.home.measureGroupPings(groups.keys[1]);
    await pumpEventQueue();
    final state = groups.other.read(homeControllerProvider);
    expect(state.pingingServers, isEmpty);
    expect(groups.other.read(pingRunsProvider).awaits(server.id), isTrue);

    vpn.endPingRun();
    await Future.wait([first, second, check]);
    expect(vpn.pingedLinks, hasLength(2));
  });

  test(
    'a server added during an open run does not stop it or start another',
    () async {
      final held = await heldGroup();
      final key = ProviderGroupKey(held.servers.first.providerId);
      final measuring = held.home.measureGroupPings(key);
      await pumpEventQueue();
      final runs = vpn.pingedLinks.length;
      final cancels = vpn.pingCancelCount;

      await held.home.addConfigs('vless://uuid@d.example.com:443#D');
      await pumpEventQueue();

      expect(vpn.pingCancelCount, cancels);
      expect(vpn.pingedLinks, hasLength(runs));
      expect(
        held.other.read(pingRunsProvider).progress.containsKey(key),
        isTrue,
      );

      vpn.endPingRun();
      await measuring;
    },
  );

  test('a duplicate is not measured again', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    await pumpEventQueue();
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    await pumpEventQueue();

    expect(vpn.pingedEngines, [VpnEngine.xray]);
  });

  group('a ping run and the engines', () {
    Future<int> addProvider() async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      await pumpEventQueue();
      vpn.pingedEngines.clear();
      return (await container.read(configRepositoryProvider).loadProviders())
          .single
          .provider
          .id;
    }

    test('passes no engine under auto where the core refuses the check of the '
        'links', () async {
      vpn.linkCheckFailed = true;
      final providerId = await addProvider();

      await controller().measureGroupPings(ProviderGroupKey(providerId));

      expect(vpn.pingedEngines, [null]);
    });

    test(
      'measures each server on the engine that carries it, by the app and by '
      'a press',
      () async {
        vpn = FakeVpnService(engines: {...VpnEngine.values});
        container = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(vpn)],
        );
        const carried = 'trojan://pw@a.example.com:443?sni=a.example.com#A';
        const unchecked = 'trojan://pw@b.example.com:443?allowInsecure=1#B';
        const refused = 'trojan://pw@c.example.com:443?sni=c.example.com#C';
        vpn
          ..stubVerdicts[unchecked] = linkVerdictResult(
            xray: false,
            xrayCode: LinkCheckCode.unsafe,
          )
          ..stubVerdicts[refused] = linkVerdictResult(
            xray: false,
            mihomo: false,
          )
          ..pingDelays = {carried: 20, unchecked: 30};
        final configs = container.read(configRepositoryProvider);

        await controller().addConfigs([unchecked, refused, carried].join('\n'));
        await pumpEventQueue();
        final group = (await configs.loadProviders()).single;
        await controller().measureGroupPings(
          ProviderGroupKey(group.provider.id),
        );

        expect(vpn.pingedForCut, [false, false, true, true]);
        for (final press in [0, 2]) {
          final runs = Map.fromIterables(
            vpn.pingedEngines.skip(press).take(2),
            vpn.pingedLinks.skip(press).take(2),
          );
          expect(runs[VpnEngine.xray], contains(carried));
          expect(runs[VpnEngine.xray], isNot(contains(unchecked)));
          expect(runs[VpnEngine.mihomo], contains(unchecked));
          expect(runs[VpnEngine.mihomo], isNot(contains(carried)));
          expect(runs.values.expand((links) => links), hasLength(3));
        }
        expect(
          {
            for (final server in (await configs.loadProviders()).single.servers)
              server.rawLink: (server.alive, server.lastPingMs),
          },
          {carried: (true, 20), unchecked: (true, 30), refused: (false, null)},
        );
      },
    );

    test('passes the default probe address, then the user’s own', () async {
      final providerId = await addProvider();
      vpn.pingedProbeUrls.clear();

      await controller().measureGroupPings(ProviderGroupKey(providerId));
      await container
          .read(settingsRepositoryProvider)
          .setProbeAddress('https://probe.example.com/204');
      await controller().measureGroupPings(ProviderGroupKey(providerId));

      expect(vpn.pingedProbeUrls, [
        defaultProbeAddress,
        'https://probe.example.com/204',
      ]);
    });

    test('passes the pinned engine', () async {
      final providerId = await addProvider();
      await (db.update(db.appSettings)..where(
        (row) => row.id.equals(settingsRowId),
      )).write(AppSettingsCompanion(engineMode: Value(EngineMode.xray)));

      await controller().measureGroupPings(ProviderGroupKey(providerId));

      expect(vpn.pingedEngines, [VpnEngine.xray]);
    });
  });

  test('nothing is selected to begin with', () {
    expect(container.read(homeControllerProvider).selectedServerId, isNull);
  });

  test('adding configs reports what happened to each entry', () async {
    final outcome = await controller().addConfigs(
      'vless://uuid@a.example.com:443#A\n'
      'vless://uuid@a.example.com:443#A\n'
      'ssr://unsupported',
    );

    expect(outcome.added, 1);
    expect(outcome.duplicates, 1);
    expect(outcome.rejected, hasLength(1));
  });

  group('the default selection', () {
    test('the first server added selects Auto across every provider', () async {
      expect(container.read(homeControllerProvider).selection, isNull);

      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      await pumpEventQueue();

      expect(
        container.read(homeControllerProvider).selection,
        const SelectedAllProviders(),
      );
    });

    test('Connect works on the default with no pick made', () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');

      expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());
    });

    test('deleting the selected server falls back to Auto while another '
        'remains', () async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\n'
        'vless://uuid@b.example.com:443#B',
      );
      final servers = await db.select(db.servers).get();
      await controller().selectServer(servers.first.id);

      await controller().deleteServer(servers.first.id);

      expect(
        container.read(homeControllerProvider).selection,
        const SelectedAllProviders(),
      );
    });

    test('a server picked after adding is kept', () async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\n'
        'vless://uuid@b.example.com:443#B',
      );
      final servers = await db.select(db.servers).get();
      await controller().selectServer(servers.last.id);
      await pumpEventQueue();

      expect(
        container.read(homeControllerProvider).selection,
        SelectedServer(servers.last.id),
      );
    });
  });

  test('deleting the selected server clears the selection', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;

    await controller().selectServer(server.id);
    expect(container.read(homeControllerProvider).selectedServerId, server.id);

    await controller().deleteServer(server.id);

    expect(container.read(homeControllerProvider).selectedServerId, isNull);
    expect(await db.select(db.servers).get(), isEmpty);
    expect(
      await container.read(settingsRepositoryProvider).readSelection(),
      isNull,
    );
  });

  group('a joined subscription', () {
    late int older;
    late int younger;
    late int kept;
    late int removed;
    late ConfigRepository configs;

    setUp(() async {
      configs = container.read(configRepositoryProvider);
      older = (await _insertSubscription(db)).id;
      younger = (await _insertSubscription(db)).id;
      for (final id in [older, younger]) {
        await db
            .into(db.subscriptions)
            .insert(
              SubscriptionsCompanion.insert(
                providerId: Value(id),
                url: 'https://panel.example/key',
              ),
            );
        valueOf(
          await configs.refreshServers(id, [
            vlessServer(
              'vless://uuid@a.example.com:443#A',
              name: 'A',
              host: 'a.example.com',
            ),
          ], isConnected: (_) => false),
        );
      }
      final servers = await db.select(db.servers).get();
      kept = servers.first.id;
      removed = servers.last.id;
      await controller().selectionRestored;
    });

    for (final auto in [false, true]) {
      test('Connect follows the chosen ${auto ? "Auto" : "server"}', () async {
        if (auto) {
          valueOf(
            await controller().selectGroupAuto(ProviderGroupKey(younger)),
          );
        } else {
          valueOf(await controller().selectServer(removed));
        }
        valueOf(await configs.joinSameAddress());
        valueOf(await controller().connect());
        expect(
          container.read(homeControllerProvider).selection,
          auto ? SelectedBalancer.ofProvider(older) : SelectedServer(kept),
        );
        expect(container.read(activeConnectionProvider).handedOver, [kept]);
      });
    }

    test('Connect waiting for a stop follows the twin', () async {
      valueOf(await controller().selectServer(removed));
      final gate = vpn.stopGate = Completer<void>();
      final stopping = controller().disconnect();
      final starting = controller().connect();
      valueOf(await configs.joinSameAddress());
      await pumpEventQueue();
      gate.complete();
      await stopping;
      valueOf(await starting);
      expect(container.read(activeConnectionProvider).handedOver, [kept]);
    });

    test(
      'Connect pressed before restore follows Auto through a join during preparation',
      () async {
        valueOf(
          await settings().setSelection(SelectedBalancer.ofProvider(younger)),
        );
        container.invalidate(homeControllerProvider);
        final gate = vpn.linkCheckGate = Completer<void>();
        final starting = controller().connect();
        await pumpEventQueue();
        expect(
          container.read(homeControllerProvider).selection,
          SelectedBalancer.ofProvider(younger),
        );
        valueOf(await configs.joinSameAddress());
        gate.complete();
        valueOf(await starting);
        expect(container.read(activeConnectionProvider).handedOver, [kept]);
      },
    );

    test(
      'Connect rebuilds the pool when a join commits during preparation',
      () async {
        valueOf(await controller().selectGroupAuto(ProviderGroupKey(younger)));
        final gate = vpn.linkCheckGate = Completer<void>();
        final starting = controller().connect();
        await pumpEventQueue();
        valueOf(await configs.joinSameAddress());
        gate.complete();
        valueOf(await starting);
        expect(container.read(activeConnectionProvider).handedOver, [kept]);
      },
    );
  });

  test('a refresh the scheduler ran that removes the selected server moves the '
      'selection to its provider Auto', () async {
    ParsedServer server(String name) => ParsedServer(
      rawLink: 'vless://uuid@$name.example.com:443#$name',
      protocol: ServerProtocol.vless,
      name: name,
      host: '$name.example.com',
      port: 443,
    );
    final configs = container.read(configRepositoryProvider);
    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );
    await configs.refreshServers(providerId, [
      server('a'),
      server('b'),
    ], isConnected: (_) => false);
    final pinned = (await db.select(db.servers).get()).firstWhere(
      (row) => row.name == 'b',
    );
    await controller().selectServer(pinned.id);

    await configs.refreshServers(providerId, [
      server('a'),
    ], isConnected: (_) => false);
    await pumpEventQueue();

    expect(
      container.read(homeControllerProvider).selection,
      SelectedBalancer.ofProvider(providerId),
    );
  });

  test(
    'connecting without a selection reports it rather than throwing',
    () async {
      expect(failureOf(await controller().connect()), isA<NothingSelected>());
    },
  );

  test('connecting a stored server whose link is refused says why', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;
    await controller().selectServer(server.id);
    await (db.update(db.servers)).write(
      const ServersCompanion(
        rawLink: Value('mihomo://W3sidHlwZSI6ImRpcmVjdCJ9XQ'),
      ),
    );

    expect(
      failureOf(await controller().connect()),
      isA<NoEngineCarriesGroup>(),
    );
    expect(
      await controller().pickRefusal(SelectedServer(server.id)),
      isA<NoEngineCarriesGroup>(),
    );
  });

  test('Auto says why when every stored link of it is refused', () async {
    await controller().addConfigs(
      'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
    );
    final servers = await db.select(db.servers).get();
    for (final server in servers) {
      await (db.update(db.servers)
        ..where((row) => row.id.equals(server.id))).write(
        ServersCompanion(
          rawLink: Value('mihomo://W3sidHlwZSI6ImRpcmVjdCJ9XQ#${server.id}'),
        ),
      );
    }
    final refusedAsUnsupported = isA<NoEngineCarriesGroup>();

    for (final auto in [
      const SelectedAllProviders(),
      SelectedBalancer.ofProvider(servers.first.providerId),
    ]) {
      expect(await controller().pickRefusal(auto), refusedAsUnsupported);
    }
    await controller().selectAllProviders();
    expect(failureOf(await controller().connect()), refusedAsUnsupported);
  });

  test('the balancer and a server exclude each other', () async {
    await controller().addConfigs(
      'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
    );
    final servers = await db.select(db.servers).get();
    final providerId = servers.first.providerId;

    await controller().selectServer(servers.first.id);
    expect(
      container.read(homeControllerProvider).selectedServerId,
      servers.first.id,
    );
    expect(container.read(homeControllerProvider).selectedGroupAuto, isNull);

    await controller().selectGroupAuto(ProviderGroupKey(providerId));
    expect(container.read(homeControllerProvider).selectedServerId, isNull);
    expect(
      container.read(homeControllerProvider).selectedGroupAuto,
      ProviderGroupKey(providerId),
    );

    await controller().selectServer(servers.last.id);
    expect(container.read(homeControllerProvider).selectedGroupAuto, isNull);
  });

  test('a selected server connects on its own', () async {
    await controller().addConfigs(
      'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
    );
    final servers = await db.select(db.servers).get();

    await controller().selectServer(servers.first.id);
    expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());

    expect(vpn.connected, hasLength(1));
    expect(vpn.connected!.single.rawLink, servers.first.rawLink);
    expect(await settings().readConnectedServerIds(), [servers.first.id]);
  });

  group('auto across all providers', () {
    Future<void> seed() async {
      await controller().addConfigs(
        'vless://uuid@own.example.com:443?security=tls#Own',
      );
      final remote = await _insertSubscription(db);
      final hysteria = hysteriaServer(0, 'hy');
      for (final (name, link, protocol) in [
        (
          'Remote',
          'vless://uuid@remote.example.com:443?security=tls#Remote',
          ServerProtocol.vless,
        ),
        (hysteria.name, hysteria.rawLink, hysteria.protocol),
      ]) {
        await db
            .into(db.servers)
            .insert(
              ServersCompanion.insert(
                providerId: remote.id,
                rawLink: link,
                protocol: protocol,
                name: name,
                host: '${name.toLowerCase()}.example.com',
                port: 443,
                addedAt: DateTime.utc(2026, 8, 2),
              ),
            );
      }
    }

    FakeVpnService linking(Set<VpnEngine> engines) {
      final linked = FakeVpnService(engines: engines);
      container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(linked)],
      );
      return linked;
    }

    test('hands the core every provider on one engine and says so', () async {
      final linked = linking({VpnEngine.xray, VpnEngine.mihomo});
      await seed();
      await settings().setXrayBalancerStrategy('random');
      await settings().setMihomoBalancerStrategy('fallback');

      await controller().selectAllProviders();
      expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());

      expect(linked.connected!.map((server) => server.host), [
        'own.example.com',
        'remote.example.com',
        'hy.example.com',
      ]);
      expect(linked.xrayStrategy, 'random');
      expect(linked.mihomoStrategy, 'fallback');
      expect(linked.scope, isA<EveryProviderServers>());
      expect(await settings().readConnectedServerIds(), hasLength(3));
    });

    Future<({int ownProviderId, int remoteId, int userGroupId})>
    seedProviderGroups() async {
      final servers = await db.select(db.servers).get();
      final ownProviderId =
          servers.firstWhere((s) => s.host == 'own.example.com').providerId;
      final remoteId =
          servers.firstWhere((s) => s.host == 'remote.example.com').providerId;
      await db
          .into(db.ruleGroups)
          .insert(
            RuleGroupsCompanion.insert(
              providerId: Value(remoteId),
              position: const Value(1),
            ),
          );
      final userGroupId = valueOf(
        await RuleRepository(
          db,
        ).createEmptyGroup('Remote only', defaultGroupTitle: 'My rules'),
      );
      valueOf(
        await RuleRepository(
          db,
        ).setGroupAppliesToServerGroups(userGroupId, {remoteId}),
      );
      return (
        ownProviderId: ownProviderId,
        remoteId: remoteId,
        userGroupId: userGroupId,
      );
    }

    test(
      'Auto leaves out the groups that miss a provider of the pool',
      () async {
        final linked = linking({VpnEngine.xray, VpnEngine.mihomo});
        await seed();
        await seedProviderGroups();
        await settings().setDesktopAdvanced(true);

        await controller().selectAllProviders();
        expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());

        expect(linked.scope, isA<EveryProviderServers>());
        expect(
          [
            for (final group in groupsInForce(
              groups: linked.groups,
              scope: linked.scope!,
            ))
              group.group.isDefault,
          ],
          [true],
        );
      },
    );

    test("a user's group reaches the engine on a server of a provider in its "
        'set', () async {
      final linked = linking({VpnEngine.xray, VpnEngine.mihomo});
      await seed();
      final providers = await seedProviderGroups();
      await settings().setDesktopAdvanced(true);
      final remote = (await db.select(db.servers).get()).firstWhere(
        (server) => server.host == 'remote.example.com',
      );

      await controller().selectServer(remote.id);
      expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());

      expect(
        linked.scope,
        isA<ProviderServers>().having(
          (scope) => scope.providerId,
          'providerId',
          providers.remoteId,
        ),
      );
      expect([
        for (final group in groupsInForce(
          groups: linked.groups,
          scope: linked.scope!,
        ))
          group.group.id,
      ], containsAll([providers.userGroupId]));
      expect(
        [
          for (final group in groupsInForce(
            groups: linked.groups,
            scope: linked.scope!,
          ))
            group.group.providerId,
        ],
        [null, providers.remoteId, null],
      );
    });

    test('leaves out the links the only linked engine cannot carry', () async {
      final linked = linking({VpnEngine.xray});
      await seed();

      await controller().selectAllProviders();
      expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());

      expect(linked.connected!.map((server) => server.host), [
        'own.example.com',
        'remote.example.com',
      ]);
      expect(await settings().readConnectedServerIds(), hasLength(2));
    });

    final autoChoices = <
      (
        String,
        Future<void> Function(
          HomeController controller,
          ConfigRepository configs,
          int providerId,
        ),
        ServerSelection Function(int providerId),
        List<ServerProtocol>,
      )
    >[
      (
        'every provider',
        (controller, configs, providerId) => controller.selectAllProviders(),
        (providerId) => const SelectedAllProviders(),
        [ServerProtocol.vless],
      ),
      (
        'a provider',
        (controller, configs, providerId) =>
            controller.selectGroupAuto(ProviderGroupKey(providerId)),
        (providerId) => SelectedBalancer.ofProvider(providerId),
        [ServerProtocol.vless],
      ),
      (
        'Favourites',
        (controller, configs, providerId) async {
          for (final provider in await configs.loadProviders()) {
            for (final server in provider.servers) {
              await configs.toggleServerFavourite(server.id);
            }
          }
          await controller.selectGroupAuto(GroupKey.favourites);
        },
        (providerId) => const SelectedBalancer(GroupKey.favourites),
        [ServerProtocol.vless],
      ),
    ];

    for (final (name, choose, selectionOf, underXray) in autoChoices) {
      test(
        'returning the engine to Auto keeps the Auto of $name selected',
        () async {
          final linked = linking({VpnEngine.xray, VpnEngine.mihomo});
          await controller().addConfigs(xrayCarriedLink('vless', 'ordinary'));
          await controller().addConfigs(
            File('test/fixtures/amnezia.conf').readAsStringSync(),
          );
          final configs = container.read(configRepositoryProvider);
          final providerId = (await configs.loadProviders()).first.provider.id;
          final autoSelection = selectionOf(providerId);
          await choose(controller(), configs, providerId);
          expect(
            container.read(homeControllerProvider).selection,
            autoSelection,
          );

          valueOf(await settings().setEngineMode(EngineMode.xray));
          valueOf(await controller().connect());
          expect(linked.connected!.map((server) => server.protocol), underXray);
          linked.emit(VpnStatus.connected);
          final reportedServer = liveServer('ordinary');
          linked.emitSelection(
            reportedPool(servers: [reportedServer], selected: reportedServer),
          );
          await pumpEventQueue();

          await controller().disconnect();
          linked.emit(VpnStatus.disconnected);
          await pumpEventQueue();
          valueOf(await settings().setEngineMode(EngineMode.auto));

          expect(
            container.read(homeControllerProvider).selection,
            autoSelection,
          );
          expect(await settings().readSelection(), autoSelection);
          valueOf(await controller().connect());
          expect(linked.preferences?.engineMode, EngineMode.auto);
          expect(
            linked.connected!.map((server) => server.protocol),
            unorderedEquals([ServerProtocol.vless, ServerProtocol.amneziaWg]),
          );
          expect(
            container.read(homeControllerProvider).selection,
            autoSelection,
          );
          expect(await settings().readSelection(), autoSelection);
        },
      );
    }

    test('is stored and comes back after a restart', () async {
      await seed();
      await controller().selectAllProviders();

      final restarted = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      restarted.listen(
        homeControllerProvider,
        (_, _) {},
        fireImmediately: true,
      );
      await pumpEventQueue();

      expect(
        restarted.read(homeControllerProvider).selection,
        const SelectedAllProviders(),
      );
    });

    test('is dropped once no server is left', () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;
      await controller().selectAllProviders();

      await controller().deleteServer(server.id);

      expect(container.read(homeControllerProvider).selection, isNull);
    });
  });

  test('a connect carries the settings and the user group', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;

    await controller().selectServer(server.id);
    expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());

    expect(vpn.preferences, isNotNull);
    expect(vpn.groups.single.group.providerId, isNull);
    expect(vpn.groups.single.group.isDefault, isTrue);
    expect(vpn.scope, isA<ProviderServers>());
    expect(vpn.geoAssetsDir, '');
  });

  test('a connect in Standard uses the engine Advanced pinned', () async {
    await settings().setEngineMode(EngineMode.xray);
    await settings().setDesktopAdvanced(false);
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;

    await controller().selectServer(server.id);
    expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());

    expect(vpn.preferences?.engineMode, EngineMode.xray);
    expect(vpn.preferences?.desktopAdvanced, isFalse);
  });

  test('a geo rule builds the assets directory and passes it on', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;
    await _seedUserGeoRules(db);

    final geoVpn = FakeVpnService();
    final geoContainer = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(geoVpn),
        geoPipelineProvider.overrideWithValue(
          _FakeGeoPipeline(
            const Ok(
              GeoAssets(
                directory: '/geo/v1',
                hasGeoip: true,
                hasGeosite: false,
              ),
            ),
          ),
        ),
      ],
    );
    final geoController = geoContainer.read(homeControllerProvider.notifier);

    await geoController.selectServer(server.id);
    expect(await geoController.connect(), isA<Ok<void, ConnectFailure>>());

    expect(geoVpn.geoAssetsDir, '/geo/v1');
  });

  group('while a pressed Connect still prepares', () {
    for (final automatic in [false, true]) {
      test(
        '${automatic ? 'an automatic' : 'a manual'} start shows Connecting before '
        'the core reports, and a press cancels it',
        () async {
          await controller().addConfigs('vless://uuid@a.example.com:443#A');
          final server = (await db.select(db.servers).get()).single;
          await controller().selectServer(server.id);
          container.listen(connectionPhaseProvider, (_, _) {});
          await pumpEventQueue();
          final gate = vpn.connectGate = Completer<void>();

          final connecting =
              automatic
                  ? controller().connectStoredSelection()
                  : controller().connect();
          expect(
            container.read(connectionPhaseProvider),
            ConnectionPhase.connecting,
          );
          await pumpEventQueue();
          expect(vpn.elevationAllowed, [true]);
          expect(vpn.status.status, VpnStatus.disconnected);

          final cancelled = controller().disconnect();
          expect(
            container.read(connectionPhaseProvider),
            ConnectionPhase.disconnecting,
          );
          expect(
            container.read(statusPhaseProvider),
            ConnectionPhase.disconnected,
          );
          await cancelled;
          gate.complete();
          await connecting;
          expect(vpn.connected, isNull);
          expect(vpn.elevationAllowed, [true]);
        },
      );
    }

    group('and the app is closed, ends quietly', () {
      late HomeController closing;

      setUp(() async {
        await controller().addConfigs('vless://uuid@a.example.com:443#A');
        final server = (await db.select(db.servers).get()).single;
        await controller().selectServer(server.id);
        closing = controller();
      });

      test('before the core is asked', () async {
        final connecting = closing.connect();
        container.dispose();

        expect(await connecting, isA<Ok<void, ConnectFailure>>());
        expect(vpn.connected, isNull);
      });

      test('where the core then refuses it', () async {
        final gate = vpn.connectGate = Completer<void>();
        final connecting = closing.connect();
        await pumpEventQueue();
        expect(vpn.elevationAllowed, [true]);
        container.dispose();
        vpn.failure = const TunnelSetupFailed();
        gate.complete();

        expect(await connecting, isA<Ok<void, ConnectFailure>>());
      });

      test('in a change nobody asked for', () async {
        await closing.connect();
        vpn.emit(VpnStatus.connected);
        await pumpEventQueue();
        final changing = closing.reconnectForChange();
        await Future<void>.value();
        container.dispose();

        expect(await changing, anyOf(isNull, isA<Ok<void, ConnectFailure>>()));
        expect(vpn.disconnects, 0);
      });
    });

    test('a refusal before the core reports ends the pending start', () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;
      await controller().selectServer(server.id);
      container.listen(connectionPhaseProvider, (_, _) {});
      await pumpEventQueue();
      final gate = vpn.connectGate = Completer<void>();
      vpn.failure = const ServiceNotRunning();

      final connecting = controller().connect();
      await pumpEventQueue();
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.connecting,
      );
      gate.complete();
      expect(
        await connecting,
        isA<Err<void, ConnectFailure>>().having(
          (result) => result.failure,
          'failure',
          isA<ServiceNotRunning>(),
        ),
      );
      expect(container.read(connectionPhaseProvider), ConnectionPhase.error);
      expect(container.read(activeConnectionProvider).handedOver, isNull);
    });

    for (final (stopped, stop) in [
      ('Disconnect', (HomeController home) => home.disconnect()),
      ('a takeover', (HomeController home) => home.takenByAnotherVpn()),
    ]) {
      test('$stopped starts nothing on one server', () async {
        await controller().addConfigs('vless://uuid@a.example.com:443#A');
        final server = (await db.select(db.servers).get()).single;
        await _seedUserGeoRules(db);
        final gate = Completer<void>();
        final held = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(vpn),
            geoPipelineProvider.overrideWithValue(
              _FakeGeoPipeline(
                const Ok(
                  GeoAssets(
                    directory: '/geo/v1',
                    hasGeoip: true,
                    hasGeosite: false,
                  ),
                ),
                gate: gate,
              ),
            ),
          ],
        );
        final home = held.read(homeControllerProvider.notifier);
        await home.selectServer(server.id);
        final connecting = home.connect();
        await pumpEventQueue();
        final active = held.read(activeConnectionProvider);
        expect(active.carries(server), isTrue);

        await stop(home);
        gate.complete();

        expect(await connecting, isA<Ok<void, ConnectFailure>>());
        expect(vpn.connected, isNull);
        expect(active.carries(server), isFalse);
      });

      test('$stopped starts and records nothing on Auto', () async {
        await addUncheckedConfigs(
          'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
        );
        await controller().selectAllProviders();
        final gate = vpn.linkCheckGate = Completer<void>();
        final connecting = controller().connect();
        await pumpEventQueue();
        expect(vpn.checkedLinkBatches, isNotEmpty);

        await stop(controller());
        gate.complete();

        expect(await connecting, isA<Ok<void, ConnectFailure>>());
        expect(vpn.connected, isNull);
        final active = container.read(activeConnectionProvider);
        expect(active.handedOver, isNull);
        expect(active.disconnectedByHand, stopped == 'Disconnect');
      });
    }
  });

  group('a start that other presses and picks meet', () {
    late List<SavedServer> servers;

    setUp(() async {
      await addUncheckedConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      servers = await db.select(db.servers).get();
      await controller().selectServer(servers.first.id);
      container.listen(connectionPhaseProvider, (_, _) {});
      await pumpEventQueue();
    });

    test('a Connect after a cancel the core is still answering keeps the '
        'record of the new start', () async {
      final held = vpn.connectGate = Completer<void>();
      final stopGate = vpn.stopGate = Completer<void>();
      final first = controller().connect();
      await pumpEventQueue();
      final active = container.read(activeConnectionProvider);
      expect(active.handedOver, [servers.first.id]);

      final stopping = controller().disconnect();
      await pumpEventQueue();
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.disconnecting,
      );
      expect(container.read(statusPhaseProvider), ConnectionPhase.disconnected);
      final second = controller().connect();
      await pumpEventQueue();
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.connecting,
      );
      expect(active.handedOver, [servers.first.id]);

      stopGate.complete();
      await stopping;
      vpn.connectGate = null;
      held.complete();
      await Future.wait([first, second]);

      expect(active.handedOver, [servers.first.id]);
      expect(active.disconnectedByHand, isFalse);
      expect(vpn.connected, isNotNull);
    });

    group('while a session is being stopped', () {
      late Completer<void> stopGate;
      late Future<void> stopping;

      setUp(() async {
        vpn.reportsSteps = true;
        await controller().connect();
        expect(vpn.connected?.single.name, 'A');
        stopGate = vpn.stopGate = Completer<void>();
        stopping = controller().disconnect();
        await pumpEventQueue();
        expect(vpn.status.status, VpnStatus.connected);
      });

      test('a pick is stored and starts nothing', () async {
        final picked = controller().selectServer(servers.last.id);
        await pumpEventQueue();
        stopGate.complete();
        await stopping;

        expect(await picked, isA<Ok<void, ConnectFailure>>());
        expect(vpn.elevationAllowed, hasLength(1));
        expect(vpn.status.status, VpnStatus.disconnected);
        expect(
          container.read(activeConnectionProvider).disconnectedByHand,
          isTrue,
        );
        expect(
          await settings().readSelection(),
          SelectedServer(servers.last.id),
        );
      });

      test('a pick over a Connect that waits starts once after it', () async {
        final connecting = controller().connect();
        final picked = controller().selectServer(servers.last.id);
        await pumpEventQueue();
        expect(vpn.elevationAllowed, hasLength(1));
        expect(container.read(sessionStartProvider), PendingStart.afterStop);

        stopGate.complete();
        await Future.wait([stopping, connecting, picked]);

        expect(vpn.elevationAllowed, hasLength(2));
        expect(vpn.replacements, isEmpty);
        expect(vpn.connected?.single.name, 'B');
        expect(vpn.status.status, VpnStatus.connected);
      });

      for (final (name, wait) in [
        (
          'a Connect',
          () async {
            await controller().selectServer(servers.last.id);
            return controller().connect();
          },
        ),
        (
          'a pick over a Connect',
          () {
            unawaited(controller().connect());
            return controller().selectServer(servers.last.id);
          },
        ),
      ]) {
        test('$name that waits ends when its server is deleted', () async {
          final waiting = wait();
          await pumpEventQueue();
          expect(
            container.read(connectionPhaseProvider),
            ConnectionPhase.connecting,
          );

          final deleted = await controller().deleteServer(servers.last.id);
          expect(deleted, isA<Ok<SavedServer, RepositoryFailure>>());
          expect(
            container.read(connectionPhaseProvider),
            ConnectionPhase.disconnecting,
          );
          stopGate.complete();
          await stopping;
          expect(await waiting, isA<Ok<void, ConnectFailure>>());
          await pumpEventQueue();

          expect(vpn.elevationAllowed, hasLength(1));
          expect(vpn.status.status, VpnStatus.disconnected);
          expect(
            container.read(activeConnectionProvider).disconnectedByHand,
            isTrue,
          );
          expect(
            container.read(homeControllerProvider).selection,
            const SelectedAllProviders(),
          );
        });
      }

      test('a Connect that waits ends when its group is emptied', () async {
        final group = ProviderGroupKey(servers.first.providerId);
        await controller().selectGroupAuto(group);
        final waiting = controller().connect();
        await pumpEventQueue();
        // The session's own server cannot be deleted while it runs.
        container.read(activeConnectionProvider).ended();
        vpn.reportedSelection = null;
        for (final server in servers) {
          await controller().deleteServer(server.id);
        }
        expect(await db.select(db.servers).get(), isEmpty);
        expect(
          container.read(connectionPhaseProvider),
          ConnectionPhase.disconnecting,
        );
        stopGate.complete();
        await stopping;

        expect(await waiting, isA<Ok<void, ConnectFailure>>());
        expect(vpn.elevationAllowed, hasLength(1));
      });

      for (final (name, change) in [
        ('server', () => controller().selectServer(servers.last.id)),
        ('mode', () => controller().reconnect()),
      ]) {
        test('a $name change over a Connect that waits meets a stop that '
            'failed', () async {
          final connecting = controller().connect();
          final changed = change();
          final failed = expectLater(stopping, throwsStateError);
          stopGate.completeError(StateError('the stop failed'));
          await failed;

          expect(await connecting, isA<Ok<void, ConnectFailure>>());
          expect(await changed, isA<Ok<void, ConnectFailure>>());
          expect(container.read(sessionStartProvider), PendingStart.none);
          expect(vpn.elevationAllowed, hasLength(1));
          expect(
            container.read(activeConnectionProvider).disconnectedByHand,
            isTrue,
          );
          expect(
            container.read(connectionPhaseProvider),
            ConnectionPhase.connected,
          );
          expect(
            container.read(homeControllerProvider).selection,
            SelectedServer(servers.first.id),
          );
        });
      }

      test('the tray goes on naming the server being stopped', () async {
        final names = <String?>[];
        container.listen(trayConnectionProvider, (_, next) {
          if (next.phase == ConnectionPhase.disconnecting) {
            names.add(next.server);
          }
        });
        await pumpEventQueue();
        // The server list is read by now.
        names.clear();
        await controller().selectServer(servers.last.id);
        await pumpEventQueue();
        expect(container.read(trayConnectionProvider).server, 'A');

        stopGate.complete();
        await stopping;
        await pumpEventQueue();
        expect(names, everyElement('A'));
        expect(container.read(trayConnectionProvider).server, 'B');
      });

      test(
        'servers deleted after their configs were read do not start',
        () async {
          await controller().selectAllProviders();
          final gate = vpn.linkCheckGate = Completer<void>();
          final connecting = controller().connect();
          stopGate.complete();
          await stopping;
          await pumpEventQueue();
          expect(vpn.checkedLinkBatches, isNotEmpty);

          for (final server in servers) {
            expect(
              await controller().deleteServer(server.id),
              isA<Ok<SavedServer, RepositoryFailure>>(),
            );
          }
          gate.complete();

          expect(await connecting, isA<Err<void, ConnectFailure>>());
          expect(vpn.elevationAllowed, hasLength(1));
          expect(container.read(activeConnectionProvider).isLive, isFalse);
        },
      );

      test('a second Disconnect ends the pick that waits', () async {
        final connecting = controller().connect();
        final picked = controller().selectServer(servers.last.id);
        await pumpEventQueue();
        final again = controller().disconnect();
        stopGate.complete();
        await Future.wait([stopping, connecting, picked, again]);

        expect(vpn.elevationAllowed, hasLength(1));
        expect(vpn.status.status, VpnStatus.disconnected);
      });
    });

    test(
      'a Connect joins an automatic start instead of cancelling it',
      () async {
        final gate = vpn.connectGate = Completer<void>();
        final automatic = controller().connectStoredSelection();
        await pumpEventQueue();

        final pressed = controller().connect();
        await pumpEventQueue();
        expect(
          container.read(connectionPhaseProvider),
          ConnectionPhase.connecting,
        );
        gate.complete();

        expect(await pressed, isA<Ok<void, ConnectFailure>>());
        expect(await automatic, isA<Ok<void, ConnectFailure>>());
        expect(vpn.connected?.single.name, 'A');
        expect(vpn.elevationAllowed, [true]);
      },
    );

    test('only a press on Connect may enable a disabled service', () async {
      await controller().connect();
      await controller().reconnect();
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();
      await controller().reconnectForChange();
      await controller().disconnect();
      await controller().connectStoredSelection();
      await controller().disconnect();
      await controller().connectWithoutDisclosure();

      expect(vpn.serviceEnabling, [true, false, false, false, true]);
    });

    test('an automatic start answers with the answer of the manual one it '
        'finds under way', () async {
      final gate = vpn.connectGate = Completer<void>();
      vpn.failure = const ServiceNotRunning();
      final manual = controller().connect();
      await pumpEventQueue();

      final automatic = controller().connectStoredSelection();
      await pumpEventQueue();
      gate.complete();

      expect(failureOf(await manual), isA<ServiceNotRunning>());
      expect(failureOf(await automatic), isA<ServiceNotRunning>());
      expect(vpn.elevationAllowed, [true]);
    });

    test(
      'a server picked while the start prepares is the one connected',
      () async {
        await controller().selectAllProviders();
        final gate = vpn.linkCheckGate = Completer<void>();
        final connecting = controller().connect();
        await pumpEventQueue();
        expect(vpn.checkedLinkBatches, isNotEmpty);

        final picked = controller().selectServer(servers.last.id);
        await pumpEventQueue();
        gate.complete();
        await picked;
        await connecting;
        await pumpEventQueue();

        expect(vpn.connected?.single.name, 'B');
        expect(vpn.elevationAllowed, [true]);
        expect(container.read(activeConnectionProvider).handedOver, [
          servers.last.id,
        ]);
      },
    );

    test(
      'a Disconnect after a Connect that joined ends the one start',
      () async {
        final gate = vpn.connectGate = Completer<void>();
        final first = controller().connect();
        final joined = controller().connect();
        await pumpEventQueue();

        await controller().disconnect();
        gate.complete();
        await Future.wait([first, joined]);

        expect(vpn.connected, isNull);
        expect(
          container.read(connectionPhaseProvider),
          ConnectionPhase.disconnected,
        );
      },
    );

    test('an automatic start reads the selection again when the first read '
        'failed', () async {
      await settings().setSelection(SelectedServer(servers.last.id));
      final reopened = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          settingsRepositoryProvider.overrideWith(
            (ref) => _FailsFirstSelectionRead(db),
          ),
        ],
      );
      final home = reopened.read(homeControllerProvider.notifier);
      await pumpEventQueue();
      expect(reopened.read(homeControllerProvider).selection, isNull);

      expect(
        await home.connectStoredSelection(),
        isA<Ok<void, ConnectFailure>>(),
      );
      expect(vpn.connected?.single.name, 'B');
    });
  });

  test('a disconnected connect that fails late leaves the next one its '
      'record', () async {
    await controller().addConfigs(
      'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
    );
    final [first, second] = await db.select(db.servers).get();
    await _seedUserGeoRules(db);
    final gate = Completer<void>();
    final held = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        geoPipelineProvider.overrideWithValue(
          _FakeGeoPipeline(const Err(GeoSourceNotFetched(1)), gate: gate),
        ),
      ],
    );
    final home = held.read(homeControllerProvider.notifier);
    await home.selectServer(first.id);
    final stalled = home.connect();
    await pumpEventQueue();
    await home.disconnect();

    await db
        .update(db.ruleGroups)
        .write(const RuleGroupsCompanion(enabled: Value(false)));
    await home.selectServer(second.id);
    expect(await home.connect(), isA<Ok<void, ConnectFailure>>());
    final active = held.read(activeConnectionProvider);
    expect(active.handedOver, [second.id]);

    gate.complete();
    await stalled;
    expect(active.handedOver, [second.id]);
  });

  group('geo rules at connect', () {
    late int serverId;
    setUp(() async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      serverId = (await db.select(db.servers).get()).single.id;
      await _seedUserGeoRules(db);
    });

    Future<
      ({
        FakeVpnService vpn,
        ProviderContainer container,
        Result<void, ConnectFailure> result,
      })
    >
    connectWith(Result<GeoAssets, GeoPipelineFailure> built) async {
      final geoVpn = FakeVpnService();
      final geoContainer = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(geoVpn),
          geoPipelineProvider.overrideWithValue(_FakeGeoPipeline(built)),
        ],
      );
      final geoController = geoContainer.read(homeControllerProvider.notifier);
      await geoController.selectServer(serverId);
      final result = await geoController.connect();
      return (vpn: geoVpn, container: geoContainer, result: result);
    }

    List<String> geoValues(FakeVpnService vpn) => [
      for (final group in vpn.groups)
        for (final rule in group.rules)
          if (rule.kind == RuleKind.geoip) rule.value,
    ];

    const holding = GeoAssets(
      directory: '/geo/v1',
      hasGeoip: true,
      hasGeosite: false,
      geoipFiles: [
        GeoFileSlice(namespace: 'gabcdef012345_', tags: {'gabcdef012345_tag0'}),
      ],
    );
    const lacking = GeoAssets(
      directory: '/geo/v1',
      hasGeoip: true,
      hasGeosite: false,
      geoipFiles: [GeoFileSlice(namespace: 'gabcdef012345_', tags: <String>{})],
    );

    Future<int> providerGroup({String? geoipUrl, String? geositeUrl}) async {
      final providerId = (await db.select(db.servers).get()).first.providerId;
      final group = await db
          .into(db.ruleGroups)
          .insertReturning(
            RuleGroupsCompanion.insert(
              providerId: Value(providerId),
              geoipUrl: Value(geoipUrl),
              geositeUrl: Value(geositeUrl),
            ),
          );
      return group.id;
    }

    Future<void> setCatchAll(CatchAll catchAll) => (db.update(db.appSettings)
      ..where(
        (row) => row.id.equals(settingsRowId),
      )).write(AppSettingsCompanion(catchAll: Value(catchAll)));

    test('a preparation a disconnect ended deletes no other version', () async {
      final gate = Completer<void>();
      final pipeline = _FakeGeoPipeline(const Ok(holding), gate: gate);
      final held = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          geoPipelineProvider.overrideWithValue(pipeline),
        ],
      );
      final home = held.read(homeControllerProvider.notifier);
      await home.selectServer(serverId);
      final stalled = home.connect();
      await pumpEventQueue();
      await home.disconnect();
      gate.complete();
      await stalled;
      await pumpEventQueue();
      expect(pipeline.keptVersions, isEmpty);
      expect(pipeline.sweeps, 0);

      expect(await home.connect(), isA<Ok<void, ConnectFailure>>());
      expect(pipeline.keptVersions, ['/geo/v1']);
      expect(pipeline.pruneIsCurrent!(), isTrue);
      await home.disconnect();
      expect(pipeline.pruneIsCurrent!(), isFalse);
    });

    test('a tag the built file holds reaches the core in its file\'s '
        'namespace', () async {
      final connected = await connectWith(const Ok(holding));

      expect(connected.result, isA<Ok<void, ConnectFailure>>());
      expect(geoValues(connected.vpn), ['gabcdef012345_tag0']);
    });

    test('a tag the built file lacks does not reach the core', () async {
      final connected = await connectWith(const Ok(lacking));

      expect(connected.result, isA<Ok<void, ConnectFailure>>());
      expect(geoValues(connected.vpn), isEmpty);
    });

    group('when the build fails', () {
      const failed = Err<GeoAssets, GeoPipelineFailure>(GeoSourceNotFetched(1));
      Future<void> reseed(List<RuleOutcome> outcomes) async {
        await db.delete(db.rules).go();
        await _seedUserGeoRules(db, outcomes: outcomes);
      }

      Future<Set<int>> allRuleIds() async => {
        for (final rule in await db.select(db.rules).get()) rule.id,
      };

      Future<void> seedProviderRule(RuleOutcome outcome) async {
        final groupId = await providerGroup(
          geoipUrl: 'https://provider.test/geoip.dat',
        );
        await db
            .into(db.rules)
            .insert(
              RulesCompanion.insert(
                groupId: groupId,
                kind: RuleKind.geoip,
                value: 'provider-tag',
                outcome: outcome,
              ),
            );
      }

      for (final outcome in RuleOutcome.values) {
        for (final catchAll in CatchAll.values) {
          test('a user\'s ${outcome.name} rule connects without it and is '
              'marked in ${catchAll.name}', () async {
            await reseed([outcome]);
            await setCatchAll(catchAll);

            final connected = await connectWith(failed);

            expect(connected.result, isA<Ok<void, ConnectFailure>>());
            expect(geoValues(connected.vpn), isEmpty);
            expect(connected.vpn.geoRuleIdsWithoutFile, await allRuleIds());
          });
        }
      }

      test('a provider rule of any outcome is left out and marked beside a '
          'user\'s direct one', () async {
        await reseed([RuleOutcome.direct]);
        await seedProviderRule(RuleOutcome.reject);

        final connected = await connectWith(failed);

        expect(connected.result, isA<Ok<void, ConnectFailure>>());
        expect(connected.vpn.geoRuleIdsWithoutFile, await allRuleIds());
      });

      test(
        'a disabled group\'s rule is not marked with no build at all',
        () async {
          await reseed([RuleOutcome.direct]);
          await (db.update(db.ruleGroups)..where(
            (g) => g.providerId.isNull(),
          )).write(const RuleGroupsCompanion(enabled: Value(false)));

          final connected = await connectWith(failed);

          expect(connected.result, isA<Ok<void, ConnectFailure>>());
          expect(connected.vpn.geoRuleIdsWithoutFile, isEmpty);
        },
      );

      test('a disabled group\'s rule is not marked after a build', () async {
        await reseed([RuleOutcome.direct]);
        await (db.update(db.ruleGroups)..where(
          (g) => g.providerId.isNull(),
        )).write(const RuleGroupsCompanion(enabled: Value(false)));
        await seedProviderRule(RuleOutcome.reject);

        final connected = await connectWith(const Ok(holding));

        expect(connected.result, isA<Ok<void, ConnectFailure>>());
        expect(connected.vpn.geoRuleIdsWithoutFile, isEmpty);
      });

      group('with rules left out', () {
        setUp(() async {
          await reseed([RuleOutcome.reject]);
          await seedProviderRule(RuleOutcome.reject);
        });

        const besideAnother = Ok<GeoAssets, GeoPipelineFailure>(
          GeoAssets(directory: '/geo/v1', hasGeoip: true, hasGeosite: false),
        );

        for (final (cause, built)
            in const <(String, Result<GeoAssets, GeoPipelineFailure>)>[
              ('no file has come', failed),
              ('the held file is gone', Err(GeoBlobMissing(1))),
              ('other files were built', besideAnother),
            ]) {
          test('the shell is not warned where $cause', () async {
            final connected = await connectWith(built);

            expect(connected.result, isA<Ok<void, ConnectFailure>>());
            expect(connected.vpn.geoRuleIdsWithoutFile, await allRuleIds());
            expect(_warningOf(connected.container), isNull);
          });
        }

        for (final (failure, warning)
            in const <(GeoPipelineFailure, GeoWarning)>[
              (
                GeoSourceUnavailable(GeoSourceMissing(1)),
                GeoWarning.preparationFailed,
              ),
              (GeoDatUnparseable(1), GeoWarning.preparationFailed),
              (GeoSliceUnsound(), GeoWarning.preparationFailed),
              (GeoAssetsUnwritable(), GeoWarning.preparationFailed),
            ]) {
          test('the shell is warned of ${failure.runtimeType}', () async {
            final connected = await connectWith(Err(failure));

            expect(connected.result, isA<Ok<void, ConnectFailure>>());
            expect(_warningOf(connected.container), warning);
          });
        }
      });

      test('a connect refused for a rule no engine takes warns the shell of '
          'nothing', () async {
        await _seedUnmatchableRoute(db);

        final connected = await connectWith(const Err(GeoAssetsUnwritable()));

        expect(failureOf(connected.result), isA<RuleUnbuildable>());
        expect(_warningOf(connected.container), isNull);
      });
    });

    group('a provider\'s rule to a named server', () {
      const namespace = 'gabcdef012345_';
      const listed = '${namespace}netflix';
      GeoAssets built(GeoFileSlice slice) => GeoAssets(
        directory: '/geo/v1',
        hasGeoip: false,
        hasGeosite: slice.namespace != null,
        geositeFiles: [slice],
      );
      final notFetched = built(const GeoFileSlice.skipped());
      final stillComing = built(
        const GeoFileSlice(
          namespace: namespace,
          tags: <String>{},
          waiting: {'netflix'},
        ),
      );
      final noCategory = built(
        const GeoFileSlice(namespace: namespace, tags: <String>{}),
      );
      final holdingNetflix = built(
        const GeoFileSlice(namespace: namespace, tags: {listed}),
      );

      setUp(() => db.delete(db.rules).go());

      Future<int> providerSiteGroup() =>
          providerGroup(geositeUrl: 'https://provider.test/geosite.dat');

      /// A `geosite:` rule of the group [groupId] that routes to [kind]'s
      /// target; a server with no id is one the provider no longer has.
      Future<int> routeRule(
        int groupId, {
        String value = 'netflix',
        RuleTargetKind kind = RuleTargetKind.server,
        int? targetServer,
        List<int> hops = const [],
      }) async {
        final rule = await db
            .into(db.rules)
            .insertReturning(
              RulesCompanion.insert(
                groupId: groupId,
                kind: RuleKind.geosite,
                value: value,
                outcome: RuleOutcome.route,
              ),
            );
        final providerId = (await db.select(db.servers).get()).first.providerId;
        await db
            .into(db.ruleTargets)
            .insert(
              RuleTargetsCompanion.insert(
                ruleId: Value(rule.id),
                kind: kind,
                serverId: Value(targetServer),
                providerId: Value(
                  kind == RuleTargetKind.group ? providerId : null,
                ),
                name: const Value('Named'),
              ),
            );
        for (final (position, hop) in hops.indexed) {
          await db
              .into(db.ruleTargetHops)
              .insert(
                RuleTargetHopsCompanion.insert(
                  ruleId: rule.id,
                  position: position,
                  serverId: Value(hop),
                  label: const Value('Hop'),
                ),
              );
        }
        return rule.id;
      }

      List<String> sentValues(FakeVpnService vpn) => [
        for (final group in vpn.groups)
          for (final rule in group.rules) rule.value,
      ];

      for (final catchAll in CatchAll.values) {
        for (final (state, assets) in [
          ('not fetched', notFetched),
          ('still coming', stillComing),
        ]) {
          test('connects without it while its file is $state, in '
              '${catchAll.name}', () async {
            final ruleId = await routeRule(
              await providerSiteGroup(),
              targetServer: serverId,
            );
            await setCatchAll(catchAll);

            final connected = await connectWith(Ok(assets));

            expect(connected.result, isA<Ok<void, ConnectFailure>>());
            expect(sentValues(connected.vpn), isEmpty);
            expect(connected.vpn.geoRuleIdsWithoutFile, {ruleId});
          });
        }
      }

      test('connects without it when its file has no such category', () async {
        await routeRule(await providerSiteGroup(), targetServer: serverId);

        final connected = await connectWith(Ok(noCategory));

        expect(connected.result, isA<Ok<void, ConnectFailure>>());
        expect(sentValues(connected.vpn), isEmpty);
        expect(connected.vpn.geoRuleIdsWithoutFile, isEmpty);
      });

      test('connects without both when one waits and the file lacks the '
          'other\'s category', () async {
        final groupId = await providerSiteGroup();
        final waiting = await routeRule(groupId, targetServer: serverId);
        await routeRule(groupId, value: 'nowhere', targetServer: serverId);

        final connected = await connectWith(Ok(stillComing));

        expect(connected.result, isA<Ok<void, ConnectFailure>>());
        expect(sentValues(connected.vpn), isEmpty);
        expect(connected.vpn.geoRuleIdsWithoutFile, {waiting});
      });

      test('connects without it when the whole build fails', () async {
        final ruleId = await routeRule(
          await providerSiteGroup(),
          targetServer: serverId,
        );

        final connected = await connectWith(const Err(GeoSourceNotFetched(1)));

        expect(connected.result, isA<Ok<void, ConnectFailure>>());
        expect(sentValues(connected.vpn), isEmpty);
        expect(connected.vpn.geoRuleIdsWithoutFile, {ruleId});
        expect(_warningOf(connected.container), isNull);
      });

      for (final (target, kind) in [
        ('a group', RuleTargetKind.group),
        ('a chain', RuleTargetKind.chain),
        ('a server that is gone', RuleTargetKind.server),
      ]) {
        test(
          'sends no target for $target while its file is not there',
          () async {
            await routeRule(
              await providerSiteGroup(),
              kind: kind,
              hops:
                  kind == RuleTargetKind.chain
                      ? [serverId, serverId]
                      : const [],
            );

            final connected = await connectWith(Ok(notFetched));

            expect(connected.result, isA<Ok<void, ConnectFailure>>());
            expect(sentValues(connected.vpn), isEmpty);
          },
        );
      }

      test('a start with no press behind it connects without it', () async {
        await routeRule(await providerSiteGroup(), targetServer: serverId);
        final geoVpn = FakeVpnService();
        final system = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(geoVpn),
            geoPipelineProvider.overrideWithValue(
              _FakeGeoPipeline(Ok(notFetched)),
            ),
          ],
        );
        await settings().setSelection(SelectedServer(serverId));

        expect(
          await system
              .read(homeControllerProvider.notifier)
              .connectStoredSelection(),
          isA<Ok<void, ConnectFailure>>(),
        );
        await pumpEventQueue();

        expect(await settings().readConnectedServerIds(), [serverId]);
      });

      for (final (state, assets) in [
        ('not fetched', notFetched),
        ('without its category', noCategory),
      ]) {
        test('the user\'s own connects without it while its file is '
            '$state', () async {
          final own =
              await (db.select(db.ruleGroups)
                ..where((g) => g.providerId.isNull())).getSingle();
          await routeRule(own.id, targetServer: serverId);

          final connected = await connectWith(Ok(assets));

          expect(connected.result, isA<Ok<void, ConnectFailure>>());
          expect(sentValues(connected.vpn), isEmpty);
        });
      }

      test('a reconnect and a pick of another server replace the session '
          'while its file is not there', () async {
        await controller().addConfigs('vless://uuid@b.example.com:443#B');
        final other = (await db.select(db.servers).get()).last;
        await routeRule(await providerSiteGroup(), targetServer: serverId);
        vpn.reportsSteps = true;
        final running = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(vpn),
            geoPipelineProvider.overrideWithValue(
              _FakeGeoPipeline(Ok(notFetched)),
            ),
          ],
        );
        final home = running.read(homeControllerProvider.notifier);
        await home.selectServer(serverId);
        expect(await home.connect(), isA<Ok<void, ConnectFailure>>());
        await pumpEventQueue();

        expect(await home.reconnect(), isA<Ok<void, ConnectFailure>>());
        await pumpEventQueue();
        expect(await home.selectServer(other.id), isA<Ok<void, Object>>());
        await pumpEventQueue();

        expect(vpn.replacements, hasLength(2));
        expect(vpn.disconnects, 0);
        expect(sentValues(vpn), isEmpty);
      });

      test(
        'a reconnect with the file carries the rule to its target',
        () async {
          final ruleId = await routeRule(
            await providerSiteGroup(),
            targetServer: serverId,
          );
          vpn.reportsSteps = true;
          final pipeline = _FakeGeoPipeline(Ok(notFetched));
          final running = makeContainer(
            db,
            overrides: [
              vpnServiceProvider.overrideWithValue(vpn),
              geoPipelineProvider.overrideWithValue(pipeline),
            ],
          );
          final home = running.read(homeControllerProvider.notifier);
          await home.selectServer(serverId);
          expect(await home.connect(), isA<Ok<void, ConnectFailure>>());
          await pumpEventQueue();

          pipeline.result = Ok(holdingNetflix);
          expect(await home.reconnect(), isA<Ok<void, ConnectFailure>>());
          await pumpEventQueue();

          final group = vpn.groups.singleWhere(
            (group) => group.rules.isNotEmpty,
          );
          expect(sentValues(vpn), [listed]);
          expect(group.targets[ruleId]?.serverId, serverId);
        },
      );
    });

    group('over a running session', () {
      const failed = Err<GeoAssets, GeoPipelineFailure>(GeoSourceNotFetched(1));
      late _FakeGeoPipeline pipeline;
      late ProviderContainer running;
      late HomeController home;

      Future<void> seed(RuleOutcome outcome) async {
        await db.delete(db.rules).go();
        await _seedUserGeoRules(db, outcomes: [outcome]);
      }

      /// Connected with no rule in play, as before a geo rule is first added.
      setUp(() async {
        await db.delete(db.rules).go();
        vpn.reportsSteps = true;
        pipeline = _FakeGeoPipeline(failed);
        running = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(vpn),
            geoPipelineProvider.overrideWithValue(pipeline),
          ],
        );
        home = running.read(homeControllerProvider.notifier);
        await home.selectServer(serverId);
        expect(await home.connect(), isA<Ok<void, ConnectFailure>>());
        await pumpEventQueue();
      });

      Future<void> expectStillRunning() async {
        await pumpEventQueue();
        final active = running.read(activeConnectionProvider);
        expect(vpn.disconnects, 0);
        expect(vpn.replacements, isEmpty);
        expect(vpn.status.status, VpnStatus.connected);
        expect(active.handedOver, [serverId]);
        expect(active.selection, SelectedServer(serverId));
        expect(await settings().readConnectedServerIds(), [serverId]);
        expect(
          running.read(homeControllerProvider).selection,
          SelectedServer(serverId),
        );
        expect(pipeline.keptVersions, isEmpty);
        expect(pipeline.sweeps, 0);
        expect(_warningOf(running), isNull);
      }

      test(
        'a reconnect goes on without a block rule whose file is not there, and '
        'carries it once it is',
        () async {
          await seed(RuleOutcome.reject);

          expect(await home.reconnect(), isA<Ok<void, ConnectFailure>>());
          await pumpEventQueue();
          expect(vpn.replacements, hasLength(1));
          expect(vpn.groups.expand((group) => group.rules), isEmpty);

          pipeline.result = const Ok(holding);
          expect(await home.reconnect(), isA<Ok<void, ConnectFailure>>());
          await pumpEventQueue();

          expect(vpn.replacements, hasLength(2));
          expect(vpn.disconnects, 0);
          final rule = vpn.groups.expand((group) => group.rules).single;
          expect(rule.outcome, RuleOutcome.reject);
          expect(rule.value, 'gabcdef012345_tag0');
          expect(pipeline.keptVersions, ['/geo/v1']);
          expect(pipeline.sweeps, 1);
        },
      );

      test('a reconnect with a rule that cannot be built deletes no geo '
          'version', () async {
        await _seedUnmatchableRoute(db);

        expect(failureOf(await home.reconnect()), isA<RuleUnbuildable>());

        await expectStillRunning();
      });

      test('a switch the core rolled back deletes no geo version', () async {
        await seed(RuleOutcome.reject);
        pipeline.result = const Ok(holding);
        vpn.swapFailure = const SwitchFailed();

        expect(failureOf(await home.reconnect()), isA<SwitchFailed>());

        await expectStillRunning();
      });

      test('a pick refused for a rule returns the choice to the running '
          'server', () async {
        await _seedUnmatchableRoute(db);
        await home.addConfigs('vless://uuid@b.example.com:443#B');
        final other = (await db.select(db.servers).get()).last;
        expect(other.id, isNot(serverId));

        expect(
          failureOf(await home.selectServer(other.id)),
          isA<RuleUnbuildable>(),
        );

        await expectStillRunning();
        expect(await settings().readSelection(), SelectedServer(serverId));
      });

      for (final switched in [true, false]) {
        test(
          'a pick refused for a rule after an unconfirmed switch '
          'leaves the choice to the late answer, switched: $switched',
          () async {
            await home.addConfigs(
              'vless://uuid@b.example.com:443#B\nvless://uuid@c.example.com:443#C',
            );
            final servers = await db.select(db.servers).get();
            final requested = servers.firstWhere(
              (server) => server.name == 'B',
            );
            final refused = servers.firstWhere((server) => server.name == 'C');
            vpn.swapFailure = const SwitchUnconfirmed(requestId: 'change');
            await home.selectServer(requested.id);
            vpn.swapFailure = null;
            await _seedUnmatchableRoute(db);

            expect(
              failureOf(await home.selectServer(refused.id)),
              isA<RuleUnbuildable>(),
            );
            if (switched) {
              vpn.emitSwitched(id: 'change');
            } else {
              vpn.emitSwitchFailure(VpnSessionChangeReason.start, id: 'change');
            }
            await pumpEventQueue();

            final confirmed = switched ? requested.id : serverId;
            expect(vpn.disconnects, 0);
            expect(running.read(activeConnectionProvider).handedOver, [
              confirmed,
            ]);
            expect(
              running.read(homeControllerProvider).selection,
              SelectedServer(confirmed),
            );
            expect(await settings().readSelection(), SelectedServer(confirmed));
          },
        );
      }

      group('that is a proxy', () {
        setUp(() async {
          await settings().setConnectionMode(ConnectionMode.proxy);
          expect(await home.reconnect(), isA<Ok<void, ConnectFailure>>());
          await pumpEventQueue();
          vpn.replacements.clear();
        });

        test('a reconnect refused for a rule leaves it', () async {
          await _seedUnmatchableRoute(db);

          expect(failureOf(await home.reconnect()), isA<RuleUnbuildable>());

          await expectStillRunning();
          expect(
            running.read(activeConnectionProvider).proxy?.mode,
            ConnectionMode.proxy,
          );
        });
      });
    });
  });

  test('a geo file left out of the build still connects', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;
    await _seedUserGeoRules(db);

    final geoVpn = FakeVpnService();
    final geoContainer = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(geoVpn),
        geoPipelineProvider.overrideWithValue(
          _FakeGeoPipeline(
            const Ok(
              GeoAssets(
                directory: '/geo/v1',
                hasGeoip: true,
                hasGeosite: false,
              ),
            ),
          ),
        ),
      ],
    );
    final geoController = geoContainer.read(homeControllerProvider.notifier);

    await geoController.selectServer(server.id);
    expect(await geoController.connect(), isA<Ok<void, ConnectFailure>>());

    expect(geoVpn.geoAssetsDir, '/geo/v1');
  });

  /// Only the home screen watches the group stream, so an action that reads it
  /// waits on a provider disposed in the same turn from the other two
  /// destinations.
  test('connecting works with nothing watching the group stream', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;
    await controller().selectServer(server.id);

    expect(container.exists(configGroupsProvider), isFalse);
    expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());
    expect(vpn.connected!.single.rawLink, server.rawLink);
  });

  test('a selected balancer connects through the whole group', () async {
    await controller().addConfigs(
      'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
    );
    final servers = await db.select(db.servers).get();
    final providerId = servers.first.providerId;
    await settings().setXrayBalancerStrategy('leastping');

    await controller().selectGroupAuto(ProviderGroupKey(providerId));
    expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());

    expect(
      vpn.connected!.map((server) => server.rawLink),
      servers.map((server) => server.rawLink),
    );
    expect(vpn.xrayStrategy, 'leastping');
    expect(vpn.mihomoStrategy, isNull);
    expect(await settings().readConnectedServerIds(), [
      for (final server in servers) server.id,
    ]);
  });

  test('Auto connects through the 50 best servers of its pool', () async {
    const count = 4000;
    await controller().addConfigs(
      List.generate(
        count,
        (index) =>
            'vless://11111111-2222-3333-4444-555555555555@server-$index.example.com:443#S$index',
      ).join('\n'),
    );
    await pumpEventQueue();
    final servers = await db.select(db.servers).get();
    expect(servers, hasLength(count));
    servers.sort((a, b) => a.sortIndex.compareTo(b.sortIndex));
    final best = servers.sublist(count - 50);
    expect(
      await container.read(configRepositoryProvider).savePings([
        for (final server in servers.take(count - 50))
          ServerPing(serverId: server.id, alive: true, delayMs: 100),
        for (final server in best)
          ServerPing(serverId: server.id, alive: true, delayMs: 10),
      ]),
      isA<Ok>(),
    );

    await controller().selectGroupAuto(
      ProviderGroupKey(servers.first.providerId),
    );
    expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());

    expect(
      vpn.connected!.map((server) => server.rawLink),
      best.map((server) => server.rawLink),
    );
  });

  test(
    'a provider’s own fingerprint reaches the core with its servers',
    () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;
      await container
          .read(configRepositoryProvider)
          .setFingerprint(server.providerId, 'chrome');

      await controller().selectServer(server.id);
      await controller().connect();

      expect(vpn.fingerprint, 'chrome');
    },
  );

  test('a provider with no fingerprint of its own passes none', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;

    await controller().selectServer(server.id);
    await controller().connect();

    expect(vpn.fingerprint, isNull);
  });

  test('a failed connect leaves no record of servers handed over', () async {
    final failing = FakeVpnService(failure: const VpnPermissionDenied());
    final other = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(failing)],
    );
    final notifier = other.read(homeControllerProvider.notifier);
    await notifier.addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;
    await notifier.selectServer(server.id);

    await notifier.connect();
    await pumpEventQueue();

    expect(await settings().readConnectedServerIds(), isNull);
  });

  test('a disconnect clears the record of servers handed over', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;
    await controller().selectServer(server.id);
    await controller().connect();

    await controller().disconnect();
    await pumpEventQueue();

    expect(await settings().readConnectedServerIds(), isNull);
    expect(container.read(activeConnectionProvider).disconnectedByHand, isTrue);
  });

  test('a session end mid-handshake leaves no connected ids', () async {
    vpn.reportsSteps = true;
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final server = (await db.select(db.servers).get()).single;
    await controller().selectServer(server.id);
    final handshake = vpn.connectGate = Completer<void>();
    final subscription = container.listen(connectionPhaseProvider, (_, _) {});
    addTearDown(subscription.close);

    final connect = controller().connect();
    await pumpEventQueue();
    expect(container.read(connectionPhaseProvider), ConnectionPhase.connecting);
    expect(await settings().readConnectedServerIds(), [server.id]);

    await vpn.stopForEndSession(Future.value(const Ok(null)));
    handshake.complete();
    await connect;
    await pumpEventQueue();

    expect(await settings().readConnectedServerIds(), isNull);
  });

  test('always-on refuses a proxy and leaves the VPN running', () async {
    vpn.reportsSteps = true;
    final phases = container.listen(connectionPhaseProvider, (_, _) {});
    addTearDown(phases.close);
    await controller().addConfigs(oneServerLink);
    final server = (await db.select(db.servers).get()).single;
    await controller().selectServer(server.id);
    expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());
    await pumpEventQueue();
    expect(container.read(connectionPhaseProvider), ConnectionPhase.connected);

    await settings().setConnectionMode(ConnectionMode.proxy);
    vpn.swapFailure = const AlwaysOnRequiresTunnel();

    expect(
      failureOf(await controller().reconnect()),
      isA<AlwaysOnRequiresTunnel>(),
    );
    expect(container.read(connectionPhaseProvider), ConnectionPhase.connected);
    expect(container.read(runningSessionModeProvider), ConnectionMode.vpn);
    expect((await settings().read()).connectionMode, ConnectionMode.proxy);
    expect(vpn.disconnects, 0);
  });

  test('a proxy start stores a login when the stored one is blank', () async {
    await controller().addConfigs(oneServerLink);
    final server = (await db.select(db.servers).get()).single;
    await controller().selectServer(server.id);
    await db
        .update(db.appSettings)
        .write(
          const AppSettingsCompanion(
            connectionMode: Value(ConnectionMode.proxy),
            proxyLogin: Value(' '),
            proxyPassword: Value(' '),
          ),
        );

    expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());
    expect((await settings().read()).proxy.credentials, isNotNull);
  });

  test('a balancer whose group is gone reports nothing selected', () async {
    await controller().addConfigs('vless://uuid@a.example.com:443#A');
    final providerId = (await db.select(db.servers).get()).single.providerId;
    await controller().selectGroupAuto(ProviderGroupKey(providerId));

    await db.customStatement('DELETE FROM providers WHERE id = ?', [
      providerId,
    ]);

    expect(failureOf(await controller().connect()), isA<NothingSelected>());
  });

  group('deleting what the tunnel runs through', () {
    Future<List<SavedServer>> connectedThroughFirstOfTwo() async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      final servers = await db.select(db.servers).get();
      await controller().selectServer(servers.first.id);
      expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());
      return servers;
    }

    test('refuses the connected server and keeps it', () async {
      final servers = await connectedThroughFirstOfTwo();

      final result = await controller().deleteServer(servers.first.id);

      expect(failureOf(result), isA<ServerIsConnected>());
      expect(await db.select(db.servers).get(), hasLength(2));
      expect(
        container.read(homeControllerProvider).selectedServerId,
        servers.first.id,
      );
    });

    /// A refused replace leaves the tunnel on one server and the choice on
    /// another: the guard has to follow the tunnel.
    test('guards the connected server, not the selected one', () async {
      final servers = await connectedThroughFirstOfTwo();
      vpn.replaceRefused = true;

      await controller().selectServer(servers.last.id);

      expect(
        failureOf(await controller().deleteServer(servers.first.id)),
        isA<ServerIsConnected>(),
      );
      expect(
        await controller().deleteServer(servers.last.id),
        isA<Ok<void, RepositoryFailure>>(),
      );
    });

    test('permits it once disconnected', () async {
      final servers = await connectedThroughFirstOfTwo();

      await controller().disconnect();

      expect(
        await controller().deleteServer(servers.first.id),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await db.select(db.servers).get(), hasLength(1));
    });

    test('permits it after a stop in the middle of the handshake', () async {
      vpn.reportsSteps = true;
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;
      await controller().selectServer(server.id);
      final handshake = vpn.connectGate = Completer<void>();
      final subscription = container.listen(connectionPhaseProvider, (_, _) {});
      addTearDown(subscription.close);

      final connect = controller().connect();
      await pumpEventQueue();
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.connecting,
      );

      await controller().disconnect();
      handshake.complete();
      await connect;
      await pumpEventQueue();

      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.disconnected,
      );
      expect(
        await controller().deleteServer(server.id),
        isA<Ok<void, RepositoryFailure>>(),
      );
    });

    test('permits it once the tunnel drops on its own', () async {
      final servers = await connectedThroughFirstOfTwo();

      vpn.emit(VpnStatus.error);
      await pumpEventQueue();

      expect(
        await controller().deleteServer(servers.first.id),
        isA<Ok<void, RepositoryFailure>>(),
      );
    });

    test('a connection that never started guards nothing', () async {
      final failing = FakeVpnService(failure: const VpnPermissionDenied());
      final other = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(failing)],
      );
      final notifier = other.read(homeControllerProvider.notifier);
      await notifier.addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;
      await notifier.selectServer(server.id);

      expect(failureOf(await notifier.connect()), isA<VpnPermissionDenied>());

      expect(
        await notifier.deleteServer(server.id),
        isA<Ok<void, RepositoryFailure>>(),
      );
    });
  });

  group('picking another node while the tunnel is up', () {
    Future<List<SavedServer>> connectedThroughFirstOfTwo() async {
      await addUncheckedConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      final servers = await db.select(db.servers).get();
      await controller().selectServer(servers.first.id);
      expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();
      return servers;
    }

    test(
      'a refused slow change clears Switching as soon as it answers',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        container.listen(statusPhaseProvider, (_, _) {});
        vpn.swapFailure = const SwitchFailed();
        final gate = vpn.refusalGate = Completer<void>();
        final change = controller().selectServer(servers.last.id);
        await Future<void>.delayed(
          switchQuiet + const Duration(milliseconds: 30),
        );
        expect(container.read(statusPhaseProvider), ConnectionPhase.switching);

        gate.complete();
        expect(failureOf(await change), isA<SwitchFailed>());
        expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
      },
    );

    test(
      'a failed last pick restores the running server after an earlier pick',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        await controller().addConfigs('vless://uuid@c.example.com:443#C');
        final last =
            await (db.select(db.servers)
              ..where((server) => server.name.equals('C'))).getSingle();
        vpn.swapFailure = const SwitchFailed();

        final superseded = controller().selectServer(servers.last.id);
        final failed = controller().selectServer(last.id);
        await superseded;
        final failure = failureOf(await failed) as SwitchFailed;

        expect(failure.server, 'A');
        expect(
          container.read(homeControllerProvider).selectedServerId,
          servers.first.id,
        );
        expect(
          await container.read(settingsRepositoryProvider).readSelection(),
          SelectedServer(servers.first.id),
        );
      },
    );

    test('a refused reconnect names the server that keeps running', () async {
      await connectedThroughFirstOfTwo();
      vpn.swapFailure = const SwitchFailed();

      final failure = failureOf(await controller().reconnect()) as SwitchFailed;
      expect(failure.server, 'A');
    });

    test(
      'failed restoration clears the record and keeps the new pick',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        final requested = servers.last;
        vpn.swapFailure = const SwitchSessionEnded();

        final failure = failureOf(
          await controller().selectServer(requested.id),
        );
        expect(failure, isA<SwitchSessionEnded>());
        expect(failure.toldByStatus, isTrue);
        expect(vpn.disconnects, 0);
        final active = container.read(activeConnectionProvider);
        await active.recorded;
        expect(active.handedOver, isNull);
        expect(active.carries(servers.first), isFalse);
        expect(active.carries(requested), isFalse);
        expect(await settings().readConnectedSession(), isNull);
        expect(await settings().readSelection(), SelectedServer(requested.id));
        expect(container.read(connectionPhaseProvider), ConnectionPhase.error);
      },
    );

    test('an unanswered switch guards both pools and allows a retry', () async {
      final servers = await connectedThroughFirstOfTwo();
      final requested = servers.last;
      vpn.swapFailure = const SwitchUnconfirmed();

      final failed = await controller().selectServer(requested.id);
      expect(failureOf(failed), isA<SwitchUnconfirmed>());
      expect(vpn.disconnects, 0);
      expect(vpn.status.status, VpnStatus.connected);
      final active = container.read(activeConnectionProvider);
      await active.recorded;
      expect(active.handedOver, isNull);
      expect(active.carries(servers.first), isTrue);
      expect(active.carries(requested), isTrue);
      expect(await settings().readConnectedSession(), isNull);
      expect(await settings().readSelection(), SelectedServer(requested.id));
      expect(container.read(liveConnectionProvider), isA<LiveUnconfirmed>());

      vpn.swapFailure = null;
      expect(
        await controller().selectServer(requested.id),
        isA<Ok<void, ConnectFailure>>(),
      );
      expect(active.handedOver, [requested.id]);
      expect(active.carries(servers.first), isFalse);
    });

    test(
      'only the matching late outcome can restore a saved identity',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        final requested = servers.last;
        vpn.swapFailure = const SwitchUnconfirmed(requestId: 'change');
        await controller().selectServer(requested.id);
        final active = container.read(activeConnectionProvider);

        vpn.emitSwitched(id: 'another');
        await pumpEventQueue();
        expect(active.handedOver, isNull);

        vpn.emitSwitched(id: 'change');
        await pumpEventQueue();
        await active.recorded;
        expect(active.handedOver, [requested.id]);
        expect(await settings().readConnectedServerIds(), [requested.id]);
        expect(active.carries(servers.first), isFalse);
      },
    );

    for (final reason in [
      VpnSessionChangeReason.superseded,
      VpnSessionChangeReason.restore,
      VpnSessionChangeReason.interface,
    ]) {
      test('${reason.name} leaves the running record unconfirmed', () async {
        final servers = await connectedThroughFirstOfTwo();
        vpn.swapFailure = const SwitchUnconfirmed(requestId: 'change');
        await controller().selectServer(servers.last.id);
        final active = container.read(activeConnectionProvider);
        await active.recorded;
        final before = await settings().readConnectedServerIds();
        expect(active.switchOutcomeUnconfirmed, isTrue);

        vpn.emitSwitchFailure(reason, id: 'change');
        await pumpEventQueue();
        await active.recorded;
        expect(active.switchOutcomeUnconfirmed, isTrue);
        expect(active.handedOver, isNull);
        expect(await settings().readConnectedServerIds(), before);

        vpn.emitSwitchFailure(VpnSessionChangeReason.start, id: 'change');
        await pumpEventQueue();
        await active.recorded;
        expect(active.switchOutcomeUnconfirmed, isFalse);
        expect(active.handedOver, [servers.first.id]);
        expect(await settings().readConnectedServerIds(), [servers.first.id]);
      });
    }

    test(
      'late rollback restores the running choice while it is current',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        final running = SelectedServer(servers.first.id);
        final requested = SelectedServer(servers.last.id);
        vpn.swapFailure = const SwitchUnconfirmed(requestId: 'change');
        await controller().selectServer(requested.serverId);
        expect(await settings().readSelection(), requested);

        vpn.emitSwitchFailure(VpnSessionChangeReason.start, id: 'change');
        await pumpEventQueue();
        expect(container.read(homeControllerProvider).selection, running);
        expect(await settings().readSelection(), running);

        await controller().selectServer(requested.serverId);
        vpn.swapFailure = null;
        await controller().selectAllProviders();
        vpn.emitSwitchFailure(VpnSessionChangeReason.start, id: 'change');
        await pumpEventQueue();
        expect(
          container.read(homeControllerProvider).selection,
          const SelectedAllProviders(),
        );
        expect(await settings().readSelection(), const SelectedAllProviders());
      },
    );

    for (final switched in [true, false]) {
      final outcome = switched ? 'switched' : 'failed';
      for (final arriveDuringClear in [false, true]) {
        for (final refuseClear in [false, true]) {
          final timing = arriveDuringClear ? 'during' : 'before';
          final clearResult = refuseClear ? 'refused' : 'accepted';
          test('late $outcome $timing the next $clearResult clear', () async {
            final store = _RefusesConnectedClear(db);
            container = makeContainer(
              db,
              overrides: [
                vpnServiceProvider.overrideWithValue(vpn),
                settingsRepositoryProvider.overrideWithValue(store),
              ],
            );
            final servers = await connectedThroughFirstOfTwo();
            await controller().addConfigs('vless://uuid@c.example.com:443#C');
            final newer =
                await (db.select(db.servers)
                  ..where((server) => server.name.equals('C'))).getSingle();
            vpn.swapFailure = const SwitchUnconfirmed(requestId: 'change');
            await controller().selectServer(servers.last.id);
            final active = container.read(activeConnectionProvider);
            await active.recorded;

            final confirmed = switched ? servers.last : servers.first;
            final retired = switched ? servers.first : servers.last;
            final enteredClear = store.clearStarted = Completer<void>();
            final held = Completer<void>();
            if (arriveDuringClear) {
              store.clearGate = held.future;
            } else {
              store.selectionGate = held.future;
            }
            store.refuseClear = refuseClear;
            vpn.swapFailure = null;
            final native = vpn.connectGate = Completer<void>();
            final picking = controller().selectServer(newer.id);
            if (arriveDuringClear) await enteredClear.future;

            if (switched) {
              vpn.emitSwitched(id: 'change');
            } else {
              vpn.emitSwitchFailure(VpnSessionChangeReason.start, id: 'change');
            }
            await pumpEventQueue();
            expect(active.handedOver, [confirmed.id]);
            expect(active.carries(retired), isFalse);
            expect(active.switchOutcomeUnconfirmed, isFalse);
            expect(
              container.read(homeControllerProvider).selectedServerId,
              newer.id,
            );

            held.complete();
            await enteredClear.future;
            if (refuseClear) {
              expect(failureOf(await picking), isA<SwitchRecordNotSaved>());
              await active.recorded;
              expect(vpn.replacements, isEmpty);
              expect(active.handedOver, [confirmed.id]);
              expect(await store.readConnectedServerIds(), [confirmed.id]);
              expect(await store.readSelection(), SelectedServer(confirmed.id));
            } else {
              await pumpEventQueue();
              expect(vpn.replacements.single.single.rawLink, newer.rawLink);
              await active.recorded;
              expect(await store.readConnectedServerIds(), isNull);
              native.complete();
              expect(await picking, isA<Ok<void, ConnectFailure>>());
              expect(active.handedOver, [newer.id]);
              expect(await store.readConnectedServerIds(), [newer.id]);
              expect(await store.readSelection(), SelectedServer(newer.id));
            }
          });
        }
      }
    }

    test('a disconnect ignores a late result during the next clear', () async {
      final store = _RefusesConnectedClear(db);
      container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          settingsRepositoryProvider.overrideWithValue(store),
        ],
      );
      final servers = await connectedThroughFirstOfTwo();
      vpn.swapFailure = const SwitchUnconfirmed(requestId: 'change');
      await controller().selectServer(servers.last.id);
      final active = container.read(activeConnectionProvider);
      await active.recorded;

      final enteredClear = store.clearStarted = Completer<void>();
      final held = Completer<void>();
      store.clearGate = held.future;
      vpn.swapFailure = null;
      final picking = controller().reconnect();
      await enteredClear.future;
      final stopping = controller().disconnect();
      vpn.emitSwitchFailure(VpnSessionChangeReason.start, id: 'change');
      await pumpEventQueue();
      held.complete();

      await picking;
      await stopping;
      expect(vpn.replacements, isEmpty);
      expect(active.handedOver, isNull);
      expect(active.switchOutcomeUnconfirmed, isFalse);
      expect(await store.readConnectedServerIds(), isNull);
      expect(await store.readSelection(), SelectedServer(servers.last.id));
    });

    test(
      'a rejected record clear cannot switch between matching endpoints',
      () async {
        final store = _RefusesConnectedClear(db);
        container = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(vpn),
            settingsRepositoryProvider.overrideWithValue(store),
          ],
        );
        await controller().addConfigs(
          'vless://first@shared.example.com:443#A\n'
          'vless://second@shared.example.com:443#B',
        );
        final servers = await db.select(db.servers).get();
        final previous = servers.first;
        await controller().selectServer(previous.id);
        await controller().connect();
        vpn.emit(VpnStatus.connected);
        await pumpEventQueue();
        store.refuseClear = true;

        final outcome = await controller().selectServer(servers.last.id);

        expect(failureOf(outcome), isA<SwitchRecordNotSaved>());
        expect(vpn.replacements, isEmpty);
        expect(vpn.disconnects, 0);
        expect(vpn.connected?.single.rawLink, previous.rawLink);
        expect(await store.readConnectedServerIds(), [previous.id]);
        expect(await store.readSelection(), SelectedServer(previous.id));
      },
    );

    test(
      'a restart never guesses between two rows at the same endpoint',
      () async {
        await controller().addConfigs(
          'vless://first@shared.example.com:443#A\n'
          'vless://second@shared.example.com:443#B',
        );
        final servers = await db.select(db.servers).get();
        final previous = servers.first;
        final requested = servers.last;
        await controller().selectServer(previous.id);
        final opening = vpn.connectGate = Completer<void>();
        final connecting = controller().connect();
        await pumpEventQueue();
        expect(await settings().readConnectedServerIds(), [previous.id]);
        opening.complete();
        await connecting;
        vpn.emit(VpnStatus.connected);
        final oldReport = liveServer('A', host: previous.host);
        vpn.emitSelection(
          reportedPool(servers: [oldReport], selected: oldReport),
        );
        await pumpEventQueue();

        Future<LiveConnection?> reattach() async {
          final restarted = makeContainer(
            db,
            overrides: [vpnServiceProvider.overrideWithValue(vpn)],
          );
          restarted.listen(liveConnectionProvider, (_, _) {});
          await restarted.read(activeConnectionProvider).restored;
          await restarted.read(configGroupsProvider.future);
          await pumpEventQueue();
          return restarted.read(liveConnectionProvider);
        }

        final switching = vpn.connectGate = Completer<void>();
        final pending = controller().selectServer(requested.id);
        await pumpEventQueue();
        expect(await settings().readConnectedServerIds(), isNull);
        expect(
          await reattach(),
          isA<LiveUnsavedServer>().having(
            (live) => live.name,
            'reported name',
            'A',
          ),
        );

        final newReport = liveServer('B', host: requested.host);
        vpn.emitSelection(
          reportedPool(servers: [newReport], selected: newReport),
        );
        switching.complete();
        await pending;
        await container.read(activeConnectionProvider).recorded;
        expect(await settings().readConnectedServerIds(), [requested.id]);
        expect(
          await reattach(),
          isA<LiveSavedServer>().having(
            (live) => live.server.id,
            'saved identity',
            requested.id,
          ),
        );
      },
    );

    test(
      'Connect after an inherited switch stop waits for the stop report',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        vpn
          ..reportsSteps = true
          ..stopReportsLater = true
          ..emit(VpnStatus.connected, switching: 'xray');
        await pumpEventQueue();
        final stopping = controller().disconnect();
        await pumpEventQueue();
        expect(vpn.status.status, VpnStatus.disconnecting);

        final starts = vpn.elevationAllowed.length;
        final connecting = controller().connect();
        await pumpEventQueue();
        expect(vpn.elevationAllowed.length, starts);

        vpn.emit(VpnStatus.disconnected);
        await stopping;
        expect(await connecting, isA<Ok<void, ConnectFailure>>());
        expect(vpn.elevationAllowed.length, starts + 1);
        expect(vpn.connected?.single.rawLink, servers.first.rawLink);
      },
    );

    test('a failed reconnect after relaunch restores the running pick', () async {
      final servers = await connectedThroughFirstOfTwo();
      final running = SelectedServer(servers.first.id);
      final pending = SelectedServer(servers.last.id);
      final active = container.read(activeConnectionProvider);
      await active.recorded;
      // The earlier process saved the pick before it could hand it to the core.
      await settings().setSelection(pending);

      final restarted = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      final home = restarted.read(homeControllerProvider.notifier);
      await home.selectionRestored;
      final restored = restarted.read(activeConnectionProvider);
      await restored.restored;
      expect(restored.handedOver, [running.serverId]);
      expect(restarted.read(homeControllerProvider).selection, pending);

      vpn.swapFailure = const SwitchFailed();
      final failure = failureOf(await home.reconnect()) as SwitchFailed;

      expect(vpn.connected!.single.rawLink, servers.first.rawLink);
      expect(failure.server, 'A');
      expect(restarted.read(homeControllerProvider).selection, running);
      expect(await settings().readSelection(), running);
    });

    test(
      'a silent refusal restores the choice to the running server',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        vpn.replaceRefused = true;

        expect(
          failureOf(await controller().selectServer(servers.last.id)),
          isA<ReplaceRefused>(),
        );
        expect(
          container.read(homeControllerProvider).selectedServerId,
          servers.first.id,
        );
      },
    );

    test('a refused rollback write is reported', () async {
      final store = _RefusesSelectionWrite(db);
      container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          settingsRepositoryProvider.overrideWithValue(store),
        ],
      );
      final servers = await connectedThroughFirstOfTwo();
      final running = SelectedServer(servers.first.id);
      final target = SelectedServer(servers.last.id);
      store.refused = running;
      vpn.replaceRefused = true;

      final result = await controller().selectServer(target.serverId);

      expect(failureOf(result), isA<SelectionNotSaved>());
      expect(container.read(homeControllerProvider).selection, running);
      expect(await store.readSelection(), target);
    });

    test(
      'the old row is still connected when first watched after handoff',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        final picked = liveServer('A', host: 'a.example.com');
        vpn.emitSelection(reportedPool(servers: [picked], selected: picked));
        final gate = vpn.connectGate = Completer<void>();
        final pick = controller().selectServer(servers.last.id);
        await pumpEventQueue();

        final newIds = container.read(activeConnectionProvider).handedOver;
        final carried = container.read(carriedServerProvider);
        gate.complete();
        await pick;

        expect(newIds, [servers.last.id]);
        expect(carried, servers.first.id);
      },
    );

    test(
      'the old Auto pick stays marked after the next server reports',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        await controller().selectAllProviders();
        container.listen(configGroupsProvider, (_, _) {});
        final groups = await container.read(configGroupsProvider.future);
        final first = liveServer('A', host: 'a.example.com');
        final second = liveServer('B', host: 'b.example.com', index: 1);
        final auto = reportedPool(servers: [first, second], selected: first);
        final active = container.read(activeConnectionProvider);
        expect(
          resolveLiveConnection(auto, active.handedOver, groups),
          isA<LiveSavedServer>(),
        );
        vpn.emitSelection(auto);
        final gate = vpn.connectGate = Completer<void>();
        final pick = controller().selectServer(servers.last.id);
        await pumpEventQueue();
        final next = liveServer('B', host: 'b.example.com');
        vpn.emitSelection(reportedPool(servers: [next], selected: next));
        await pumpEventQueue();

        final carried = container.read(carriedServerProvider);
        gate.complete();
        await pick;

        expect(carried, servers.first.id);
      },
    );

    group('the connection phase', () {
      final phases = <ConnectionPhase>[];

      setUp(() async {
        container.listen(
          connectionPhaseProvider,
          (_, next) => phases.add(next),
          fireImmediately: true,
        );
        vpn.reportsSteps = true;
      });

      tearDown(phases.clear);

      Future<List<SavedServer>> connectedAndWatched() async {
        final servers = await connectedThroughFirstOfTwo();
        await pumpEventQueue();
        phases.clear();
        return servers;
      }

      test('never reads not connected', () async {
        final servers = await connectedAndWatched();

        final moved = await controller().selectServer(servers.last.id);
        await pumpEventQueue();

        expect(moved, isA<Ok<void, ConnectFailure>>());
        expect(phases, [ConnectionPhase.switching, ConnectionPhase.connected]);
      });

      test('reads Switching from the pick on, while the old session still '
          'runs', () async {
        await connectedAndWatched();
        final gate = vpn.linkCheckGate = Completer<void>();

        final pick = controller().selectAllProviders();
        expect(
          container.read(connectionPhaseProvider),
          ConnectionPhase.switching,
        );
        await pumpEventQueue();
        expect(vpn.checkedLinkBatches, isNotEmpty);
        expect(vpn.status.status, VpnStatus.connected);
        expect(phases, [ConnectionPhase.switching]);

        gate.complete();
        await pick;
        await pumpEventQueue();
        expect(phases.last, ConnectionPhase.connected);
      });

      test('a disconnect while the replace prepares never reads Connected '
          'again', () async {
        await connectedAndWatched();
        final started = vpn.connected;
        final gate = vpn.linkCheckGate = Completer<void>();
        final pick = controller().selectAllProviders();
        await pumpEventQueue();

        await controller().disconnect();
        gate.complete();
        await pick;
        await pumpEventQueue();

        expect(vpn.connected, same(started));
        expect(phases, [
          ConnectionPhase.switching,
          ConnectionPhase.disconnecting,
          ConnectionPhase.disconnected,
        ]);
      });

      test('ends in the reported error when the start fails', () async {
        final servers = await connectedAndWatched();
        vpn.failure = const CoreUnavailable();

        final moved = await controller().selectServer(servers.last.id);
        await pumpEventQueue();

        expect(moved, isA<Err<void, ConnectFailure>>());
        expect(phases, isNot(contains(ConnectionPhase.disconnected)));
        expect(phases.last, ConnectionPhase.error);
      });

      test(
        'ends not connected when the start never reaches the core',
        () async {
          final servers = await connectedAndWatched();
          await db.delete(db.servers).go();

          final moved = await controller().selectServer(servers.last.id);
          await pumpEventQueue();

          expect(moved, isA<Err<void, ConnectFailure>>());
          expect(vpn.replacements, isEmpty);
          expect(vpn.status.status, VpnStatus.disconnected);
          expect(container.read(activeConnectionProvider).handedOver, isNull);
          expect(phases.last, ConnectionPhase.disconnected);
        },
      );

      test('a disconnect while the old session is stopping ends both, and the '
          'pick waiting behind it starts nothing', () async {
        final servers = await connectedAndWatched();
        final started = vpn.connected;
        final stop = vpn.replacedStopGate = Completer<void>();

        final pick = controller().selectServer(servers.last.id);
        await pumpEventQueue();
        final waiting = controller().selectAllProviders();
        await pumpEventQueue();
        final disconnect = controller().disconnect();
        stop.complete();
        await Future.wait([disconnect, pick, waiting]);
        await pumpEventQueue();

        expect(vpn.connected, same(started));
        expect(vpn.replacements, hasLength(1));
        expect(phases, [
          ConnectionPhase.switching,
          ConnectionPhase.disconnecting,
          ConnectionPhase.disconnected,
        ]);
        final active = container.read(activeConnectionProvider);
        expect(active.handedOver, isNull);
        expect(active.disconnectedByHand, isTrue);
      });

      test(
        'stays down when the user disconnects right after the pick',
        () async {
          final servers = await connectedAndWatched();
          final started = vpn.connected;

          final pick = controller().selectServer(servers.last.id);
          await controller().disconnect();
          await pick;
          await pumpEventQueue();

          expect(vpn.connected, same(started));
          expect(
            container.read(connectionPhaseProvider),
            ConnectionPhase.disconnected,
          );
        },
      );
    });

    test(
      'a change the engine cannot start leaves the running server',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        vpn.swapFailure = const SwitchFailed();

        final moved = await controller().selectServer(servers.last.id);

        expect(
          moved,
          isA<Err<void, ConnectFailure>>().having(
            (result) => result.failure,
            'failure',
            isA<SwitchFailed>().having(
              (failure) => failure.server,
              'server',
              'A',
            ),
          ),
        );
        expect(
          container.read(homeControllerProvider).selectedServerId,
          servers.first.id,
        );
        expect(container.read(activeConnectionProvider).handedOver, [
          servers.first.id,
        ]);
        expect(vpn.status.status, VpnStatus.connected);
      },
    );

    group('a disconnect leaves no record', () {
      setUp(() => vpn.reportsSteps = true);

      // The plugin disconnects by itself when the notification's handler runs
      // out of its time, so the start finds no cancel of the app's.
      for (final (who, disconnect) in [
        ('the user’s', () => controller().disconnect()),
        ('the plugin’s own', () => vpn.disconnect()),
      ]) {
        Future<void> expectNothingRuns() async {
          await pumpEventQueue();
          expect(vpn.status.status, VpnStatus.disconnected);
          expect(container.read(activeConnectionProvider).handedOver, isNull);
          expect(await settings().readConnectedServerIds(), isNull);
          expect(
            container.read(connectionPhaseProvider),
            ConnectionPhase.disconnected,
          );
        }

        test('$who, while the replaced session stops', () async {
          final servers = await connectedThroughFirstOfTwo();
          final stop = vpn.replacedStopGate = Completer<void>();

          final pick = controller().selectServer(servers.last.id);
          await pumpEventQueue();
          expect(vpn.replacements, hasLength(1));
          final disconnecting = disconnect();
          stop.complete();
          expect(await pick, isA<Ok<void, ConnectFailure>>());
          await disconnecting;

          await expectNothingRuns();
        });

        test('$who, while the new session comes up', () async {
          final servers = await connectedThroughFirstOfTwo();
          final start = vpn.connectGate = Completer<void>();

          final pick = controller().selectServer(servers.last.id);
          await pumpEventQueue();
          await disconnect();
          start.complete();
          expect(await pick, isA<Ok<void, ConnectFailure>>());

          await expectNothingRuns();
        });

        test('$who, while a plain connect comes up', () async {
          await controller().addConfigs('vless://uuid@a.example.com:443#A');
          final start = vpn.connectGate = Completer<void>();

          final connect = controller().connect();
          await pumpEventQueue();
          await disconnect();
          start.complete();
          expect(await connect, isA<Ok<void, ConnectFailure>>());

          await expectNothingRuns();
        });
      }
    });

    group('a replace the plugin refuses before it begins', () {
      test('leaves the old session up and recorded', () async {
        final servers = await connectedThroughFirstOfTwo();
        vpn.replaceRefused = true;

        final moved = await controller().selectServer(servers.last.id);
        await pumpEventQueue();

        expect(failureOf(moved), isA<ReplaceRefused>());
        expect(vpn.disconnects, 0);
        expect(vpn.status.status, VpnStatus.connected);
        final active = container.read(activeConnectionProvider);
        expect(active.handedOver, [servers.first.id]);
        expect(active.carries(servers.last), isFalse);
        expect(await settings().readConnectedServerIds(), [servers.first.id]);

        vpn.emit(VpnStatus.disconnected);
        await pumpEventQueue();
        expect(active.handedOver, isNull);
      });

      test('gives the record back before the next pick takes it', () async {
        await controller().addConfigs('vless://uuid@c.example.com:443#C');
        final servers = await connectedThroughFirstOfTwo();
        vpn.replaceRefused = true;
        final answer = vpn.refusalGate = Completer<void>();

        final refused = controller().selectServer(servers[1].id);
        await pumpEventQueue();
        final last = controller().selectServer(servers.last.id);
        await pumpEventQueue();
        answer.complete();
        await Future.wait([refused, last]);
        await pumpEventQueue();

        expect(container.read(activeConnectionProvider).handedOver, [
          servers.first.id,
        ]);
      });
    });

    test('moves the tunnel onto it', () async {
      final servers = await connectedThroughFirstOfTwo();

      expect(
        await controller().selectServer(servers.last.id),
        isA<Ok<void, ConnectFailure>>(),
      );

      expect(vpn.connected!.single.rawLink, servers.last.rawLink);
      expect(vpn.replacements, [vpn.connected]);
      expect(vpn.disconnects, 0);
    });

    test('a reconnect for a changed setting is one replace', () async {
      await connectedThroughFirstOfTwo();
      await settings().setEngineMode(EngineMode.xray);

      expect(await controller().reconnect(), isA<Ok<void, ConnectFailure>>());

      expect(vpn.preferences?.engineMode, EngineMode.xray);
      expect(vpn.replacements, hasLength(1));
      expect(vpn.disconnects, 0);
    });

    test('a mode change replaces the session and its recorded port', () async {
      await connectedThroughFirstOfTwo();
      await settings().setConnectionMode(ConnectionMode.proxy);
      await settings().setProxyPort(15808);

      expect(await controller().reconnect(), isA<Ok<void, ConnectFailure>>());
      final proxy = await settings().readConnectedProxy();
      expect(proxy?.mode, ConnectionMode.proxy);
      expect(proxy?.port, 15808);

      await settings().setConnectionMode(ConnectionMode.vpn);
      expect(await controller().reconnect(), isA<Ok<void, ConnectFailure>>());
      expect(await settings().readConnectedProxy(), isNull);
      expect(vpn.replacements, hasLength(2));
      expect(vpn.disconnects, 0);
    });

    test('the record names the old session until the new one starts, and both '
        'are kept from a delete', () async {
      final servers = await connectedThroughFirstOfTwo();
      await _seedUserGeoRules(db);
      final gate = Completer<void>();
      final held = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          geoPipelineProvider.overrideWithValue(
            _FakeGeoPipeline(
              const Ok(
                GeoAssets(
                  directory: '/geo/v1',
                  hasGeoip: true,
                  hasGeosite: false,
                ),
              ),
              gate: gate,
            ),
          ),
        ],
      );
      final home = held.read(homeControllerProvider.notifier);
      final active = held.read(activeConnectionProvider);
      await active.restored;
      expect(active.handedOver, [servers.first.id]);

      final pick = home.selectServer(servers.last.id);
      await pumpEventQueue();
      expect(active.handedOver, [servers.first.id]);
      expect(await settings().readConnectedServerIds(), [servers.first.id]);
      for (final server in servers) {
        expect(
          failureOf(await home.deleteServer(server.id)),
          isA<ServerIsConnected>(),
        );
      }

      gate.complete();
      await pick;
      expect(active.handedOver, [servers.last.id]);
      expect(active.carries(servers.first), isFalse);
    });

    test('moves the tunnel onto the balancer over the whole group', () async {
      final servers = await connectedThroughFirstOfTwo();

      await controller().selectGroupAuto(
        ProviderGroupKey(servers.first.providerId),
      );

      expect(
        vpn.connected!.map((server) => server.rawLink),
        servers.map((server) => server.rawLink),
      );
      expect(vpn.replacements, hasLength(1));
      expect(vpn.disconnects, 0);
    });

    test('leaves it alone when the node already carrying is picked', () async {
      final servers = await connectedThroughFirstOfTwo();

      await controller().selectServer(servers.first.id);

      expect(vpn.replacements, isEmpty);
      expect(vpn.connected!.single.rawLink, servers.first.rawLink);
    });

    for (final (refusal, afterHandover) in const [
      (AlwaysOnRequiresTunnel(), true),
      (KillSwitchBlocksProxy(), false),
      (KillSwitchBlocksProxy(), true),
    ]) {
      test(
        '${refusal.runtimeType} ${afterHandover ? 'after' : 'before'} the '
        'handover, over a running VPN, returns the choice to its server',
        () async {
          final servers = await connectedThroughFirstOfTwo();
          await settings().setConnectionMode(ConnectionMode.proxy);
          if (afterHandover) {
            vpn.swapFailure = refusal;
          } else {
            vpn.refusalBeforeHandover = refusal;
          }

          final result = await controller().selectServer(servers.last.id);

          expect(failureOf(result), same(refusal));
          expect(vpn.disconnects, 0);
          final active = container.read(activeConnectionProvider);
          await active.recorded;
          expect(active.handedOver, [servers.first.id]);
          expect(active.proxy, isNull);
          expect(active.carries(servers.last), isFalse);
          expect(
            await settings().readSelection(),
            SelectedServer(servers.first.id),
          );
          expect(await settings().readConnectedServerIds(), [servers.first.id]);
          expect(container.read(connectedTunnelProvider), isTrue);
          expect(
            container.read(connectionPhaseProvider),
            ConnectionPhase.connected,
          );
        },
      );
    }

    test(
      'a refusal leaves alone the record of the start in the core',
      () async {
        await connectedThroughFirstOfTwo();
        await controller().addConfigs('vless://uuid@c.example.com:443#C');
        final servers = await db.select(db.servers).get();
        final stop = vpn.replacedStopGate = Completer<void>();
        final inCore = controller().selectServer(servers[1].id);
        await pumpEventQueue();
        expect(vpn.replacements, hasLength(1));

        await settings().setConnectionMode(ConnectionMode.proxy);
        vpn.refusalBeforeHandover = const KillSwitchBlocksProxy();
        final pick = controller().selectServer(servers[2].id);
        await pumpEventQueue();
        final active = container.read(activeConnectionProvider);
        expect(active.handedOver, [servers[1].id]);

        stop.complete();
        await inCore;
        expect(failureOf(await pick), isA<KillSwitchBlocksProxy>());
        await active.recorded;
        expect(vpn.connected!.single.rawLink, servers[1].rawLink);
        expect(active.handedOver, [servers[1].id]);
        expect(active.carries(servers[2]), isFalse);
        expect(await settings().readConnectedServerIds(), [servers[1].id]);
        expect(await settings().readSelection(), SelectedServer(servers[1].id));
      },
    );

    test(
      'a pick that falls back after a later refusal returns the choice',
      () async {
        await connectedThroughFirstOfTwo();
        await controller().addConfigs('vless://uuid@c.example.com:443#C');
        final servers = await db.select(db.servers).get();
        vpn.swapFailure = const SwitchFailed();
        final answer = vpn.refusalGate = Completer<void>();
        final inCore = controller().selectServer(servers[1].id);
        await pumpEventQueue();

        await settings().setConnectionMode(ConnectionMode.proxy);
        vpn.refusalBeforeHandover = const KillSwitchBlocksProxy();
        final refused = controller().selectServer(servers[2].id);
        await pumpEventQueue();
        answer.complete();
        await Future.wait([inCore, refused]);
        await pumpEventQueue();

        final active = container.read(activeConnectionProvider);
        await active.recorded;
        expect(active.handedOver, [servers[0].id]);
        expect(await settings().readConnectedServerIds(), [servers[0].id]);
        expect(
          container.read(homeControllerProvider).selectedServerId,
          servers[0].id,
        );
        expect(await settings().readSelection(), SelectedServer(servers[0].id));
      },
    );

    test('a System proxy whose setting was taken reads as a plain proxy, and '
        'still gives way to one with a login', () async {
      await connectedThroughFirstOfTwo();
      // System proxy is kept only on Windows.
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      vpn.reportsSteps = true;
      container.listen(connectionPhaseProvider, (_, _) {});
      await settings().setConnectionMode(ConnectionMode.systemProxy);
      await controller().reconnect();
      await pumpEventQueue();
      expect(
        container.read(runningProxyProvider)?.mode,
        ConnectionMode.systemProxy,
      );

      vpn.takeSystemProxy();

      expect(container.read(runningProxyProvider)?.mode, ConnectionMode.proxy);
      expect(controller().modeStartsSession(ConnectionMode.proxy), isTrue);
      expect(controller().modeStartsSession(ConnectionMode.vpn), isTrue);
      expect(
        controller().modeStartsSession(ConnectionMode.systemProxy),
        isFalse,
      );
    });

    test('a proxy being prepared is not read as the VPN before it', () async {
      await connectedThroughFirstOfTwo();
      vpn.reportsSteps = true;
      await controller().disconnect();
      await settings().setConnectionMode(ConnectionMode.proxy);
      container.listen(connectionPhaseProvider, (_, _) {});
      final stored = await settings().read();
      final gate = Completer<AppPreferences>();
      preferenceRead.nextRead = gate.future;

      final start = controller().connect();
      await pumpEventQueue();
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.connecting,
      );
      expect(container.read(runningSessionModeProvider), isNull);

      gate.complete(stored);
      await start;
      expect(container.read(runningSessionModeProvider), ConnectionMode.proxy);
    });

    test('a VPN that is stopping keeps its word, whatever mode is chosen '
        'next', () async {
      await connectedThroughFirstOfTwo();
      container.listen(statusModeProvider, (_, _) {});
      await settings().setConnectionMode(ConnectionMode.proxy);

      vpn.emit(VpnStatus.disconnecting);
      await pumpEventQueue();
      expect(container.read(statusModeProvider), ConnectionMode.vpn);

      vpn.emit(VpnStatus.disconnected);
      await pumpEventQueue();
      expect(container.read(statusModeProvider), ConnectionMode.proxy);
    });

    for (final (running, chosen) in [
      (ConnectionMode.proxy, ConnectionMode.vpn),
      (ConnectionMode.vpn, ConnectionMode.proxy),
    ]) {
      test('a ${running.name} being replaced keeps its word until it stops, '
          'with ${chosen.name} chosen', () async {
        await settings().setConnectionMode(running);
        await connectedThroughFirstOfTwo();
        vpn.emit(VpnStatus.connected);
        container.listen(statusModeProvider, (_, _) {});
        await settings().setConnectionMode(chosen);
        final stop = vpn.replacedStopGate = Completer<void>();

        final change = controller().reconnect();
        await pumpEventQueue();
        expect(vpn.replacements, hasLength(1));
        expect(container.read(statusModeProvider), running);

        vpn.emit(VpnStatus.connecting);
        await pumpEventQueue();
        expect(container.read(statusModeProvider), chosen);

        vpn.emit(VpnStatus.connected);
        await pumpEventQueue();
        expect(container.read(statusModeProvider), chosen);

        stop.complete();
        expect(await change, isA<Ok<void, ConnectFailure>>());
        expect(container.read(statusModeProvider), chosen);
      });
    }

    // Android can end the process as soon as the start has answered.
    test(
      'a start that has answered has recorded the login of its proxy',
      () async {
        await connectedThroughFirstOfTwo();
        await controller().disconnect();
        await settings().setConnectionMode(ConnectionMode.proxy);
        final proxy = (await settings().read()).proxy;
        vpn.proxyCredentials = proxy.credentials;

        expect(await controller().connect(), isA<Ok<void, ConnectFailure>>());
        final recorded = await settings().readConnectedProxy();
        expect(recorded?.withLoginOf(proxy).credentials, proxy.credentials);
      },
    );

    for (final granted in [true, false, null]) {
      late int consentReads;
      ProviderContainer withConsent() => makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          systemPermissionReadsProvider.overrideWithValue(
            SystemPermissionReads(
              vpnConsent: () async {
                consentReads++;
                return granted;
              },
            ),
          ),
          // The provider's own build listens to the app's lifecycle, which
          // needs a binding.
          vpnConsentProvider.overrideWith(
            (ref) => ref.watch(systemPermissionReadsProvider).vpnConsent(),
          ),
        ],
      );

      setUp(() => consentReads = 0);

      test('an undisclosed Connect that finds VPN chosen, the consent read as '
          '$granted', () async {
        await controller().addConfigs(oneServerLink);
        final server = (await db.select(db.servers).get()).single;
        await controller().selectServer(server.id);
        final home = withConsent().read(homeControllerProvider.notifier);

        final result = await home.connectWithoutDisclosure();

        expect(vpn.connected != null, granted == true);
        expect(
          result,
          granted == true
              ? isA<Ok<void, ConnectFailure>>()
              : isA<Err<void, ConnectFailure>>(),
        );
      });

      for (final picks in [true, false]) {
        test('a ${picks ? 'pick' : 'Reconnect'} that enters the VPN from a '
            'proxy, the consent read as $granted', () async {
          await settings().setConnectionMode(ConnectionMode.proxy);
          final servers = await connectedThroughFirstOfTwo();
          final held = withConsent();
          final home = held.read(homeControllerProvider.notifier);
          final active = held.read(activeConnectionProvider);
          await home.selectionRestored;
          await home.reconnect();
          final replaced = vpn.replacements.length;
          await held.read(vpnConsentProvider.future);
          expect(consentReads, 1);
          await settings().setConnectionMode(ConnectionMode.vpn);

          final result =
              await (picks
                  ? home.selectServer(servers.last.id)
                  : home.reconnect());
          await active.recorded;

          expect(vpn.disconnects, 0);
          if (granted == true) {
            expect(result, isA<Ok<void, ConnectFailure>>());
            expect(vpn.replacements, hasLength(replaced + 1));
            expect(active.proxy, isNull);
            return;
          }
          expect(failureOf(result), isA<VpnConsentMissing>());
          expect(vpn.replacements, hasLength(replaced));
          expect(vpn.status.status, VpnStatus.connected);
          expect(active.proxy?.mode, ConnectionMode.proxy);
          expect(active.handedOver, [servers.first.id]);
          expect(active.carries(servers.last), isFalse);
          expect(
            await settings().readSelection(),
            SelectedServer(servers.first.id),
          );
          expect(held.read(sessionStartProvider), PendingStart.none);
          // The next Connect asks on a grant read anew.
          expect(consentReads, 2);
          await held.read(vpnConsentProvider.future);
          expect(consentReads, 3);
        });
      }
    }

    test('a pick a disconnect cancelled before the stored choice was read '
        'leaves a newer one', () async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B\n'
        'vless://uuid@c.example.com:443#C',
      );
      final servers = await db.select(db.servers).get();
      await controller().selectServer(servers[0].id);
      final reattached =
          FakeVpnService()
            ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);
      final held = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(reattached)],
      );
      final home = held.read(homeControllerProvider.notifier);

      final cancelled = home.selectServer(servers[1].id);
      final stop = home.disconnect();
      final newer = home.selectServer(servers[2].id);
      expect(held.read(homeControllerProvider).selectedServerId, servers[2].id);
      await Future.wait([cancelled, stop, newer]);
      await pumpEventQueue();

      expect(held.read(homeControllerProvider).selectedServerId, servers[2].id);
      expect(await settings().readSelection(), SelectedServer(servers[2].id));
      expect(reattached.replacements, isEmpty);
    });

    for (final beforeRestore in [false, true]) {
      test('a refused pick over a proxy with no session on record keeps the '
          'choice from before the picks, picked before it was read: '
          '$beforeRestore', () async {
        await controller().addConfigs(
          'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B\n'
          'vless://uuid@c.example.com:443#C',
        );
        final servers = await db.select(db.servers).get();
        await controller().selectServer(servers[0].id);
        final reattached =
            FakeVpnService(platform: RoutingPlatform.android)
              ..reportedSessionKind = VpnSessionKind.proxy
              ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);
        final consent = Completer<bool?>();
        final held = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(reattached),
            systemPermissionReadsProvider.overrideWithValue(
              SystemPermissionReads(vpnConsent: () => consent.future),
            ),
            vpnConsentProvider.overrideWith((ref) async => false),
          ],
        );
        final home = held.read(homeControllerProvider.notifier);
        if (!beforeRestore) {
          await home.selectionRestored;
          await held.read(activeConnectionProvider).restored;
        }

        final superseded = home.selectServer(servers[1].id);
        await pumpEventQueue();
        final refused = home.selectServer(servers[2].id);
        await pumpEventQueue();
        consent.complete(false);
        await superseded;

        expect(failureOf(await refused), isA<VpnConsentMissing>());
        expect(reattached.replacements, isEmpty);
        expect(
          held.read(homeControllerProvider).selectedServerId,
          servers[0].id,
        );
        expect(await settings().readSelection(), SelectedServer(servers[0].id));
      });
    }

    test('a pick refused while the start before it fails in the core leaves '
        'no session on record', () async {
      await connectedThroughFirstOfTwo();
      await controller().addConfigs('vless://uuid@c.example.com:443#C');
      final servers = await db.select(db.servers).get();
      vpn
        ..reportsSteps = true
        ..failure = const EngineStartFailed();
      final stop = vpn.replacedStopGate = Completer<void>();
      final inCore = controller().selectServer(servers[1].id);
      await pumpEventQueue();
      expect(vpn.replacements, hasLength(1));

      await settings().setConnectionMode(ConnectionMode.proxy);
      vpn.refusalBeforeHandover = const KillSwitchBlocksProxy();
      final refused = controller().selectServer(servers[2].id);
      await pumpEventQueue();
      stop.complete();
      await inCore;

      expect(failureOf(await refused), isA<KillSwitchBlocksProxy>());
      expect(vpn.status.status, VpnStatus.error);
      final active = container.read(activeConnectionProvider);
      await active.recorded;
      expect(active.handedOver, isNull);
      expect(servers.where(active.carries), isEmpty);
      expect(await settings().readConnectedServerIds(), isNull);
      expect(await settings().readSelection(), SelectedServer(servers[2].id));
    });

    test('another server for a running proxy is one replace', () async {
      await settings().setConnectionMode(ConnectionMode.proxy);
      final servers = await connectedThroughFirstOfTwo();
      container.listen(connectionPhaseProvider, (_, _) {});
      container.listen(connectControlPhaseProvider, (_, _) {});
      expect(container.read(connectedTunnelProvider), isFalse);
      vpn.reportsSteps = true;
      final stop = vpn.replacedStopGate = Completer<void>();

      final pick = controller().selectServer(servers.last.id);
      await pumpEventQueue();

      expect(vpn.replacements, hasLength(1));
      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.switching,
      );
      expect(
        container.read(connectControlPhaseProvider),
        ConnectionPhase.connecting,
      );
      stop.complete();
      expect(await pick, isA<Ok<void, ConnectFailure>>());
      final active = container.read(activeConnectionProvider);
      await active.recorded;
      expect(vpn.disconnects, 0);
      expect(active.handedOver, [servers.last.id]);
      expect(active.proxy?.mode, ConnectionMode.proxy);
      expect(
        (await settings().readConnectedSession())?.proxy?.mode,
        ConnectionMode.proxy,
      );
      expect(container.read(runningSessionModeProvider), ConnectionMode.proxy);
    });

    for (final (what, picks) in [
      ('a change of mode', false),
      ('a pick', true),
    ]) {
      test('$what that fails after the stop leaves nothing', () async {
        final servers = await connectedThroughFirstOfTwo();
        await settings().setConnectionMode(ConnectionMode.proxy);
        vpn
          ..reportsSteps = true
          ..failure = const EngineStartFailed();

        final chosen = picks ? servers.last : servers.first;
        final result =
            picks
                ? await controller().selectServer(chosen.id)
                : await controller().reconnect();

        expect(failureOf(result), isA<EngineStartFailed>());
        expect(vpn.status.status, VpnStatus.error);
        expect(vpn.disconnects, 0);
        expect(container.read(connectedTunnelProvider), isFalse);
        final active = container.read(activeConnectionProvider);
        await active.recorded;
        expect(vpn.replacements, hasLength(1));
        expect(active.handedOver, isNull);
        expect(active.proxy, isNull);
        expect(active.carries(servers.first), isFalse);
        expect(await settings().readConnectedSession(), isNull);
        expect(await settings().readSelection(), SelectedServer(chosen.id));
      });
    }

    test(
      'disconnect clears a session whose record is still being written',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        await controller().disconnect();
        final active = container.read(activeConnectionProvider);
        final gate = Completer<void>();
        preferenceRead.nextSessionWrite = gate.future;

        final handedOver = active.changes.firstWhere(
          (serverIds) => serverIds?.single == servers.first.id,
        );
        final start = controller().connect();
        await handedOver;
        final stopped = controller().disconnect();
        await pumpEventQueue();
        gate.complete();
        await Future.wait([start, stopped]);
        await active.recorded;

        expect(active.handedOver, isNull);
        expect(await settings().readConnectedServerIds(), isNull);
        expect(active.disconnectedByHand, isTrue);
        expect(vpn.elevationAllowed, hasLength(1));
        expect(vpn.status.status, VpnStatus.disconnected);
      },
    );

    test(
      'disconnect ends the running session while a replacement waits to clear '
      'its record',
      () async {
        final servers = await connectedThroughFirstOfTwo();
        final active = container.read(activeConnectionProvider);
        final gate = Completer<void>();
        preferenceRead.nextSessionWrite = gate.future;

        final pick = controller().selectServer(servers.last.id);
        await pumpEventQueue();
        expect(active.handedOver, [servers.first.id]);
        expect(vpn.replacements, isEmpty);
        final cleared = active.changes.firstWhere((servers) => servers == null);
        final stopped = controller().disconnect();
        await cleared;
        gate.complete();
        await Future.wait([pick, stopped]);
        await active.recorded;

        expect(active.handedOver, isNull);
        expect(await settings().readConnectedServerIds(), isNull);
        expect(active.disconnectedByHand, isTrue);
        expect(vpn.replacements, isEmpty);
        expect(vpn.status.status, VpnStatus.disconnected);
      },
    );

    test('starts nothing while no tunnel is up', () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;

      await controller().selectServer(server.id);

      expect(vpn.connected, isNull);
      expect(vpn.disconnects, 0);
    });

    test('of the picks made while the old session is stopping the last alone '
        'starts after it', () async {
      await controller().addConfigs(
        'vless://uuid@c.example.com:443#C\nvless://uuid@d.example.com:443#D',
      );
      final servers = await connectedThroughFirstOfTwo();
      final stop = vpn.replacedStopGate = Completer<void>();

      final picks = <Future<Result<void, ConnectFailure>>>[];
      for (final server in servers.skip(1)) {
        picks.add(controller().selectServer(server.id));
        await pumpEventQueue();
      }
      stop.complete();
      await Future.wait(picks);

      expect(servers, hasLength(4));
      expect(
        container.read(homeControllerProvider).selectedServerId,
        servers.last.id,
      );
      expect(vpn.connected!.single.rawLink, servers.last.rawLink);
      expect(vpn.replacements.map((pool) => pool.single.rawLink), [
        servers[1].rawLink,
        servers.last.rawLink,
      ]);
      expect(container.read(activeConnectionProvider).handedOver, [
        servers.last.id,
      ]);
    });

    test('reports a move that could not start', () async {
      final servers = await connectedThroughFirstOfTwo();
      final refusing = FakeVpnService(failure: const VpnPermissionDenied());
      final other = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(refusing)],
      );
      final notifier = other.read(homeControllerProvider.notifier);
      await notifier.selectServer(servers.first.id);
      refusing.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(
        failureOf(await notifier.selectServer(servers.last.id)),
        isA<VpnPermissionDenied>(),
      );
    });
  });

  group('the providers by last use', () {
    Future<List<int>> idsOf(ProviderContainer over) async {
      over.listen(serverGroupsProvider(byLastUse: true), (_, _) {});
      await over.read(configGroupsProvider.future);
      await pumpEventQueue();
      return [
        for (final group
            in over.read(serverGroupsProvider(byLastUse: true)).requireValue)
          if (group.provider case final provider?) provider.id,
      ];
    }

    test('put the last used first and the never used last', () async {
      final older = await _insertSubscription(
        db,
        name: 'Older',
        lastUsedAt: DateTime.utc(2026, 9, 1),
      );
      final unused = await _insertSubscription(db, name: 'Unused');
      final newer = await _insertSubscription(
        db,
        name: 'Newer',
        lastUsedAt: DateTime.utc(2026, 9, 2),
      );

      expect(await idsOf(container), [newer.id, older.id, unused.id]);
    });

    test('move the group of a picked server to the top', () async {
      await _insertSubscription(
        db,
        name: 'Earlier',
        lastUsedAt: DateTime.utc(2026, 9, 1),
      );
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;

      await controller().selectServer(server.id);

      expect((await idsOf(container)).first, server.providerId);
    });

    test('a stamp the store refuses still moves the tunnel', () async {
      final refusing = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          configRepositoryProvider.overrideWith(
            (ref) => _RefusesStamps(db, ref.watch(activeConnectionProvider)),
          ),
        ],
      );
      final notifier = refusing.read(homeControllerProvider.notifier);
      await notifier.addConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      final servers = await db.select(db.servers).get();
      await notifier.selectServer(servers.first.id);
      await notifier.connect();
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      expect(
        await notifier.selectServer(servers.last.id),
        isA<Ok<void, ConnectFailure>>(),
      );
      expect(vpn.connected!.single.rawLink, servers.last.rawLink);
    });
  });

  /// `disconnect()` returns once the stop is issued, and the core force-cleans
  /// a previous tunnel from inside `connect()`, so the `disconnected` those
  /// produce arrives with the next session already recorded.
  group('a drop reported by the session being replaced', () {
    Future<ProviderContainer> connectedThrough(
      FakeVpnService service,
      SavedServer server,
    ) async {
      final container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(service)],
      );
      final notifier = container.read(homeControllerProvider.notifier);
      await notifier.selectServer(server.id);
      expect(await notifier.connect(), isA<Ok<void, ConnectFailure>>());
      service.emit(VpnStatus.connected);
      await pumpEventQueue();
      return container;
    }

    test('leaves the node it was replaced by guarded', () async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      final servers = await db.select(db.servers).get();
      final service = FakeVpnService()..dropsWhileConnecting = true;
      final container = await connectedThrough(service, servers.first);
      final notifier = container.read(homeControllerProvider.notifier);

      await notifier.selectServer(servers.last.id);
      await pumpEventQueue();

      expect(
        failureOf(await notifier.deleteServer(servers.last.id)),
        isA<ServerIsConnected>(),
      );
    });

    test('leaves a hand-started session guarded', () async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      final servers = await db.select(db.servers).get();
      final service = FakeVpnService()..dropsWhileConnecting = true;
      final container = await connectedThrough(service, servers.first);
      final notifier = container.read(homeControllerProvider.notifier);

      await notifier.disconnect();
      await notifier.selectServer(servers.last.id);
      expect(await notifier.connect(), isA<Ok<void, ConnectFailure>>());
      await pumpEventQueue();

      expect(
        failureOf(await notifier.deleteServer(servers.last.id)),
        isA<ServerIsConnected>(),
      );
    });
  });

  group('a selection its group no longer backs', () {
    Future<SavedServer> serverIn(ConfigProvider group) async =>
        (await container
            .read(configRepositoryProvider)
            .addConfigs(
              'vless://uuid@a.example.com:443#A',
              providerId: group.id,
            )).added.single;

    test('drops the balancer when the group goes', () async {
      final group = await _insertSubscription(db);
      await serverIn(group);
      await controller().selectGroupAuto(ProviderGroupKey(group.id));

      expect(
        await controller().deleteProvider(group.id),
        isA<Ok<void, RepositoryFailure>>(),
      );

      expect(container.read(homeControllerProvider).selection, isNull);
      expect(
        await container.read(settingsRepositoryProvider).readSelection(),
        isNull,
      );
    });

    test('drops a server the group took with it', () async {
      final group = await _insertSubscription(db);
      final server = await serverIn(group);
      await controller().selectServer(server.id);

      expect(
        await controller().deleteProvider(group.id),
        isA<Ok<void, RepositoryFailure>>(),
      );

      expect(container.read(homeControllerProvider).selection, isNull);
    });

    test("keeps a choice in another provider's group", () async {
      final kept = await _insertSubscription(db);
      final gone = await _insertSubscription(db);
      await serverIn(gone);
      final server = await serverIn(kept);

      await controller().selectServer(server.id);

      valueOf(await controller().deleteProvider(gone.id));

      expect(
        container.read(homeControllerProvider).selection,
        SelectedServer(server.id),
      );
    });

    test('keeps the selection when the delete was refused', () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;
      await controller().selectGroupAuto(ProviderGroupKey(server.providerId));

      expect(
        failureOf(await controller().deleteProvider(server.providerId)),
        isA<ProviderIsPermanent>(),
      );
      expect(
        container.read(homeControllerProvider).selection,
        SelectedBalancer.ofProvider(server.providerId),
      );
    });

    test('drops the balancer once the last server under it goes', () async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      final servers = await db.select(db.servers).get();
      await controller().selectGroupAuto(
        ProviderGroupKey(servers.first.providerId),
      );

      await controller().deleteServer(servers.first.id);
      expect(
        container.read(homeControllerProvider).selection,
        SelectedBalancer.ofProvider(servers.first.providerId),
      );

      await controller().deleteServer(servers.last.id);
      expect(container.read(homeControllerProvider).selection, isNull);
    });
  });

  group('the addresses traffic leaves by', () {
    ExternalAddresses reported() =>
        container.read(externalAddressesControllerProvider);

    test('are unknown until the core reports them', () async {
      expect(reported().ipv4, isA<ExternalAddressPending>());
      expect(reported().ipv6, isA<ExternalAddressPending>());

      vpn.emitExternalIp(ipv4: '203.0.113.7', ipv6Error: 'disabled');
      await pumpEventQueue();

      expect(
        reported().ipv4,
        isA<ExternalAddressReported>().having(
          (a) => a.value,
          'value',
          '203.0.113.7',
        ),
      );
      expect(reported().ipv6, isA<ExternalAddressDisabled>());
    });

    test('go back to unknown when the session ends', () async {
      expect(reported().ipv4, isA<ExternalAddressPending>());

      vpn.emitExternalIp(ipv4: '203.0.113.7', ipv6: '2001:db8::1');
      await pumpEventQueue();
      expect(reported().ipv4, isA<ExternalAddressReported>());

      vpn.emit(VpnStatus.disconnected);
      await pumpEventQueue();

      expect(reported().ipv4, isA<ExternalAddressPending>());
      expect(reported().ipv6, isA<ExternalAddressPending>());
    });
  });

  group('the selection outlives the process', () {
    Future<HomeState> restored() async {
      final restarted = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      restarted.listen(
        homeControllerProvider,
        (_, _) {},
        fireImmediately: true,
      );
      await pumpEventQueue();
      return restarted.read(homeControllerProvider);
    }

    test('a chosen server comes back', () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;
      await controller().selectServer(server.id);

      expect((await restored()).selection, SelectedServer(server.id));
    });

    test('a chosen balancer comes back', () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final providerId = (await db.select(db.servers).get()).single.providerId;
      await controller().selectGroupAuto(ProviderGroupKey(providerId));

      expect(
        (await restored()).selection,
        SelectedBalancer.ofProvider(providerId),
      );
    });

    test('a server deleted meanwhile comes back as nothing', () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final server = (await db.select(db.servers).get()).single;
      await controller().selectServer(server.id);

      await db.customStatement('DELETE FROM servers WHERE id = ?', [server.id]);

      expect((await restored()).selection, isNull);
      expect(
        await container.read(settingsRepositoryProvider).readSelection(),
        isNull,
      );
    });

    test('a balancer over an emptied group comes back as nothing', () async {
      await controller().addConfigs('vless://uuid@a.example.com:443#A');
      final servers = await db.select(db.servers).get();
      await controller().selectGroupAuto(
        ProviderGroupKey(servers.single.providerId),
      );

      await db.customStatement('DELETE FROM servers');

      expect((await restored()).selection, isNull);
      expect(
        await container.read(settingsRepositoryProvider).readSelection(),
        isNull,
      );
    });

    test('a tap during the restore wins', () async {
      await controller().addConfigs(
        'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
      );
      final servers = await db.select(db.servers).get();
      await controller().selectServer(servers.first.id);

      final restarted = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      restarted.listen(
        homeControllerProvider,
        (_, _) {},
        fireImmediately: true,
      );
      await restarted
          .read(homeControllerProvider.notifier)
          .selectServer(servers.last.id);
      await pumpEventQueue();

      expect(
        restarted.read(homeControllerProvider).selection,
        SelectedServer(servers.last.id),
      );
    });
  });

  group('a store that will not answer', () {
    ProviderContainer overBrokenStore() => makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        configRepositoryProvider.overrideWith(
          (ref) => _UnreadableConfigs(db, ref.watch(activeConnectionProvider)),
        ),
        settingsRepositoryProvider.overrideWith(
          (ref) => _UnwritableSettings(db),
        ),
      ],
    );

    HomeController brokenController() =>
        overBrokenStore().read(homeControllerProvider.notifier);

    test('reports a pick it could not save', () async {
      expect(
        failureOf(await brokenController().selectServer(1)),
        isA<SelectionNotSaved>(),
      );
    });

    test('reports a connect whose configs it could not read', () async {
      final notifier = brokenController();
      await notifier.selectServer(1);

      expect(failureOf(await notifier.connect()), isA<ConfigsUnreadable>());
    });

    test('reports a ping run it could not read the group for', () async {
      expect(
        failureOf(
          await brokenController().measureGroupPings(const ProviderGroupKey(1)),
        ),
        isA<StoreUnavailable>(),
      );
    });

    test('restores nothing on a cold start and raises nothing', () async {
      final restarted = overBrokenStore();
      restarted.listen(
        homeControllerProvider,
        (_, _) {},
        fireImmediately: true,
      );
      await pumpEventQueue();

      expect(restarted.read(homeControllerProvider).selection, isNull);
    });
  });

  group('adding a subscription URL', () {
    test(
      'waits for the first fetch and reads the group off the store',
      () async {
        final other = overTransport(
          FakeSubscriptionTransport([
            fetchResponse(
              200,
              body:
                  'vless://uuid@a.example.com:443#A\n'
                  'vless://uuid@b.example.com:443#B\n'
                  'hy://a@c.example:1',
              headers: const {
                'subscription-userinfo':
                    'upload=0; download=0; total=1073741824',
                'profile-title': 'Panel',
              },
            ),
          ]),
        );
        final notifier = other.read(homeControllerProvider.notifier);

        final added =
            valueOf(
                  await notifier.addSubscription(
                    'https://panel.example.com/sub',
                  ),
                )
                as FirstFetchLanded;

        expect(added.added.name, 'Panel');
        expect(added.added.serverCount, 2);
        expect(added.added.refused.single.entry, 'hy://…');
        expect(added.added.trafficTotal, 1073741824);

        final subscriptions =
            await other.read(subscriptionRepositoryProvider).watchAll().first;
        expect(subscriptions, hasLength(1));
        expect(subscriptions.single.state, SubscriptionState.ok);
        expect(firstFetchWaits, isEmpty);
      },
    );

    test('fetches the geo files its profile names at once, with downloads kept '
        'to Wi-Fi and the network metered', () async {
      valueOf(await settings().setBackgroundWifiOnly(true));
      final pipeline = _DownloadingGeoPipeline();
      final other = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(FakeVpnService()),
          networkMeterProvider.overrideWithValue(_MeteredNetwork()),
          geoPipelineProvider.overrideWithValue(pipeline),
          subscriptionTransportProvider.overrideWithValue(
            FakeSubscriptionTransport([
              fetchResponse(
                200,
                body: 'vless://uuid@a.example.com:443#A',
                headers: {
                  'routing': routingProfile(
                    '{"name": "rules", "geosite": '
                    '"https://panel.example.com/geosite.dat", '
                    '"direct": ["geosite:netflix"]}',
                  ),
                },
              ),
            ]),
          ),
        ],
      );

      await other
          .read(homeControllerProvider.notifier)
          .addSubscription('https://panel.example.com/sub');
      await other.read(geoGroupFetcherProvider).idle;

      expect(pipeline.downloaded, ['https://panel.example.com/geosite.dat']);
    });

    test(
      'measures the servers its first fetch brought, without a tap',
      () async {
        final measuring = FakeVpnService();
        final other = overTransport(
          FakeSubscriptionTransport([
            fetchResponse(200, body: 'vless://uuid@a.example.com:443#A'),
          ]),
          vpnService: measuring,
        );

        await other
            .read(homeControllerProvider.notifier)
            .addSubscription('https://panel.example.com/sub');
        await pumpEventQueue();

        expect(measuring.pingedForCut, [false]);
      },
    );

    test('an answer with no servers is no added subscription', () async {
      final other = overTransport(
        FakeSubscriptionTransport([
          fetchResponse(200, headers: const {'profile-title': 'Panel'}),
        ]),
      );

      final result = valueOf(
        await other
            .read(homeControllerProvider.notifier)
            .addSubscription('https://panel.example.com/sub'),
      );

      expect(
        result,
        isA<FirstFetchFailed>().having(
          (failed) => failed.noServers.reason,
          'reason',
          NoServersReason.empty,
        ),
      );
    });

    test('the same link again fetches the subscription there is, and leaves '
        'nothing for an abandoned add to delete', () async {
      final transport = FakeSubscriptionTransport([
        fetchResponse(404),
        fetchResponse(200, body: oneServerLink),
        fetchResponse(404),
      ]);
      final other = overTransport(transport);
      final notifier = other.read(homeControllerProvider.notifier);
      const url = 'https://panel.example.com/sub';
      final created = <int>[];

      final first = valueOf(
        await notifier.addSubscription(url, onCreated: created.add),
      );
      final second = valueOf(
        await notifier.addSubscription(url, onCreated: created.add),
      );
      final third = valueOf(
        await notifier.addSubscription(url, onCreated: created.add),
      );

      expect(first, isA<FirstFetchFailed>());
      expect(second, isA<FirstFetchLanded>());
      expect(
        third,
        isA<FirstFetchFailed>(),
        reason: 'the address answered 404',
      );
      expect(await notifier.arrivedSubscription(created.single), isNull);
      expect(created, [(first as FirstFetchFailed).providerId]);
      expect(transport.calls, hasLength(3));
      expect(
        await other.read(subscriptionRepositoryProvider).watchAll().first,
        hasLength(1),
      );
    });

    test('a stored subscription no fetch has answered is not one this add '
        'made', () async {
      final other = overTransport(
        FakeSubscriptionTransport([fetchResponse(404)]),
      );
      const url = 'https://panel.example.com/sub';
      valueOf(
        await other
            .read(subscriptionRepositoryProvider)
            .createSubscription(url),
      );
      final created = <int>[];

      await other
          .read(homeControllerProvider.notifier)
          .addSubscription(url, onCreated: created.add);

      expect(created, isEmpty);
    });

    test('a server kept only for the running session is no success', () async {
      final other = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(FakeVpnService()),
          carriedServersProvider.overrideWithValue(const _EveryServerCarried()),
          subscriptionTransportProvider.overrideWithValue(
            FakeSubscriptionTransport([
              fetchResponse(200, body: oneServerLink),
              fetchResponse(200, headers: const {'profile-title': 'Panel'}),
            ]),
          ),
        ],
      );
      final notifier = other.read(homeControllerProvider.notifier);
      const url = 'https://panel.example.com/sub';
      final landed =
          valueOf(await notifier.addSubscription(url)) as FirstFetchLanded;

      final again = valueOf(await notifier.addSubscription(url));

      final groups = await other.read(configRepositoryProvider).loadProviders();
      expect(
        groups
            .singleWhere((g) => g.provider.id == landed.added.providerId)
            .servers
            .single
            .pendingRemoval,
        isTrue,
      );
      expect(again, isA<FirstFetchFailed>());
      expect(
        await notifier.arrivedSubscription(landed.added.providerId),
        isNull,
      );
    });

    for (final (status, reason) in [
      (403, NoServersReason.refused),
      (304, NoServersReason.empty),
    ]) {
      test('a link answered $status after the old address brought servers is a '
          'subscription of its own, and no success', () async {
        final other = overTransport(
          FakeSubscriptionTransport([
            fetchResponse(404),
            fetchResponse(200, body: oneServerLink),
            fetchResponse(status),
          ]),
        );
        final notifier = other.read(homeControllerProvider.notifier);
        const old = 'https://panel.example.com/old';
        final waiting =
            valueOf(await notifier.addSubscription(old)) as FirstFetchFailed;
        await notifier.refreshSubscription(waiting.providerId);

        final created = <int>[];
        final replaced =
            valueOf(
                  await notifier.replaceSubscriptionLink(
                    waiting.providerId,
                    'https://panel.example.com/new',
                    onCreated: created.add,
                  ),
                )
                as FirstFetchFailed;

        expect(replaced.noServers.reason, reason);
        expect(created, [replaced.providerId]);
        expect(replaced.providerId, isNot(waiting.providerId));
        expect(await notifier.arrivedSubscription(replaced.providerId), isNull);
        final subscriptions = other.read(subscriptionRepositoryProvider);
        expect(await subscriptions.subscriptionUrl(waiting.providerId), old);
        expect(
          (await notifier.arrivedSubscription(waiting.providerId))?.serverCount,
          1,
        );
      });
    }

    test('a new link that fails offers no page the old one named', () async {
      const account = 'https://panel.example.com/account';
      final other = overTransport(
        FakeSubscriptionTransport([
          fetchResponse(402, headers: const {'profile-web-page-url': account}),
          fetchResponse(402),
        ]),
      );
      final notifier = other.read(homeControllerProvider.notifier);
      final flow = AddConfigFlow(
        addSubscription: notifier.addSubscription,
        replaceSubscriptionLink: notifier.replaceSubscriptionLink,
        deleteSubscription: notifier.deleteProvider,
        addConfigs: notifier.addConfigs,
        readLink: (text) async => ImportedSubscription(text),
      );
      addTearDown(flow.dispose);
      Future<NoServersStep> stepAfterAdding(String url) async {
        flow.input.text = url;
        await pumpEventQueue();
        await flow.submit();
        final rows =
            await other.read(subscriptionRepositoryProvider).watchAll().first;
        return noServersStepFor(
          flow.noServers!.reason,
          rows.singleWhere((row) => row.providerId == flow.storedProviderId),
        );
      }

      expect(
        await stepAfterAdding('https://panel.example.com/old'),
        isA<OpenProviderPage>().having((step) => step.address, 'page', account),
      );
      final storedId = flow.storedProviderId;
      expect(
        await stepAfterAdding('https://panel.example.com/new'),
        isA<FetchAgain>(),
      );
      expect(flow.storedProviderId, storedId);
    });

    test(
      'adding an old address lands on the subscription already at its destination',
      () async {
        const current = 'https://panel.example.com/current';
        final other = overTransport(
          FakeSubscriptionTransport([
            fetchResponse(200, body: oneServerLink),
            fetchResponse(410, headers: const {'new-url': current}),
            fetchResponse(200, body: oneServerLink),
          ]),
        );
        final home = other.read(homeControllerProvider.notifier);
        final first =
            valueOf(await home.addSubscription(current)) as FirstFetchLanded;
        final second =
            valueOf(await home.addSubscription('https://panel.example.com/old'))
                as FirstFetchLanded;
        expect(second.added.providerId, first.added.providerId);
        expect(
          await other.read(subscriptionRepositoryProvider).watchAll().first,
          hasLength(1),
        );
      },
    );

    test(
      'a joined list replaces the surviving subscription’s empty answer',
      () async {
        const current = 'https://panel.example.com/current';
        final other = overTransport(
          FakeSubscriptionTransport([
            fetchResponse(404),
            fetchResponse(410, headers: const {'new-url': current}),
            fetchResponse(200, body: oneServerLink),
          ]),
        );
        final home = other.read(homeControllerProvider.notifier);
        final empty =
            valueOf(await home.addSubscription(current)) as FirstFetchFailed;
        final mover = valueOf(
          await other
              .read(subscriptionRepositoryProvider)
              .createSubscription('https://panel.example.com/old'),
        );
        valueOf(await home.refreshSubscription(mover.providerId));
        expect(
          (await home.arrivedSubscription(empty.providerId))?.serverCount,
          1,
        );
      },
    );

    test(
      'Refresh reports refused entries against the surviving subscription',
      () async {
        const current = 'https://panel.example.com/current';
        final other = overTransport(
          FakeSubscriptionTransport([
            fetchResponse(410, headers: const {'new-url': current}),
            fetchResponse(200, body: '$oneServerLink\nhy://a@c.example:1'),
          ]),
        );
        final repository = other.read(subscriptionRepositoryProvider);
        final kept =
            valueOf(await repository.createSubscription(current)).providerId;
        final added =
            valueOf(
              await repository.createSubscription(
                'https://panel.example.com/old',
              ),
            ).providerId;
        final home = other.read(homeControllerProvider.notifier);
        final answer = valueOf(await home.refreshSubscription(added));
        final scheduler = other.read(refreshSchedulerProvider);
        expect(answer.providerId, kept);
        expect(answer.refused.single.entry, 'hy://…');
        expect(scheduler.refusedOf(kept), same(answer.refused));
        expect(scheduler.lastAnswer(added), isNull);
        expect(other.read(homeControllerProvider).refreshing, isEmpty);
      },
    );

    test(
      'Stop during a move leaves the subscription already at the destination',
      () async {
        const current = 'https://destination.example.com/current';
        final reached = Completer<void>();
        final deliver = Completer<void>();
        final other = overTransport(
          InterceptingSubscriptionTransport(
            [
              fetchResponse(410, headers: const {'new-url': current}),
              fetchResponse(200, body: oneServerLink),
            ],
            host: 'destination.example.com',
            onRequest: () async {
              reached.complete();
              await deliver.future;
            },
          ),
        );
        final repository = other.read(subscriptionRepositoryProvider);
        final kept =
            valueOf(await repository.createSubscription(current)).providerId;
        final home = other.read(homeControllerProvider.notifier);
        final flow = AddConfigFlow(
          addSubscription: home.addSubscription,
          replaceSubscriptionLink: home.replaceSubscriptionLink,
          deleteSubscription: home.deleteProvider,
          addConfigs: home.addConfigs,
          readLink: (text) async => ImportedSubscription(text),
        );
        addTearDown(flow.dispose);
        flow.input.text = 'https://panel.example.com/old';
        await pumpEventQueue();
        final adding = flow.submit();
        await reached.future.timeout(const Duration(seconds: 3));
        valueOf(await flow.stopFetching());
        deliver.complete();
        await adding;
        expect((await repository.watchAll().first).single.providerId, kept);
        expect(await db.select(db.servers).get(), isEmpty);
      },
    );

    test(
      'a link that filled while replacement waited keeps its servers',
      () async {
        final transport = HeldSubscriptionTransport([
          fetchResponse(200, body: oneServerLink),
        ]);
        final other = overTransport(transport);
        final home = other.read(homeControllerProvider.notifier);
        final repository = other.read(subscriptionRepositoryProvider);
        final waiting = valueOf(
          await repository.createSubscription(
            'https://panel.example.com/waiting',
          ),
        );
        const current = 'https://panel.example.com/current';
        final present = valueOf(await repository.createSubscription(current));
        final open = home.refreshSubscription(waiting.providerId);
        await transport.entered.future;
        final replacing = home.replaceSubscriptionLink(
          waiting.providerId,
          current,
        );
        await pumpEventQueue();
        transport.release();
        await open;
        final added = valueOf(await replacing) as FirstFetchLanded;
        expect(added.added.providerId, present.providerId);
        expect(
          (await home.arrivedSubscription(waiting.providerId))?.serverCount,
          1,
        );
      },
    );

    test('a new link takes the place of a refused one, and one that is stored '
        'already leaves a single subscription', () async {
      final other = overTransport(
        FakeSubscriptionTransport([
          fetchResponse(404),
          fetchResponse(200, body: oneServerLink),
        ]),
      );
      final notifier = other.read(homeControllerProvider.notifier);
      final subscriptions = other.read(subscriptionRepositoryProvider);
      final refused =
          valueOf(
                await notifier.addSubscription('https://panel.example.com/old'),
              )
              as FirstFetchFailed;

      final replaced =
          valueOf(
                await notifier.replaceSubscriptionLink(
                  refused.providerId,
                  'https://panel.example.com/new',
                ),
              )
              as FirstFetchLanded;
      expect(replaced.added.providerId, refused.providerId);

      final another =
          valueOf(
            await subscriptions.createSubscription(
              'https://panel.example.com/empty',
            ),
          ).providerId;
      final kept =
          valueOf(
                await notifier.replaceSubscriptionLink(
                  another,
                  'https://panel.example.com/new',
                ),
              )
              as FirstFetchLanded;
      expect(kept.added.providerId, refused.providerId);
      expect(await subscriptions.watchAll().first, hasLength(1));
    });

    test('starts no ping when the first fetch fails', () async {
      final measuring = FakeVpnService();
      final other = overTransport(
        FakeSubscriptionTransport([fetchResponse(404)]),
        vpnService: measuring,
      );

      await other
          .read(homeControllerProvider.notifier)
          .addSubscription('https://panel.example.com/sub');
      await pumpEventQueue();

      expect(measuring.pingedLinks, isEmpty);
    });

    test('retries a 503 under the loader and lands when it clears', () async {
      final transport = FakeSubscriptionTransport([
        fetchResponse(503),
        fetchResponse(
          200,
          body: 'vless://uuid@a.example.com:443#A',
          headers: const {'profile-title': 'Panel'},
        ),
      ]);
      final other = overTransport(transport);

      final result = valueOf(
        await other
            .read(homeControllerProvider.notifier)
            .addSubscription('https://panel.example.com/sub'),
      );

      expect(result, isA<FirstFetchLanded>());
      expect(transport.calls, hasLength(2));
      expect(firstFetchWaits, [firstFetchDefaultWait]);
    });

    test('waits out a short 429 Retry-After', () async {
      final transport = FakeSubscriptionTransport([
        fetchResponse(429, retryAfter: const Duration(seconds: 3)),
        fetchResponse(
          200,
          body: 'vless://uuid@a.example.com:443#A',
          headers: const {'profile-title': 'Panel'},
        ),
      ]);
      final other = overTransport(transport);

      await other
          .read(homeControllerProvider.notifier)
          .addSubscription('https://panel.example.com/sub');

      expect(firstFetchWaits, [const Duration(seconds: 3)]);
    });

    test('gives up after the retries and leaves the group empty', () async {
      final transport = FakeSubscriptionTransport([fetchResponse(503)]);
      final other = overTransport(transport);

      final result =
          valueOf(
                await other
                    .read(homeControllerProvider.notifier)
                    .addSubscription('https://panel.example.com/sub'),
              )
              as FirstFetchFailed;

      expect(
        result.noServers.failure!.kind,
        FetchFailureKind.serverUnavailable,
      );
      expect(result.noServers.failure!.status, 503);
      expect(transport.calls, hasLength(1 + firstFetchRetries));
      final subscriptions =
          await other.read(subscriptionRepositoryProvider).watchAll().first;
      expect(subscriptions.single.providerId, result.providerId);
      expect(subscriptions.single.state, SubscriptionState.transient);
    });

    test('does not wait out a 429 asking for minutes', () async {
      final transport = FakeSubscriptionTransport([
        fetchResponse(429, retryAfter: const Duration(minutes: 5)),
      ]);
      final other = overTransport(transport);

      final result =
          valueOf(
                await other
                    .read(homeControllerProvider.notifier)
                    .addSubscription('https://panel.example.com/sub'),
              )
              as FirstFetchFailed;

      expect(result.noServers.failure!.kind, FetchFailureKind.tooManyRequests);
      expect(transport.calls, hasLength(1));
      expect(firstFetchWaits, isEmpty);
    });

    test('a 404 is not retried', () async {
      final transport = FakeSubscriptionTransport([fetchResponse(404)]);
      final other = overTransport(transport);

      final result =
          valueOf(
                await other
                    .read(homeControllerProvider.notifier)
                    .addSubscription('https://panel.example.com/sub'),
              )
              as FirstFetchFailed;

      expect(result.noServers.failure!.kind, FetchFailureKind.notFound);
      expect(transport.calls, hasLength(1));
    });
  });

  group('the Windows kill switch, on over a VPN that goes during a ping', () {
    late ProviderContainer connected;
    late KillSwitchHold hold;

    setUp(() async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      hold = KillSwitchHold(phase: ConnectionPhase.connected);
      connected = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          ...hold.stateOverrides,
        ],
      );
      vpn.pingGate = Completer();
    });

    Future<void> loseVpn() async {
      hold.phase = ConnectionPhase.disconnected;
      await pumpEventQueue();
    }

    test('ends the one a new server brought by itself', () async {
      final home = connected.read(homeControllerProvider.notifier);
      await home.addConfigs(oneServerLink);
      await pumpEventQueue();
      expect(vpn.pingedLinks, hasLength(1));

      await loseVpn();
      expect(vpn.pingSubscriptionCancelled, isTrue);
    });

    test('ends the one a changed address brought by itself', () async {
      final home = connected.read(homeControllerProvider.notifier);
      home.measureServerWhenAddressMoved(
        savedServer(1, 'Old').copyWith(host: 'old.example.com'),
        savedServer(1, 'New').copyWith(host: 'new.example.com'),
      );
      await pumpEventQueue();
      expect(vpn.pingedLinks, hasLength(1));

      await loseVpn();
      expect(vpn.pingSubscriptionCancelled, isTrue);
    });

    test('that lost its link ends the one brought by itself, and begins '
        'none', () async {
      final home = connected.read(homeControllerProvider.notifier);
      await home.addConfigs(oneServerLink);
      await pumpEventQueue();
      expect(vpn.pingedLinks, hasLength(1));

      vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: false));
      await pumpEventQueue();
      expect(vpn.pingSubscriptionCancelled, isTrue);

      home.measureServerWhenAddressMoved(
        savedServer(1, 'Old').copyWith(host: 'old.example.com'),
        savedServer(1, 'New').copyWith(host: 'new.example.com'),
      );
      await pumpEventQueue();
      expect(vpn.pingedLinks, hasLength(1));
    });

    test('leaves the one a press asked for', () async {
      final home = connected.read(homeControllerProvider.notifier);
      unawaited(home.measureServerPing(savedServer(1, 'Pressed')));
      await pumpEventQueue();
      expect(vpn.pingedLinks, hasLength(1));

      await loseVpn();
      expect(vpn.pingSubscriptionCancelled, isFalse);
      vpn.pingGate!.complete();
    });
  });

  group('refreshing and pinging every provider', () {
    for (final mixed in [true, false]) {
      test(
        'Update all names a proxy only for shared route failures (mixed $mixed)',
        () async {
          final proxyFailure = FetchResponse.failed(
            const TransportFailed(
              TransportFailure.timeout,
              chosenRoute: UpdateRouteChoice.proxy,
            ),
          );
          final other = overTransport(
            FakeSubscriptionTransport([
              proxyFailure,
              if (mixed) fetchResponse(403),
            ]),
          );
          final subscriptions = other.read(subscriptionRepositoryProvider);
          await subscriptions.createSubscription('https://one.example.com/sub');
          await subscriptions.createSubscription('https://two.example.com/sub');
          final answers = valueOf(
            await other
                .read(homeControllerProvider.notifier)
                .refreshEverySubscription(),
          );
          await other.read(geoGroupFetcherProvider).idle;
          expect(
            answers.values.where((answer) => answer.fetchFailed),
            hasLength(2),
          );
          expect(
            answers.values
                .map((answer) => answer.chosenRoute)
                .toSet()
                .singleOrNull,
            mixed ? null : UpdateRouteChoice.proxy,
          );
        },
      );
    }

    test(
      'Update all replaces the survivor’s failure with the joined entries',
      () async {
        const current = 'https://panel.example.com/current';
        final other = overTransport(
          FakeSubscriptionTransport([
            fetchResponse(503),
            fetchResponse(410, headers: const {'new-url': current}),
            fetchResponse(200, body: '$oneServerLink\nhy://a@c.example:1'),
          ]),
        );
        final subscriptions = other.read(subscriptionRepositoryProvider);
        final kept = valueOf(await subscriptions.createSubscription(current));
        await subscriptions.createSubscription('https://panel.example.com/old');
        final home = other.read(homeControllerProvider.notifier);
        final answers = valueOf(await home.refreshEverySubscription());
        expect(answers.keys, [kept.providerId]);
        expect(answers.values.single.fetchFailed, isFalse);
        expect(answers.values.single.refused.single.entry, 'hy://…');
      },
    );

    test('Update all omits a provider deleted during its fetch', () async {
      final transport = HeldSubscriptionTransport([fetchResponse(503)]);
      final other = overTransport(transport);
      final subscription = valueOf(
        await other
            .read(subscriptionRepositoryProvider)
            .createSubscription('https://one.example.com/sub'),
      );
      final home = other.read(homeControllerProvider.notifier);
      final update = home.refreshEverySubscription();
      await transport.entered.future;
      valueOf(await home.deleteProvider(subscription.providerId));
      transport.release();
      expect(valueOf(await update), isEmpty);
    });

    test('refreshes every subscription together and counts the failures, '
        'leaving the own configs out', () async {
      final transport = FailingSubscriptionTransport([
        fetchResponse(200, body: '$oneServerLink\nhy://a@b.example:1'),
      ], failingHost: 'bad.example.com');
      final other = overTransport(transport);
      final subscriptions = other.read(subscriptionRepositoryProvider);
      await subscriptions.createSubscription('https://good.example.com/sub');
      await subscriptions.createSubscription('https://bad.example.com/sub');
      await other
          .read(homeControllerProvider.notifier)
          .addConfigs('vless://uuid@a.example.com:443#A');
      transport.calls.clear();

      final answers = valueOf(
        await other
            .read(homeControllerProvider.notifier)
            .refreshEverySubscription(),
      );

      expect(
        answers.values.where((answer) => answer.fetchFailed),
        hasLength(1),
      );
      expect(
        answers.values.expand((answer) => answer.refused).single.entry,
        'hy://…',
      );
      expect(transport.calls.map((call) => call.url.host).toSet(), {
        'good.example.com',
        'bad.example.com',
      });
      expect(other.read(homeControllerProvider).refreshing, isEmpty);
    });

    test(
      'does not dial a subscription that is already being refreshed',
      () async {
        final transport = HeldSubscriptionTransport([
          fetchResponse(200, body: oneServerLink),
        ]);
        final other = overTransport(transport);
        await other
            .read(subscriptionRepositoryProvider)
            .createSubscription('https://panel.example.com/sub');
        final notifier = other.read(homeControllerProvider.notifier);

        final first = notifier.refreshEverySubscription();
        await transport.entered.future;
        final second = notifier.refreshEverySubscription();

        transport.release();
        expect(valueOf(await first).values.single.fetchFailed, isFalse);
        expect(valueOf(await second), isEmpty);
        expect(transport.calls, hasLength(1));
      },
    );

    test('pings the providers one after another, and a second call stops '
        'before the rest', () async {
      final pings = FakeVpnService();
      final other = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(pings),
          subscriptionTransportProvider.overrideWithValue(
            FakeSubscriptionTransport([
              fetchResponse(200, body: oneServerLink),
            ]),
          ),
        ],
      );
      final subscriptions = other.read(subscriptionRepositoryProvider);
      final notifier = other.read(homeControllerProvider.notifier);
      for (final host in ['one', 'two']) {
        final created = await subscriptions.createSubscription(
          'https://$host.example.com/sub',
        );
        await notifier.refreshSubscription(valueOf(created).providerId);
      }
      await pumpEventQueue();
      pings.pingedLinks.clear();
      pings.pingGate = Completer<void>();

      final run = notifier.measureEveryProviderPings();
      await pumpEventQueue();
      expect(other.read(homeControllerProvider).pingingEveryProvider, isTrue);
      expect(pings.pingedLinks, hasLength(1));
      await notifier.measureEveryProviderPings();
      expect(pings.pingSubscriptionCancelled, isTrue);
      expect(pings.pingedLinks, hasLength(1));
      await run;

      expect(other.read(homeControllerProvider).pingingEveryProvider, isFalse);
      pings.pingGate!.complete();
      await pumpEventQueue();
    });
  });

  group('refreshing a subscription by hand', () {
    test(
      'a second tap while the first fetch is open does not dial again',
      () async {
        final transport = HeldSubscriptionTransport([
          fetchResponse(200, body: oneServerLink),
        ]);
        final other = overTransport(transport);
        final id =
            valueOf(
              await other
                  .read(subscriptionRepositoryProvider)
                  .createSubscription('https://panel.example.com/sub'),
            ).providerId;
        final notifier = other.read(homeControllerProvider.notifier);

        final first = notifier.refreshSubscription(id);
        await transport.entered.future;
        expect(other.read(homeControllerProvider).refreshing, {id});
        final second = notifier.refreshSubscription(id);

        transport.release();
        expect(valueOf(await first).isEmpty, isTrue);
        expect(valueOf(await second).isEmpty, isTrue);
        expect(transport.calls, hasLength(1));
        expect(other.read(homeControllerProvider).refreshing, isEmpty);

        await notifier.refreshSubscription(id);
        expect(transport.calls, hasLength(2));
      },
    );

    test('hands on each refused entry and a refused profile', () async {
      final transport = FakeSubscriptionTransport([
        fetchResponse(
          200,
          body: 'ssr://c3NyLmV4YW1wbGUuY29tOjQ0Mw\n$oneServerLink',
          headers: const {'routing': '{"name": "empty"}'},
        ),
      ]);
      final other = overTransport(transport);
      final id =
          valueOf(
            await other
                .read(subscriptionRepositoryProvider)
                .createSubscription('https://panel.example.com/sub'),
          ).providerId;

      final refusals = valueOf(
        await other
            .read(homeControllerProvider.notifier)
            .refreshSubscription(id),
      );

      expect(refusals.refused, [isA<UnsupportedScheme>()]);
      expect(refusals.routingRefused, isA<RoutingLinkProfileRefused>());
    });
  });

  group('Auto waits on core verdicts', () {
    test(
      'provider Auto starts its 50 fastest eligible servers on their engine',
      () async {
        final linked = FakeVpnService(
          engines: const {VpnEngine.xray, VpnEngine.mihomo},
        );
        final other = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(linked)],
        );
        final notifier = other.read(homeControllerProvider.notifier);
        await notifier.addConfigs(
          [
            for (var index = 1; index <= 61; index++)
              'vless://uuid@s$index.example.com:443?security=tls#S$index',
            'hysteria2://pass@h.example.com:443#H',
          ].join('\n'),
        );
        final configs = other.read(configRepositoryProvider);
        final provider = (await configs.loadProviders()).first;
        final fastest = provider.servers.singleWhere(
          (server) => server.name == 'S1',
        );
        linked.stubVerdicts[fastest.rawLink] = linkVerdictResult(mihomo: false);
        valueOf(
          await configs.savePings([
            for (final server in provider.servers)
              if (server.protocol == ServerProtocol.vless)
                ServerPing(
                  serverId: server.id,
                  alive: true,
                  delayMs: int.parse(server.name.substring(1)),
                ),
          ]),
        );
        await notifier.selectGroupAuto(ProviderGroupKey(provider.provider.id));

        valueOf(await notifier.connect());

        expect(linked.connected!.map((server) => server.name), [
          for (var index = 1; index <= 50; index++) 'S$index',
        ]);
      },
    );

    test(
      'a provider Auto with no eligible server names the protocols and engines',
      () async {
        final linked = FakeVpnService(engines: const {VpnEngine.xray});
        final other = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(linked)],
        );
        final notifier = other.read(homeControllerProvider.notifier);
        await notifier.addConfigs('hysteria2://pass@h.example.com:443#H');
        final groups =
            await other.read(configRepositoryProvider).loadProviders();
        await notifier.selectGroupAuto(
          ProviderGroupKey(groups.first.provider.id),
        );

        expect(
          failureOf(await notifier.connect()),
          isA<NoEngineCarriesGroup>().having(
            (failure) => failure.pinnedEngine,
            'pinned engine',
            isNull,
          ),
        );
        expect(linked.connected, isNull);
        expect(
          await other.read(settingsRepositoryProvider).readConnectedServerIds(),
          isNull,
        );
      },
    );

    test(
      'a stored provider Auto narrows with the core verdicts before start',
      () async {
        final gate = Completer<void>();
        final narrowVpn = FakeVpnService(engines: const {VpnEngine.xray})
          ..linkCheckGate = gate;
        final other = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(narrowVpn)],
        );
        final notifier = other.read(homeControllerProvider.notifier);
        await notifier.addConfigs(
          'vless://uuid@a.example.com:443?security=tls#A\n'
          'hysteria2://pass@h.example.com:443#H',
        );
        final groups =
            await other.read(configRepositoryProvider).loadProviders();
        final selection = SelectedBalancer.ofProvider(groups.first.provider.id);
        await other.read(settingsRepositoryProvider).setSelection(selection);

        final connecting = notifier.connectStoredSelection();
        await pumpEventQueue();
        expect(narrowVpn.connected, isNull);

        gate.complete();
        expect(await connecting, isA<Ok<void, ConnectFailure>>());
        expect(narrowVpn.connected!.map((server) => server.name), ['A']);
        expect(
          await other.read(settingsRepositoryProvider).readConnectedServerIds(),
          [groups.first.servers.first.id],
        );
      },
    );

    test(
      'a provider Auto identifies a pinned engine that carries none of it',
      () async {
        final linked = FakeVpnService(
          engines: const {VpnEngine.xray, VpnEngine.mihomo},
        );
        final other = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(linked)],
        );
        final notifier = other.read(homeControllerProvider.notifier);
        final settings = other.read(settingsRepositoryProvider);
        await settings.setEngineMode(EngineMode.xray);
        await notifier.addConfigs('hysteria2://pass@h.example.com:443#H');
        final groups =
            await other.read(configRepositoryProvider).loadProviders();
        await notifier.selectGroupAuto(
          ProviderGroupKey(groups.first.provider.id),
        );

        expect(
          failureOf(await notifier.connect()),
          isA<NoEngineCarriesGroup>().having(
            (failure) => failure.pinnedEngine,
            'pinned engine',
            VpnEngine.xray,
          ),
        );
        expect(linked.connected, isNull);
        expect((await settings.read()).engineMode, EngineMode.xray);
      },
    );

    test(
      'returns LinkCheckFailed without connecting when link check fails',
      () async {
        final failingVpn = FakeVpnService(engines: const {VpnEngine.xray})
          ..linkCheckFailed = true;
        final other = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(failingVpn)],
        );
        final notifier = other.read(homeControllerProvider.notifier);
        await notifier.addConfigs(
          'vless://uuid@a.example.com:443?security=tls#A',
        );
        await other
            .read(settingsRepositoryProvider)
            .setSelection(const SelectedAllProviders());

        final result = await notifier.connect();

        expect(failureOf(result), isA<LinkCheckFailed>());
        expect(failingVpn.connected, isNull);
      },
    );

    test(
      'a disconnect during the verdict wait does not start the tunnel',
      () async {
        final gate = Completer<void>();
        final narrowVpn = FakeVpnService(engines: const {VpnEngine.xray})
          ..linkCheckGate = gate;
        final other = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(narrowVpn)],
        );
        final notifier = other.read(homeControllerProvider.notifier);
        await notifier.addConfigs(
          'vless://uuid@a.example.com:443?security=tls#A\n'
          'vless://uuid@b.example.com:443?security=tls#B',
        );
        final servers = await db.select(db.servers).get();
        await notifier.selectServer(servers.first.id);
        expect(await notifier.connect(), isA<Ok<void, ConnectFailure>>());
        narrowVpn.emit(VpnStatus.connected);
        await pumpEventQueue();

        final pick = notifier.selectAllProviders();
        await pumpEventQueue();
        expect(narrowVpn.checkedLinkBatches, isNotEmpty);
        final started = narrowVpn.connected;

        await notifier.disconnect();
        gate.complete();
        await pick;
        await pumpEventQueue();

        expect(narrowVpn.connected, same(started));
      },
    );

    test('a link check that fails after the disconnect is not told', () async {
      final gate = Completer<void>();
      final narrowVpn =
          FakeVpnService(engines: const {VpnEngine.xray})
            ..linkCheckFailed = true
            ..linkCheckGate = gate;
      final other = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(narrowVpn)],
      );
      final notifier = other.read(homeControllerProvider.notifier);
      await notifier.addConfigs(
        'vless://uuid@a.example.com:443?security=tls#A\n'
        'vless://uuid@b.example.com:443?security=tls#B',
      );
      await notifier.selectAllProviders();
      final connecting = notifier.connect();
      await pumpEventQueue();
      expect(narrowVpn.checkedLinkBatches, isNotEmpty);

      await notifier.disconnect();
      gate.complete();

      expect(await connecting, isA<Ok<void, ConnectFailure>>());
    });

    test(
      'returns CoreUnavailable without asking for verdicts when the core never loaded',
      () async {
        final unavailableVpn =
            FakeVpnService(engines: const {VpnEngine.xray})
              ..unavailable = true
              ..linkCheckFailed = true
              ..failure = const CoreUnavailable();
        final other = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(unavailableVpn)],
        );
        final notifier = other.read(homeControllerProvider.notifier);
        await notifier.addConfigs(
          'vless://uuid@a.example.com:443?security=tls#A',
        );
        await other
            .read(settingsRepositoryProvider)
            .setSelection(const SelectedAllProviders());
        await pumpEventQueue();
        unavailableVpn.checkedLinkBatches.clear();

        final result = await notifier.connect();

        expect(failureOf(result), isA<CoreUnavailable>());
        expect(unavailableVpn.checkedLinkBatches, isEmpty);
        expect(unavailableVpn.connected, isNull);
      },
    );
  });
}

class _EveryServerCarried implements CarriedServers {
  const _EveryServerCarried();

  @override
  Future<void> get restored async {}

  @override
  bool get isLive => true;

  @override
  bool carries(SavedServer server) => true;
}
