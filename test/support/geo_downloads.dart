// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/geo/geo_file_waits.dart';
import 'package:glitch/data/geo/geo_group_fetcher.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/data/geo/geo_wanted_tags.dart';
import 'package:glitch/data/net/background_download_gate.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/rule_repository.dart';

import 'fixtures.dart' show routingRule, ruleGroupWithRules;
import 'results.dart';

/// Addresses the user typed, for a suite that lands or fails a download: the
/// files the app carries are never downloaded.
const typedGeoipUrl = 'https://files.example.com/geoip.dat';
const typedGeositeUrl = 'https://files.example.com/geosite.dat';

Future<void> typeGeoAddresses(RuleRepository rules) async => valueOf(
  await rules.setUserGeoUrls(
    geoipUrl: typedGeoipUrl,
    geositeUrl: typedGeositeUrl,
  ),
);

/// What the rules of [groups] say of their files, each file as [downloads] has
/// it, with no stream that outlives the tree.
Override geoFileWaitsOverride(
  List<RuleGroupWithRules> groups,
  GeoDownloads downloads,
) => geoFileWaitsProvider.overrideWith(
  (ref) => Stream.value(GeoFileWaits.read(groups, downloads)),
);

/// Where the geo file a rule waits for stands on Home.
enum AwaitedGeoFile { coming, failed, notDownloaded, there }

/// The rule of [providerId], in its group, that waits for a [file].
Override providerGeoFileOverride(int providerId, AwaitedGeoFile file) =>
    providerGeoFilesOverride({providerId: file});

/// [providerGeoFileOverride] for several providers, each with a file of its own,
/// and for a rule of the user's own that waits for [own].
Override providerGeoFilesOverride(
  Map<int, AwaitedGeoFile> files, {
  AwaitedGeoFile? own,
}) {
  final downloads = GeoDownloads();
  final groups = <RuleGroupWithRules>[];
  for (final (providerId, file) in [
    for (final entry in files.entries) (entry.key, entry.value),
    if (own != null) (null, own),
  ]) {
    final id = providerId ?? 0;
    final url = 'https://files-$id.example.com/geosite.dat';
    switch (file) {
      case AwaitedGeoFile.coming:
        downloads.expect([url]);
      case AwaitedGeoFile.failed:
        downloads.finish(url, failure: const GeoRefreshUnreachable());
      case AwaitedGeoFile.notDownloaded || AwaitedGeoFile.there:
        break;
    }
    groups.add(
      ruleGroupWithRules(
        id: 100 + id,
        provider: providerId != null,
        providerId: providerId,
        geositeUrl: url,
        rules: [
          routingRule(
            1000 + id,
            RuleKind.geosite,
            'category-ru',
            RuleOutcome.direct,
            groupId: 100 + id,
            geoFileHeld: file == AwaitedGeoFile.there,
          ),
        ],
      ),
    );
  }
  return geoFileWaitsOverride(groups, downloads);
}

/// Puts [bytes] among the held files under the digest of [content], its own
/// where left out, as a download does.
Future<String> holdGeoBlob(
  GeoBlobStore blobs,
  Uint8List bytes, {
  Uint8List? content,
}) async {
  final digest = crypto.sha256.convert(content ?? bytes).toString();
  final scratch = await blobs.createScratch();
  await scratch.writeAsBytes(bytes);
  await blobs.adopt(scratch, digest);
  return digest;
}

/// The store's record that the file of [url] is held with [tags].
Future<void> holdGeoFile(
  AppDatabase db,
  String url,
  GeoTagKind kind,
  Iterable<String> tags, {
  String sha256 = 'held',
}) async {
  final geo = GeoRepository(db);
  final source = valueOf(await geo.ensureSource(url));
  valueOf(
    await geo.recordFetch(
      source.id,
      sha256: sha256,
      bytes: 1,
      at: DateTime.utc(2026, 12, 23),
      tags: [
        for (final tag in tags)
          GeoTagSpec(kind: kind, tag: tag, entries: 1, bytes: 1),
      ],
    ),
  );
}

/// The downloads of [db]'s rules, each held on its way until the test lands or
/// fails it.
class HeldGeoDownloads implements GeoPipeline {
  HeldGeoDownloads(
    this.db, {
    this.backgroundAllowed,
    this.windowsAutomaticTrafficAllowed,
  }) : rules = RuleRepository(db);

  final AppDatabase db;
  final BackgroundDownloadGate? backgroundAllowed;
  final bool Function()? windowsAutomaticTrafficAllowed;
  final RuleRepository rules;

  /// The codes no file of theirs lists.
  final Set<String> unlisted = {};

  /// Every download asked for, in order.
  final List<String> asked = [];
  final Map<String, Completer<bool>> _ends = {};

