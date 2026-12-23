// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/carried_servers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/stored_configs.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch/features/settings/application/rule_support.dart';
import 'package:glitch/features/settings/application/server_group_choices.dart';

import '../support/fake_vpn_service.dart';
import '../support/provider_container.dart';
import '../support/results.dart';

const _serverCount = 4000;

String _link(int index, {String? name}) {
  final host = 'server-$index.example.com';
  final remark = name ?? (index.isEven ? 'Shared' : 'Server-$index');
  return switch (index % 4) {
    0 => 'vless://11111111-2222-3333-4444-555555555555@$host:443#$remark',
    1 => 'ss://YWVzLTI1Ni1nY206aHVudGVyMg==@$host:443#$remark',
    2 => 'trojan://fixture@$host:443#$remark',
    _ => 'hysteria2://fixture@$host:443#$remark',
  };
}

class _Writes extends QueryInterceptor {
  final updatedServerIds = <int>[];
  int serverRowsRead = 0;
  int wholeReads = 0;

  /// Each way the servers were asked for in part, with one set of arguments.
  final partialReads = <String, List<Object?>>{};
  int batches = 0;
  Future<void> Function(int)? afterBatch;
  Future<void> Function()? afterWholeRead;
  Future<void> Function()? afterBegin;
  int dataVersionReads = 0;
  bool refusesDataVersion = false;

  void _recordUpdate(String statement, List<Object?> arguments) {
    if (statement.startsWith('UPDATE "servers"')) {
      updatedServerIds.add(arguments.last as int);
    }
  }

  @override
  Future<bool> ensureOpen(
    QueryExecutor executor,
    QueryExecutorUser user,
  ) async {
    final opened = await super.ensureOpen(executor, user);
    if (executor is TransactionExecutor) await afterBegin?.call();
    return opened;
  }

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    _recordUpdate(statement, args);
    return super.runUpdate(executor, statement, args);
  }

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) async {
    for (final arguments in statements.arguments) {
      _recordUpdate(
        statements.statements[arguments.statementIndex],
        arguments.arguments,
      );
    }
    await super.runBatched(executor, statements);
    batches++;
    await afterBatch?.call(batches);
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (statement == 'PRAGMA data_version') {
      dataVersionReads++;
      if (refusesDataVersion) throw StateError('fixture read refused');
    }
    final rows = await super.runSelect(executor, statement, args);
    if (statement.startsWith('SELECT * FROM "servers"')) {
      serverRowsRead += rows.length;
      if (!statement.contains('WHERE')) {
        wholeReads++;
        await afterWholeRead?.call();
      } else {
        partialReads[statement] = args;
      }
    }
    return rows;
  }
}

class _RecordingVpn extends FakeVpnService {
  int checks = 0;
  int stored = 0;

  @override
  Future<Result<LinkVerdicts, LinkCheckRefused>> ensureLinkVerdictBatches(
    Map<String, Set<String>> batches,
  ) {
    checks++;
    return super.ensureLinkVerdictBatches(batches);
  }

  @override
  void rememberStored({
    required List<ProviderWithServers> providers,
    required Set<String> subscriptionHosts,
  }) {
    stored++;
    super.rememberStored(
      providers: providers,
      subscriptionHosts: subscriptionHosts,
    );
  }
}

class _WatchedConfigs extends ConfigRepository {
  _WatchedConfigs(super.db, super.active);

  var watches = 0;

