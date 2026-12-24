// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_fetcher.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/geo/geo_group_fetcher.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/geo/geo_rule_validation.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/rule_content.dart';

import '../../support/geo_dat_fixtures.dart';
import '../../support/held_rule_reads.dart';
import '../../support/results.dart';

class _RecordingInterceptor extends QueryInterceptor {
  bool recording = false;
  final List<String> geoTagsRead = [];
  int ruleGroupQueries = 0;
  int totalSelectRows = 0;
  int ruleUpdates = 0;
  int geoTagUpdates = 0;

  void reset() {
    geoTagsRead.clear();
    ruleGroupQueries = 0;
    totalSelectRows = 0;
    ruleUpdates = 0;
    geoTagUpdates = 0;
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final rows = await executor.runSelect(statement, args);
    if (recording) {
      totalSelectRows += rows.length;
      if (statement.contains('geo_tags')) {
        for (final row in rows) {
          final tag = row['tag'];
          if (tag is String) geoTagsRead.add(tag);
        }
      }
      if (statement.contains('FROM "rule_groups"') ||
          statement.contains('FROM rule_groups')) {
        ruleGroupQueries++;
      }
    }
    return rows;
  }

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (recording) {
      if (statement.contains('UPDATE "rules"') ||
          statement.contains('UPDATE rules')) {
        ruleUpdates++;
      }
      if (statement.contains('UPDATE "geo_tags"') ||
          statement.contains('UPDATE geo_tags')) {
        geoTagUpdates++;
      }
    }
    return executor.runUpdate(statement, args);
  }

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) async {
    if (recording) {
      for (final statement in statements.statements) {
        if (statement.contains('UPDATE "rules"') ||
            statement.contains('UPDATE rules')) {
          ruleUpdates++;
        }
      }
    }
    return executor.runBatched(statements);
  }
}

class _StubGeoFetcher implements GeoFetcher {
  @override
  Future<GeoFetchResult> fetch(
    GeoSource source, {
    required UpdateOwner owner,
    required GeoTagKind kind,
    required Set<String> wanted,
    void Function(int received, int total)? onProgress,
  }) async => GeoNotModified(source.id);
}

/// The file a source names as held, empty, for a row that records no bytes.
Future<void> _keepBytes(Directory cache, String digest) async =>
    (await GeoBlobStore(() async => cache).fileFor(digest)).create();

