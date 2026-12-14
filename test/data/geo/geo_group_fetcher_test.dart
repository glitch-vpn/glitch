// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_group_fetcher.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';

import '../../support/geo_dat_fixtures.dart';
import '../../support/geo_stack.dart';
import '../../support/results.dart';
import '../../support/scripted_server.dart';
import '../../support/subscription_harness.dart';

void main() {
  final harness = SubscriptionHarness();
  final geoip = datOf([record('ru', entries: 4)]);

  late GeoStack stack;
  late GeoGroupFetcher fetcher;
  late GeoRepository geo;
  var backgroundOpen = true;

  setUp(() async {
    backgroundOpen = true;
    stack = await GeoStack.open(
      harness,
      name: 'geo-group-fetcher',
      backgroundAllowed: () async => backgroundOpen,
    );
    fetcher = stack.groupFetcher;
    geo = stack.repository;
  });

  tearDown(() => stack.close());

  Future<ScriptedServer> userGeoServer() async {
    final server = await harness.extraServer();
    server.script(
      ScriptedResponse(status: 200, body: geoip, headers: const {}),
    );
    valueOf(
      await harness.rules.setUserGeoUrls(
        geoipUrl: server.url('/geoip.dat').toString(),
        geositeUrl: null,
      ),
    );
    return server;
  }

  test('a group the user switched off is fetched like any other', () async {
    final server = await userGeoServer();
    valueOf(
      await harness.rules.setGroupEnabled(
        await harness.rules.defaultGroupId(),
        false,
      ),
    );

    fetcher.scheduleDefaultGroup();
    await fetcher.idle;

    expect(server.requests, isNotEmpty);
  });

  test(
    'a group made from a link dials nothing the link would be refused',
    () async {
      final server = await harness.extraServer();
      server.script(
        ScriptedResponse(status: 200, body: geoip, headers: const {}),
      );
      final db = harness.db;
      await db
          .into(db.ruleGroups)
          .insert(
            RuleGroupsCompanion.insert(
              name: const Value('Linked'),
              geoipUrl: Value(server.url('/geoip.dat').toString()),
            ),
          );

      fetcher.scheduleImportedGroups();
      await fetcher.idle;

      expect(server.requests, isEmpty);
    },
  );

  test('an address the user typed stays dialled whatever it is', () async {
    final server = await userGeoServer();

    fetcher.scheduleImportedGroups();
    fetcher.scheduleDefaultGroup();
    await fetcher.idle;

    expect(server.requests, hasLength(1));
  });

  test('a file checked within the interval is left to the next tick', () async {
    final server = await userGeoServer();
    fetcher.scheduleDefaultGroup(onlyDue: true);
    await fetcher.idle;
    expect(server.requests, hasLength(1));

    fetcher.scheduleDefaultGroup(onlyDue: true);
    await fetcher.idle;
    expect(server.requests, hasLength(1));

    harness.now = harness.now.add(geoRecheckInterval);
    fetcher.scheduleDefaultGroup(onlyDue: true);
    await fetcher.idle;
    expect(server.requests.length, greaterThan(1));
  });

  group('on a network the user keeps background downloads off', () {
    test('a tick waits, and takes the file once the network allows', () async {
      final server = await userGeoServer();
      backgroundOpen = false;

      fetcher.scheduleDefaultGroup(onlyDue: true);
      await fetcher.idle;
      expect(server.requests, isEmpty);

      backgroundOpen = true;
      fetcher.scheduleDefaultGroup(onlyDue: true);
      await fetcher.idle;
      expect(server.requests, hasLength(1));
    });

    test('a download the user started never waits', () async {
      final server = await userGeoServer();
      backgroundOpen = false;

      fetcher.scheduleDefaultGroup();
      await fetcher.idle;

      expect(server.requests, hasLength(1));
    });
  });

  group('watching the rules with background downloads off', () {
    Future<void> settleWatch() async {
      for (var round = 0; round < 5; round++) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await fetcher.idle;
      }
    }

    test('the settle at start waits for the network', () async {
      final server = await userGeoServer();
      valueOf(
        await harness.rules.addRule(
          groupId: await harness.rules.defaultGroupId(),
          kind: RuleKind.geoip,
          value: 'ru',
          outcome: RuleOutcome.direct,
        ),
      );
      backgroundOpen = false;

      final watching = fetcher.watchRules();
      addTearDown(watching.cancel);
      await settleWatch();

      expect(server.requests, isEmpty);
    });

    test('a rule the user adds downloads at once', () async {
      final server = await userGeoServer();
      backgroundOpen = false;
      final watching = fetcher.watchRules();
      addTearDown(watching.cancel);
      await settleWatch();

      valueOf(
        await harness.rules.addRule(
          groupId: await harness.rules.defaultGroupId(),
          kind: RuleKind.geoip,
          value: 'ru',
          outcome: RuleOutcome.direct,
        ),
      );
      await settleWatch();

      expect(server.requests, hasLength(1));
    });
  });

  test('a failed fetch keeps the file already held', () async {
    final server = await userGeoServer();
    fetcher.scheduleDefaultGroup();
    await fetcher.idle;
    final held = (await geo.sources()).single.sha256;
    expect(held, isNotNull);

    server.script(ScriptedResponse.empty(500));
    server.script(ScriptedResponse.empty(500));
    fetcher.scheduleDefaultGroup();
    await fetcher.idle;

    expect((await geo.sources()).single.sha256, held);
  });

  group('whose servers may carry a geo file', () {
    const providerGeoip = 'https://provider.example.com/geoip.dat';
    const linkedGeoip = 'https://linked.example.com/geoip.dat';
    const userGeoip = 'https://user.example.com/geoip.dat';
    late _RecordingPipeline pipeline;
    late GeoGroupFetcher recording;
    late int providerId;

    Future<int> groupNaming(String url) async {
      final db = harness.db;
      return (await (db.select(db.ruleGroups)
            ..where((g) => g.geoipUrl.equals(url))).getSingle())
          .id;
    }

    setUp(() async {
      pipeline = _RecordingPipeline();
      recording = GeoGroupFetcher(
        pipeline: pipeline,
        rules: harness.rules,
        geo: geo,
        nowUtc: () => harness.now,
      );
      providerId = await harness.create();
      final db = harness.db;
      await db
          .into(db.ruleGroups)
          .insert(
            RuleGroupsCompanion.insert(
              providerId: Value(providerId),
              geoipUrl: const Value(providerGeoip),
            ),
          );
      await db
          .into(db.ruleGroups)
          .insert(
            RuleGroupsCompanion.insert(
              name: const Value('Linked'),
              geoipUrl: const Value(linkedGeoip),
            ),
          );
      valueOf(
        await harness.rules.setUserGeoUrls(
          geoipUrl: userGeoip,
          geositeUrl: null,
        ),
      );
    });

    test('are the provider\'s for the files its group names', () async {
      recording.scheduleProvider(providerId, allowed: (_) => true);
      await recording.idle;

      expect(pipeline.owners, {providerGeoip: ProviderOwner(providerId)});
    });

    test('are the user\'s for the addresses the user typed', () async {
      recording.scheduleDefaultGroup();
      await recording.idle;

      expect(pipeline.owners, {userGeoip: const UserOwner()});
    });

    test('are the user\'s for a group made from a link', () async {
      recording.scheduleImportedGroups();
      await recording.idle;

      expect(pipeline.owners, {linkedGeoip: const UserOwner()});
    });

    test('are the group\'s own while the rules are watched', () async {
      for (final url in [providerGeoip, linkedGeoip, userGeoip]) {
        valueOf(
          await harness.rules.addRule(
            groupId: await groupNaming(url),
            kind: RuleKind.geoip,
            value: 'ru',
            outcome: RuleOutcome.direct,
          ),
        );
      }

      final watching = recording.watchRules();
      addTearDown(watching.cancel);
      for (var round = 0; round < 5; round++) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await recording.idle;
      }

      expect(pipeline.owners, {
        providerGeoip: ProviderOwner(providerId),
        linkedGeoip: const UserOwner(),
        userGeoip: const UserOwner(),
      });
    });
  });

  group('a group whose own address is blank', () {
    test('reads the built-in pair, which is settled and fetched too', () async {
      final pipeline = _RecordingPipeline();
      final watching = GeoGroupFetcher(
        pipeline: pipeline,
        rules: harness.rules,
        geo: geo,
        nowUtc: () => harness.now,
      );
      valueOf(
        await harness.rules.setUserGeoUrls(geoipUrl: null, geositeUrl: null),
      );
      valueOf(
        await harness.rules.addRule(
          groupId: await harness.rules.defaultGroupId(),
          kind: RuleKind.geoip,
          value: 'ru',
          outcome: RuleOutcome.direct,
        ),
      );

      final subscription = watching.watchRules();
      addTearDown(subscription.cancel);
      for (var round = 0; round < 5; round++) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await watching.idle;
      }

      expect(pipeline.settled, contains(defaultGeoipUrl));
      expect(pipeline.refreshed, contains(defaultGeoipUrl));
      expect(pipeline.settled, isNot(contains(defaultGeositeUrl)));
    });

    test(
      'editing a non-geo rule does not settle again, while a new geo category does',
      () async {
        final pipeline = _RecordingPipeline();
        final watching = GeoGroupFetcher(
          pipeline: pipeline,
          rules: harness.rules,
          geo: geo,
          nowUtc: () => harness.now,
        );
        final groupId = await harness.rules.defaultGroupId();
        valueOf(
          await harness.rules.setUserGeoUrls(
            geoipUrl: 'https://user.example.com/geoip.dat',
            geositeUrl: null,
          ),
        );
        valueOf(
          await harness.rules.addRule(
            groupId: groupId,
            kind: RuleKind.domain,
            value: 'one.example',
            outcome: RuleOutcome.proxy,
          ),
        );

        final subscription = watching.watchRules();
        addTearDown(subscription.cancel);
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await watching.idle;
        expect(pipeline.settled, ['https://user.example.com/geoip.dat']);

        pipeline.settled.clear();
        final ruleId =
            (await harness.rules.loadGroups()).single.rules.single.id;
        valueOf(await harness.rules.updateRule(ruleId, value: 'two.example'));
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await watching.idle;
        expect(pipeline.settled, isEmpty);

        valueOf(
          await harness.rules.addRule(
            groupId: groupId,
            kind: RuleKind.geoip,
            value: 'ru',
            outcome: RuleOutcome.direct,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await watching.idle;
        expect(pipeline.settled, ['https://user.example.com/geoip.dat']);
      },
    );
  });
}

/// A pipeline that only notes which addresses it is asked about.
class _RecordingPipeline implements GeoPipeline {
  final List<String> settled = [];
  final List<String> refreshed = [];
  final Map<String, UpdateOwner> owners = {};

  @override
  Future<GeoHold> settleHeld(
    String url,
    GeoTagKind kind, {
    required List<RuleGroupWithRules> groups,
  }) async {
    settled.add(url);
    return GeoHold.needsDownload;
  }

  @override
  Future<Result<GeoFetchResult, GeoPipelineFailure>> refreshSource(
    String url,
    GeoTagKind kind, {
    required UpdateOwner owner,
  }) async {
    refreshed.add(url);
    owners[url] = owner;
    return Ok(GeoNotModified(0));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