  @override
  Stream<List<ProviderWithServers>> watchProviders() {
    watches++;
    return super.watchProviders();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  _snapshotTests();

  // A golden cannot see the calculations and writes behind a row update.
  test(
    'saving pings and a star only refreshes rows at subscription scale',
    () async {
      final writes = _Writes();
      final database = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory().interceptWith(writes),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(database.close);
      final vpn = _RecordingVpn();
      final container = makeContainer(
        database,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          configRepositoryProvider.overrideWith(
            (ref) =>
                _WatchedConfigs(database, ref.watch(activeConnectionProvider)),
          ),
        ],
      );
      final subscriptions = container.read(subscriptionRepositoryProvider);
      final subscription = valueOf(
        await subscriptions.createSubscription(
          'https://subscription.example.com/fixture',
        ),
      );
      final configs =
          container.read(configRepositoryProvider) as _WatchedConfigs;
      const selection = SelectedAllProviders();
      await container.read(settingsRepositoryProvider).setSelection(selection);
      final body = List.generate(_serverCount, _link).join('\n');
      final parsed = parseConfigBlob(body);
      expect(parsed.servers, hasLength(_serverCount));

      Future<void> refresh(List<ParsedServer> servers) async {
        expect(
          await configs.refreshServers(
            subscription.providerId,
            servers,
            isConnected: (_) => false,
          ),
          isA<Ok>(),
        );
      }

      Future<void> settle() async {
        await pumpEventQueue();
        await container.pump();
      }

      await refresh(parsed.servers);
      var rowEmissions = 0;
      var verdictEmissions = 0;
      var supportEmissions = 0;
      var previewEmissions = 0;
      var groupChoiceEmissions = 0;
      container.listen(configGroupsProvider, (_, _) => rowEmissions++);
      container.listen(linkVerdictsProvider, (_, _) => verdictEmissions++);
      container.listen(ruleSupportProvider, (_, _) => supportEmissions++);
      container.listen(
        whatAppliesPlanProvider(selection),
        (_, _) => previewEmissions++,
      );
      container.listen(
        serverGroupChoicesProvider,
        (_, _) => groupChoiceEmissions++,
      );
      container.listen(vpnStoredRecordsProvider, (_, _) {});
      await container.read(linkVerdictsProvider.future);
      await settle();
      expect(configs.watches, 1);
      expect(vpn.checks, greaterThan(0));
      expect(vpn.stored, greaterThan(0));
      expect(container.read(whatAppliesPlanProvider(selection)), isNotNull);
      final groupChoices = container.read(serverGroupChoicesProvider);
      expect(
        groupChoices.map((choice) => choice.providerId),
        contains(subscription.providerId),
      );
      final choicesBefore = groupChoiceEmissions;
      final original = await configs.loadProviders();
      final servers = _group(original, subscription.providerId).servers;
      final before = (
        rowEmissions,
        verdictEmissions,
        supportEmissions,
        previewEmissions,
        vpn.checks,
        vpn.stored,
      );
      final readsBefore = writes.serverRowsRead;
      final wholeReads = writes.wholeReads;
      final checks = container.read(storedLinkChecksProvider);
      final link = servers.first.rawLink;
      final cache = container.read(storedLinkCacheProvider);
      final firstParse = cache.parse(link);
      var parses = 0;
      cache.onParses = (count) => parses += count;

      await configs.savePings([
        for (final server in servers)
          ServerPing(serverId: server.id, alive: true, delayMs: 25),
      ]);
      await settle();
      expect(
        writes.updatedServerIds,
        unorderedEquals(servers.map((server) => server.id)),
      );
      await configs.toggleServerFavourite(servers.first.id);
      await settle();
      final starred = await configs.loadProviders();
      expect(starred.first, same(original.first));
      expect(
        _group(starred, subscription.providerId).provider,
        same(_group(original, subscription.providerId).provider),
      );
      final after = (
        rowEmissions,
        verdictEmissions,
        supportEmissions,
        previewEmissions,
        vpn.checks,
        vpn.stored,
      );
      expect(after, (
        before.$1 + 2,
        before.$2,
        before.$3 + 1,
        before.$4 + 1,
        before.$5,
        before.$6,
      ));
      expect(writes.wholeReads, wholeReads);
      expect(writes.serverRowsRead - readsBefore, _serverCount + 2);
      expect(groupChoiceEmissions, choicesBefore);
      expect(container.read(storedLinkChecksProvider), same(checks));
      expect(cache.parse(link), same(firstParse));
      expect(parses, 0);

      final rowBefore = _group(starred, subscription.providerId).servers.last;
      final beforeOnePing = writes.serverRowsRead;
      await configs.savePings([
        ServerPing(serverId: servers.first.id, alive: true, delayMs: 24),
      ]);
      final pinged = _group(
        await configs.loadProviders(),
        subscription.providerId,
      );
      expect(writes.serverRowsRead - beforeOnePing, 1);
      expect(pinged.servers.last, same(rowBefore));
      expect(parses, 0);
      await settle();

      writes.updatedServerIds.clear();
      await refresh(parsed.servers);
      await settle();
      expect(writes.updatedServerIds, isEmpty);

      await (database.update(database.subscriptions)
        ..where((row) => row.providerId.equals(subscription.providerId))).write(
        const SubscriptionsCompanion(
          fallbackUrl: Value('https://fallback.example.net/fixture'),
        ),
      );
      await settle();
      expect(vpn.stored, before.$6 + 1);
      await vpn.storedRecordsReady;
      expect(
        vpn.recordRedactor.text('dial fallback.example.net').value,
        isNot(contains('fallback.example.net')),
      );

      const revisedNames = {1: 'Renamed-one', 4: 'Renamed-four'};
      final revised = parseConfigBlob(
        [
          for (var index = 0; index < _serverCount; index++)
            _link(index, name: revisedNames[index]),
        ].join('\n'),
      );
      await refresh(revised.servers);
      await settle();
      expect(
        writes.updatedServerIds,
        unorderedEquals(revisedNames.keys.map((index) => servers[index].id)),
      );
      final refreshed = (await configs.loadProvider(subscription.providerId))!;
      expect(refreshed.servers, hasLength(_serverCount));
      for (final MapEntry(key: index, value: name) in revisedNames.entries) {
        expect(refreshed.servers[index].id, servers[index].id);
        expect(refreshed.servers[index].name, name);
      }

      await refresh(revised.servers.skip(1).toList());
      await settle();
      expect(cache.parse(link), isNot(same(firstParse)));

      expect(container.read(serverGroupChoicesProvider).first.isOwn, isTrue);
      valueOf(
        await configs.renameProvider(
          await configs.manualProviderId(),
          'Renamed manual group',
        ),
      );
      await settle();
      expect(
        container.read(serverGroupChoicesProvider).first.provider.name,
        'Renamed manual group',
      );
    },
  );

