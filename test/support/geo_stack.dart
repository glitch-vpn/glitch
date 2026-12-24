// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_fetcher.dart';
import 'package:glitch/data/net/background_download_gate.dart';
import 'package:glitch/data/geo/geo_group_fetcher.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/geo/geo_transport.dart';
import 'package:glitch/data/repositories/geo_repository.dart';

import 'subscription_harness.dart';

/// The real geo stack — transport, blob store, pipeline and group fetcher —
/// over the harness's in-memory database and a temporary cache directory, for
/// a suite that fetches from a loopback [ScriptedServer]. Opened in `setUp`,
/// closed in `tearDown`.
class GeoStack {
  GeoStack._({
    required this.cache,
    required this.repository,
    required this.transport,
    required this.pipeline,
    required this.groupFetcher,
  });

  static Future<GeoStack> open(
    SubscriptionHarness harness, {
    required String name,
    BackgroundDownloadGate? backgroundAllowed,
    bool Function()? windowsAutomaticTrafficAllowed,
  }) async {
    final cache = await Directory.systemTemp.createTemp(name);
    final repository = GeoRepository(harness.db);
    final blobs = GeoBlobStore(() async => cache);
    final transport = GeoTransport(
      version: SubscriptionHarness.version,
      platform: SubscriptionHarness.platform,
      stallTimeout: const Duration(milliseconds: 750),
      totalTimeout: const Duration(seconds: 60),
    );
    final pipeline = GeoPipeline(
      fetcher: GeoFetcher(
        transport: transport,
        blobStore: blobs,
        repository: repository,
        now: () => harness.now,
      ),
      blobStore: blobs,
      repository: repository,
      rules: harness.rules,
      cacheDirectory: () async => cache,
      supportDirectory: () async => cache,
    );
    return GeoStack._(
      cache: cache,
      repository: repository,
      transport: transport,
      pipeline: pipeline,
      groupFetcher: GeoGroupFetcher(
        pipeline: pipeline,
        rules: harness.rules,
        geo: repository,
        nowUtc: () => harness.now,
        backgroundAllowed: backgroundAllowed,
        windowsAutomaticTrafficAllowed: windowsAutomaticTrafficAllowed,
      ),
    );
  }

  final Directory cache;
  final GeoRepository repository;
  final GeoTransport transport;
  final GeoPipeline pipeline;
  final GeoGroupFetcher groupFetcher;

  Future<void> close() async {
    transport.close();
    await cache.delete(recursive: true);
  }
}
