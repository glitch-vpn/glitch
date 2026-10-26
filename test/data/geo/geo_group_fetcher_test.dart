// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/geo/geo_blob_store.dart';
import 'package:glitch_vpn/data/geo/geo_fetcher.dart';
import 'package:glitch_vpn/data/geo/geo_group_fetcher.dart';
import 'package:glitch_vpn/data/geo/geo_pipeline.dart';
import 'package:glitch_vpn/data/geo/geo_transport.dart';
import 'package:glitch_vpn/data/repositories/geo_repository.dart';

import '../../support/geo_dat_fixtures.dart';
import '../../support/results.dart';
import '../../support/scripted_server.dart';
import '../../support/subscription_harness.dart';

void main() {
  final harness = SubscriptionHarness();
  final geoip = datOf([record('ru', entries: 4)]);

  late Directory cache;
  late GeoTransport transport;
  late GeoGroupFetcher fetcher;
  late GeoRepository geo;

  setUp(() async {
    cache = await Directory.systemTemp.createTemp('geo-group-fetcher');
    geo = GeoRepository(harness.db);
    final blobs = GeoBlobStore(() async => cache);
    transport = GeoTransport(
      version: SubscriptionHarness.version,
      platform: SubscriptionHarness.platform,
      stallTimeout: const Duration(milliseconds: 750),
    );
    fetcher = GeoGroupFetcher(
      pipeline: GeoPipeline(
        fetcher: GeoFetcher(
          transport: transport,
          blobStore: blobs,
          repository: geo,
          now: () => harness.now,
        ),
        blobStore: blobs,
        repository: geo,
        cacheDirectory: () async => cache,
      ),
      rules: harness.rules,
      geo: geo,
      nowUtc: () => harness.now,
    );
  });

  tearDown(() async {
    transport.close();
    await cache.delete(recursive: true);
  });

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
        await harness.rules.userGroupId(),
        false,
      ),
    );

    fetcher.scheduleUserGroup();
    await fetcher.idle;

    expect(server.requests, isEmpty);
  });

  test('a file checked within the interval is left to the next tick', () async {
    final server = await userGeoServer();
    fetcher.scheduleUserGroup(onlyDue: true);
    await fetcher.idle;
    expect(server.requests, hasLength(1));

    fetcher.scheduleUserGroup(onlyDue: true);
    await fetcher.idle;
    expect(server.requests, hasLength(1));

    harness.now = harness.now.add(geoRecheckInterval);
    fetcher.scheduleUserGroup(onlyDue: true);
    await fetcher.idle;
    expect(server.requests.length, greaterThan(1));
  });

  test('a failed fetch keeps the file already held', () async {
    final server = await userGeoServer();
    fetcher.scheduleUserGroup();
    await fetcher.idle;
    final held = (await geo.sources()).single.sha256;
    expect(held, isNotNull);

    server.script(ScriptedResponse.empty(500));
    server.script(ScriptedResponse.empty(500));
    fetcher.scheduleUserGroup();
    await fetcher.idle;

    expect((await geo.sources()).single.sha256, held);
  });
}
