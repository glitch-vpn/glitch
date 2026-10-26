// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/geo/geo_group_fetcher.dart';
import 'package:glitch_vpn/data/repositories/geo_repository.dart';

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

  setUp(() async {
    stack = await GeoStack.open(harness, name: 'geo-group-fetcher');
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

  test('a group the user switched off fetches nothing', () async {
    final server = await userGeoServer();
    valueOf(
      await harness.rules.setGroupEnabled(
        await harness.rules.defaultGroupId(),
        false,
      ),
    );

    fetcher.scheduleDefaultGroup();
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
}
