// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/payload_limit.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../support/console.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/gated_settings.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';

const _vless = 'vless://uuid@one.example.com:443?type=xhttp#One';
const _trojan = 'trojan://pass@two.example.com:443#Two';
const _third = 'vless://uuid@three.example.com:443#Three';

const _deviceConfig = '''
[Interface]
PrivateKey = made-up-key
Address = 10.8.0.2/32

[Peer]
PublicKey = made-up-peer
Endpoint = 192.0.2.24:51820

[Device]
Jc = 4
''';

void main() {
  late AppDatabase db;
  late FakeVpnService vpn;
  late ActiveConnection active;
  late ConfigRepository repository;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
    active = ActiveConnection(vpn, SettingsRepository(db));
    repository = ConfigRepository(db, active);
  });

  tearDown(() => db.close());

  test('a saved Trojan server keeps its declared transport', () async {
    await repository.addConfigs(_trojan.replaceFirst('#', '?type=ws#'));

    final saved = await db.select(db.servers).getSingle();
    expect(saved.protocol, ServerProtocol.trojan);
    expect(saved.transport, 'ws');
  });

  test(
    'a named config file keeps its name and original text when stored',
    () async {
      const config =
          '[Interface]\r\nAddress = 10.8.0.2/32\r\n'
          '[Peer]\r\nEndpoint = 198.51.100.24:51820\r\n';
      await repository.addConfigs(config, wireguardConfigName: 'Home router');

      final saved = await db.select(db.servers).getSingle();
      expect(saved.name, 'Home router');
      expect(saved.rawLink, config);
    },
  );

  Future<int> insertSubscriptionProvider() => db
      .into(db.providers)
      .insert(
        ProvidersCompanion.insert(
          name: 'Remote',
          kind: ProviderKind.subscription,
        ),
      );

  Future<SavedServer> delete(int serverId) async =>
      valueOf(await repository.deleteServer(serverId));

  group('markSelectionUsed', () {
    // The store keeps whole seconds, so a stamp is held to the second it
    // was written in.
    late DateTime pickedAt;
    setUp(() => pickedAt = DateTime.now());

    Future<DateTime?> lastUsedOf(int providerId) async =>
        (await (db.select(db.providers)
              ..where((p) => p.id.equals(providerId))).getSingle())
            .lastUsedAt;

    Matcher stampedNearPick() => isA<DateTime>().having(
      (stamp) => stamp.difference(pickedAt).inSeconds.abs(),
      'seconds from the pick',
      lessThanOrEqualTo(1),
    );

    test('stamps the group a picked server belongs to', () async {
      final added = await repository.addConfigs(_vless);

      expect(
        await repository.markSelectionUsed(
          SelectedServer(added.added.single.id),
        ),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(
        await lastUsedOf(await repository.manualProviderId()),
        stampedNearPick(),
      );
    });

    test('stamps the group a picked balancer names', () async {
      await repository.addConfigs(_vless);
      final providerId = await repository.manualProviderId();

      await repository.markSelectionUsed(
        SelectedBalancer.ofProvider(providerId),
      );

      expect(await lastUsedOf(providerId), stampedNearPick());
    });

    test('reports nothing for a server that is gone', () async {
      expect(
        await repository.markSelectionUsed(const SelectedServer(404)),
        isA<Ok<void, RepositoryFailure>>(),
      );
    });

    group('on a store that refuses the write', () {
      final printed = silenceDebugPrint();

      test('reports an unwritable store and logs no statement', () async {
        await db.customStatement('DROP TABLE servers');

        expect(
          failureOf(
            await repository.markSelectionUsed(const SelectedServer(1)),
          ),
          isA<StoreUnavailable>().having(
            (failure) => failure.failure,
            'failure',
            isA<StoreUnwritable>(),
          ),
        );
        final console = printed.join();
        expect(console, contains('local store unavailable'));
        expect(console, contains('no such table: servers'));
        expect(console, isNot(contains('SELECT')));
        expect(console, isNot(contains('FROM')));
      });
    });
  });

  group('addConfigs', () {
    test('refuses a payload over the limit and stores nothing', () async {
      final result = await repository.addConfigs(
        '$_vless\n${' ' * maximumPayloadBytes}',
      );

      expect(result.added, isEmpty);
      expect(result.rejected, hasLength(1));
      expect(await db.select(db.servers).get(), isEmpty);
    });

    test('stores parsed servers in the manual group by default', () async {
      final result = await repository.addConfigs('$_vless\n$_trojan');

      expect(result.added, hasLength(2));
      expect(result.rejected, isEmpty);
      expect(result.duplicates, 0);

      final manualId = await repository.manualProviderId();
      expect(result.added.every((s) => s.providerId == manualId), isTrue);
      expect(result.added.first.protocol, ServerProtocol.vless);
      expect(result.added.first.transport, 'xhttp');
    });

    test('keeps good entries and reports the bad one', () async {
      final result = await repository.addConfigs(
        '$_vless\nssr://unsupported\n$_trojan',
      );

      expect(result.added, hasLength(2));
      expect(result.rejected, hasLength(1));
      expect(result.rejected.single, isA<UnsupportedScheme>());
    });

    test(
      'reports failures without storing anything when all entries fail',
      () async {
        final result = await repository.addConfigs('nonsense\nssr://x');

        expect(result.added, isEmpty);
        expect(result.rejected, hasLength(2));
        expect(await db.select(db.servers).get(), isEmpty);
      },
    );

    test('skips links already present in the group', () async {
      await repository.addConfigs(_vless);
      final result = await repository.addConfigs('$_vless\n$_trojan');

      expect(result.added, hasLength(1));
      expect(result.duplicates, 1);
      expect(await db.select(db.servers).get(), hasLength(2));
    });

    test('knows a config with [Device] copied out and pasted back', () async {
      final added = (await repository.addConfigs(_deviceConfig)).added.single;
      for (final pasted in [added.rawLink, _deviceConfig]) {
        final again = await repository.addConfigs(pasted);
        expect(again.added, isEmpty);
        expect(again.duplicates, 1);
      }
    });

    test('appends rather than reordering existing servers', () async {
      await repository.addConfigs(_vless);
      final second = await repository.addConfigs(_trojan);

      expect(second.added.single.sortIndex, 1);
    });
  });

  group("replacing a server's config", () {
    const sameEndpoint =
        'vless://uuid@one.example.com:443?type=tcp#🇩🇪 Berlin';
    const movedEndpoint = 'vless://uuid@192.0.2.10:8443?type=xhttp#One';
    const wireguardConfig =
        '[Interface]\nPrivateKey = made-up-key\n'
        'Address = 10.8.0.2/32\n'
        '[Peer]\nPublicKey = made-up-peer\n'
        'Endpoint = 192.0.2.24:51820\n';
    const amneziaConfig =
        '[Interface]\nPrivateKey = made-up-key\n'
        'Jc = 4\n'
        'Address = 10.8.0.2/32\n'
        '[Peer]\nPublicKey = made-up-peer\n'
        'Endpoint = [2001:db8::20]:51820\n';

    Future<SavedServer> stored(int id) =>
        (db.select(db.servers)..where((row) => row.id.equals(id))).getSingle();

    Future<SavedServer> addedServer() async {
      await repository.addConfigs(_trojan);
      return (await repository.addConfigs(_vless)).added.single;
    }

    Future<ServerConfigReplaced> replace(
      int id,
      String text, {
      String? wireguardConfigName,
    }) async {
      final outcome = valueOf(
        await repository.replaceServerConfig(
          id,
          text,
          wireguardConfigName: wireguardConfigName,
        ),
      );
      return switch (outcome) {
        ServerConfigReplaced() => outcome,
        _ => fail('expected the config to replace the row'),
      };
    }

    test('keeps an edit of a key that came in [Device]', () async {
      final added = (await repository.addConfigs(_deviceConfig)).added.single;
      expect('Jc = 4'.allMatches(added.rawLink), hasLength(1));

      final edited = added.rawLink.replaceFirst('Jc = 4', 'Jc = 9');
      await replace(added.id, edited);
      expect((await stored(added.id)).rawLink, edited);
    });

    test(
      'keeps the name, place, Favourites mark and ping when the endpoint stays',
      () async {
        final added = await addedServer();
        valueOf(await repository.renameServer(added.id, 'Mine'));
        valueOf(await repository.toggleServerFavourite(added.id));
        valueOf(
          await repository.savePings([
            ServerPing(serverId: added.id, alive: true, delayMs: 87),
          ]),
        );
        final before = await stored(added.id);

        final replaced = await replace(added.id, sameEndpoint);
        final after = replaced.server;

        expect(after.id, before.id);
        expect(after.providerId, before.providerId);
        expect(after.name, 'Mine');
        expect(after.sortIndex, before.sortIndex);
        expect(after.sortIndex, 1);
        expect(after.favourite, isTrue);
        expect(after.addedAt, before.addedAt);
        expect(after.lastPingMs, 87);
        expect(after.lastPingAt, before.lastPingAt);
        expect(after.alive, isTrue);
        expect(after.rawLink, sameEndpoint);
        expect(after.protocol, ServerProtocol.vless);
        expect(after.transport, 'tcp');
        expect(after.host, 'one.example.com');
        expect(after.port, 443);
        expect(after.countryCode, 'de');
        expect((await stored(added.id)).name, 'Mine');
        final neighbour =
            await (db.select(db.servers)
              ..where((row) => row.rawLink.equals(_trojan))).getSingle();
        expect(neighbour.name, 'Two');
      },
    );

    test('clears the ping when the host or the port changes', () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      valueOf(
        await repository.savePings([
          ServerPing(serverId: added.id, alive: true, delayMs: 87),
        ]),
      );

      final replaced = await replace(added.id, movedEndpoint);

      expect(replaced.server.host, '192.0.2.10');
      expect(replaced.server.port, 8443);
      expect(replaced.server.lastPingMs, isNull);
      expect(replaced.server.lastPingAt, isNull);
      expect(replaced.server.alive, isNull);
      expect(replaced.server.name, 'One');
    });

    test(
      'keeps a learned country when the new config names none and the host stays',
      () async {
        final added = (await repository.addConfigs(_vless)).added.single;
        valueOf(await repository.learnCountry(added.id, added.rawLink, 'nl'));
        valueOf(
          await repository.savePings([
            ServerPing(serverId: added.id, alive: true, delayMs: 87),
          ]),
        );

        final replaced = await replace(
          added.id,
          'vless://uuid@one.example.com:8443?type=tcp#One',
        );

        expect(replaced.server.host, 'one.example.com');
        expect(replaced.server.port, 8443);
        expect(replaced.server.countryCode, 'nl');
        expect(replaced.server.lastPingMs, isNull);
        expect(replaced.server.name, 'One');
      },
    );

    test(
      'clears a learned country when the host changes and the config names none',
      () async {
        final added = (await repository.addConfigs(_vless)).added.single;
        valueOf(await repository.learnCountry(added.id, added.rawLink, 'nl'));

        final replaced = await replace(added.id, movedEndpoint);

        expect(replaced.server.host, '192.0.2.10');
        expect(replaced.server.countryCode, isNull);
      },
    );

    test('a flag in the new config sets the country', () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      valueOf(await repository.learnCountry(added.id, added.rawLink, 'nl'));

      final replaced = await replace(
        added.id,
        'vless://uuid@192.0.2.10:8443?type=xhttp#🇩🇪 Berlin',
      );

      expect(replaced.server.host, '192.0.2.10');
      expect(replaced.server.countryCode, 'de');
    });

    test("stores a WireGuard file and keeps the user's name", () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      valueOf(await repository.renameServer(added.id, 'Mine'));

      final replaced = await replace(
        added.id,
        wireguardConfig,
        wireguardConfigName: 'Home router',
      );
      final server = replaced.server;

      expect(server.name, 'Mine');
      expect(server.protocol, ServerProtocol.wireguard);
      expect(server.rawLink, wireguardConfig);
      expect(server.host, '192.0.2.24');
      expect(server.port, 51820);
      expect(server.transport, isNull);
    });

    test("stores an AmneziaWG file as that protocol", () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      valueOf(await repository.renameServer(added.id, 'Mine'));

      final replaced = await replace(
        added.id,
        amneziaConfig,
        wireguardConfigName: 'Home router',
      );

      expect(replaced.server.name, 'Mine');
      expect(replaced.server.protocol, ServerProtocol.amneziaWg);
      expect(replaced.server.rawLink, amneziaConfig);
      expect(replaced.server.host, '2001:db8::20');
      expect(replaced.server.port, 51820);
    });

    test('reports text that does not parse and leaves the row', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      final outcome = valueOf(
        await repository.replaceServerConfig(added.id, 'nonsense'),
      );

      expect(outcome, isA<ServerConfigUnreadable>());
      final failures = (outcome as ServerConfigUnreadable).failures;
      expect(failures, hasLength(1));
      expect(failures.single, isA<UnsupportedScheme>());
      expect((await stored(added.id)).rawLink, _vless);
    });

    test('reports a list of servers and leaves the row', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      final outcome = valueOf(
        await repository.replaceServerConfig(added.id, '$_vless\n$_trojan'),
      );

      expect(outcome, isA<ServerConfigSeveral>());
      expect((outcome as ServerConfigSeveral).count, 2);
      expect((await stored(added.id)).rawLink, _vless);
    });

    test('reports a list even when a line failed', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      final outcome = valueOf(
        await repository.replaceServerConfig(
          added.id,
          '$_vless\n$_trojan\nnonsense',
        ),
      );

      expect((outcome as ServerConfigSeveral).count, 2);
      expect((await stored(added.id)).rawLink, _vless);
    });

    test('reports one server beside a failed line as unreadable', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      final outcome = valueOf(
        await repository.replaceServerConfig(added.id, '$_trojan\nnonsense'),
      );

      expect(outcome, isA<ServerConfigUnreadable>());
      expect((outcome as ServerConfigUnreadable).failures, isNotEmpty);
      expect((await stored(added.id)).rawLink, _vless);
    });

    test('reports empty text as unreadable', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      final outcome = valueOf(
        await repository.replaceServerConfig(added.id, '   '),
      );

      expect(
        outcome,
        isA<ServerConfigUnreadable>().having(
          (result) => result.failures,
          'failures',
          isEmpty,
        ),
      );
      expect((await stored(added.id)).rawLink, _vless);
    });

    test('reports a payload over the limit and stores nothing', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      final outcome = valueOf(
        await repository.replaceServerConfig(
          added.id,
          '$_vless\n${' ' * maximumPayloadBytes}',
        ),
      );

      expect(outcome, isA<ServerConfigUnreadable>());
      expect(
        (outcome as ServerConfigUnreadable).failures.single,
        isA<MalformedLink>(),
      );
      expect((await stored(added.id)).rawLink, _vless);
    });

    test('reports a link another server of the group already holds', () async {
      final added = await addedServer();

      final outcome = valueOf(
        await repository.replaceServerConfig(added.id, _trojan),
      );

      expect(outcome, isA<ServerConfigDuplicate>());
      expect((await stored(added.id)).rawLink, _vless);
    });

    test("stores a link that only another group holds", () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      final elsewhere = await insertSubscriptionProvider();
      await repository.addConfigs(_trojan, providerId: elsewhere);

      final replaced = await replace(added.id, _trojan);

      expect(replaced.server.rawLink, _trojan);
      expect(await db.select(db.servers).get(), hasLength(2));
    });

    test("stores the server's own link again", () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      valueOf(
        await repository.savePings([
          ServerPing(serverId: added.id, alive: true, delayMs: 41),
        ]),
      );

      final replaced = await replace(added.id, _vless);

      expect(replaced.server.rawLink, _vless);
      expect(replaced.server.lastPingMs, 41);
    });

    test('names a server that is not there', () async {
      expect(
        failureOf(await repository.replaceServerConfig(404, _vless)),
        isA<ServerMissing>().having((failure) => failure.id, 'id', 404),
      );
    });

    test('refuses a server a subscription owns', () async {
      final providerId = await insertSubscriptionProvider();
      final added =
          (await repository.addConfigs(
            _vless,
            providerId: providerId,
          )).added.single;

      expect(
        failureOf(await repository.replaceServerConfig(added.id, _trojan)),
        isA<ServerIsManaged>().having(
          (failure) => failure.name,
          'name',
          'Remote',
        ),
      );
      expect((await stored(added.id)).rawLink, _vless);
    });

    test(
      'announces the move when the replaced server is the selection',
      () async {
        final added = (await repository.addConfigs(_vless)).added.single;
        final settings = SettingsRepository(db);
        await settings.setSelection(SelectedServer(added.id));
        final moves = expectLater(
          repository.selectionInputChanges,
          emits(isNull),
        );

        await replace(added.id, sameEndpoint);
        await moves;

        expect(await settings.readSelection(), SelectedServer(added.id));
      },
    );

    test('stays quiet when the replaced server is not the selection', () async {
      final added = await addedServer();
      final other =
          await (db.select(db.servers)
            ..where((row) => row.rawLink.equals(_trojan))).getSingle();
      final settings = SettingsRepository(db);
      await settings.setSelection(SelectedServer(other.id));
      final moves = <void>[];
      final subscription = repository.selectionInputChanges.listen(
        (_) => moves.add(null),
      );

      await replace(added.id, sameEndpoint);
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(moves, isEmpty);
    });

    test('stays quiet when nothing is written', () async {
      final added = await addedServer();
      final settings = SettingsRepository(db);
      await settings.setSelection(SelectedServer(added.id));
      final moves = <void>[];
      final subscription = repository.selectionInputChanges.listen(
        (_) => moves.add(null),
      );

      final outcome = valueOf(
        await repository.replaceServerConfig(added.id, _trojan),
      );
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(outcome, isA<ServerConfigDuplicate>());
      expect(moves, isEmpty);
    });
  });

  group('providers', () {
    test('refuses to delete the permanent manual group', () async {
      final manualId = await repository.manualProviderId();

      final result = await repository.deleteProvider(manualId);

      expect(result, isA<Err<void, RepositoryFailure>>());
      expect(
        (result as Err<void, RepositoryFailure>).failure,
        isA<ProviderIsPermanent>(),
      );
      expect(await db.select(db.providers).get(), hasLength(1));
    });

    test('deletes a subscription group with its servers', () async {
      final id = await insertSubscriptionProvider();
      await repository.addConfigs(_vless, providerId: id);

      expect(
        await repository.deleteProvider(id),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await db.select(db.servers).get(), isEmpty);
    });

    test('deletes a subscription group and nothing of anybody else', () async {
      final kept = await insertSubscriptionProvider();
      final own = (await repository.addConfigs(_trojan)).added.single;
      final favourite =
          (await repository.addConfigs(_third, providerId: kept)).added.single;
      valueOf(await repository.toggleServerFavourite(favourite.id));
      final settings = SettingsRepository(db);
      await settings.setSelection(SelectedServer(favourite.id));
      valueOf(await settings.setUpdateServer(SelectedServer(own.id)));
      final rules = RuleRepository(db);
      final scoped = valueOf(
        await rules.createEmptyGroup('Work', defaultGroupTitle: 'My rules'),
      );
      valueOf(await rules.setGroupAppliesToServerGroups(scoped, {kept}));
      for (final (group, target) in [
        (
          await rules.defaultGroupId(),
          RouteTarget.server(serverId: own.id, name: own.name),
        ),
        (scoped, RouteTarget.group(providerId: kept, name: 'Remote')),
      ]) {
        valueOf(
          await rules.addRule(
            groupId: group,
            kind: RuleKind.domain,
            value: 'work.example',
            outcome: RuleOutcome.route,
            target: target,
          ),
        );
      }
      const profile = RuleGroupContent(
        rules: [
          RuleSpec(
            kind: RuleKind.domain,
            value: 'provider.example',
            outcome: RuleOutcome.direct,
          ),
        ],
      );
      valueOf(await rules.replaceProviderGroup(kept, profile));
      Future<Map<String, List<Map<String, Object?>>>> stored() async => {
        for (final table in db.allTables)
          table.actualTableName: [
            for (final row
                in await db
                    .customSelect('SELECT * FROM ${table.actualTableName}')
                    .get())
              row.data,
          ],
      };
      final before = await stored();

      final deleted = await insertSubscriptionProvider();
      await repository.addConfigs(_vless, providerId: deleted);
      valueOf(await rules.replaceProviderGroup(deleted, profile));
      valueOf(await repository.deleteProvider(deleted));

      expect(await stored(), before);
    });

    test('reports a missing group instead of failing silently', () async {
      final result = await repository.deleteProvider(4242);
      expect(
        (result as Err<void, RepositoryFailure>).failure,
        isA<ProviderMissing>(),
      );
    });

    test('renames, trimming the input', () async {
      final manualId = await repository.manualProviderId();

      expect(
        await repository.renameProvider(manualId, '  My VPNs  '),
        isA<Ok<void, RepositoryFailure>>(),
      );

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(manualId))).getSingle();
      expect(provider.name, 'My VPNs');
    });

    test('rejects a blank name', () async {
      final manualId = await repository.manualProviderId();

      final result = await repository.renameProvider(manualId, '   ');

      expect(
        (result as Err<void, RepositoryFailure>).failure,
        isA<ProviderNameEmpty>(),
      );
    });

    test('keeps a fingerprint of its own and gives it back', () async {
      final manualId = await repository.manualProviderId();
      Future<String?> stored() async =>
          (await (db.select(db.providers)
                ..where((p) => p.id.equals(manualId))).getSingle())
              .fingerprint;

      await repository.setFingerprint(manualId, 'chrome');
      expect(await stored(), 'chrome');

      await repository.setFingerprint(manualId, null);
      expect(await stored(), isNull);
    });

    test('reports a missing group when setting its fingerprint', () async {
      expect(
        failureOf(await repository.setFingerprint(4242, 'chrome')),
        isA<ProviderMissing>(),
      );
    });
  });

  group('deleting servers', () {
    test('removes a server nothing is connected through', () async {
      final added = (await repository.addConfigs('$_vless\n$_trojan')).added;

      expect(
        await repository.deleteServer(added.first.id),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await db.select(db.servers).get(), hasLength(1));
    });

    test('reports a missing server instead of failing silently', () async {
      expect(
        failureOf(await repository.deleteServer(4242)),
        isA<ServerMissing>(),
      );
    });

    /// The app records what it handed the engine, but that record dies with the
    /// process while the tunnel does not. The pool the core reports is what
    /// covers the gap, and it knows the endpoint rather than the row id.
    test(
      'refuses a server the core reports as live, with nothing recorded',
      () async {
        final added = (await repository.addConfigs(_vless)).added.single;
        vpn.reportedSelection = VpnServerSelection(
          engine: 'xray',
          strategy: '',
          total: 1,
          selected: null,
          servers: const [
            VpnServerInfo(
              index: 0,
              name: 'One',
              host: 'one.example.com',
              port: 443,
              protocol: 'vless',
            ),
          ],
          at: DateTime.utc(2026),
        );

        expect(active.handedOver, isNull);
        expect(
          failureOf(await repository.deleteServer(added.id)),
          isA<ServerIsConnected>(),
        );
      },
    );

    test('allows a server absent from the pool the core reports', () async {
      final added = (await repository.addConfigs('$_vless\n$_trojan')).added;
      vpn.reportedSelection = VpnServerSelection(
        engine: 'xray',
        strategy: '',
        total: 1,
        selected: null,
        servers: const [
          VpnServerInfo(
            index: 0,
            name: 'One',
            host: 'one.example.com',
            port: 443,
            protocol: 'vless',
          ),
        ],
        at: DateTime.utc(2026),
      );

      expect(
        await repository.deleteServer(added[1].id),
        isA<Ok<SavedServer, RepositoryFailure>>(),
      );
    });

    test('hands back the row it removed', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      expect(await delete(added.id), added);
    });
  });

  group('restoring a deleted server', () {
    test('puts the row back where it was in the group', () async {
      final added =
          (await repository.addConfigs('$_vless\n$_trojan\n$_third')).added;
      final deleted = await delete(added[1].id);

      expect(
        await repository.restoreServer(deleted),
        isA<Ok<void, RepositoryFailure>>(),
      );

      final servers = (await repository.loadProviders()).single.servers;
      expect(servers.map((s) => s.name), ['One', 'Two', 'Three']);
      expect(servers[1].id, added[1].id);
      expect(servers[1].sortIndex, added[1].sortIndex);
    });

    test('brings back everything the row carried', () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      await repository.savePings([
        ServerPing(serverId: added.id, alive: true, delayMs: 87),
      ]);
      final measured =
          await (db.select(db.servers)
            ..where((s) => s.id.equals(added.id))).getSingle();

      await repository.restoreServer(await delete(measured.id));

      expect(await db.select(db.servers).getSingle(), measured);
    });

    /// Two deletions in a row are two pending rows, and each undo has to put
    /// back its own.
    test('keeps two deleted rows apart', () async {
      final added =
          (await repository.addConfigs('$_vless\n$_trojan\n$_third')).added;
      final first = await delete(added[0].id);
      final second = await delete(added[2].id);

      await repository.restoreServer(second);
      await repository.restoreServer(first);

      final servers = (await repository.loadProviders()).single.servers;
      expect(servers.map((s) => s.name), ['One', 'Two', 'Three']);
      expect(servers.map((s) => s.id), added.map((s) => s.id));
    });

    /// The window an undo stands in is long enough to paste the same link
    /// again, and a group holds one row per link.
    test('refuses a row whose link was added again meanwhile', () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      final deleted = await delete(added.id);
      await repository.addConfigs(_vless);

      final failure = failureOf(await repository.restoreServer(deleted));

      expect(failure, isA<ServerAlreadyInGroup>());
      expect((failure as ServerAlreadyInGroup).name, 'One');
      expect(await db.select(db.servers).get(), hasLength(1));
    });

    test('refuses a row whose group is gone', () async {
      final providerId = await insertSubscriptionProvider();
      final added =
          (await repository.addConfigs(_vless, providerId: providerId)).added;
      final deleted = await delete(added.single.id);
      await repository.deleteProvider(providerId);

      final failure = failureOf(await repository.restoreServer(deleted));

      expect(failure, isA<ServerGroupMissing>());
      expect((failure as ServerGroupMissing).name, 'One');
      expect(await db.select(db.servers).get(), isEmpty);
    });
  });

  /// A relaunch over a live tunnel has no answer about its servers until the
  /// store has been read, and a delete asked in that window finds none.
  group('before a relaunch has read the connect’s record', () {
    late GatedSettings gated;
    late ConfigRepository relaunched;

    setUp(() {
      gated = GatedSettings(db);
      relaunched = ConfigRepository(
        db,
        ActiveConnection(FakeVpnService(), gated),
      );
    });

    test('a delete of a server waits', () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      final asked = relaunched.deleteServer(added.id);

      expect(await answeredByNow(asked), isFalse);

      gated.open();
      expect(await asked, isA<Ok<SavedServer, RepositoryFailure>>());
    });

    test('a delete of a group waits', () async {
      final providerId = await insertSubscriptionProvider();
      await repository.addConfigs(_vless, providerId: providerId);
      final asked = relaunched.deleteProvider(providerId);

      expect(await answeredByNow(asked), isFalse);

      gated.open();
      expect(await asked, isA<Ok<void, RepositoryFailure>>());
    });
  });

  group('deleting while connected', () {
    test('refuses the server the tunnel runs through', () async {
      final added = (await repository.addConfigs('$_vless\n$_trojan')).added;
      await active.started([added.first.id]);

      final failure = failureOf(await repository.deleteServer(added.first.id));

      expect(failure, isA<ServerIsConnected>());
      expect((failure as ServerIsConnected).name, added.first.name);
      expect(await db.select(db.servers).get(), hasLength(2));
    });

    test('leaves the other servers in the group deletable', () async {
      final added = (await repository.addConfigs('$_vless\n$_trojan')).added;
      await active.started([added.first.id]);

      expect(
        await repository.deleteServer(added.last.id),
        isA<Ok<void, RepositoryFailure>>(),
      );
    });

    /// A balancer hands the whole group to the engine, so no member of it is
    /// idle while the tunnel is up.
    test('refuses every server of a connected balancer', () async {
      final added = (await repository.addConfigs('$_vless\n$_trojan')).added;
      await active.started([for (final server in added) server.id]);

      for (final server in added) {
        expect(
          failureOf(await repository.deleteServer(server.id)),
          isA<ServerIsConnected>(),
        );
      }
      expect(await db.select(db.servers).get(), hasLength(2));
    });

    test('refuses the group holding the connected server', () async {
      final providerId = await insertSubscriptionProvider();
      final added =
          (await repository.addConfigs(_vless, providerId: providerId)).added;
      await active.started([added.single.id]);

      final failure = failureOf(await repository.deleteProvider(providerId));

      expect(failure, isA<ProviderIsConnected>());
      expect((failure as ProviderIsConnected).name, 'Remote');
      expect(await db.select(db.providers).get(), hasLength(2));
      expect(await db.select(db.servers).get(), hasLength(1));
    });

    test('refuses the group a connected balancer runs over', () async {
      final providerId = await insertSubscriptionProvider();
      final added =
          (await repository.addConfigs(_vless, providerId: providerId)).added;
      await active.started([for (final server in added) server.id]);

      expect(
        failureOf(await repository.deleteProvider(providerId)),
        isA<ProviderIsConnected>(),
      );
    });

    test('leaves a group holding no connected server deletable', () async {
      final providerId = await insertSubscriptionProvider();
      await repository.addConfigs(_vless, providerId: providerId);
      final elsewhere = (await repository.addConfigs(_trojan)).added.single;
      await active.started([elsewhere.id]);

      expect(
        await repository.deleteProvider(providerId),
        isA<Ok<void, RepositoryFailure>>(),
      );
    });

    test('permits both once the tunnel is down', () async {
      final providerId = await insertSubscriptionProvider();
      final added =
          (await repository.addConfigs(
            '$_vless\n$_trojan',
            providerId: providerId,
          )).added;
      await active.started([for (final server in added) server.id]);

      active.ended();

      expect(
        await repository.deleteServer(added.first.id),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(
        await repository.deleteProvider(providerId),
        isA<Ok<void, RepositoryFailure>>(),
      );
      expect(await db.select(db.servers).get(), isEmpty);
    });
  });

  group('server state', () {
    test('stores a latency for a live server', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      await repository.savePings([
        ServerPing(serverId: added.id, alive: true, delayMs: 87),
      ]);

      final stored =
          await (db.select(db.servers)
            ..where((s) => s.id.equals(added.id))).getSingle();
      expect(stored.alive, isTrue);
      expect(stored.lastPingMs, 87);
      expect(stored.lastPingAt, isNotNull);
    });

    test('clears the latency of a server that stopped responding', () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      await repository.savePings([
        ServerPing(serverId: added.id, alive: true, delayMs: 87),
      ]);

      await repository.savePings([
        ServerPing(serverId: added.id, alive: false),
      ]);

      final stored =
          await (db.select(db.servers)
            ..where((s) => s.id.equals(added.id))).getSingle();
      expect(stored.alive, isFalse);
      expect(stored.lastPingMs, isNull);
    });
  });

  group('watchProviders', () {
    test(
      'groups servers under their provider and keeps empty groups',
      () async {
        await db
            .into(db.providers)
            .insert(
              ProvidersCompanion.insert(
                name: 'Empty',
                kind: ProviderKind.subscription,
              ),
            );
        await repository.addConfigs('$_vless\n$_trojan');

        final groups = await repository.watchProviders().first;

        expect(groups, hasLength(2));
        final manual = groups.firstWhere(
          (g) => g.provider.kind == ProviderKind.manual,
        );
        expect(manual.servers.map((s) => s.name), ['One', 'Two']);
        final empty = groups.firstWhere((g) => g.provider.name == 'Empty');
        expect(empty.servers, isEmpty);
      },
    );

    test('puts pinned groups first', () async {
      final pinnedId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Pinned',
              kind: ProviderKind.subscription,
            ),
          );
      await (db.update(db.providers)..where(
        (p) => p.id.equals(pinnedId),
      )).write(const ProvidersCompanion(pinned: Value(true)));

      final groups = await repository.watchProviders().first;

      expect(groups.first.provider.name, 'Pinned');
    });
  });

  group('the order of the groups', () {
    Future<int> insertSubscription(String name) => db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: name,
            kind: ProviderKind.subscription,
          ),
        );

    Future<List<int>> reloadedIds() async => [
      for (final group in await ConfigRepository(db, active).loadProviders())
        group.provider.id,
    ];

    test('stand in the order they were added', () async {
      final manual = await repository.manualProviderId();
      final first = await insertSubscription('First');
      final second = await insertSubscription('Second');

      expect(await reloadedIds(), [manual, first, second]);
    });

    test('keep their places when a server is picked', () async {
      final manual = await repository.manualProviderId();
      final first = await insertSubscription('First');
      final second = await insertSubscription('Second');
      await repository.addConfigs(_vless, providerId: second);
      final picked = (await db.select(db.servers).get()).single;

      await repository.markSelectionUsed(SelectedServer(picked.id));

      expect(await reloadedIds(), [manual, first, second]);
    });

    test(
      'keep the user’s group on top when a server is added to it, after a reload',
      () async {
        final manual = await repository.manualProviderId();
        final first = await insertSubscription('First');
        await repository.addConfigs(_vless, providerId: first);
        final second = await insertSubscription('Second');

        await repository.addConfigs(_trojan);

        expect(await reloadedIds(), [manual, first, second]);
      },
    );
  });

  group('one row per link in a group', () {
    test('sqlite refuses a second row carrying the same link', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      await expectLater(
        db
            .into(db.servers)
            .insert(
              ServersCompanion.insert(
                providerId: added.providerId,
                rawLink: _vless,
                protocol: ServerProtocol.vless,
                name: 'One again',
                host: 'one.example.com',
                port: 443,
                addedAt: DateTime.utc(2026),
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('the same link under another group is untouched', () async {
      await repository.addConfigs(_vless);
      final elsewhere = await insertSubscriptionProvider();

      final result = await repository.addConfigs(_vless, providerId: elsewhere);

      expect(result.added, hasLength(1));
      expect(await db.select(db.servers).get(), hasLength(2));
    });
  });

  group('a store that refuses a write', () {
    final console = silenceDebugPrint();

    test('hands the caller a typed failure rather than throwing', () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      await db.customStatement('DROP TABLE servers');

      expect(
        failureOf(await repository.deleteServer(added.id)),
        isA<StoreUnavailable>(),
      );
      expect(
        failureOf(await repository.renameServer(added.id, 'Renamed')),
        isA<StoreUnavailable>(),
      );
      expect(
        failureOf(await repository.replaceServerConfig(added.id, _trojan)),
        isA<StoreUnavailable>(),
      );
      expect(
        failureOf(
          await repository.savePings([
            ServerPing(serverId: added.id, alive: true, delayMs: 12),
          ]),
        ),
        isA<StoreUnavailable>(),
      );
    });

    /// A failed insert stringifies with the values bound to it, and for this
    /// table one of them is the config link.
    test('keeps the config link out of the failure and the console', () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      final deleted = await delete(added.id);
      await db
          .into(db.servers)
          .insert(
            ServersCompanion.insert(
              id: Value(deleted.id),
              providerId: deleted.providerId,
              rawLink: _trojan,
              protocol: ServerProtocol.trojan,
              name: 'Two',
              host: 'two.example.com',
              port: 443,
              addedAt: DateTime.utc(2026),
            ),
          );

      final failure = failureOf(await repository.restoreServer(deleted));
      final printed = console.join('\n');

      expect(failure, isA<StoreUnavailable>());
      expect('$failure', isNot(contains(_vless)));
      expect(printed, isNot(contains(_vless)));
      expect(printed, isNot(contains('parameters')));
      expect(printed, isNot(contains('INSERT')));
      expect(printed, contains('SqliteException('));
    });

    test('names the entries a refused batch did not store', () async {
      await db.customStatement('DROP TABLE servers');

      final result = await repository.addConfigs('$_vless\n$_trojan\nnonsense');

      expect(result.added, isEmpty);
      expect(result.unstored.map((u) => u.name), ['One', 'Two']);
      expect(
        result.unstored.every((u) => u.failure is StoreUnwritable),
        isTrue,
      );
      expect(result.rejected, hasLength(1));
      expect(console.join('\n'), isNot(contains(_vless)));
    });

    test('raises the typed failure out of a one-shot read', () async {
      await db.customStatement('DROP TABLE servers');

      await expectLater(
        repository.loadProviders(),
        throwsA(isA<StoreUnreadable>()),
      );
      expect(console.join('\n'), isNot(contains('SELECT')));
    });
  });

  group('a store the stream cannot read', () {
    silenceDebugPrint();

    setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
    tearDown(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

    Future<Object?> errorFrom(Stream<Object?> stream) =>
        stream.first.then<Object?>((_) => null, onError: (Object e) => e);

    test('reports a broken query as an unreadable store', () async {
      await db.customStatement('DROP TABLE servers');

      expect(
        await errorFrom(repository.watchProviders()),
        isA<StoreUnreadable>(),
      );
    });

    test('keeps the sql and the table names out of the failure', () async {
      await db.customStatement('DROP TABLE servers');

      final error = await errorFrom(repository.watchProviders());

      expect('$error', isNot(contains('servers')));
      expect('$error', isNot(contains('SELECT')));
    });

    test('reports a keychain that never answered as such', () async {
      final locked = AppDatabase(
        LazyDatabase(() async => throw const DatabaseKeyUnavailable()),
      );

      expect(
        await errorFrom(ConfigRepository(locked, active).watchProviders()),
        isA<StoreKeyUnavailable>(),
      );
    });
  });

  group('a fold in the servers table', () {
    Future<bool> foldedIn(ConfigRepository store, int providerId) async =>
        (await store.loadProviders())
            .singleWhere((group) => group.provider.id == providerId)
            .provider
            .folded;

    test('survives a new container on the same database', () async {
      final providerId = await insertSubscriptionProvider();
      final first = makeContainer(db);
      valueOf(
        await first
            .read(configRepositoryProvider)
            .setProviderFolded(providerId, true),
      );
      first.dispose();

      final second = makeContainer(db);

      expect(
        await foldedIn(second.read(configRepositoryProvider), providerId),
        isTrue,
      );
    });

    test('can be undone', () async {
      final providerId = await insertSubscriptionProvider();
      valueOf(await repository.setProviderFolded(providerId, true));
      valueOf(await repository.setProviderFolded(providerId, false));

      expect(await foldedIn(repository, providerId), isFalse);
    });

    test('goes with the group when it is deleted', () async {
      final providerId = await insertSubscriptionProvider();
      valueOf(await repository.setProviderFolded(providerId, true));
      valueOf(await repository.deleteProvider(providerId));

      expect(
        (await repository.loadProviders()).where(
          (group) => group.provider.id == providerId,
        ),
        isEmpty,
      );
    });

    test('names a group that is not there', () async {
      expect(
        await repository.setProviderFolded(99, true),
        isA<Err<void, RepositoryFailure>>(),
      );
    });
  });
}
