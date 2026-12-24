// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/server_choice.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/parsed_server.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/results.dart';

ParsedServer vlessServer(
  String link, {
  String name = 'S',
  String host = 'h.example.com',
}) => ParsedServer(
  rawLink: link,
  protocol: ServerProtocol.vless,
  name: name,
  host: host,
  port: 443,
);

bool isNotConnected(SavedServer server) => false;

void main() {
  late AppDatabase db;
  late ConfigRepository repository;
  late int providerId;

  final a = vlessServer('vless://a', name: 'A', host: 'a.example.com');
  final b = vlessServer('vless://b', name: 'B', host: 'b.example.com');
  final c = vlessServer('vless://c', name: 'C', host: 'c.example.com');

  setUp(() async {
    db = AppDatabase.inMemory();
    repository = ConfigRepository(
      db,
      ActiveConnection(FakeVpnService(), SettingsRepository(db)),
    );
    providerId = await repository.manualProviderId();
  });

  tearDown(() => db.close());

  Future<List<SavedServer>> rows() =>
      (db.select(db.servers)
        ..where((s) => s.providerId.equals(providerId))).get();

  SavedServer byLink(List<SavedServer> servers, String link) =>
      servers.firstWhere((s) => s.rawLink == link);

  group('a refresh and the selected server', () {
    late SettingsRepository settings;

    setUp(() => settings = SettingsRepository(db));

    Future<int> idOf(String link) async => byLink(await rows(), link).id;

    test('falls back to the group Auto when the server goes', () async {
      await repository.refreshServers(providerId, [
        a,
        b,
      ], isConnected: isNotConnected);
      await settings.setSelection(SelectedServer(await idOf('vless://b')));

      await repository.refreshServers(providerId, [
        a,
      ], isConnected: isNotConnected);

      expect(
        await settings.readSelection(),
        SelectedBalancer.ofProvider(providerId),
      );
    });

    test('keeps the selection while the server stays', () async {
      await repository.refreshServers(providerId, [
        a,
        b,
      ], isConnected: isNotConnected);
      final selection = SelectedServer(await idOf('vless://a'));
      await settings.setSelection(selection);

      await repository.refreshServers(providerId, [
        a,
        c,
      ], isConnected: isNotConnected);

      expect(await settings.readSelection(), selection);
    });

    test('leaves Auto across every provider alone', () async {
      await repository.refreshServers(providerId, [
        a,
        b,
      ], isConnected: isNotConnected);
      await settings.setSelection(const SelectedAllProviders());

      await repository.refreshServers(providerId, [
        a,
      ], isConnected: isNotConnected);

      expect(await settings.readSelection(), const SelectedAllProviders());
    });

    test('falls back once the tunnel lets a carried server go', () async {
      await repository.refreshServers(providerId, [
        a,
        b,
      ], isConnected: isNotConnected);
      await settings.setSelection(SelectedServer(await idOf('vless://b')));
      await repository.refreshServers(providerId, [
        a,
      ], isConnected: (s) => s.rawLink == 'vless://b');
      expect(
        await settings.readSelection(),
        SelectedServer(await idOf('vless://b')),
      );

      await repository.dropPendingRemovals();

      expect(
        await settings.readSelection(),
        SelectedBalancer.ofProvider(providerId),
      );
    });
  });

  test(
    'a subscription refresh fills in a kept Trojan server’s transport',
    () async {
      const link = 'trojan://pass@relay.example.com:443?type=ws#Relay';
      final subscriptionId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      final serverId = await db
          .into(db.servers)
          .insert(
            ServersCompanion.insert(
              providerId: subscriptionId,
              rawLink: link,
              protocol: ServerProtocol.trojan,
              name: 'Relay',
              host: 'relay.example.com',
              port: 443,
              addedAt: DateTime.utc(2026),
            ),
          );
      expect((await db.select(db.servers).getSingle()).transport, isNull);

      valueOf(
        await repository.refreshServers(
          subscriptionId,
          parseConfigBlob(link).servers,
          isConnected: isNotConnected,
        ),
      );

      final retainedServer = await db.select(db.servers).getSingle();
      expect(retainedServer.id, serverId);
      expect(retainedServer.transport, 'ws');
    },
  );

  group('a kept row and the names the provider sets', () {
    test('takes the fresh name and country on a subscription row', () async {
      final remote = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      await repository.refreshServers(remote, [
        vlessServer('vless://a', name: '| Paris'),
      ], isConnected: isNotConnected);

      await repository.refreshServers(remote, [
        ParsedServer(
          rawLink: 'vless://a',
          protocol: ServerProtocol.vless,
          name: 'Paris',
          host: 'h.example.com',
          port: 443,
          countryCode: 'fr',
        ),
      ], isConnected: isNotConnected);

      final row = (await db.select(db.servers).get()).single;
      expect(row.name, 'Paris');
      expect(row.countryCode, 'fr');
    });

    test('keeps a learned country when the fresh name has no flag', () async {
      final remote = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      await repository.refreshServers(remote, [
        vlessServer('vless://a', name: 'Paris'),
      ], isConnected: isNotConnected);
      final id = (await db.select(db.servers).getSingle()).id;
      await repository.learnCountry(id, 'vless://a', 'fr');

      await repository.refreshServers(remote, [
        vlessServer('vless://a', name: 'Paris 2'),
      ], isConnected: isNotConnected);

      final row = await db.select(db.servers).getSingle();
      expect(row.name, 'Paris 2');
      expect(row.countryCode, 'fr');
    });

    test('replaces a learned country when the name gains a flag', () async {
      final remote = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      await repository.refreshServers(remote, [
        vlessServer('vless://a', name: 'Paris'),
      ], isConnected: isNotConnected);
      final id = (await db.select(db.servers).getSingle()).id;
      await repository.learnCountry(id, 'vless://a', 'fr');

      await repository.refreshServers(remote, [
        ParsedServer(
          rawLink: 'vless://a',
          protocol: ServerProtocol.vless,
          name: 'Berlin',
          host: 'h.example.com',
          port: 443,
          countryCode: 'de',
        ),
      ], isConnected: isNotConnected);

      expect((await db.select(db.servers).getSingle()).countryCode, 'de');
    });

    test(
      'stores a learned country only on a row whose link is unchanged',
      () async {
        await repository.refreshServers(providerId, [
          vlessServer('vless://a', name: 'A'),
        ], isConnected: isNotConnected);
        final id = (await rows()).single.id;

        await repository.learnCountry(id, 'vless://other', 'de');
        expect((await rows()).single.countryCode, isNull);

        await repository.learnCountry(id, 'vless://a', 'de');
        expect((await rows()).single.countryCode, 'de');
      },
    );

    test('never touches the name of the own row of the user', () async {
      await repository.refreshServers(providerId, [
        vlessServer('vless://a', name: 'Mine'),
      ], isConnected: isNotConnected);

      await repository.refreshServers(providerId, [
        vlessServer('vless://a', name: 'Other'),
      ], isConnected: isNotConnected);

      expect((await rows()).single.name, 'Mine');
    });
  });

  group('refreshServers', () {
    test(
      'keeps a surviving row, inserts a new one, deletes a gone one',
      () async {
        await repository.refreshServers(providerId, [
          a,
          b,
        ], isConnected: isNotConnected);
        final seeded = await rows();
        final keptId = byLink(seeded, 'vless://a').id;
        await repository.savePings([
          ServerPing(serverId: keptId, alive: true, delayMs: 87),
        ]);

        await repository.refreshServers(providerId, [
          a,
          c,
        ], isConnected: isNotConnected);

        final after = await rows();
        expect(after.map((s) => s.rawLink).toSet(), {'vless://a', 'vless://c'});
        final kept = byLink(after, 'vless://a');
        expect(kept.id, keptId);
        expect(kept.lastPingMs, 87);
        expect(
          byLink(after, 'vless://c').sortIndex,
          greaterThan(kept.sortIndex),
        );
      },
    );

    test('takes the address the link reads as now, without the measurements '
        'and the country of the one before', () async {
      final providerId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      Future<SavedServer> onlyRow() =>
          (db.select(db.servers)
            ..where((s) => s.providerId.equals(providerId))).getSingle();
      await repository.refreshServers(providerId, [
        a,
      ], isConnected: isNotConnected);
      await (db.update(db.servers)..where(
        (s) => s.providerId.equals(providerId),
      )).write(const ServersCompanion(countryCode: Value('de')));
      final id = (await onlyRow()).id;
      await repository.savePings([
        ServerPing(serverId: id, alive: true, delayMs: 87),
      ]);

      await repository.refreshServers(providerId, [
        const ParsedServer(
          rawLink: 'vless://a',
          protocol: ServerProtocol.amneziaWg,
          name: 'A',
          host: 'moved.example.com',
          port: 8443,
        ),
      ], isConnected: isNotConnected);

      final row = await onlyRow();
      expect(row.id, id);
      expect(row.countryCode, isNull);
      expect(row.protocol, ServerProtocol.amneziaWg);
      expect((row.host, row.port), ('moved.example.com', 8443));
      expect((row.lastPingMs, row.lastPingAt, row.alive), (null, null, null));
    });

    test('marks a gone-but-connected row instead of deleting it', () async {
      await repository.refreshServers(providerId, [
        a,
        b,
      ], isConnected: isNotConnected);

      await repository.refreshServers(providerId, [
        a,
      ], isConnected: (s) => s.rawLink == 'vless://b');

      final after = await rows();
      expect(after.map((s) => s.rawLink).toSet(), {'vless://a', 'vless://b'});
      expect(byLink(after, 'vless://b').pendingRemoval, isTrue);
    });

    test('clears the mark when a dropped link returns', () async {
      await repository.refreshServers(providerId, [
        a,
        b,
      ], isConnected: isNotConnected);
      await repository.refreshServers(providerId, [
        a,
      ], isConnected: (s) => s.rawLink == 'vless://b');

      await repository.refreshServers(providerId, [
        a,
        b,
      ], isConnected: (s) => s.rawLink == 'vless://b');

      expect(byLink(await rows(), 'vless://b').pendingRemoval, isFalse);
    });

    test('announces the servers it adds, once they are stored', () async {
      final stored = <int>[];
      final subscription = repository.selectionInputChanges.listen(
        (_) async => stored.add((await rows()).length),
      );
      addTearDown(subscription.cancel);

      await repository.refreshServers(providerId, [
        a,
      ], isConnected: isNotConnected);
      await pumpEventQueue();

      expect(stored, [1]);
    });

    test('reports a provider it cannot find', () async {
      expect(
        failureOf(
          await repository.refreshServers(4242, [
            a,
          ], isConnected: isNotConnected),
        ),
        isA<ProviderMissing>(),
      );
    });
  });

  group('clearServers', () {
    test('removes every row but the one the tunnel is carrying', () async {
      await repository.refreshServers(providerId, [
        a,
        b,
      ], isConnected: isNotConnected);

      await repository.clearServers(
        providerId,
        isConnected: (s) => s.rawLink == 'vless://a',
      );

      final after = await rows();
      expect(after.map((s) => s.rawLink), ['vless://a']);
      expect(after.single.pendingRemoval, isTrue);
    });
  });

  group('dropPendingRemovals', () {
    test('sweeps the rows a refresh could not delete', () async {
      await repository.refreshServers(providerId, [
        a,
        b,
      ], isConnected: isNotConnected);
      await repository.clearServers(providerId, isConnected: (s) => true);
      expect(await rows(), hasLength(2));

      await repository.dropPendingRemovals();

      expect(await rows(), isEmpty);
    });
  });

  group('a provider renaming a server', () {
    late int remote;
    late SettingsRepository settings;

    ParsedServer named(String base, String name) =>
        vlessServer('$base#$name', name: name);

    setUp(() async {
      settings = SettingsRepository(db);
      remote = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
    });

    Future<List<SavedServer>> remoteRows() =>
        (db.select(db.servers)
          ..where((s) => s.providerId.equals(remote))).get();

    const entry = 'type: vless, server: node.test, port: 443, uuid: user';
    Future<void> refreshClash(String proxies) async {
      final blob = parseConfigBlob('proxies: [$proxies]');
      expect(blob.failures, isEmpty);
      valueOf(
        await repository.refreshServers(
          remote,
          blob.servers,
          isConnected: isNotConnected,
        ),
      );
    }

    // The link an import that dropped the setting stored, and the answer that
    // now brings a longer link or a document.
    for (final (what, earlier, answer) in [
      (
        'early data',
        'vless://u@a.test:443?encryption=none&security=tls&type=ws&path=%2Fp#n',
        'proxies: [{name: n, type: vless, server: a.test, port: 443, uuid: u, tls: true, network: ws, ws-opts: {path: /p, max-early-data: 10, early-data-header-name: Sec-WebSocket-Protocol}}]',
      ),
      (
        'a Trojan with REALITY',
        'trojan://p@a.test:443?type=tcp&sni=s.test#n',
        'proxies: [{name: n, type: trojan, server: a.test, port: 443, password: p, sni: s.test, reality-opts: {public-key: k}}]',
      ),
      (
        'Hysteria2 rates',
        'hysteria2://p@a.test:443#n',
        'proxies: [{name: n, type: hysteria2, server: a.test, port: 443, password: p, up: 30, down: 200}]',
      ),
      (
        'UDP over TCP',
        'ss://Yzpw@a.test:443#n',
        'proxies: [{name: n, type: ss, server: a.test, port: 443, cipher: c, password: p, udp-over-tcp: true}]',
      ),
      (
        'XHTTP',
        'vless://u@a.test:443?encryption=none&type=xhttp#n',
        'proxies: [{name: n, type: vless, server: a.test, port: 443, uuid: u, network: xhttp, xhttp-opts: {path: /p, mode: auto}}]',
      ),
      (
        '0-RTT',
        'tuic://u:p@a.test:443?sni=s.test#n',
        'proxies: [{name: n, type: tuic, server: a.test, port: 443, uuid: u, password: p, sni: s.test, reduce-rtt: true}]',
      ),
    ]) {
      test('$what keeps the selection, favourite and routing target', () async {
        Future<SavedServer> refresh(String text) async {
          final blob = parseConfigBlob(text);
          expect(blob.failures, isEmpty);
          valueOf(
            await repository.refreshServers(
              remote,
              blob.servers,
              isConnected: isNotConnected,
            ),
          );
          return (await remoteRows()).single;
        }

        final before = await refresh(earlier);
        await settings.setSelection(SelectedServer(before.id));
        valueOf(await repository.toggleServerFavourite(before.id));
        final group = await db.select(db.ruleGroups).getSingle();
        final rule = await db
            .into(db.rules)
            .insert(
              RulesCompanion.insert(
                groupId: group.id,
                kind: RuleKind.domain,
                value: 'test.example',
                outcome: RuleOutcome.route,
              ),
            );
        await db
            .into(db.ruleTargets)
            .insert(
              RuleTargetsCompanion.insert(
                ruleId: Value(rule),
                kind: RuleTargetKind.server,
                serverId: Value(before.id),
              ),
            );

        final after = await refresh(answer);
        expect(after.rawLink, isNot(before.rawLink));
        expect(after.id, before.id);
        expect(after.favourite, isTrue);
        expect(await settings.readSelection(), SelectedServer(before.id));
        expect(
          (await db.select(db.ruleTargets).getSingle()).serverId,
          before.id,
        );
      });
    }

    test(
      'a document keeps the selection, favourite and routing target',
      () async {
        await refreshClash('{name: Old, $entry}');
        final before = (await remoteRows()).single;
        expect(before.rawLink, startsWith('vless://'));
        await (db.update(db.servers)..where(
          (row) => row.id.equals(before.id),
        )).write(const ServersCompanion(lastPingMs: Value(48)));
        await settings.setSelection(SelectedServer(before.id));
        valueOf(await repository.toggleServerFavourite(before.id));
        final group = await db.select(db.ruleGroups).getSingle();
        final rule = await db
            .into(db.rules)
            .insert(
              RulesCompanion.insert(
                groupId: group.id,
                kind: RuleKind.domain,
                value: 'test.example',
                outcome: RuleOutcome.route,
              ),
            );
        await db
            .into(db.ruleTargets)
            .insert(
              RuleTargetsCompanion.insert(
                ruleId: Value(rule),
                kind: RuleTargetKind.server,
                serverId: Value(before.id),
              ),
            );
        for (final (name, detail) in [('New', 'true'), ('Again', 'true')]) {
          await refreshClash(
            '{name: $name, $entry, packet-addr: $detail, smux: {enabled: true}}',
          );
          final after = (await remoteRows()).single;
          expect(after.rawLink, startsWith('mihomo://'));
          expect(after.name, name);
          expect(
            serverMatchesQuery(after, queryWords('$name vless tcp')),
            isTrue,
          );
          expect(after.lastPingMs, 48);
          expect(after.id, before.id);
          expect(after.favourite, isTrue);
          expect(await settings.readSelection(), SelectedServer(before.id));
          expect(
            (await db.select(db.ruleTargets).getSingle()).serverId,
            before.id,
          );
        }
      },
    );

    test(
      'an ambiguous document or new credential never inherits a star',
      () async {
        await refreshClash('{name: Old, $entry}');
        final before = (await remoteRows()).single;
        valueOf(await repository.toggleServerFavourite(before.id));
        await refreshClash(
          '{name: A, $entry, global-padding: true}, {name: B, $entry, packet-addr: true}',
        );
        expect((await remoteRows()).any((row) => row.favourite), isFalse);
        await refreshClash('{name: A, $entry, packet-addr: true}');
        valueOf(
          await repository.toggleServerFavourite(
            (await remoteRows()).single.id,
          ),
        );
        await refreshClash(
          '{name: A, $entry, packet-addr: true}'.replaceFirst('user', 'other'),
        );
        expect((await remoteRows()).single.favourite, isFalse);
      },
    );

    test('a mierus profile rename keeps the favourite', () async {
      Future<void> refresh(String name) async {
        final blob = parseConfigBlob(
          'mierus://alice:pw@h.example.com?port=443&profile=$name&protocol=TCP',
        );
        valueOf(
          await repository.refreshServers(
            remote,
            blob.servers,
            isConnected: isNotConnected,
          ),
        );
      }

      await refresh('Old');
      final before = (await remoteRows()).single;
      expect(
        valueOf(await repository.toggleServerFavourite(before.id)),
        isTrue,
      );
      await refresh('New');
      final after = (await remoteRows()).single;
      expect(after.name, 'New');
      expect(after.favourite, isTrue);
      expect(after.id, before.id);
    });

    test('keeps the row, the selection and the new name', () async {
      await repository.refreshServers(remote, [
        named('vless://u@h:443?x=1', 'Old'),
      ], isConnected: isNotConnected);
      final before = (await remoteRows()).single;
      await settings.setSelection(SelectedServer(before.id));

      await repository.refreshServers(remote, [
        named('vless://u@h:443?x=1', 'New'),
      ], isConnected: isNotConnected);

      final after = (await remoteRows()).single;
      expect(after.id, before.id);
      expect(after.rawLink, 'vless://u@h:443?x=1#New');
      expect(after.name, 'New');
      expect(await settings.readSelection(), SelectedServer(before.id));
    });

    test('keeps the row when an unnamed link gains a name', () async {
      await repository.refreshServers(remote, [
        vlessServer('vless://u@h:443', name: 'h'),
      ], isConnected: isNotConnected);
      final before = (await remoteRows()).single;

      await repository.refreshServers(remote, [
        named('vless://u@h:443', 'Named'),
      ], isConnected: isNotConnected);

      final after = (await remoteRows()).single;
      expect(after.id, before.id);
      expect(after.name, 'Named');
    });

    test('gives a changed credential a new row', () async {
      await repository.refreshServers(remote, [
        named('vless://u1@h:443', 'S'),
      ], isConnected: isNotConnected);
      final before = (await remoteRows()).single;
      await settings.setSelection(SelectedServer(before.id));

      await repository.refreshServers(remote, [
        named('vless://u2@h:443', 'S'),
      ], isConnected: isNotConnected);

      final after = await remoteRows();
      expect(after.single.rawLink, 'vless://u2@h:443#S');
      expect(after.single.id, isNot(before.id));
      expect(
        await settings.readSelection(),
        SelectedBalancer.ofProvider(remote),
      );
    });

    test('treats a reordered query as another server', () async {
      await repository.refreshServers(remote, [
        named('vless://u@h:443?a=1&b=2', 'S'),
      ], isConnected: isNotConnected);
      final before = (await remoteRows()).single;

      await repository.refreshServers(remote, [
        named('vless://u@h:443?b=2&a=1', 'S'),
      ], isConnected: isNotConnected);

      expect((await remoteRows()).single.id, isNot(before.id));
    });

    test('pairs nothing when two new links read the same', () async {
      await repository.refreshServers(remote, [
        named('vless://u@h:443', 'Old'),
      ], isConnected: isNotConnected);
      final before = (await remoteRows()).single;

      await repository.refreshServers(remote, [
        named('vless://u@h:443', 'One'),
        named('vless://u@h:443', 'Two'),
      ], isConnected: isNotConnected);

      final after = await remoteRows();
      expect(after, hasLength(2));
      expect(after.map((s) => s.id), isNot(contains(before.id)));
    });

    test('pairs nothing when two old rows read the same', () async {
      await repository.refreshServers(remote, [
        named('vless://u@h:443', 'One'),
        named('vless://u@h:443', 'Two'),
      ], isConnected: isNotConnected);
      final before = await remoteRows();

      await repository.refreshServers(remote, [
        named('vless://u@h:443', 'Three'),
      ], isConnected: isNotConnected);

      final after = await remoteRows();
      expect(after, hasLength(1));
      expect(before.map((s) => s.id), isNot(contains(after.single.id)));
    });

    test('keeps each id on its own link when the names swap', () async {
      await repository.refreshServers(remote, [
        named('vless://u@h:443', 'A'),
        named('vless://u@h:443', 'B'),
      ], isConnected: isNotConnected);
      final before = await remoteRows();

      await repository.refreshServers(remote, [
        named('vless://u@h:443', 'B'),
        named('vless://u@h:443', 'A'),
      ], isConnected: isNotConnected);

      final after = await remoteRows();
      for (final row in before) {
        expect(byLink(after, row.rawLink).id, row.id);
      }
    });

    test('two servers told apart by one field keep all of theirs', () async {
      Future<void> refresh(String options) => repository.refreshServers(
        remote,
        parseConfigBlob('''
base: &base {type: vless, server: a.test, port: 443, uuid: u, tls: true, network: ws}
proxies:
  - {<<: *base, name: One, servername: one.test, ws-opts: {path: /p, $options}}
  - {<<: *base, name: Two, servername: two.test, ws-opts: {path: /p, $options}}
''').servers,
        isConnected: isNotConnected,
      );
      await refresh('headers: {}');
      final before = await remoteRows();
      await (db.update(db.servers)..where(
        (row) => row.id.equals(before.last.id),
      )).write(const ServersCompanion(lastPingMs: Value(42)));
      await repository.toggleServerFavourite(before.last.id);
      await settings.setSelection(SelectedServer(before.last.id));

      await refresh(
        'max-early-data: 2048, early-data-header-name: Sec-WebSocket-Protocol',
      );

      final after = await remoteRows();
      expect(after.map((row) => row.id), before.map((row) => row.id));
      expect(after.last.rawLink, contains('two.test'));
      expect(after.last.rawLink, contains('ed%3D2048'));
      expect(after.last.favourite, isTrue);
      expect(after.last.lastPingMs, 42);
      expect(await settings.readSelection(), SelectedServer(after.last.id));
    });

    test('many renamed servers keep their rows', () async {
      List<ParsedServer> servers(String name) => [
        for (var index = 0; index < 600; index++)
          named('vless://u@h$index:443', '$name$index'),
      ];
      await repository.refreshServers(
        remote,
        servers('Old'),
        isConnected: isNotConnected,
      );
      final before = await remoteRows();
      await repository.refreshServers(
        remote,
        servers('New'),
        isConnected: isNotConnected,
      );
      final after = await remoteRows();
      expect(after.map((row) => row.id), before.map((row) => row.id));
      expect(after.first.name, 'New0');
    });

    group('a WireGuard server of a Clash subscription', () {
      const entry =
          'name: Node, type: wireguard, server: a.test, port: 1, '
          'private-key: a, public-key: b';

      Future<void> refresh(List<String> entries) async {
        final blob = parseConfigBlob(
          'proxies: [${entries.map((entry) => '{$entry}').join(', ')}]',
        );
        expect(blob.failures, isEmpty);
        await repository.refreshServers(
          remote,
          blob.servers,
          isConnected: isNotConnected,
        );
      }

      for (final gained in [
        'persistent-keepalive: 25',
        'amnezia-wg-option: {jc: 4, i1: "<b 0x01>"}',
        'amnezia-wg-option: {header-protection-key: k}',
        'peers: [{public-key: b, server: a.test, port: 1, allowed-ips: [0.0.0.0/0]}, '
            '{public-key: c, server: c.test, port: 1, allowed-ips: [10.0.0.0/8]}]',
      ]) {
        test('keeps its row, star, choice and rule with $gained', () async {
          final answer =
              parseConfigBlob('proxies: [{$entry, $gained}]').servers.single;
          await repository.refreshServers(
            remote,
            parseConfigBlob(answer.formerLink!).servers,
            isConnected: isNotConnected,
          );
          final before = (await remoteRows()).single;
          await repository.toggleServerFavourite(before.id);
          await settings.setSelection(SelectedServer(before.id));
          final group = await db.select(db.ruleGroups).getSingle();
          final rule = await db
              .into(db.rules)
              .insert(
                RulesCompanion.insert(
                  groupId: group.id,
                  kind: RuleKind.domain,
                  value: 'a.example',
                  outcome: RuleOutcome.route,
                ),
              );
          await db
              .into(db.ruleTargets)
              .insert(
                RuleTargetsCompanion.insert(
                  ruleId: Value(rule),
                  kind: RuleTargetKind.server,
                  serverId: Value(before.id),
                ),
              );

          await refresh(['$entry, $gained']);

          final after = (await remoteRows()).single;
          expect(after.rawLink, isNot(before.rawLink));
          expect(after.id, before.id);
          expect(after.favourite, isTrue);
          expect(await settings.readSelection(), SelectedServer(before.id));
          final target = await db.select(db.ruleTargets).getSingle();
          expect(target.serverId, before.id);
        });
      }

      test('is another server under another key', () async {
        await refresh([entry]);
        final before = (await remoteRows()).single;

        await refresh([
          '${entry.replaceFirst('private-key: a', 'private-key: c')}, mtu: 1280',
        ]);

        expect((await remoteRows()).single.id, isNot(before.id));
      });

      test('pairs with nothing when two entries hold its keys', () async {
        await refresh([entry]);
        final before = (await remoteRows()).single;

        await refresh(['$entry, mtu: 1280', '$entry, mtu: 1300']);

        final after = await remoteRows();
        expect(after.map((row) => row.id), isNot(contains(before.id)));
        expect(after, hasLength(2));
      });
    });

    test('gives a renamed link of the user a new row', () async {
      await repository.refreshServers(providerId, [
        named('vless://u@h:443', 'Mine'),
      ], isConnected: isNotConnected);
      final before = (await rows()).single;

      await repository.refreshServers(providerId, [
        named('vless://u@h:443', 'Theirs'),
      ], isConnected: isNotConnected);

      final after = await rows();
      expect(after.single.id, isNot(before.id));
      expect(after.single.name, 'Theirs');
    });
  });
}