void main() {
  group('narrow rule-group queries and shared watch stream', () {
    test(
      'scoped groups with chain targets read linearly rather than K x R rows',
      () async {
        final interceptor = _RecordingInterceptor();
        final db = AppDatabase(
          NativeDatabase.memory().interceptWith(interceptor),
        );
        addTearDown(db.close);
        final rules = RuleRepository(db);
        final defaultGroupId = await rules.defaultGroupId();

        final providerIds = <int>[];
        final serverIds = <int>[];
        for (var i = 0; i < 5; i++) {
          final providerId = await db
              .into(db.providers)
              .insert(
                ProvidersCompanion.insert(
                  name: 'Provider $i',
                  kind: ProviderKind.subscription,
                ),
              );
          providerIds.add(providerId);
          final serverId = await db
              .into(db.servers)
              .insert(
                ServersCompanion.insert(
                  providerId: providerId,
                  rawLink: 'vless://id$i@host$i.example:443#S$i',
                  protocol: ServerProtocol.vless,
                  name: 'S$i',
                  host: 'host$i.example',
                  port: 443,
                  addedAt: DateTime.utc(2026, 12, 14),
                ),
              );
          serverIds.add(serverId);
        }

        valueOf(
          await rules.setGroupAppliesToServerGroups(
            defaultGroupId,
            providerIds.toSet(),
          ),
        );
        valueOf(
          await rules.replaceGroupRules(defaultGroupId, [
            for (var i = 0; i < 200; i++)
              RuleSpec(
                kind: RuleKind.domain,
                value: 'scoped$i.example',
                outcome: RuleOutcome.proxy,
              ),
          ]),
        );
        valueOf(
          await rules.addRule(
            groupId: defaultGroupId,
            kind: RuleKind.domain,
            value: 'chain.example',
            outcome: RuleOutcome.route,
            target: RouteTarget.chain([
              RouteHop(serverId: serverIds[0], label: 'S0'),
              RouteHop(serverId: serverIds[1], label: 'S1'),
              RouteHop(serverId: serverIds[2], label: 'S2'),
            ]),
          ),
        );

        interceptor.reset();
        interceptor.recording = true;
        final loaded = await rules.loadGroups();
        interceptor.recording = false;

        final group = loaded.single;
        expect(group.serverGroupIds, providerIds.toSet());
        expect(group.rules, hasLength(201));
        expect(group.targets.values.single.hops, hasLength(3));
        // 1 group + 201 rules + 5 scopes + 3 target-hop rows = 210, not 5 * 201 * 3.
        expect(interceptor.totalSelectRows, lessThan(250));
      },
    );

    test('five watchers share one load per change', () async {
      final interceptor = _RecordingInterceptor();
      final db = AppDatabase(
        NativeDatabase.memory().interceptWith(interceptor),
      );
      addTearDown(db.close);
      final rules = RuleRepository(db);
      final defaultGroupId = await rules.defaultGroupId();

      final received = List.generate(5, (_) => <List<RuleGroupWithRules>>[]);
      final subscriptions = <StreamSubscription<List<RuleGroupWithRules>>>[];

      interceptor.reset();
      interceptor.recording = true;
      for (var i = 0; i < 5; i++) {
        subscriptions.add(rules.watchGroups().listen(received[i].add));
      }
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(interceptor.ruleGroupQueries, 1);
      for (final list in received) {
        expect(list, hasLength(1));
      }

      interceptor.reset();
      valueOf(
        await rules.addRule(
          groupId: defaultGroupId,
          kind: RuleKind.domain,
          value: 'shared.example',
          outcome: RuleOutcome.proxy,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      interceptor.recording = false;

      // 1 query in _present + 1 shared reload for all five watchers.
      expect(interceptor.ruleGroupQueries, 2);
      for (final list in received) {
        expect(list.last.single.rules, hasLength(1));
      }

      for (final sub in subscriptions) {
        await sub.cancel();
      }
      expect((await rules.watchGroups().first).single.rules, hasLength(1));
    });

    test('a paused watcher receives only the newest state on resume', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final rules = RuleRepository(db);
      final defaultGroupId = await rules.defaultGroupId();

      final emissions = <int>[];
      final sub = rules.watchGroups().listen(
        (groups) => emissions.add(groups.single.rules.length),
      );
      addTearDown(sub.cancel);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(emissions, [0]);

      sub.pause();
      for (var i = 0; i < 20; i++) {
        valueOf(
          await rules.addRule(
            groupId: defaultGroupId,
            kind: RuleKind.domain,
            value: 'paused$i.example',
            outcome: RuleOutcome.proxy,
          ),
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(emissions, [0]);

      sub.resume();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(emissions, [0, 20]);
    });

    test(
      'a watcher joining during a reload does not receive stale pre-write groups',
      () async {
        final reads = HeldRuleReads();
        final db = reads.database;
        addTearDown(db.close);
        final rules = RuleRepository(db);
        final defaultGroupId = await rules.defaultGroupId();

        final firstEmissions = <int>[];
        final firstSub = rules.watchGroups().listen(
          (groups) => firstEmissions.add(groups.single.rules.length),
        );
        addTearDown(firstSub.cancel);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(firstEmissions, [0]);

        // Write a rule, then hold the triggered reload mid-flight.
        reads.hold();
        valueOf(
          await rules.addRule(
            groupId: defaultGroupId,
            kind: RuleKind.domain,
            value: 'fresh.example',
            outcome: RuleOutcome.proxy,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        final lateEmissions = <int>[];
        final lateSub = rules.watchGroups().listen(
          (groups) => lateEmissions.add(groups.single.rules.length),
        );
        addTearDown(lateSub.cancel);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(lateEmissions, isEmpty);

        reads.release();
        await Future<void>.delayed(const Duration(milliseconds: 40));
        expect(lateEmissions, [1]);
      },
    );

    test(
      'a read that a later write has overtaken is given to nobody',
      () async {
        final reads = HeldRuleReads();
        final db = reads.database;
        addTearDown(db.close);
        final rules = RuleRepository(db);
        final defaultGroupId = await rules.defaultGroupId();
        Future<void> block(String site) async => valueOf(
          await rules.addRule(
            groupId: defaultGroupId,
            kind: RuleKind.domain,
            value: site,
            outcome: RuleOutcome.reject,
          ),
        );
        final emissions = <int>[];
        final sub = rules.watchGroups().listen(
          (groups) => emissions.add(groups.single.rules.length),
        );
        addTearDown(sub.cancel);
        await pumpEventQueue();
        expect(emissions, [0]);

        reads.hold();
        await block('one.example');
        await pumpEventQueue();
        expect(reads.held, 1);
        await block('two.example');
        final joined = rules.watchGroups().first;
        reads.release();

        expect((await joined).single.rules, hasLength(2));
        expect(emissions, [0, 2]);
      },
    );

    test('a watcher that joins after a read has failed gets a read of its own, '
        'or the failure', () async {
      final reads = HeldRuleReads();
      final db = reads.database;
      addTearDown(db.close);
      final rules = RuleRepository(db);
      final defaultGroupId = await rules.defaultGroupId();
      final emissions = <int>[];
      final failures = <Object>[];
      final sub = rules.watchGroups().listen(
        (groups) => emissions.add(groups.single.rules.length),
        onError: failures.add,
      );
      addTearDown(sub.cancel);
      await pumpEventQueue();

      reads.refuses = true;
      valueOf(
        await rules.addRule(
          groupId: defaultGroupId,
          kind: RuleKind.domain,
          value: 'one.example',
          outcome: RuleOutcome.reject,
        ),
      );
      await pumpEventQueue();
      expect(failures, [isA<StoreFailure>()]);

      await expectLater(
        rules.watchGroups().first.timeout(const Duration(seconds: 5)),
        throwsA(isA<StoreFailure>()),
      );
      reads.refuses = false;
      final joined = await rules.watchGroups().first.timeout(
        const Duration(seconds: 5),
      );

      expect(joined.single.rules, hasLength(1));
      expect(emissions, [0, 1]);
    });
  });

  group('mixed-case geo tag matching', () {
    test(
      'matches mixed-case stored tags across repository, validation, and buildAssets',
      () async {
        final db = AppDatabase.inMemory();
        final tempDir = await Directory.systemTemp.createTemp('glitch-mixed-');
        addTearDown(() async {
          await db.close();
          if (await tempDir.exists()) await tempDir.delete(recursive: true);
        });

        final rules = RuleRepository(db);
        final geo = GeoRepository(db);
        final blobs = GeoBlobStore(() async => tempDir);
        final pipeline = GeoPipeline(
          fetcher: _StubGeoFetcher(),
          blobStore: blobs,
          repository: geo,
          rules: rules,
          cacheDirectory: () async => tempDir,
          supportDirectory: () async => tempDir,
        );

        const geositeUrl = 'https://provider.example/geosite.dat';
        final defaultGroupId = await rules.defaultGroupId();
        valueOf(
          await rules.setUserGeoUrls(geoipUrl: null, geositeUrl: geositeUrl),
        );
        final source = valueOf(await geo.ensureSource(geositeUrl));
        final scratch = await blobs.createScratch();
        final bytes = datOf([record('Ru-Held')]);
        await scratch.writeAsBytes(bytes);
        final sha = 'a' * 64;
        await blobs.adopt(scratch, sha);

        valueOf(
          await geo.recordFetch(
            source.id,
            sha256: sha,
            bytes: bytes.length,
            at: DateTime.utc(2026, 12, 14),
            tags: const [
              GeoTagSpec(
                kind: GeoTagKind.site,
                tag: 'Ru-Held',
                entries: 1,
                bytes: 10,
                held: true,
              ),
              GeoTagSpec(
                kind: GeoTagKind.site,
                tag: 'Ru-Blocked',
                entries: 1,
                bytes: 10,
                held: false,
              ),
            ],
          ),
        );

        expect(
          await geo.wantedButNotHeld(source.id, const {
            'ru-blocked',
          }, kind: GeoTagKind.site),
          {'ru-blocked'},
        );
        expect(
          await geo.heldButNotWanted(source.id, const {
            'ru-held',
          }, kind: GeoTagKind.site),
          isEmpty,
        );
        expect(
          await geo.heldButNotWanted(
            source.id,
            const {},
            kind: GeoTagKind.site,
          ),
          {'ru-held'},
        );

        valueOf(
          await rules.addRule(
            groupId: defaultGroupId,
            kind: RuleKind.geosite,
            value: 'ru-held',
            outcome: RuleOutcome.direct,
          ),
        );
        valueOf(
          await rules.addRule(
            groupId: defaultGroupId,
            kind: RuleKind.geosite,
            value: 'ru-blocked',
            outcome: RuleOutcome.reject,
          ),
        );

        final storedRules = (await rules.loadGroups()).single.rules;
        final heldRule = storedRules.firstWhere((r) => r.value == 'ru-held');
        final blockedRule = storedRules.firstWhere(
          (r) => r.value == 'ru-blocked',
        );
        expect(recordedGeoStatus(heldRule), GeoRuleStatus.ok);
        expect(
          recordedGeoStatus(blockedRule),
          GeoRuleStatus.unknownNoInventory,
        );

        final built = await pipeline.buildAssets(
          geositeFiles: [
            const GeoFileTags(url: geositeUrl, tags: {'ru-held', 'ru-blocked'}),
          ],
        );
        expect(valueOf(built).geositeFiles.single.waiting, {'ru-blocked'});
      },
    );
  });

  group('geo settle and tag lookups', () {
    test(
      'settleHeld with groups reads no rule_groups and no unnamed geo_tags',
      () async {
        final interceptor = _RecordingInterceptor();
        final db = AppDatabase(
          NativeDatabase.memory().interceptWith(interceptor),
        );
        final tempDir = await Directory.systemTemp.createTemp('glitch-settle-');
        addTearDown(() async {
          await db.close();
          if (await tempDir.exists()) await tempDir.delete(recursive: true);
        });

        final rules = RuleRepository(db);
        final geo = GeoRepository(db);
        final pipeline = GeoPipeline(
          fetcher: _StubGeoFetcher(),
          blobStore: GeoBlobStore(() async => tempDir),
          repository: geo,
          rules: rules,
          cacheDirectory: () async => tempDir,
          supportDirectory: () async => tempDir,
        );

        const geositeUrl = 'https://provider.example/geosite.dat';
        final defaultGroupId = await rules.defaultGroupId();
        valueOf(
          await rules.setUserGeoUrls(geoipUrl: null, geositeUrl: geositeUrl),
        );
        final source = valueOf(await geo.ensureSource(geositeUrl));
        valueOf(
          await geo.recordFetch(
            source.id,
            sha256: 'held-sha',
            bytes: 0,
            at: DateTime.utc(2026, 12, 14),
            tags: [
              const GeoTagSpec(
                kind: GeoTagKind.site,
                tag: 'RU',
                entries: 1,
                bytes: 10,
                held: true,
              ),
              for (var i = 0; i < 500; i++)
                GeoTagSpec(
                  kind: GeoTagKind.site,
                  tag: 'other$i',
                  entries: 1,
                  bytes: 10,
                  held: false,
                ),
            ],
          ),
        );
        valueOf(
          await rules.addRule(
            groupId: defaultGroupId,
            kind: RuleKind.geosite,
            value: 'ru',
            outcome: RuleOutcome.direct,
          ),
        );

        await _keepBytes(tempDir, 'held-sha');

        final groups = await rules.loadGroups();
        interceptor.reset();
        interceptor.recording = true;
        final hold = await pipeline.settleHeld(
          geositeUrl,
          GeoTagKind.site,
          groups: groups,
        );
        interceptor.recording = false;

        expect(hold, GeoHold.current);
        expect(interceptor.ruleGroupQueries, 0);
        expect(interceptor.geoTagsRead, isEmpty);
      },
    );
  });

  group('batched and set-based writes', () {
    test('recordGeoTagChecks updates rules in set-based statements', () async {
      final interceptor = _RecordingInterceptor();
      final db = AppDatabase(
        NativeDatabase.memory().interceptWith(interceptor),
      );
      addTearDown(db.close);
      final rules = RuleRepository(db);
      final geo = GeoRepository(db);
      final defaultGroupId = await rules.defaultGroupId();
      const geositeUrl = 'https://provider.example/geosite.dat';

      valueOf(
        await rules.setUserGeoUrls(geoipUrl: null, geositeUrl: geositeUrl),
      );
      valueOf(
        await rules.replaceGroupRules(defaultGroupId, [
          for (var i = 0; i < 20; i++)
            RuleSpec(
              kind: RuleKind.geosite,
              value: i < 10 ? 'present$i' : 'missing$i',
              outcome: RuleOutcome.direct,
            ),
        ]),
      );

      final source = valueOf(await geo.ensureSource(geositeUrl));
      interceptor.reset();
      interceptor.recording = true;
      valueOf(
        await geo.replaceTags(source.id, [
          for (var i = 0; i < 10; i++)
            GeoTagSpec(
              kind: GeoTagKind.site,
              tag: 'present$i',
              entries: 1,
              bytes: 10,
            ),
        ]),
      );
      interceptor.recording = false;

      // 10 rules -> true, 10 rules -> false: two set-based UPDATEs, not 20.
      expect(interceptor.ruleUpdates, 2);
      final stored = (await rules.loadGroups()).single.rules;
      expect(stored.where((r) => r.geoTagPresent == true), hasLength(10));
      expect(stored.where((r) => r.geoTagPresent == false), hasLength(10));
    });

    test('recordShrink clears dropped held tags in one statement', () async {
      final interceptor = _RecordingInterceptor();
      final db = AppDatabase(
        NativeDatabase.memory().interceptWith(interceptor),
      );
      addTearDown(db.close);
      final geo = GeoRepository(db);
      final source = valueOf(
        await geo.ensureSource('https://provider.example/geoip.dat'),
      );
      valueOf(
        await geo.recordFetch(
          source.id,
          sha256: 'v1',
          bytes: 500,
          at: DateTime.utc(2026, 12, 14),
          tags: [
            for (var i = 0; i < 100; i++)
              GeoTagSpec(
                kind: GeoTagKind.ip,
                tag: 'TAG$i',
                entries: 1,
                bytes: 5,
                held: true,
              ),
          ],
        ),
      );

      interceptor.reset();
      interceptor.recording = true;
      final shrunk = valueOf(
        await geo.recordShrink(
          source.id,
          from: 'v1',
          sha256: 'v2',
          bytes: 50,
          kept: const {'tag0', 'tag1'},
        ),
      );
      interceptor.recording = false;

      expect(shrunk, isTrue);
      expect(interceptor.geoTagUpdates, 1);
      final held = (await geo.tags(source.id)).where((t) => t.held).toList();
      expect(held.map((t) => t.tag), ['TAG0', 'TAG1']);
    });

    test(
      'replaceGroupRules skips unchanged sort indices and batches writes',
      () async {
        final interceptor = _RecordingInterceptor();
        final db = AppDatabase(
          NativeDatabase.memory().interceptWith(interceptor),
        );
        addTearDown(db.close);
        final rules = RuleRepository(db);
        final defaultGroupId = await rules.defaultGroupId();

        final initial = [
          for (var i = 0; i < 50; i++)
            RuleSpec(
              kind: RuleKind.domain,
              value: 'rule$i.example',
              outcome: RuleOutcome.proxy,
            ),
        ];
        valueOf(await rules.replaceGroupRules(defaultGroupId, initial));

        interceptor.reset();
        interceptor.recording = true;
        valueOf(
          await rules.replaceGroupRules(defaultGroupId, [
            ...initial,
            const RuleSpec(
              kind: RuleKind.domain,
              value: 'rule50.example',
              outcome: RuleOutcome.proxy,
            ),
          ]),
        );
        interceptor.recording = false;

        expect(interceptor.ruleUpdates, 0);
        expect((await rules.loadGroups()).single.rules, hasLength(51));
      },
    );
  });

  test(
    'one rule edit on a 5 000-rule profile reads no geo tag of an unnamed category',
    () async {
      final interceptor = _RecordingInterceptor();
      final db = AppDatabase(
        NativeDatabase.memory().interceptWith(interceptor),
      );
      final rules = RuleRepository(db);
      final geo = GeoRepository(db);
      final tempDir = await Directory.systemTemp.createTemp('glitch-b0706-');
      addTearDown(() async {
        await db.close();
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      const geoipUrl = 'https://provider.example/geoip.dat';
      const geositeUrl = 'https://provider.example/geosite.dat';

      final providerId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Scale provider',
              kind: ProviderKind.subscription,
            ),
          );
      await db
          .into(db.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
              providerId: Value(providerId),
              url: 'https://provider.example/sub',
            ),
          );

      final geositeSource = valueOf(await geo.ensureSource(geositeUrl));
      final geoipSource = valueOf(await geo.ensureSource(geoipUrl));
      final now = DateTime.utc(2026, 12, 14);
      valueOf(
        await geo.recordFetch(
          geositeSource.id,
          sha256: 'geosite-sha',
          bytes: 0,
          at: now,
          tags: [
            for (var i = 0; i < 1500; i++)
              GeoTagSpec(
                kind: GeoTagKind.site,
                tag: 'site$i',
                entries: 10,
                bytes: 100,
                held: i < 5,
              ),
          ],
        ),
      );
      valueOf(
        await geo.recordFetch(
          geoipSource.id,
          sha256: 'geoip-sha',
          bytes: 0,
          at: now,
          tags: [
            for (var i = 0; i < 300; i++)
              GeoTagSpec(
                kind: GeoTagKind.ip,
                tag: 'ip$i',
                entries: 10,
                bytes: 100,
                held: i < 5,
              ),
          ],
        ),
      );

      await _keepBytes(tempDir, 'geosite-sha');
      await _keepBytes(tempDir, 'geoip-sha');

      final profileRules = <RuleSpec>[
        for (var i = 0; i < 5; i++)
          RuleSpec(
            kind: RuleKind.geosite,
            value: 'site$i',
            outcome: RuleOutcome.direct,
          ),
        for (var i = 0; i < 5; i++)
          RuleSpec(
            kind: RuleKind.geoip,
            value: 'ip$i',
            outcome: RuleOutcome.direct,
          ),
        for (var i = 0; i < 4990; i++)
          RuleSpec(
            kind: RuleKind.domain,
            value: 'host$i.example',
            outcome: RuleOutcome.proxy,
          ),
      ];
      final profile = RuleGroupContent(
        name: 'Scale rules',
        geoipUrl: geoipUrl,
        geositeUrl: geositeUrl,
        rules: profileRules,
      );
      valueOf(await rules.replaceProviderGroup(providerId, profile));

      final pipeline = GeoPipeline(
        fetcher: _StubGeoFetcher(),
        blobStore: GeoBlobStore(() async => tempDir),
        repository: geo,
        rules: rules,
        cacheDirectory: () async => tempDir,
        supportDirectory: () async => tempDir,
      );
      final fetcher = GeoGroupFetcher(
        pipeline: pipeline,
        rules: rules,
        geo: geo,
        nowUtc: () => now,
      );

      final watchers = <StreamSubscription<List<RuleGroupWithRules>>>[
        for (var i = 0; i < 4; i++) rules.watchGroups().listen((_) {}),
      ];
      final geoSub = fetcher.watchRules();
      addTearDown(() async {
        await geoSub.cancel();
        for (final sub in watchers) {
          await sub.cancel();
        }
      });

      await fetcher.idle;
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final loaded = await rules.loadGroups();
      final providerGroup = loaded.firstWhere(
        (g) => g.group.providerId == providerId,
      );
      final domainRule = providerGroup.rules.firstWhere(
        (r) => r.kind == RuleKind.domain,
      );
      final geoRule = providerGroup.rules.firstWhere(
        (r) => r.kind == RuleKind.geosite,
      );

      // Editing a domain rule reads no geo_tags rows at all.
      interceptor.reset();
      interceptor.recording = true;
      valueOf(await rules.updateRule(domainRule.id, value: 'edited.example'));
      await Future<void>.delayed(Duration.zero);
      await fetcher.idle;
      final editTags = List<String>.of(interceptor.geoTagsRead);

      // Editing a geo rule reads only named categories, never unnamed ones.
      interceptor.reset();
      valueOf(await rules.updateRule(geoRule.id, value: 'site2'));
      await Future<void>.delayed(Duration.zero);
      await fetcher.idle;
      final geoEditTags = List<String>.of(interceptor.geoTagsRead);
      interceptor.recording = false;

      expect(editTags, isEmpty);
      final namedCategories = {
        for (var i = 0; i < 5; i++) 'site$i',
        for (var i = 0; i < 5; i++) 'ip$i',
      };
      expect(geoEditTags.where((t) => !namedCategories.contains(t)), isEmpty);
      expect(
        recordedGeoStatus(
          (await rules.loadGroups())
              .firstWhere((g) => g.group.providerId == providerId)
              .rules
              .firstWhere((r) => r.id == geoRule.id),
        ),
        GeoRuleStatus.ok,
      );
    },
  );
}
