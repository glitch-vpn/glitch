// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/rule_content.dart';

import '../../support/console.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/results.dart';

const _address = 'https://panel.example/list/key?one=2';
const _same = 'https://PANEL.example:443/list/key?one=2#Title';
final _early = DateTime(2026);
final _late = DateTime(2026, 2);

void main() {
  late AppDatabase db;
  late ConfigRepository configs;
  late SettingsRepository settings;
  late ActiveConnection active;
  late int older;
  late int younger;
  late int first;
  late int second;

  Future<int> subscribe(String url, {DateTime? success}) async {
    final id = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: url == _same ? 'New' : 'Old',
            kind: ProviderKind.subscription,
          ),
        );
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            providerId: Value(id),
            url: url,
            lastSuccessAt: Value(success),
            lastFetchAt: Value(success),
            etag: const Value('validator'),
            lastModified: const Value('Monday'),
            trafficTotal: Value(id * 100),
          ),
        );
    return id;
  }

  ServersCompanion server(
    int provider,
    String key, {
    String name = 'Node',
    int place = 0,
  }) => ServersCompanion.insert(
    providerId: provider,
    rawLink: 'vless://$key@host.example:443#$name',
    protocol: ServerProtocol.vless,
    name: name,
    host: 'host.example',
    port: 443,
    addedAt: _early,
    sortIndex: Value(place),
  );

  Future<void> join() async => valueOf(await configs.joinSameAddress());
  Future<List<int>> owners() async => [
    for (final row in await db.select(db.subscriptions).get()) row.providerId,
  ];

  Future<int> groupFor(
    int? provider, {
    bool enabled = true,
    bool edited = true,
  }) => db
      .into(db.ruleGroups)
      .insert(
        RuleGroupsCompanion.insert(
          providerId: Value(provider),
          enabled: Value(enabled),
          position: const Value(7),
          providerContentEdited: Value(provider != null && edited),
          scopedToServerGroups: Value(provider == null),
        ),
      );

  Future<int> rule(
    int group,
    RuleTargetKind kind, {
    int? provider,
    int? server,
  }) async {
    final id = await db
        .into(db.rules)
        .insert(
          RulesCompanion.insert(
            groupId: group,
            kind: RuleKind.domain,
            value: 'test.example',
            outcome: RuleOutcome.route,
          ),
        );
    await db
        .into(db.ruleTargets)
        .insert(
          RuleTargetsCompanion.insert(
            ruleId: Value(id),
            kind: kind,
            serverId: Value(server),
            providerId: Value(provider),
            name: const Value('Node'),
          ),
        );
    return id;
  }

  Future<void> references(int provider, int node, int group) async {
    await db
        .into(db.ruleGroupScopes)
        .insert(
          RuleGroupScopesCompanion.insert(groupId: group, providerId: provider),
        );
    await rule(group, RuleTargetKind.server, server: node);
    await rule(group, RuleTargetKind.group, provider: provider);
    final chain = await rule(group, RuleTargetKind.chain);
    await db
        .into(db.ruleTargetHops)
        .insert(
          RuleTargetHopsCompanion.insert(
            ruleId: chain,
            position: 0,
            serverId: Value(node),
          ),
        );
    await db.into(db.servers).insert(server(provider, 'only-$provider'));
    await NoticeRepository(
      db,
    ).recordAnnouncement(provider, 'News $provider', at: _early);
  }

  Future<void> choose(int provider, int node, {bool auto = false}) async {
    await db
        .update(db.appSettings)
        .write(
          AppSettingsCompanion(
            selectedServerId: Value(auto ? null : node),
            updateServerId: Value(auto ? null : node),
            updateServerProviderId: Value(auto ? null : provider),
            selectedBalancerProviderId: Value(auto ? provider : null),
            updateBalancerProviderId: Value(auto ? provider : null),
          ),
        );
  }

  setUp(() async {
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (database) {
          database.createFunction(
            functionName: 'start_session',
            directOnly: false,
            function: (_) {
              active.preparing([second]);
              return null;
            },
          );
        },
      ),
    );
    settings = SettingsRepository(db);
    active = ActiveConnection(FakeVpnService(), settings);
    configs = ConfigRepository(db, active);
    await active.restored;
    older = await subscribe(_address, success: _early);
    younger = await subscribe(_same, success: _late);
    first = await db.into(db.servers).insert(server(older, 'shared', place: 9));
    second = await db.into(db.servers).insert(server(younger, 'shared'));
  });
  tearDown(() => db.close());

  test(
    'covers every foreign key to a provider or server in the store',
    () async {
      expect(
        (await db.customSelect('PRAGMA foreign_keys').getSingle())
            .data
            .values
            .single,
        1,
      );
      final covered = <String>{};
      for (final auto in [false, true]) {
        if (auto) {
          younger = await subscribe(_same);
          second = await db.into(db.servers).insert(server(younger, 'shared'));
        }
        await references(younger, second, await groupFor(null));
        await groupFor(younger);
        await choose(younger, second, auto: auto);
        final keys = <String>{};
        final expected = <String, int>{};
        for (final table in db.allTables) {
          final name = table.actualTableName;
          final foreign =
              await db.customSelect('PRAGMA foreign_key_list("$name")').get();
          for (final key in foreign) {
            final target = key.read<String>('table');
            if (target != 'servers' && target != 'providers') continue;
            final column = key.read<String>('from');
            final field = '$name.$column';
            keys.add(field);
            final id = target == 'servers' ? second : younger;
            final rows =
                await db
                    .customSelect('SELECT 1 FROM "$name" WHERE "$column" = $id')
                    .get();
            if (rows.isNotEmpty) {
              covered.add(field);
              expected[field] = target == 'servers' ? first : older;
            }
          }
        }
        await join();
        for (final MapEntry(key: field, value: id) in expected.entries) {
          final [table, column] = field.split('.');
          final rows =
              await db.customSelect('SELECT "$column" FROM "$table"').get();
          expect(
            rows.map((row) => row.data[column]),
            contains(id),
            reason: field,
          );
        }
        if (auto) expect(covered, keys);
      }
    },
  );

  for (final side in ['older', 'younger', 'both']) {
    test('keeps the targets, hops, notices and scopes on $side', () async {
      final group = await groupFor(null);
      if (side != 'younger') await references(older, first, group);
      if (side != 'older') await references(younger, second, group);
      final count = side == 'both' ? 2 : 1;
      await join();
      final targets = await db.select(db.ruleTargets).get();
      expect(targets.where((row) => row.serverId == first), hasLength(count));
      expect(targets.where((row) => row.providerId == older), hasLength(count));
      expect(
        (await db.select(db.ruleTargetHops).get()).map((row) => row.serverId),
        List.filled(count, first),
      );
      expect(
        (await db.select(db.ruleGroupScopes).getSingle()).providerId,
        older,
      );
      final notices = await db.select(db.notices).get();
      expect(notices.map((row) => row.providerId), List.filled(count, older));
      expect(notices.where((row) => row.withdrawnAt == null), hasLength(1));
      expect(await owners(), [older]);
    });

    test(
      'keeps switches, interval, fingerprint, pin and stars on $side',
      () async {
        for (final id in [older, younger]) {
          final changed = side == 'both' || (side == 'older') == (id == older);
          if (!changed) continue;
          await (db.update(db.providers)
            ..where((row) => row.id.equals(id))).write(
            ProvidersCompanion(
              pinned: const Value(true),
              fingerprint: Value('choice$id'),
              lastUsedAt: Value(id == older ? _early : _late),
            ),
          );
          await (db.update(db.servers)
            ..where((row) => row.providerId.equals(id))).write(
            ServersCompanion(
              favourite: const Value(true),
              countryCode: Value(id == older ? 'de' : 'tr'),
              pendingRemoval: const Value(true),
            ),
          );
          await (db.update(db.subscriptions)
            ..where((row) => row.providerId.equals(id))).write(
            SubscriptionsCompanion(
              refreshIntervalHours: Value(id == older ? 3 : 6),
              announceEnabled: const Value(false),
            ),
          );
        }
        await (db.update(db.providers)
          ..where((row) => row.id.equals(older))).write(
          const ProvidersCompanion(folded: Value(true), sortIndex: Value(11)),
        );
        final later = (await SubscriptionRepository(db).read(younger))!;
        await join();
        final kept =
            await (db.select(db.providers)
              ..where((row) => row.id.equals(older))).getSingle();
        expect(
          (kept.name, kept.folded, kept.sortIndex, kept.pinned),
          ('New', true, 11, true),
        );
        expect(
          kept.fingerprint,
          'choice${side == 'younger' ? younger : older}',
        );
        expect(kept.lastUsedAt, side == 'older' ? _early : _late);
        final node = await db.select(db.servers).getSingle();
        expect(
          (node.id, node.favourite, node.pendingRemoval, node.countryCode),
          (first, true, side == 'both', side == 'younger' ? 'tr' : 'de'),
        );
        expect(
          await db.select(db.subscriptions).getSingle(),
          later.copyWith(
            providerId: older,
            revision: 1,
            refreshIntervalHours: Value(side == 'younger' ? 6 : 3),
            announceEnabled: false,
            etag: const Value(null),
            lastModified: const Value(null),
            lastFetchAt: const Value(null),
          ),
        );
      },
    );
  }

  for (final fromOlder in [false, true]) {
    test(
      'keeps a dismissed announcement hidden when dismissed on ${fromOlder ? "older" : "younger"}',
      () async {
        final notices = NoticeRepository(db);
        for (final id in [older, younger]) {
          await notices.recordAnnouncement(id, 'Same', at: _early);
        }
        final dismissed =
            await (db.select(db.notices)..where(
              (row) => row.providerId.equals(fromOlder ? older : younger),
            )).getSingle();
        valueOf(await notices.dismiss([dismissed.id]));
        await join();
        expect(await notices.watchVisible().first, isEmpty);
        expect(await db.select(db.notices).get(), hasLength(2));
        expect(
          (await db.select(db.notices).get()).where(
            (n) => n.withdrawnAt == null,
          ),
          hasLength(1),
        );
      },
    );

    for (final auto in [false, true]) {
      test(
        'keeps the ${fromOlder ? "older" : "younger"} ${auto ? "Auto" : "server"} for Home and downloads',
        () async {
          await choose(
            fromOlder ? older : younger,
            fromOlder ? first : second,
            auto: auto,
          );
          await join();
          final row = await db.select(db.appSettings).getSingle();
          expect((
            row.selectedServerId,
            row.updateServerId,
            row.updateServerProviderId,
          ), auto ? (null, null, null) : (first, first, older));
          expect((
            row.selectedBalancerProviderId,
            row.updateBalancerProviderId,
          ), auto ? (older, older) : (null, null));
          expect(await owners(), [older]);
        },
      );
    }

    test(
      'keeps an edited disabled group belonging only to the ${fromOlder ? "older" : "younger"} subscription',
      () async {
        final source = fromOlder ? older : younger;
        final group = await groupFor(source, enabled: false);
        final target = await rule(
          group,
          RuleTargetKind.providerName,
          provider: source,
        );
        await join();
        final kept =
            await (db.select(db.ruleGroups)
              ..where((g) => g.providerId.isNotNull())).getSingle();
        expect(
          (kept.id, kept.providerId, kept.position, kept.enabled),
          (group, older, 7, false),
        );
        final row = await db.select(db.ruleTargets).getSingle();
        expect((row.ruleId, row.providerId, row.name), (target, older, 'Node'));
        expect(await owners(), [older]);
      },
    );
  }

  for (final olderIsLater in [false, true]) {
    test(
      'keeps the older group position when the latest is ${olderIsLater ? "older" : "younger"}',
      () async {
        final position = await groupFor(older);
        final other = await groupFor(younger);
        await (db.update(db.ruleGroups)..where(
          (row) => row.id.equals(position),
        )).write(const RuleGroupsCompanion(position: Value(1)));
        await (db.update(db.ruleGroups)..where(
          (row) => row.isDefault,
        )).write(const RuleGroupsCompanion(position: Value(2)));
        if (olderIsLater) {
          await (db.update(db.subscriptions)
            ..where((row) => row.providerId.equals(older))).write(
            SubscriptionsCompanion(lastSuccessAt: Value(DateTime(2027))),
          );
        }
        await join();
        final groups = await RuleRepository(db).loadGroups();
        expect(groups.first.group.id, olderIsLater ? position : other);
        expect(groups.first.group.position, 1);
        expect(groups.last.group.isDefault, isTrue);
      },
    );
  }

  for (final tied in [false, true]) {
    test(
      'a dismissed announcement stays dismissed when successes ${tied ? "tie" : "differ"}',
      () async {
        if (tied) {
          await db
              .update(db.subscriptions)
              .write(SubscriptionsCompanion(lastSuccessAt: Value(_late)));
        }
        final notices = NoticeRepository(db);
        await notices.recordAnnouncement(older, 'A', at: _early);
        await notices.recordAnnouncement(younger, 'B', at: _late);
        final latest = (await db.select(db.notices).get()).singleWhere(
          (n) => n.body == 'B',
        );
        valueOf(await notices.dismiss([latest.id]));
        await join();
        await notices.recordAnnouncement(older, 'B', at: DateTime(2027));
        final standing = (await db.select(db.notices).get()).singleWhere(
          (n) => n.withdrawnAt == null,
        );
        expect(standing.id, latest.id);
        expect(standing.dismissedAt, isNotNull);
        expect(await notices.unpushed(), isEmpty);
      },
    );
  }

  test(
    'an ended list with an obsolete provider profile joins without another fetch',
    () async {
      final rules = RuleRepository(db);
      for (final id in [older, younger]) {
        valueOf(
          await rules.replaceProviderGroup(
            id,
            RuleGroupContent(
              dnsServers: '["192.0.2.$id"]',
              rules: [
                RuleSpec(
                  kind: RuleKind.domain,
                  value: 'node$id.example',
                  outcome: RuleOutcome.direct,
                ),
              ],
            ),
          ),
        );
      }
      await (db.update(db.subscriptions)
        ..where((row) => row.providerId.equals(older))).write(
        const SubscriptionsCompanion(state: Value(SubscriptionState.ended)),
      );
      await join();
      expect(await owners(), [older]);
      final group = (await rules.loadGroups()).singleWhere(
        (g) => g.group.providerId == older,
      );
      expect(group.group.dnsServers, '["192.0.2.$younger"]');
      expect(group.rules.single.value, 'node$younger.example');
    },
  );

  test(
    'keeps the later group switched off if the earlier one was off',
    () async {
      await groupFor(older, enabled: false, edited: false);
      final later = await groupFor(younger);
      await rule(later, RuleTargetKind.server, server: second);
      await join();
      final group =
          await (db.select(db.ruleGroups)
            ..where((row) => row.providerId.isNotNull())).getSingle();
      expect(
        (group.id, group.enabled, group.providerId),
        (later, false, older),
      );
      expect((await db.select(db.ruleTargets).getSingle()).serverId, first);
    },
  );

  test(
    'leaves two groups intact when deleting one would lose a rule',
    () async {
      await rule(await groupFor(older), RuleTargetKind.server, server: first);
      await rule(
        await groupFor(younger),
        RuleTargetKind.group,
        provider: younger,
      );
      await join();
      expect(await owners(), [older, younger]);
      expect(await db.select(db.rules).get(), hasLength(2));
    },
  );

  test(
    'combines identical provider rules after matching their targets',
    () async {
      await rule(await groupFor(older), RuleTargetKind.server, server: first);
      final later = await rule(
        await groupFor(younger),
        RuleTargetKind.server,
        server: second,
      );
      await join();
      expect(await owners(), [older]);
      expect((await db.select(db.rules).getSingle()).id, later);
      expect((await db.select(db.ruleTargets).getSingle()).serverId, first);
    },
  );

  test('keeps a chain through both copies usable', () async {
    final chain = await rule(await groupFor(null), RuleTargetKind.chain);
    for (final (position, id) in [first, second].indexed) {
      await db
          .into(db.ruleTargetHops)
          .insert(
            RuleTargetHopsCompanion.insert(
              ruleId: chain,
              position: position,
              serverId: Value(id),
            ),
          );
    }
    await join();
    expect(
      (await db.select(db.ruleTargetHops).get()).map((hop) => hop.serverId),
      [first, second],
    );
    expect(await owners(), [older, younger]);
  });

  test(
    'keeps a named target when only the younger list uses that name',
    () async {
      await (db.update(db.servers)..where((row) => row.id.equals(first))).write(
        const ServersCompanion(
          name: Value('Other'),
          rawLink: Value('vless://shared@host.example:443#Other'),
        ),
      );
      await rule(
        await groupFor(younger),
        RuleTargetKind.providerName,
        provider: younger,
      );
      await join();
      expect(await owners(), [older]);
      final target = await db.select(db.ruleTargets).getSingle();
      expect((target.providerId, target.name), (older, 'Node'));
      final node =
          await (db.select(db.servers)
            ..where((row) => row.name.equals('Node'))).getSingle();
      expect(node.providerId, older);
    },
  );

  for (final change in ['delete rule', 'clear DNS']) {
    test(
      'a provider update can supersede a local edit but a join cannot: $change',
      () async {
        final rules = RuleRepository(db);
        const profile = RuleGroupContent(
          dnsServers: '["192.0.2.1"]',
          rules: [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'node.example',
              outcome: RuleOutcome.direct,
            ),
          ],
        );
        for (final id in [older, younger]) {
          valueOf(await rules.replaceProviderGroup(id, profile));
        }
        final group = (await rules.loadGroups()).singleWhere(
          (g) => g.group.providerId == older,
        );
        if (change == 'delete rule') {
          valueOf(await rules.deleteRule(group.rules.single.id));
        } else {
          valueOf(await rules.setGroupDnsServers(group.group.id, null));
        }
        await join();
        expect(await owners(), [older, younger]);
        valueOf(await rules.replaceProviderGroup(older, profile));
        await join();
        expect(await owners(), [older]);
      },
    );
  }

  test(
    'keeps the earlier routing group when it holds distinct DNS settings',
    () async {
      final group = await groupFor(older);
      await groupFor(younger);
      await (db.update(db.ruleGroups)..where(
        (row) => row.id.equals(group),
      )).write(const RuleGroupsCompanion(dnsServers: Value('["192.0.2.1"]')));
      await join();
      expect(await owners(), [older, younger]);
    },
  );

  for (final auto in [false, true]) {
    test(
      'keeps ${auto ? "Auto" : "a server"} picked from Favourites',
      () async {
        valueOf(await configs.toggleServerFavourite(second));
        valueOf(
          await settings.setSelection(
            auto
                ? const SelectedBalancer(GroupKey.favourites)
                : SelectedServer(second, pickedFrom: GroupKey.favourites),
          ),
        );
        await join();
        expect((await db.select(db.servers).getSingle()).favourite, true);
        expect(
          await settings.readSelection(),
          auto
              ? const SelectedBalancer(GroupKey.favourites)
              : SelectedServer(first, pickedFrom: GroupKey.favourites),
        );
      },
    );
  }

  test(
    'pairs a rename but keeps ambiguous names and unique rows in order',
    () async {
      final renamed = await db
          .into(db.servers)
          .insert(server(older, 'rename', name: 'New'));
      final old = await db
          .into(db.servers)
          .insert(server(younger, 'rename', name: 'Old'));
      await choose(younger, old);
      final a = await db
          .into(db.servers)
          .insert(server(older, 'ambiguous', name: 'A'));
      final c = await db
          .into(db.servers)
          .insert(server(younger, 'ambiguous', name: 'C', place: 2));
      final b = await db
          .into(db.servers)
          .insert(server(younger, 'ambiguous', name: 'B', place: 1));
      await configs.loadProviders();
      await join();
      final kept = (await configs.loadProvider(older))!;
      expect(kept.servers.map((s) => s.id), [renamed, a, first, b, c]);
      expect(kept.servers.last.sortIndex, 11);
      expect(await settings.readSelection(), SelectedServer(renamed));
      expect(await configs.loadProvider(younger), isNull);
    },
  );

  test(
    'moves thousands of rows and redirects a choice on the last twin',
    () async {
      await db.batch((batch) {
        for (var i = 0; i < 2200; i++) {
          if (i.isOdd) batch.insert(db.servers, server(older, 'node$i'));
          batch.insert(db.servers, server(younger, 'node$i'));
        }
      });
      final rows = await db.select(db.servers).get();
      await choose(younger, rows.last.id);
      await join();
      expect(await db.select(db.servers).get(), hasLength(2201));
      expect(
        await settings.readSelection(),
        SelectedServer(rows[rows.length - 2].id),
      );
    },
  );

  test(
    'uses the latest success across three copies and retries an ended list in full',
    () async {
      await subscribe(_address);
      await (db.update(db.subscriptions)
        ..where((row) => row.providerId.equals(younger))).write(
        const SubscriptionsCompanion(state: Value(SubscriptionState.ended)),
      );
      final events = <void>[];
      final subscription = configs.selectionInputChanges.listen(events.add);
      addTearDown(subscription.cancel);
      await join();
      await join();
      await pumpEventQueue();
      final row = await db.select(db.subscriptions).getSingle();
      expect(
        (row.providerId, row.url, row.state),
        (older, _same, SubscriptionState.transient),
      );
      expect((row.lastFetchAt, row.etag, row.lastModified), (null, null, null));
      expect(events, hasLength(2));
    },
  );

  test(
    'finds the oldest owner and leaves other paths, keys, queries and invalid addresses alone',
    () async {
      final repository = SubscriptionRepository(db);
      final others = [
        for (final url in [
          'https://panel.example/other/key?one=2',
          'https://panel.example/list/other?one=2',
          'https://panel.example/list/key?one=3',
          'https://[',
          'https://[',
        ])
          await subscribe(url),
      ];
      expect((await repository.storedAt(_same))?.providerId, older);
      expect(await repository.storedAt('https://['), isNull);
      await join();
      expect(await owners(), [older, ...others]);
    },
  );

  for (final session in ['older', 'younger', 'both', 'starting']) {
    test('waits while a session is on $session', () async {
      if (session == 'starting') {
        active.preparing([second]);
      } else {
        await active.started([
          if (session != 'younger') first,
          if (session != 'older') second,
        ]);
      }
      await join();
      expect(await owners(), [older, younger]);
      active.ended();
      await active.recorded;
      await join();
      expect(await owners(), [older]);
    });
  }

  test(
    'waits for the record and checks the session again after acquiring the transaction',
    () async {
      final replay = Completer<void>();
      active = ActiveConnection(
        FakeVpnService(),
        settings,
        replayed: replay.future,
      );
      configs = ConfigRepository(db, active);
      final joining = join();
      await pumpEventQueue();
      expect(await owners(), [older, younger]);
      await db.transaction(() async {
        replay.complete();
        await pumpEventQueue();
        active.preparing([second]);
      });
      await joining;
      expect(await owners(), [older, younger]);
    },
  );

  test(
    'rolls back a join if preparation begins during the last delete',
    () async {
      await db.customStatement(
        'CREATE TRIGGER starting AFTER DELETE ON providers BEGIN SELECT start_session(); END',
      );
      await join();
      expect(active.isLive, isTrue);
      expect(await owners(), [older, younger]);
    },
  );

  group('a refused write', () {
    silenceDebugPrint();
    test('a failed join still sweeps pending servers', () async {
      await (db.update(db.servers)..where(
        (row) => row.id.equals(second),
      )).write(const ServersCompanion(pendingRemoval: Value(true)));
      await db.customStatement(
        "CREATE TRIGGER refuse BEFORE DELETE ON providers BEGIN SELECT RAISE(ABORT, 'test'); END",
      );
      valueOf(await configs.settleUnseenSessionEnd());
      expect(await owners(), [older, younger]);
      expect(
        (await db.select(db.servers).get()).map((server) => server.id),
        isNot(contains(second)),
      );
    });
    for (final operation in [
      'UPDATE ON servers',
      'DELETE ON servers',
      'UPDATE ON app_settings',
      'UPDATE ON rule_targets',
      'UPDATE ON rule_target_hops',
      'UPDATE ON rule_group_scopes',
      'UPDATE ON rule_groups',
      'DELETE ON rule_groups',
      'UPDATE ON notices',
      'UPDATE ON subscriptions',
      'UPDATE ON providers',
      'DELETE ON providers',
    ]) {
      test('rolls back $operation without announcing a change', () async {
        await choose(younger, second);
        await references(younger, second, await groupFor(null));
        await groupFor(older);
        await groupFor(younger);
        final signals = <void>[];
        final changes = configs.selectionInputChanges.listen(signals.add);
        final resets = configs.updateRouteResets.listen(signals.add);
        addTearDown(changes.cancel);
        addTearDown(resets.cancel);
        Future<List<Object>> snapshot() async => [
          for (final table in db.allTables) await db.select(table).get(),
        ];
        final before = await snapshot();
        await db.customStatement(
          "CREATE TRIGGER refused BEFORE $operation BEGIN SELECT RAISE(ABORT, 'refused'); END",
        );
        expect(
          failureOf(await configs.joinSameAddress()),
          isA<StoreUnavailable>(),
        );
        await pumpEventQueue();
        expect(await snapshot(), before);
        expect(signals, isEmpty);
      });
    }
  });
}
