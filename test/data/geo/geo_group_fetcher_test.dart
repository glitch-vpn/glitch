// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/geo/geo_group_fetcher.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';

import '../../support/geo_dat_fixtures.dart';
import '../../support/geo_stack.dart';
import '../../support/results.dart';
import '../../support/scripted_server.dart';
import '../../support/subscription_harness.dart';

void main() {
  final harness = SubscriptionHarness();
  final geoip = datOf([record('ru', entries: 4), record('us', entries: 2)]);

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

  Future<ScriptedServer> userGeoServer({ScriptedResponse? answer}) async {
    final server = await harness.extraServer();
    server.script(
      answer ?? ScriptedResponse(status: 200, body: geoip, headers: const {}),
    );
    valueOf(
      await harness.rules.setUserGeoUrls(
        geoipUrl: server.url('/geoip.dat').toString(),
        geositeUrl: null,
      ),
    );
    return server;
  }

  Future<void> addUserRule(RuleKind kind, String value) async => valueOf(
    await harness.rules.addRule(
      groupId: await harness.rules.defaultGroupId(),
      kind: kind,
      value: value,
      outcome: RuleOutcome.reject,
    ),
  );

  /// A provider whose group names no address of its own.
  Future<void> addProviderReadingRussia() async => valueOf(
    await harness.rules.replaceProviderGroup(
      await harness.create(),
      const RuleGroupContent(
        rules: [
          RuleSpec(
            kind: RuleKind.geoip,
            value: 'ru',
            outcome: RuleOutcome.direct,
          ),
        ],
      ),
    ),
  );

  Future<void> settleWatch() async {
    for (var round = 0; round < 5; round++) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      await fetcher.idle;
    }
  }

  test('a group the user switched off is not fetched', () async {
    final server = await userGeoServer();
    await addUserRule(RuleKind.geoip, 'ru');
    valueOf(
      await harness.rules.setGroupEnabled(
        await harness.rules.defaultGroupId(),
        false,
      ),
    );

    fetcher.scheduleUserGroups();
    await fetcher.idle;

    expect(server.requests, isEmpty);
  });

  test(
    'a group made from a link dials nothing the link would be refused',
    () async {
      final server = await harness.extraServer();
      server.script(
        ScriptedResponse(status: 200, body: geoip, headers: const {}),
      );
      final db = harness.db;
      final groupId = await db
          .into(db.ruleGroups)
          .insert(
            RuleGroupsCompanion.insert(
              name: const Value('Linked'),
              geoipUrl: Value(server.url('/geoip.dat').toString()),
            ),
          );
      valueOf(
        await harness.rules.addRule(
          groupId: groupId,
          kind: RuleKind.geoip,
          value: 'ru',
          outcome: RuleOutcome.direct,
        ),
      );

      fetcher.scheduleUserGroups();
      await fetcher.idle;

      expect(server.requests, isEmpty);
    },
  );

  test('an address the user typed stays dialled whatever it is', () async {
    final server = await userGeoServer();
    await addUserRule(RuleKind.geoip, 'ru');

    fetcher.scheduleUserGroups();
    await fetcher.idle;

    expect(server.requests, hasLength(1));
  });

  test('a file checked within the interval is left to the next tick', () async {
    final server = await userGeoServer();
    await addUserRule(RuleKind.geoip, 'ru');
    fetcher.scheduleUserGroups();
    await fetcher.idle;
    expect(server.requests, hasLength(1));

    fetcher.scheduleUserGroups();
    await fetcher.idle;
    expect(server.requests, hasLength(1));

    harness.now = harness.now.add(geoRecheckInterval);
    fetcher.scheduleUserGroups();
    await fetcher.idle;
    expect(server.requests.length, greaterThan(1));
  });

  group('a category added after the file was fetched', () {
    late ScriptedServer server;

    setUp(() async {
      server = await userGeoServer();
      await addUserRule(RuleKind.geoip, 'ru');
      fetcher.scheduleUserGroups();
      await fetcher.idle;
      server.requests.clear();
    });

    Future<Set<String>> heldTags() async => {
      for (final tag in await geo.tags((await geo.sources()).single.id))
        if (tag.held) tag.tag,
    };

    Future<void> tick() async {
      fetcher.scheduleUserGroups();
      await fetcher.idle;
    }

    test('is fetched by the next tick, and again after a failure', () async {
      await addUserRule(RuleKind.geoip, 'us');
      server.script(ScriptedResponse.empty(500));
      await tick();
      expect(await heldTags(), {'ru'});

      harness.now = harness.now.add(geoUnreachableInterval);
      server.script(
        ScriptedResponse(status: 200, body: geoip, headers: const {}),
      );
      await tick();
      expect(await heldTags(), {'ru', 'us'});

      final asked = server.requests.length;
      await tick();
      expect(server.requests, hasLength(asked));
    });

    test('is not asked for when the file never listed it', () async {
      await addUserRule(RuleKind.geoip, 'nowhere');

      await tick();

      expect(server.requests, isEmpty);
    });

    test(
      'waits out the interval after an answer that is no geo list',
      () async {
        await addUserRule(RuleKind.geoip, 'us');
        server.script(
          ScriptedResponse(
            status: 200,
            body: Uint8List.fromList('<html>blocked</html>'.codeUnits),
            headers: const {},
          ),
        );
        await tick();
        final asked = server.requests.length;

        await tick();

        expect(server.requests, hasLength(asked));
      },
    );
  });

  group('the addresses a fresh install names', () {
    late _RecordingPipeline pipeline;
    late GeoGroupFetcher fresh;

    setUp(() {
      pipeline = _RecordingPipeline();
      fresh = GeoGroupFetcher(
        pipeline: pipeline,
        rules: harness.rules,
        geo: geo,
        nowUtc: () => harness.now,
      );
    });

    /// What nobody asks for: the settle at the start, then a tick.
    Future<void> runUnasked() async {
      final watching = fresh.watchRules();
      addTearDown(watching.cancel);
      for (var round = 0; round < 5; round++) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await fresh.idle;
      }
      fresh.scheduleUserGroups();
      await fresh.idle;
    }

    setUp(() async {
      final group = (await harness.rules.loadGroups()).single.group;
      expect(group.geoipUrl, defaultGeoipUrl);
      expect(group.geositeUrl, defaultGeositeUrl);
    });

    test('are not contacted by a start, a tick or a provider with no geo '
        'rule', () async {
      await runUnasked();
      final providerId = await harness.create();
      valueOf(
        await harness.rules.replaceProviderGroup(
          providerId,
          const RuleGroupContent(
            rules: [
              RuleSpec(
                kind: RuleKind.domain,
                value: 'example.org',
                outcome: RuleOutcome.direct,
              ),
            ],
          ),
        ),
      );
      fresh.scheduleProvider(providerId, allowed: (_) => true);
      await runUnasked();

      expect(pipeline.settled, isNotEmpty);
      expect(pipeline.refreshed, isEmpty);
    });

    test('are contacted for the file a rule reads and no other', () async {
      await addUserRule(RuleKind.geosite, 'category-ads-all');

      await runUnasked();

      expect(pipeline.refreshed.toSet(), {defaultGeositeUrl});
    });
  });

  group('on a network the user keeps background downloads off', () {
    test('a tick waits, and takes the file once the network allows', () async {
      final server = await userGeoServer();
      await addUserRule(RuleKind.geoip, 'ru');
      backgroundOpen = false;

      fetcher.scheduleUserGroups();
      await fetcher.idle;
      expect(server.requests, isEmpty);

      backgroundOpen = true;
      fetcher.scheduleUserGroups();
      await fetcher.idle;
      expect(server.requests, hasLength(1));
    });

    test('a file whose turn comes on another network waits', () async {
      final pipeline = _RecordingPipeline()..gate = Completer<void>();
      final ticking = GeoGroupFetcher(
        pipeline: pipeline,
        rules: harness.rules,
        geo: geo,
        nowUtc: () => harness.now,
        backgroundAllowed: () async => backgroundOpen,
      );
      await addUserRule(RuleKind.geoip, 'ru');
      await addUserRule(RuleKind.geosite, 'ru');

      ticking.scheduleUserGroups();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(pipeline.refreshed, [defaultGeoipUrl]);
      backgroundOpen = false;
      pipeline.gate!.complete();
      await ticking.idle;

      expect(pipeline.refreshed, [defaultGeoipUrl]);
    });
  });

  for (final schedule in [true, false]) {
    test('switching off a group skips its queued file during a '
        '${schedule ? "tick" : "settle"}', () async {
      final pipeline = _RecordingPipeline()..gate = Completer<void>();
      final downloads = GeoGroupFetcher(
        pipeline: pipeline,
        rules: harness.rules,
        geo: geo,
        nowUtc: () => harness.now,
      );
      await addUserRule(RuleKind.geoip, 'ru');
      await addUserRule(RuleKind.geosite, 'ru');
      if (schedule) {
        downloads.scheduleUserGroups();
      } else {
        final subscription = downloads.watchRules();
        addTearDown(subscription.cancel);
      }
      await pumpEventQueue();
      expect(pipeline.refreshed, [defaultGeoipUrl]);
      valueOf(
        await harness.rules.setGroupEnabled(
          await harness.rules.defaultGroupId(),
          false,
        ),
      );
      pipeline.gate!.complete();
      await downloads.idle;
      expect(pipeline.refreshed, [defaultGeoipUrl]);
    });
  }

  for (final (interval, failure)
      in <(String, Result<GeoFetchResult, GeoPipelineFailure>)>[
        ('hour', const Ok(GeoTransportFailed(0, TransportFailure.unreachable))),
        ('twelve hours', const Err(GeoDatUnparseable(0))),
      ]) {
    test(
      'turning a provider group back on retries on mobile data within the $interval',
      () async {
        const url = 'https://shared.example.com/geoip.dat';
        final pipeline = _RecordingPipeline()..answer = failure;
        final downloads = GeoGroupFetcher(
          pipeline: pipeline,
          rules: harness.rules,
          geo: geo,
          nowUtc: () => harness.now,
          backgroundAllowed: () async => backgroundOpen,
        );
        final providerId = await harness.create();
        valueOf(
          await harness.rules.replaceProviderGroup(
            providerId,
            const RuleGroupContent(
              geoipUrl: url,
              rules: [
                RuleSpec(
                  kind: RuleKind.geoip,
                  value: 'ru',
                  outcome: RuleOutcome.direct,
                ),
              ],
            ),
          ),
        );
        final group = (await harness.rules.loadGroups()).firstWhere(
          (entry) => entry.group.providerId == providerId,
        );
        final watching = downloads.watchRules();
        addTearDown(watching.cancel);
        Future<void> settle() async {
          await pumpEventQueue();
          await downloads.idle;
        }

        await settle();
        expect(pipeline.refreshed, [url]);
        backgroundOpen = false;
        valueOf(await harness.rules.setGroupEnabled(group.group.id, false));
        await settle();
        valueOf(await harness.rules.setGroupEnabled(group.group.id, true));
        await settle();
        expect(pipeline.refreshed, [url, url]);
      },
    );
  }

  test('two groups that name one address fetch it once', () async {
    const url = 'https://shared.example.com/geoip.dat';
    final pipeline = _RecordingPipeline();
    final ticking = GeoGroupFetcher(
      pipeline: pipeline,
      rules: harness.rules,
      geo: geo,
      nowUtc: () => harness.now,
    );
    valueOf(
      await harness.rules.setUserGeoUrls(geoipUrl: url, geositeUrl: null),
    );
    final db = harness.db;
    final linked = await db
        .into(db.ruleGroups)
        .insert(
          RuleGroupsCompanion.insert(
            name: const Value('Linked'),
            geoipUrl: const Value(url),
          ),
        );
    await addUserRule(RuleKind.geoip, 'ru');
    valueOf(
      await harness.rules.addRule(
        groupId: linked,
        kind: RuleKind.geoip,
        value: 'us',
        outcome: RuleOutcome.direct,
      ),
    );

    ticking.scheduleUserGroups();
    await ticking.idle;

    expect(pipeline.refreshed, [url]);
  });

  group('watching the rules with background downloads off', () {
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

  Future<void> removeUserRule(String value) async => valueOf(
    await harness.rules.deleteRule(
      (await harness.rules.loadGroups()).single.rules
          .singleWhere((rule) => rule.value == value)
          .id,
    ),
  );

  final notAGeoList = ScriptedResponse(
    status: 200,
    body: Uint8List.fromList('<html>blocked</html>'.codeUnits),
    headers: const {},
  );

  group('a download that did not come through', () {
    late ScriptedServer server;

    setUp(() async {
      server = await userGeoServer(answer: ScriptedResponse.empty(500));
      await addUserRule(RuleKind.geoip, 'ru');
      fetcher.scheduleUserGroups();
      await fetcher.idle;
      server.requests.clear();
      server.script(
        ScriptedResponse(status: 200, body: geoip, headers: const {}),
      );
    });

    test('is left alone by the ticks for an hour', () async {
      harness.now = harness.now.add(const Duration(minutes: 45));
      fetcher.scheduleUserGroups();
      await fetcher.idle;
      expect(server.requests, isEmpty);

      harness.now = harness.now.add(const Duration(minutes: 15));
      fetcher.scheduleUserGroups();
      await fetcher.idle;
      expect(server.requests, hasLength(1));
    });

    test('is left alone by a return to the app for an hour', () async {
      final watching = fetcher.watchRules();
      addTearDown(watching.cancel);
      await settleWatch();

      expect(server.requests, isEmpty);
    });

    test('is tried again at once when the user changes a rule', () async {
      final watching = fetcher.watchRules();
      addTearDown(watching.cancel);
      await settleWatch();

      await removeUserRule('ru');
      await addUserRule(RuleKind.geoip, 'ru');
      await settleWatch();

      expect(server.requests, hasLength(1));
    });
  });

  test('a rule turned off and on fetches a file that was no geo list again '
      'at once', () async {
    final server = await userGeoServer(answer: notAGeoList);
    final watching = fetcher.watchRules();
    addTearDown(watching.cancel);
    await addUserRule(RuleKind.geoip, 'ru');
    await settleWatch();
    final asked = server.requests.length;
    expect(asked, isPositive);

    await removeUserRule('ru');
    await settleWatch();
    await addUserRule(RuleKind.geoip, 'ru');
    await settleWatch();

    expect(server.requests.length, greaterThan(asked));
  });

  test('a rule turned off and on fetches again a file another group still '
      'waits for', () async {
    final server = await userGeoServer(answer: ScriptedResponse.empty(500));
    await addProviderReadingRussia();
    final watching = fetcher.watchRules();
    addTearDown(watching.cancel);
    await addUserRule(RuleKind.geoip, 'ru');
    await settleWatch();
    server.requests.clear();

    final own = (await harness.rules.loadGroups()).firstWhere(
      (entry) => entry.group.isDefault,
    );
    valueOf(await harness.rules.deleteRule(own.rules.single.id));
    await settleWatch();
    expect(server.requests, isEmpty);
    await addUserRule(RuleKind.geoip, 'ru');
    await settleWatch();

    expect(server.requests, hasLength(1));
  });

  test('an address the user changes fetches its own file and no '
      'other', () async {
    final pipeline = _RecordingPipeline();
    final watched = GeoGroupFetcher(
      pipeline: pipeline,
      rules: harness.rules,
      geo: geo,
      nowUtc: () => harness.now,
      backgroundAllowed: () async => false,
    );
    await addUserRule(RuleKind.geoip, 'ru');
    final watching = watched.watchRules();
    addTearDown(watching.cancel);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    await watched.idle;
    expect(pipeline.refreshed, isEmpty);

    valueOf(
      await harness.rules.setUserGeoUrls(
        geoipUrl: 'https://user.example.com/geoip.dat',
        geositeUrl: defaultGeositeUrl,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));
    await watched.idle;

    expect(pipeline.refreshed, ['https://user.example.com/geoip.dat']);
  });

  test('a category a provider\'s refresh brings waits for the network the '
      'user allows', () async {
    final server = await harness.extraServer();
    server.script(
      ScriptedResponse(status: 200, body: geoip, headers: const {}),
    );
    final providerId = await harness.create();
    RuleGroupContent content(RuleKind kind, String value) => RuleGroupContent(
      geoipUrl: server.url('/geoip.dat').toString(),
      rules: [RuleSpec(kind: kind, value: value, outcome: RuleOutcome.direct)],
    );
    valueOf(
      await harness.rules.replaceProviderGroup(
        providerId,
        content(RuleKind.domain, 'example.org'),
      ),
    );
    final watching = fetcher.watchRules();
    addTearDown(watching.cancel);
    await settleWatch();

    backgroundOpen = false;
    valueOf(
      await harness.rules.replaceProviderGroup(
        providerId,
        content(RuleKind.geoip, 'ru'),
      ),
    );
    await settleWatch();

    expect(server.requests, isEmpty);
  });

  group('a subscription the person added or refreshed, naming no address, '
      'with background downloads held back', () {
    late _RecordingPipeline pipeline;
    late GeoGroupFetcher loader;

    setUp(() {
      backgroundOpen = false;
      pipeline = _RecordingPipeline();
      loader = GeoGroupFetcher(
        pipeline: pipeline,
        rules: harness.rules,
        geo: geo,
        nowUtc: () => harness.now,
        backgroundAllowed: () async => backgroundOpen,
      );
      final watching = loader.watchRules();
      addTearDown(watching.cancel);
    });

    Future<void> settle() async {
      for (var round = 0; round < 5; round++) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await loader.idle;
      }
    }

    Future<int> providerId() async =>
        (await harness.rules.loadGroups())
            .map((entry) => entry.group.providerId)
            .nonNulls
            .single;

    test('fetches the built-in file its rules read at once', () async {
      await addProviderReadingRussia();
      loader.scheduleProvider(await providerId(), allowed: (_) => false);
      await settle();

      expect(pipeline.refreshed, [defaultGeoipUrl]);
      expect(pipeline.owners[defaultGeoipUrl], const UserOwner());
    });

    test('leaves it to the network the user allows when the schedule brought '
        'the refresh', () async {
      await addProviderReadingRussia();
      loader.scheduleProvider(
        await providerId(),
        allowed: (_) => true,
        background: true,
      );
      await settle();

      expect(pipeline.refreshed, isEmpty);
    });

    test('fetches nothing for a group that is switched off', () async {
      await addProviderReadingRussia();
      final group = (await harness.rules.loadGroups()).firstWhere(
        (entry) => entry.group.providerId != null,
      );
      valueOf(await harness.rules.setGroupEnabled(group.group.id, false));
      loader.scheduleProvider(await providerId(), allowed: (_) => true);
      await settle();

      expect(pipeline.refreshed, isEmpty);
    });

    test('fetches nothing where Windows lets nothing out', () async {
      var trafficAllowed = false;
      final gated = GeoGroupFetcher(
        pipeline: pipeline,
        rules: harness.rules,
        geo: geo,
        nowUtc: () => harness.now,
        windowsAutomaticTrafficAllowed: () => trafficAllowed,
      );
      await addProviderReadingRussia();
      gated.scheduleProvider(await providerId(), allowed: (_) => true);
      await gated.idle;
      expect(pipeline.refreshed, isEmpty);

      // Closed again while the held file is looked at.
      trafficAllowed = true;
      pipeline.onSettle = () async => trafficAllowed = false;
      gated.scheduleProvider(await providerId(), allowed: (_) => true);
      await gated.idle;

      expect(pipeline.refreshed, isEmpty);
    });

    test('fetches nothing for a group switched off while the held file is '
        'looked at', () async {
      await addProviderReadingRussia();
      final group = (await harness.rules.loadGroups()).firstWhere(
        (entry) => entry.group.providerId != null,
      );
      pipeline.onSettle =
          () async => valueOf(
            await harness.rules.setGroupEnabled(group.group.id, false),
          );
      loader.scheduleProvider(await providerId(), allowed: (_) => true);
      await settle();

      expect(pipeline.refreshed, isEmpty);
    });
  });

  group('a press for a file that is already downloading, with background '
      'downloads held back', () {
    late ScriptedServer server;

    setUp(() async {
      backgroundOpen = false;
      server = await userGeoServer();
      server.script(
        ScriptedResponse(status: 200, body: geoip, headers: const {}),
      );
      final watching = fetcher.watchRules();
      addTearDown(watching.cancel);
    });

    /// A subscription whose rule reads [code] from [address], or from the
    /// user's where it names none.
    Future<int> add(String code, {String? address}) async {
      final id = await harness.create();
      valueOf(
        await harness.rules.replaceProviderGroup(
          id,
          RuleGroupContent(
            geoipUrl: address,
            rules: [
              RuleSpec(
                kind: RuleKind.geoip,
                value: code,
                outcome: RuleOutcome.direct,
              ),
            ],
          ),
        ),
      );
      return id;
    }

    Future<Set<String>> heldCodes() async {
      final source = (await geo.sources()).single;
      return {
        for (final tag in await geo.tags(source.id))
          if (tag.held) tag.tag,
      };
    }

    Future<void> addWhileTheFirstDownloads(
      String second,
      String? address,
    ) async {
      fetcher.scheduleProvider(
        await add('ru', address: address),
        allowed: (_) => true,
      );
      while (server.requests.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      fetcher.scheduleProvider(
        await add(second, address: address),
        allowed: (_) => true,
      );
      await settleWatch();
    }

    for (final named in [false, true]) {
      final whose = named ? 'both subscriptions name' : 'neither names';

      test('brings what is still lacking after it, where $whose the '
          'address', () async {
        await addWhileTheFirstDownloads(
          'us',
          named ? server.url('/geoip.dat').toString() : null,
        );

        expect(await heldCodes(), containsAll(['ru', 'us']));
        expect(server.requests, hasLength(2));
      });

      test('asks once for what it already brings, where $whose the '
          'address', () async {
        await addWhileTheFirstDownloads(
          'ru',
          named ? server.url('/geoip.dat').toString() : null,
        );

        expect(await heldCodes(), contains('ru'));
        expect(server.requests, hasLength(1));
      });
    }
  });

  test('the address the user named for the files a provider\'s group reads '
      'is fetched at once, and once', () async {
    backgroundOpen = false;
    final server = await userGeoServer();
    final watching = fetcher.watchRules();
    addTearDown(watching.cancel);
    await addProviderReadingRussia();
    final providerId =
        (await harness.rules.loadGroups())
            .map((entry) => entry.group.providerId)
            .nonNulls
            .single;
    await settleWatch();
    expect(server.requests, isEmpty);

    for (var refresh = 0; refresh < 2; refresh++) {
      fetcher.scheduleProvider(providerId, allowed: (_) => true);
      await settleWatch();
    }

    expect(server.requests, hasLength(1));
  });

  test('a country\'s two files are both on their way from the press', () async {
    final pipeline = _RecordingPipeline();
    final watching = GeoGroupFetcher(
      pipeline: pipeline,
      rules: harness.rules,
      geo: geo,
      nowUtc: () => harness.now,
    );
    await addUserRule(RuleKind.geoip, 'ru');
    await addUserRule(RuleKind.geosite, 'ru');
    pipeline.gate = Completer<void>();
    final subscription = watching.watchRules();
    addTearDown(subscription.cancel);
    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect(pipeline.refreshed, [defaultGeoipUrl]);
    expect(pipeline.downloads.of(defaultGeositeUrl).coming, isTrue);

    pipeline.gate!.complete();
    await watching.idle;
    expect(pipeline.refreshed, [defaultGeoipUrl, defaultGeositeUrl]);
    expect(pipeline.downloads.of(defaultGeositeUrl).coming, isFalse);
  });

  group('a refresh the user presses on a rule', () {
    test('fetches at once a file that was no geo list', () async {
      final server = await userGeoServer(answer: notAGeoList);
      await addUserRule(RuleKind.geoip, 'ru');
      fetcher.scheduleUserGroups();
      await fetcher.idle;
      final url = server.url('/geoip.dat').toString();
      expect(stack.pipeline.downloads.of(url).failure, isNotNull);
      final asked = server.requests.length;
      server.script(
        ScriptedResponse(status: 200, body: geoip, headers: const {}),
      );

      await fetcher.refreshRead({url});

      expect(server.requests.length, greaterThan(asked));
      expect(stack.pipeline.downloads.of(url).failure, isNull);
    });

    test('fetches nothing that no rule reads', () async {
      final server = await userGeoServer();

      await fetcher.refreshRead({server.url('/geoip.dat').toString()});

      expect(server.requests, isEmpty);
    });
  });

  test('a failed fetch keeps the file already held', () async {
    final server = await userGeoServer();
    await addUserRule(RuleKind.geoip, 'ru');
    fetcher.scheduleUserGroups();
    await fetcher.idle;
    final held = (await geo.sources()).single.sha256;
    expect(held, isNotNull);

    server.script(ScriptedResponse.empty(500));
    server.script(ScriptedResponse.empty(500));
    harness.now = harness.now.add(geoRecheckInterval);
    fetcher.scheduleUserGroups();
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

    test('are the provider\'s for the files its group reads', () async {
      recording.scheduleProvider(providerId, allowed: (_) => true);
      await recording.idle;
      expect(pipeline.owners, isEmpty);

      valueOf(
        await harness.rules.addRule(
          groupId: await groupNaming(providerGeoip),
          kind: RuleKind.geoip,
          value: 'ru',
          outcome: RuleOutcome.direct,
        ),
      );
      recording.scheduleProvider(providerId, allowed: (_) => true);
      await recording.idle;

      expect(pipeline.owners, {providerGeoip: ProviderOwner(providerId)});
    });

    test(
      'are the user\'s for the addresses the user typed and for a group made '
      'from a link',
      () async {
        for (final url in [userGeoip, linkedGeoip]) {
          valueOf(
            await harness.rules.addRule(
              groupId: await groupNaming(url),
              kind: RuleKind.geoip,
              value: 'ru',
              outcome: RuleOutcome.direct,
            ),
          );
        }

        recording.scheduleUserGroups();
        await recording.idle;

        expect(pipeline.owners, {
          userGeoip: const UserOwner(),
          linkedGeoip: const UserOwner(),
        });
      },
    );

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
    test(
      'has the built-in file fetched while the default group, which names it '
      'too, is off',
      () async {
        final pipeline = _RecordingPipeline();
        final ticking = GeoGroupFetcher(
          pipeline: pipeline,
          rules: harness.rules,
          geo: geo,
          nowUtc: () => harness.now,
        );
        await addProviderReadingRussia();
        valueOf(
          await harness.rules.setGroupEnabled(
            await harness.rules.defaultGroupId(),
            false,
          ),
        );

        ticking.scheduleUserGroups();
        await ticking.idle;

        expect(pipeline.refreshed, [defaultGeoipUrl]);
      },
    );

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

    group('and is the user\'s own', () {
      late _RecordingPipeline pipeline;
      late GeoGroupFetcher ticking;

      setUp(() async {
        pipeline = _RecordingPipeline();
        ticking = GeoGroupFetcher(
          pipeline: pipeline,
          rules: harness.rules,
          geo: geo,
          nowUtc: () => harness.now,
        );
        valueOf(
          await harness.rules.setUserGeoUrls(geoipUrl: null, geositeUrl: null),
        );
      });

      test('has its built-in file fetched by the tick when a rule reads '
          'it', () async {
        await addUserRule(RuleKind.geosite, 'category-ads-all');

        ticking.scheduleUserGroups();
        await ticking.idle;

        expect(pipeline.refreshed, [defaultGeositeUrl]);
        expect(pipeline.owners, {defaultGeositeUrl: const UserOwner()});
      });

      test('fetches nothing on the tick when no rule reads it', () async {
        await addUserRule(RuleKind.domain, 'example.org');

        ticking.scheduleUserGroups();
        await ticking.idle;

        expect(pipeline.refreshed, isEmpty);
      });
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
  final GeoDownloads downloads = GeoDownloads();

  /// Holds every download until it completes.
  Completer<void>? gate;

  /// Runs while a held file is being looked at.
  Future<void> Function()? onSettle;
  Result<GeoFetchResult, GeoPipelineFailure> answer = Ok(GeoNotModified(0));

  @override
  Future<GeoHold> settleHeld(
    String url,
    GeoTagKind kind, {
    required List<RuleGroupWithRules> groups,
  }) async {
    settled.add(url);
    await onSettle?.call();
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
    await gate?.future;
    return answer;
  }

  @override
  Future<GeoSource?> heldSource(String url) async {
    await onSettle?.call();
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
