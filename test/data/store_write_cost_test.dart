// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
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
        before.$3,
        before.$4,
        before.$5,
        before.$6,
        before.$7,
      ));
      expect(writeJoins, 2);
      expect(groupChoiceEmissions, choicesBefore);
      expect(container.read(storedLinkChecksProvider), same(checks));
      expect(
        container.read(leftOutServerIdsProvider(selection)),
        same(leftOut),
      );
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
}
