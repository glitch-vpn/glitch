// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/geo/geo_group_fetcher.dart';
import 'package:glitch_vpn/data/net/subscription_client.dart';
import 'package:glitch_vpn/data/net/subscription_move.dart';
import 'package:glitch_vpn/data/net/subscription_refresher.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/store_failure.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';

import 'fake_vpn_service.dart';
import 'results.dart';
import 'scripted_server.dart';

/// The real transport against a loopback [ScriptedServer], the real refresher
/// and the real repositories over an in-memory database, opened before each
/// test and closed after it. Constructed once in a suite's `main`.
class SubscriptionHarness {
  SubscriptionHarness() {
    setUp(_open);
    tearDown(_close);
  }

  static const version = '9.9.9';
  static const platform = 'testos';
  static const userAgent = 'GlitchVPN/$version ($platform)';

  late AppDatabase db;
  late SubscriptionRepository subscriptions;
  late ConfigRepository configs;
  late SettingsRepository settings;
  late RuleRepository rules;
  late ActiveConnection active;
  late HttpSubscriptionTransport transport;
  late ScriptedServer server;

  /// Where the refreshers the harness builds offer a move.
  late MoveOffers moveOffers;

  /// The clock the refresher reads.
  late DateTime now;

  /// Where a refresh sends the geo files its group names; a suite that holds
  /// them sets it, and a refresh then settles the background fetches before
  /// it returns.
  GeoGroupFetcher? geoFetcher;

  final _extraServers = <ScriptedServer>[];

  Future<void> _open() async {
    db = AppDatabase.inMemory();
    subscriptions = SubscriptionRepository(db);
    active = ActiveConnection(FakeVpnService(), SettingsRepository(db));
    configs = ConfigRepository(db, active);
    settings = SettingsRepository(db);
    rules = RuleRepository(db);
    transport = HttpSubscriptionTransport(
      version: version,
      platform: platform,
      stallTimeout: const Duration(milliseconds: 500),
      totalTimeout: const Duration(seconds: 5),
    );
    now = DateTime.utc(2026, 8, 8, 12);
    geoFetcher = null;
    moveOffers = MoveOffers();
    server = await ScriptedServer.start();
  }

  Future<void> _close() async {
    moveOffers.dispose();
    transport.close();
    await server.close();
    for (final extra in _extraServers) {
      await extra.close();
    }
    _extraServers.clear();
    await db.close();
  }

  /// A second host, closed with the rest.
  Future<ScriptedServer> extraServer() async {
    final extra = await ScriptedServer.start();
    _extraServers.add(extra);
    return extra;
  }

  /// Over [transport] where a test needs an origin the loopback server cannot
  /// stand in for, such as a public host; the real one otherwise.
  SubscriptionRefresher refresher({SubscriptionTransport? over}) =>
      _SettlingRefresher(
        geoFetcher,
        transport: over ?? transport,
        subscriptions: subscriptions,
        configs: configs,
        settings: settings,
        active: active,
        rules: rules,
        nowUtc: () => now,
        moveOffers: moveOffers,
      );

  /// A subscription at [url], or at [server]'s default path.
  Future<int> create([Uri? url]) async =>
      valueOf(
        await subscriptions.createSubscription(
          (url ?? server.url()).toString(),
        ),
      ).providerId;

  Future<void> setColumns(int id, SubscriptionsCompanion values) =>
      (db.update(db.subscriptions)
        ..where((s) => s.providerId.equals(id))).write(values);

  Future<List<SavedServer>> serversOf(int id) =>
      (db.select(db.servers)..where((s) => s.providerId.equals(id))).get();

  Future<Set<String>> hostsOf(int id) async =>
      (await serversOf(id)).map((s) => s.host).toSet();

  Future<Subscription> rowOf(int id) async => (await subscriptions.read(id))!;

  Future<String> nameOf(int id) async =>
      (await (db.select(db.providers)
            ..where((p) => p.id.equals(id))).getSingle())
          .name;
}

/// A refresher whose call returns after the geo fetches it started, so a test
/// reads their effect without racing them.
class _SettlingRefresher extends SubscriptionRefresher {
  _SettlingRefresher(
    this._geoFetcher, {
    required super.transport,
    required super.subscriptions,
    required super.configs,
    required super.settings,
    required super.active,
    required super.rules,
    required super.nowUtc,
    required super.moveOffers,
  }) : _rules = rules,
       super(geoFetcher: _geoFetcher);

  final GeoGroupFetcher? _geoFetcher;
  final RuleRepository _rules;

  @override
  Future<Result<RefreshOutcome, RepositoryFailure>> refresh(
    int providerId, {
    bool background = false,
  }) async {
    final result = await super.refresh(providerId, background: background);
    // The loopback server speaks http, whose profile waits for the user's tap;
    // the suites read what a profile does once applied, so the tap is made here.
    try {
      for (final group in await _rules.loadGroups()) {
        if (group.group.providerId == providerId &&
            group.group.pendingProfile != null) {
          await _rules.applyPendingProfile(group.group.id);
          _geoFetcher?.scheduleProvider(providerId, allowed: (_) => true);
        }
      }
    } on StoreFailure {
      // A test that broke the store on purpose reads the refresh's own result.
    }
    await _geoFetcher?.idle;
    return result;
  }
}