  test(
    'a ping save leaves the rule screens alone when Auto’s pool is within the cap',
    () async {
      final database = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(database.close);
      final container = makeContainer(
        database,
        overrides: [vpnServiceProvider.overrideWithValue(FakeVpnService())],
      );
      final configs = container.read(configRepositoryProvider);
      const selection = SelectedAllProviders();
      await container.read(settingsRepositoryProvider).setSelection(selection);
      final subscription = valueOf(
        await container
            .read(subscriptionRepositoryProvider)
            .createSubscription('https://small.example.com/fixture'),
      );
      final parsed = parseConfigBlob(
        List.generate(10, (index) => _link(index)).join('\n'),
      );
      expect(
        await configs.refreshServers(
          subscription.providerId,
          parsed.servers,
          isConnected: (_) => false,
        ),
        isA<Ok>(),
      );

      Future<void> settle() async {
        await pumpEventQueue();
        await container.pump();
      }

      container.listen(configGroupsProvider, (_, _) {});
      await settle();
      expect(container.read(configGroupsProvider).value, isNotNull);
      container.listen(linkVerdictsProvider, (_, _) {});
      var supportEmissions = 0;
      var previewEmissions = 0;
      container.listen(ruleSupportProvider, (_, _) => supportEmissions++);
      container.listen(
        whatAppliesPlanProvider(selection),
        (_, _) => previewEmissions++,
      );
      await container.read(linkVerdictsProvider.future);
      await settle();
      supportEmissions = 0;
      previewEmissions = 0;
      final servers =
          (await configs.loadProvider(subscription.providerId))!.servers;

      await configs.savePings([
        for (final server in servers)
          ServerPing(serverId: server.id, alive: true, delayMs: 25),
      ]);
      await settle();

      expect(supportEmissions, 0);
      expect(previewEmissions, 0);
    },
  );

  test(
    'the rule screens and the connect keep the same servers after a ping',
    () async {
      final database = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(database.close);
      final container = makeContainer(
        database,
        overrides: [vpnServiceProvider.overrideWithValue(FakeVpnService())],
      );
      final subscriptions = container.read(subscriptionRepositoryProvider);
      final configs = container.read(configRepositoryProvider);
      const selection = SelectedAllProviders();
      await container.read(settingsRepositoryProvider).setSelection(selection);
      final slower = valueOf(
        await subscriptions.createSubscription('https://a.example.com/fixture'),
      );
      final faster = valueOf(
        await subscriptions.createSubscription('https://b.example.com/fixture'),
      );

      Future<void> refresh(int providerId, int count, String host) async {
        final parsed = parseConfigBlob(
          List.generate(
            count,
            (index) => 'vless://uuid@$host-$index.example.com:443#n$index',
          ).join('\n'),
        );
        expect(
          await configs.refreshServers(
            providerId,
            parsed.servers,
            isConnected: (_) => false,
          ),
          isA<Ok>(),
        );
      }

      await refresh(slower.providerId, 50, 'slow');
      await refresh(faster.providerId, 5, 'fast');

      Future<void> settle() async {
        await pumpEventQueue();
        await container.pump();
      }

      container.listen(configGroupsProvider, (_, _) {});
      await settle();
      expect(container.read(configGroupsProvider).value, isNotNull);
      final loaded = await configs.loadProviders();
      final slowServers =
          loaded
              .singleWhere((group) => group.provider.id == slower.providerId)
              .servers;
      final fastServers =
          loaded
              .singleWhere((group) => group.provider.id == faster.providerId)
              .servers;
      // The rule screens are already watching. A ping save has to change the
      // pool they hold, not only the next read from the database.
      container.listen(storedPoolSourcesProvider(favourites: false), (_, _) {});
      await settle();
      expect(
        await configs.savePings([
          for (final server in slowServers)
            ServerPing(serverId: server.id, alive: true, delayMs: 100),
          for (final server in fastServers)
            ServerPing(serverId: server.id, alive: true, delayMs: 10),
        ]),
        isA<Ok>(),
      );
      await settle();

      final preferences =
          await container.read(settingsRepositoryProvider).read();
      ConnectPool poolOf(List<ProviderWithServers> groups) =>
          sessionPoolFor(
            selection,
            groups,
            available: const {VpnEngine.xray},
            mode: preferences.engineMode,
            verdicts: LinkVerdicts.empty,
            globalFingerprint: preferences.tlsFingerprint,
            parse: container.read(storedLinkCacheProvider).parse,
          )!;
      final screens = poolOf(
        container.read(storedPoolSourcesProvider(favourites: false))!.groups,
      );
      final connect = poolOf(await configs.loadProviders());

      expect(connect.serverIds, [
        ...slowServers.take(45).map((server) => server.id),
        ...fastServers.map((server) => server.id),
      ]);
      expect(screens.serverIds, connect.serverIds);
    },
  );
}