  late final GeoGroupFetcher fetcher = GeoGroupFetcher(
    pipeline: this,
    rules: rules,
    geo: GeoRepository(db),
    nowUtc: () => DateTime.utc(2026, 12, 23),
    backgroundAllowed: backgroundAllowed,
    windowsAutomaticTrafficAllowed: windowsAutomaticTrafficAllowed,
  );

  List<Override> get overrides => [
    appDatabaseProvider.overrideWithValue(db),
    ...dataOverrides,
  ];

  /// [overrides] for a harness that brings [db] itself.
  List<Override> get dataOverrides => [
    ruleRepositoryProvider.overrideWithValue(rules),
    geoPipelineProvider.overrideWithValue(this),
    geoGroupFetcherProvider.overrideWithValue(fetcher),
  ];

  /// What the rules of [db] wait for, for a harness that brings its own.
  Override get waits => geoFileWaitsProvider.overrideWith(
    (ref) => watchGeoFileWaits(rules, downloads),
  );

  void land(String url) => _ends.remove(url)!.complete(true);

  final _failedRoutes = <String, UpdateRouteChoice?>{};

  void fail(String url, {UpdateRouteChoice? chosenRoute}) {
    _failedRoutes[url] = chosenRoute;
    _ends.remove(url)!.complete(false);
  }

  @override
  final GeoDownloads downloads = GeoDownloads();

  @override
  Future<GeoHold> settleHeld(
    String url,
    GeoTagKind kind, {
    required List<RuleGroupWithRules> groups,
  }) async =>
      GeoFileWaits.read(await rules.loadGroups(), downloads).file(url) == null
          ? GeoHold.current
          : GeoHold.needsDownload;

  @override
  Future<Result<GeoFetchResult, GeoStoringFailure>> refreshSource(
    String url,
    GeoTagKind kind, {
    required UpdateOwner owner,
    DownloadPermission? mayBegin,
  }) async {
    asked.add(url);
    downloads.progress(url, const GeoTransfer(received: 1, total: 4));
    final landed = await (_ends[url] = Completer()).future;
    if (!landed) {
      final chosenRoute = _failedRoutes.remove(url);
      downloads.finish(
        url,
        failure: GeoRefreshUnreachable(chosenRoute: chosenRoute),
      );
      return Ok(
        GeoTransportFailed(
          1,
          TransportFailure.unreachable,
          chosenRoute: chosenRoute,
        ),
      );
    }
    await holdGeoFile(db, url, kind, {
      for (final tag
          in geoTagsWantedByUrl(await rules.loadGroups())[url] ?? const {})
        unlisted.contains(tag) ? 'not-$tag' : tag,
    });
    downloads.finish(url);
    return const Ok(GeoFetched(1, sha256: 'held', bytes: 1));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// [HeldGeoDownloads] whose files a session can be built from once they have
/// landed.
class SessionGeoFiles extends HeldGeoDownloads {
  SessionGeoFiles(
    super.db, {
    super.backgroundAllowed,
    super.windowsAutomaticTrafficAllowed,
  });

  /// Holds every build open until it completes.
  Completer<void>? buildGate;

  /// The files whose bytes are gone, though the store calls them held.
  final Set<String> withoutBytes = {};

  /// What every build fails with, though the files are there.
  GeoPipelineFailure? buildFailure;

  /// What every build throws.
  Object? buildError;

  @override
  Future<Result<GeoAssets, GeoPipelineFailure>> buildAssets({
    List<GeoFileTags> geoipFiles = const [],
    List<GeoFileTags> geositeFiles = const [],
  }) async {
    await buildGate?.future;
    if (buildError case final error?) throw error;
    if (buildFailure case final failure?) return Err(failure);
    final slices = [for (final file in geositeFiles) await _sliceOf(file)];
    if (slices.every((slice) => slice.namespace == null)) {
      return const Err(GeoSourceNotFetched(1));
    }
    return Ok(
      GeoAssets(
        directory: '/geo/v1',
        hasGeoip: false,
        hasGeosite: true,
        geositeFiles: slices,
      ),
    );
  }

  Future<GeoFileSlice> _sliceOf(GeoFileTags file) async {
    final source = await GeoRepository(db).sourceByUrl(file.url);
    if (source?.sha256 == null || withoutBytes.contains(file.url)) {
      return const GeoFileSlice.skipped();
    }
    return GeoFileSlice(
      namespace: 'gaa_',
      tags: {
        for (final tag in file.tags)
          if (!unlisted.contains(tag)) 'gaa_$tag',
      },
    );
  }

  @override
  Future<void> pruneStale({
    String? keep,
    bool Function()? stillCurrent,
  }) async {}

  @override
  Future<void> pruneUnreferencedSources() async {}
}
