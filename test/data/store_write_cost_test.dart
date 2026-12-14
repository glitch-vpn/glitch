// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch/features/home/application/auto_left_out.dart';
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
  int joins = 0;

  void _recordUpdate(String statement, List<Object?> arguments) {
    if (statement.startsWith('UPDATE "servers"')) {
      updatedServerIds.add(arguments.last as int);
    }
  }

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    _recordUpdate(statement, args);
    return super.runUpdate(executor, statement, args);
  }

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) {
    for (final arguments in statements.arguments) {
      _recordUpdate(
        statements.statements[arguments.statementIndex],
        arguments.arguments,
      );
    }
    return super.runBatched(executor, statements);
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (statement.contains('LEFT OUTER JOIN "servers"')) joins++;
    return super.runSelect(executor, statement, args);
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
      var leftOutEmissions = 0;
      var supportEmissions = 0;
      var previewEmissions = 0;
      var groupChoiceEmissions = 0;
      container.listen(configGroupsProvider, (_, _) => rowEmissions++);
      container.listen(linkVerdictsProvider, (_, _) => verdictEmissions++);
      container.listen(
        leftOutServerIdsProvider(selection),
        (_, _) => leftOutEmissions++,
      );
      container.listen(autoLeftOutProvider, (_, _) {});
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
      final servers =
          (await configs.loadProviders())
              .singleWhere(
                (group) => group.provider.id == subscription.providerId,
              )
              .servers;
      final before = (
        rowEmissions,
        verdictEmissions,
        leftOutEmissions,
        supportEmissions,
        previewEmissions,
        vpn.checks,
        vpn.stored,
      );
      final joinsBefore = writes.joins;
      final checks = container.read(storedLinkChecksProvider);
      final leftOut = container.read(leftOutServerIdsProvider(selection));
      final link = servers.first.rawLink;
      final cache = container.read(storedLinkCacheProvider);
      final firstParse = cache.parse(link);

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
      final after = (
        rowEmissions,
        verdictEmissions,
        leftOutEmissions,
        supportEmissions,
        previewEmissions,
        vpn.checks,
        vpn.stored,
      );
      final writeJoins = writes.joins - joinsBefore;
      expect(after, (
        before.$1 + 2,
        before.$2,
        // The cap ranks by ping, so this projection rebuilds on the ping. The
        // ids left out do not change. The star is not part of the comparison.
        before.$3 + 1,
        before.$4 + 1,
        before.$5 + 1,
        before.$6,
        before.$7,
      ));
      expect(writeJoins, 2);
      expect(groupChoiceEmissions, choicesBefore);
      expect(container.read(storedLinkChecksProvider), same(checks));
      expect(container.read(leftOutServerIdsProvider(selection)), leftOut);
      expect(container.read(autoLeftOutProvider).servers.first.lastPingMs, 25);
      expect(cache.parse(link), same(firstParse));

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
      expect(vpn.stored, before.$7 + 1);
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