ConfigRepository _configsFor(AppDatabase database) => ConfigRepository(
  database,
  StoredCarriedServers(SettingsRepository(database)),
);

AppDatabase _interceptedDatabase(_Writes writes, {File? file}) {
  final database = AppDatabase(
    DatabaseConnection(
      (file == null ? NativeDatabase.memory() : NativeDatabase(file))
          .interceptWith(writes),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(database.close);
  return database;
}

List<ParsedServer> _parsedServers(int count) =>
    parseConfigBlob(List.generate(count, _link).join('\n')).servers;

ProviderWithServers _group(List<ProviderWithServers> groups, int providerId) =>
    groups.singleWhere((group) => group.provider.id == providerId);

String _users(int count, String user) => [
  for (var i = 0; i < count; i++) '$user@node-$i.example.com:443#Node-$i',
].join('\n');

void _snapshotTests() {
  group('committed config snapshots', () {
    test('an unnamed write reads the whole store', () async {
      final writes = _Writes();
      final database = _interceptedDatabase(writes);
      final configs = _configsFor(database);
      final saved = (await configs.addConfigs(_link(0))).added.single;
      final previous = await configs.loadProviders();
      writes.wholeReads = 0;

      await (database.update(database.servers)..where(
        (row) => row.id.equals(saved.id),
      )).write(const ServersCompanion(name: Value('Changed directly')));

      final next = await configs.loadProviders();
      expect(writes.wholeReads, 1);
      expect(
        _group(next, saved.providerId).servers.single.name,
        'Changed directly',
      );
      expect(
        _group(next, saved.providerId).provider,
        same(_group(previous, saved.providerId).provider),
      );
    });

    test('an unnamed write beside a named one in a transaction is read whole, '
        'the named write inside a nested transaction included', () async {
      final writes = _Writes();
      final database = _interceptedDatabase(writes);
      final configs = _configsFor(database);
      final added =
          (await configs.addConfigs([_link(0), _link(1)].join('\n'))).added;
      await configs.loadProviders();
      writes.wholeReads = 0;

      await database.transaction(() async {
        valueOf(await configs.toggleServerFavourite(added.first.id));
        await (database.update(database.servers)..where(
          (row) => row.id.equals(added.last.id),
        )).write(const ServersCompanion(name: Value('Changed directly')));
      });

      final rows =
          _group(await configs.loadProviders(), added.first.providerId).servers;
      expect(writes.wholeReads, 1);
      expect(rows.first.favourite, isTrue);
      expect(rows.last.name, 'Changed directly');
    });

    test('a named write and an unnamed one on the same rows of one '
        'transaction are both read', () async {
      final writes = _Writes();
      final database = _interceptedDatabase(writes);
      final configs = _configsFor(database);
      final added =
          (await configs.addConfigs([_link(0), _link(1)].join('\n'))).added;
      await configs.loadProviders();
      Future<void> rename(int id, String name) =>
          (database.update(database.servers)..where(
            (row) => row.id.equals(id),
          )).write(ServersCompanion(name: Value(name)));

      for (final namedFirst in [true, false]) {
        writes.wholeReads = 0;
        final named = added.first.id;
        final unnamed = added.last.id;
        await database.transaction(() async {
          Future<void> namedWrite() => database.writeConfigRows(
            ConfigRowsChanged(serverIds: [named]),
            () => rename(named, 'named $namedFirst'),
          );
          if (namedFirst) await namedWrite();
          await rename(unnamed, 'unnamed $namedFirst');
          if (!namedFirst) await namedWrite();
        });

        final rows =
            _group(
              await configs.loadProviders(),
              added.first.providerId,
            ).servers;
        expect(rows.map((row) => row.name), [
          'named $namedFirst',
          'unnamed $namedFirst',
        ]);
        expect(writes.wholeReads, 1);
      }
    });

    test('a read that failed is followed by the read that mends it', () async {
      final writes = _Writes();
      final database = _interceptedDatabase(writes);
      final configs = _configsFor(database);
      final saved = (await configs.addConfigs(_link(0))).added.single;
      final seen = <Object>[];
      final listener = configs.watchProviders().listen(
        (groups) => seen.add(_group(groups, saved.providerId)),
        onError: seen.add,
      );
      addTearDown(listener.cancel);
      await pumpEventQueue();

      writes.afterWholeRead = () async {
        writes.afterWholeRead = null;
        throw StateError('fixture read refused');
      };
      database.markTablesUpdated(database.allTables);
      await pumpEventQueue();
      database.markTablesUpdated(database.allTables);
      await pumpEventQueue();

      expect(seen.map((event) => event.runtimeType), [
        ProviderWithServers,
        isNot(ProviderWithServers),
        ProviderWithServers,
      ]);
    });

    test('a change told while a read fails is read next', () async {
      final writes = _Writes();
      final database = _interceptedDatabase(writes);
      final configs = _configsFor(database);
      final saved = (await configs.addConfigs(_link(0))).added.single;
      final seen = <Object>[];
      final listener = configs.watchProviders().listen(
        (groups) => seen.add(_group(groups, saved.providerId)),
        onError: seen.add,
      );
      addTearDown(listener.cancel);
      await pumpEventQueue();

      writes.afterWholeRead = () async {
        writes.afterWholeRead = null;
        Zone.root.run(() => database.markTablesUpdated({database.servers}));
        throw StateError('fixture read refused');
      };
      database.markTablesUpdated(database.allTables);
      await pumpEventQueue();

      expect(seen.map((event) => event.runtimeType), [
        ProviderWithServers,
        isNot(ProviderWithServers),
        ProviderWithServers,
      ]);
    });

    test('a store that keeps refusing reads is asked once more for a change, '
        'not without end', () async {
      final writes = _Writes();
      final database = _interceptedDatabase(writes);
      final configs = _configsFor(database);
      final saved = (await configs.addConfigs(_link(0))).added.single;
      final seen = <Object>[];
      final listener = configs.watchProviders().listen(
        (groups) => seen.add(_group(groups, saved.providerId)),
        onError: seen.add,
      );
      addTearDown(listener.cancel);
      await pumpEventQueue();

      final readsBefore = writes.dataVersionReads;
      writes.refusesDataVersion = true;
      database.markTablesUpdated({database.servers});
      await pumpEventQueue(times: 200);
      expect(writes.dataVersionReads - readsBefore, lessThanOrEqualTo(2));

      writes.refusesDataVersion = false;
      database.markTablesUpdated({database.servers});
      await pumpEventQueue();
      expect(seen.last, isA<ProviderWithServers>());
    });

    test(
      'a watch paused over a change and a failed read hears them in order',
      () async {
        final writes = _Writes();
        final database = _interceptedDatabase(writes);
        final configs = _configsFor(database);
        final saved = (await configs.addConfigs(_link(0))).added.single;
        final seen = <Object>[];
        final listener = configs.watchProviders().listen(
          (groups) => seen.add(_group(groups, saved.providerId)),
          onError: seen.add,
        );
        addTearDown(listener.cancel);
        await pumpEventQueue();

        listener.pause();
        valueOf(await configs.toggleServerFavourite(saved.id));
        await pumpEventQueue();
        writes.refusesDataVersion = true;
        database.markTablesUpdated({database.servers});
        await pumpEventQueue();
        listener.resume();
        await pumpEventQueue();

        expect(seen.take(3).map((event) => event.runtimeType), [
          ProviderWithServers,
          ProviderWithServers,
          isNot(ProviderWithServers),
        ]);
      },
    );

    test('a paused watch gets the latest list once it resumes', () async {
      final database = _interceptedDatabase(_Writes());
      final configs = _configsFor(database);
      final saved = (await configs.addConfigs(_link(0))).added.single;
      final seen = <bool>[];
      final listener = configs.watchProviders().listen(
        (groups) =>
            seen.add(_group(groups, saved.providerId).servers.single.favourite),
      );
      addTearDown(listener.cancel);
      await pumpEventQueue();

      listener.pause();
      for (var star = 0; star < 3; star++) {
        valueOf(await configs.toggleServerFavourite(saved.id));
        await pumpEventQueue();
      }
      expect(seen, [false]);
      listener.resume();
      await pumpEventQueue();

      expect(seen, [false, true]);
    });

    test('a store that changes while a worker parses keeps what it parsed, '
        'and asks only for the new links', () async {
      final database = _interceptedDatabase(_Writes());
      final configs = _configsFor(database);
      final providerId =
          valueOf(
            await SubscriptionRepository(
              database,
            ).createSubscription('https://parsed.example.invalid/feed'),
          ).providerId;
      Future<void> refresh(Set<int> renamed) async => valueOf(
        await configs.refreshServers(
          providerId,
          parseConfigBlob(
            [
              for (var index = 0; index < _serverCount; index++)
                _link(index, name: renamed.contains(index) ? 'New' : null),
            ].join('\n'),
          ).servers,
          isConnected: (_) => false,
        ),
      );
      await refresh({});
      final cache = StoredLinkCache();
      var parses = 0;
      cache.onParses = (count) => parses += count;

      cache.retain(StoredLinks(await configs.loadProviders()));
      await refresh({1, 2});
      cache.retain(StoredLinks(await configs.loadProviders()));
      await cache.ready;
      final links = [
        for (final group in await configs.loadProviders())
          for (final server in group.servers) server.rawLink,
      ];
      for (final link in links) {
        cache.parse(link);
      }

      expect(links, hasLength(_serverCount));
      expect(parses, _serverCount + 2);
    });

    test('overlapping writes keep both changes', () async {
      final writes = _Writes();
      final database = _interceptedDatabase(writes);
      final configs = _configsFor(database);
      final added =
          (await configs.addConfigs([_link(0), _link(1)].join('\n'))).added;
      await configs.loadProviders();
      final inBatch = Completer<void>();
      final resume = Completer<void>();
      writes.afterBatch = (_) async {
        inBatch.complete();
        await resume.future;
      };
      final ping = configs.savePings([
        ServerPing(serverId: added.first.id, alive: true, delayMs: 28),
      ]);
      await inBatch.future;
      final star = configs.toggleServerFavourite(added.last.id);
      resume.complete();
      valueOf(await ping);
      expect(valueOf(await star), isTrue);

      final rows =
          _group(await configs.loadProviders(), added.first.providerId).servers;
      expect(rows.first.lastPingMs, 28);
      expect(rows.last.favourite, isTrue);
      expect(configs.shownPingWrite, configs.pingWrites);
    });

    test(
      'a write queued during the full read reaches the watch and load',
      () async {
        final writes = _Writes();
        final database = _interceptedDatabase(writes);
        final configs = _configsFor(database);
        final saved = (await configs.addConfigs(_link(0))).added.single;
        final sleeping = Completer<void>();
        final resume = Completer<void>();
        writes.afterWholeRead = () async {
          writes.afterWholeRead = null;
          sleeping.complete();
          await resume.future;
        };
        final publications = <bool>[];
        final listener = configs.watchProviders().listen(
          (groups) => publications.add(
            _group(groups, saved.providerId).servers.single.favourite,
          ),
        );
        addTearDown(listener.cancel);
        await sleeping.future;
        final write = configs.toggleServerFavourite(saved.id);
        resume.complete();
        expect(valueOf(await write), isTrue);
        final latest = _group(await configs.loadProviders(), saved.providerId);
        expect(latest.servers.single.favourite, isTrue);
        await pumpEventQueue();
        expect(publications.last, isTrue);
        expect(publications.skipWhile((value) => !value), everyElement(isTrue));
      },
    );

    test(
      'a second connection commit is read by the next load, told or not',
      () async {
        final directory = Directory.systemTemp.createTempSync(
          'glitch_snapshot_',
        );
        addTearDown(() => directory.deleteSync(recursive: true));
        final file = File.fromUri(directory.uri.resolve('configs.db'));
        final writes = _Writes();
        final database = _interceptedDatabase(writes, file: file);
        addTearDown(database.close);
        final configs = _configsFor(database);
        final saved = (await configs.addConfigs(_link(0))).added.single;
        final published = <bool>[];
        final listener = configs.watchProviders().listen(
          (groups) => published.add(
            _group(groups, saved.providerId).servers.single.favourite,
          ),
        );
        addTearDown(listener.cancel);
        await configs.loadProviders();
        final second = _interceptedDatabase(_Writes(), file: file);
        addTearDown(second.close);
        expect(
          valueOf(await _configsFor(second).toggleServerFavourite(saved.id)),
          isTrue,
        );

        writes.wholeReads = 0;
        expect(
          _group(
            await configs.loadProviders(),
            saved.providerId,
          ).servers.single.favourite,
          isTrue,
        );
        await pumpEventQueue();
        expect(published, [false, true]);
        expect(writes.wholeReads, 1);

        await configs.loadProviders();
        expect(writes.wholeReads, 1);
      },
    );

    test('a second connection that rotates every link reaches a new watch, '
        'an add and a refresh with the same answer', () async {
      final directory = Directory.systemTemp.createTempSync('glitch_snapshot_');
      addTearDown(() => directory.deleteSync(recursive: true));
      final file = File.fromUri(directory.uri.resolve('configs.db'));
      final database = _interceptedDatabase(_Writes(), file: file);
      addTearDown(database.close);
      final configs = _configsFor(database);
      final providerId =
          valueOf(
            await SubscriptionRepository(
              database,
            ).createSubscription('https://rotated.example.invalid/feed'),
          ).providerId;
      Future<void> refresh(AppDatabase on, String user) async => valueOf(
        await _configsFor(on).refreshServers(
          providerId,
          parseConfigBlob(_users(5, user)).servers,
          isConnected: (_) => false,
        ),
      );
      Future<Set<String>> users(
        Future<List<ProviderWithServers>> groups,
      ) async => {
        for (final group in await groups)
          for (final server in group.servers) server.rawLink.split('@').first,
      };
      await refresh(database, 'vless://old');
      expect(await users(configs.loadProviders()), {'vless://old'});

      final second = _interceptedDatabase(_Writes(), file: file);
      addTearDown(second.close);
      await refresh(second, 'vless://new');
      expect(await users(configs.loadProviders()), {'vless://new'});

      await refresh(second, 'vless://newer');
      await refresh(database, 'vless://newer');
      expect(await users(configs.loadProviders()), {'vless://newer'});

      await refresh(second, 'vless://latest');
      await configs.addConfigs('vless://own@own.example.com:443#Own');
      expect(await users(configs.loadProviders()), {
        'vless://latest',
        'vless://own',
      });

      await refresh(second, 'vless://last');
      expect(await users(configs.watchProviders().first), {
        'vless://last',
        'vless://own',
      });
    });

    test(
      'a load made while a large refresh is written answers after it',
      () async {
        final writes = _Writes();
        final database = _interceptedDatabase(writes);
        final configs = _configsFor(database);
        final providerId =
            valueOf(
              await SubscriptionRepository(
                database,
              ).createSubscription('https://refreshing.example.invalid/feed'),
            ).providerId;
        valueOf(
          await configs.refreshServers(
            providerId,
            parseConfigBlob(_users(600, 'vless://old')).servers,
            isConnected: (_) => false,
          ),
        );
        await configs.loadProviders();
        final inTransaction = Completer<void>();
        final resume = Completer<void>();
        writes.afterBegin = () async {
          writes.afterBegin = null;
          inTransaction.complete();
          await resume.future;
        };
        final refresh = configs.refreshServers(
          providerId,
          parseConfigBlob(_users(600, 'vless://new')).servers,
          isConnected: (_) => false,
        );
        await inTransaction.future;
        final load = configs.loadProviders();
        var answered = false;
        unawaited(load.then((_) => answered = true));
        await pumpEventQueue();
        expect(answered, isFalse);

        resume.complete();
        valueOf(await refresh);
        final servers = _group(await load, providerId).servers;
        expect(servers, hasLength(600));
        expect(
          servers.map((server) => server.rawLink.split('@').first).toSet(),
          {'vless://new'},
        );
      },
    );

    test(
      'failure in a later add portion rolls back the earlier rows',
      () async {
        final writes = _Writes();
        final database = _interceptedDatabase(writes);
        final configs = _configsFor(database);
        final subscription = valueOf(
          await SubscriptionRepository(
            database,
          ).createSubscription('https://failed.example.invalid/feed'),
        );
        final before = await configs.loadProviders();
        final nextBatch = writes.batches + 1;
        writes.afterBatch = (batch) async {
          if (batch == nextBatch + 1) throw StateError('fixture batch refused');
        };
        final result = await configs.refreshServers(
          subscription.providerId,
          _parsedServers(600),
          isConnected: (_) => false,
        );
        expect(result, isA<Err>());
        expect(await configs.loadProviders(), same(before));
        expect(await database.select(database.servers).get(), isEmpty);
        expect(
          await SubscriptionRepository(database).read(subscription.providerId),
          isNotNull,
        );
      },
    );

    test('an add and a refresh of thousands find their rows by id', () async {
      final writes = _Writes();
      final database = _interceptedDatabase(writes);
      final configs = _configsFor(database);
      final providerId =
          valueOf(
            await SubscriptionRepository(
              database,
            ).createSubscription('https://large.example.invalid/feed'),
          ).providerId;
      final listener = configs.watchProviders().listen((_) {});
      addTearDown(listener.cancel);
      for (final count in [2600, 2500]) {
        valueOf(
          await configs.refreshServers(
            providerId,
            _parsedServers(count),
            isConnected: (_) => false,
          ),
        );
        await pumpEventQueue();
      }

      expect(writes.partialReads, isNotEmpty);
      for (final MapEntry(key: statement, value: arguments)
          in writes.partialReads.entries.toList()) {
        final plan =
            await database
                .customSelect(
                  'EXPLAIN QUERY PLAN $statement',
                  variables: [
                    for (final argument in arguments) Variable(argument),
                  ],
                )
                .get();
        // The provider's index would be walked whole for every portion.
        expect(
          plan.map((step) => step.read<String>('detail')),
          contains(contains('INTEGER PRIMARY KEY')),
          reason: statement,
        );
      }
    });

    test('a watch never sees half an add', () async {
      final writes = _Writes();
      final database = _interceptedDatabase(writes);
      final configs = _configsFor(database);
      final subscription = valueOf(
        await SubscriptionRepository(
          database,
        ).createSubscription('https://atomic.example.invalid/feed'),
      );
      final before = await configs.loadProviders();
      final counts = <int>[];
      final listener = configs.watchProviders().listen(
        (groups) =>
            counts.add(_group(groups, subscription.providerId).servers.length),
      );
      addTearDown(listener.cancel);
      await pumpEventQueue();
      final inBatch = Completer<void>();
      final resume = Completer<void>();
      writes.afterBatch = (_) async {
        if (inBatch.isCompleted) return;
        inBatch.complete();
        await resume.future;
      };
      final adding = configs.refreshServers(
        subscription.providerId,
        _parsedServers(600),
        isConnected: (_) => false,
      );
      await inBatch.future;
      try {
        await pumpEventQueue();
        expect(counts, [0]);
        expect(writes.serverRowsRead, 0);
      } finally {
        resume.complete();
      }
      valueOf(await adding);

      final rows = await configs.loadProviders();
      await pumpEventQueue();
      expect(counts, [0, 600]);
      expect(_group(rows, subscription.providerId).servers, hasLength(600));
      expect(rows.first, same(before.first));
      expect(writes.serverRowsRead, 600);
    });

    test(
      'removal and undo keep the untouched rows and provider lists',
      () async {
        final writes = _Writes();
        final database = _interceptedDatabase(writes);
        final configs = _configsFor(database);
        final subscription = valueOf(
          await SubscriptionRepository(
            database,
          ).createSubscription('https://untouched.example.invalid/feed'),
        );
        final added =
            (await configs.addConfigs([_link(1), _link(2)].join('\n'))).added;
        final previous = await configs.loadProviders();
        final target = added.first;
        final before = _group(previous, target.providerId);
        final untouched = _group(previous, subscription.providerId);
        writes.serverRowsRead = 0;
        writes.wholeReads = 0;
        final removed = valueOf(await configs.deleteServer(target.id));
        final afterDelete = await configs.loadProviders();
        expect(writes.serverRowsRead, 1);
        expect(writes.wholeReads, 0);
        expect(
          _group(afterDelete, target.providerId).servers.single,
          same(before.servers.last),
        );
        expect(_group(afterDelete, subscription.providerId), same(untouched));

        valueOf(await configs.restoreServer(removed));
        final afterUndo = await configs.loadProviders();
        final restored = _group(afterUndo, target.providerId);
        expect(restored.provider, same(before.provider));
        expect(restored.servers.first, before.servers.first);
        expect(restored.servers.last, same(before.servers.last));
        expect(_group(afterUndo, subscription.providerId), same(untouched));
      },
    );
  });
}
