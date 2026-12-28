// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/geo/geo_group_fetcher.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/retry_holds.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/subscription_refresher.dart';
import 'package:glitch/data/net/update_route.dart' show ServerSearch;
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';

import 'fake_vpn_service.dart';
import 'results.dart';
import 'scripted_server.dart';

/// The real transport against a loopback [ScriptedServer], the real refresher
/// and the real repositories over an in-memory database, opened before each
/// test and closed after it. Constructed once in a suite's `main`.
class SubscriptionHarness {
  SubscriptionHarness({this.secure = false}) {
    setUp(_open);
    tearDown(_close);
  }

  final bool secure;

  static const version = '9.9.9';
  static const platform = 'testos';
  static const userAgent = 'Glitch/$version ($platform)';

  late AppDatabase db;
  late SubscriptionRepository subscriptions;
  late ConfigRepository configs;
  late SettingsRepository settings;
  late RuleRepository rules;
  late ActiveConnection active;
  late HttpSubscriptionTransport transport;
  late ScriptedServer server;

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
    server = await (secure ? ScriptedServer.secure() : ScriptedServer.start());
  }

  Future<void> _close() async {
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
    final extra =
        await (secure ? ScriptedServer.secure() : ScriptedServer.start());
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
  }) : super(geoFetcher: _geoFetcher);

  final GeoGroupFetcher? _geoFetcher;

  @override
  Future<Result<RefreshOutcome, RepositoryFailure>> refresh(
    int providerId, {
    bool background = false,
    int scheduledTries = 0,
    RetryHold? held,
    FetchLeave? letThrough,
    ServerSearch? throughItsServers,
  }) async {
    final result = await super.refresh(
      providerId,
      background: background,
      scheduledTries: scheduledTries,
      held: held,
      letThrough: letThrough,
      throughItsServers: throughItsServers,
    );
    await _geoFetcher?.idle;
    return result;
  }
}
