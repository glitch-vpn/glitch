// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show GeoTagKind;
import '../net/response_policy.dart';
import '../net/update_routes.dart' show UpdateOwner;
import '../repositories/geo_repository.dart';
import '../repositories/repository_failure.dart';
import '../repositories/store_failure.dart';
import 'disk_full.dart';
import 'geo_blob_store.dart';
import 'geo_fetch_result.dart';
import 'geo_reduction.dart';
import 'geo_transport.dart';

/// Fetches or refreshes one geo source, skipping the transfer when nothing
/// changed, and keeps of the download only the categories the rules read. The
/// revalidation ladder runs cheapest first: a published digest sidecar, then a
/// conditional GET, then the download itself; it is skipped when a category a
/// rule reads is one the held file lacks, since only the download holds it.
class GeoFetcher {
  GeoFetcher({
    required GeoTransport transport,
    required GeoBlobStore blobStore,
    required GeoRepository repository,
    required DateTime Function() now,
  }) : _transport = transport,
       _blobs = blobStore,
       _repository = repository,
       _now = now;

  final GeoTransport _transport;
  final GeoBlobStore _blobs;
  final GeoRepository _repository;
  final DateTime Function() _now;

  /// [wanted] is every code (lower-cased) a rule reads from this address, and
  /// [owner] whose servers may carry the download.
  ///
  /// Throws the [FileSystemException] of a disk that has no room for the file or
  /// for its cut.
  Future<GeoFetchResult> fetch(
    GeoSource source, {
    required UpdateOwner owner,
    required GeoTagKind kind,
    required Set<String> wanted,
    void Function(int received, int total)? onProgress,
  }) async {
    final url = Uri.tryParse(source.url);
    if (url == null || !(url.isScheme('https') || url.isScheme('http'))) {
      return GeoTransportFailed(source.id, TransportFailure.unreachable);
    }

    // Unchanged upstream means the held file is current only while it holds
    // every category asked for, and a file refused for size has nothing held to
    // be current.
    final lacksWanted =
        (await _repository.wantedButNotHeld(
          source.id,
          wanted,
          kind: kind,
        )).isNotEmpty;
    final revalidate =
        !lacksWanted && !source.refusedTooLarge && await _holdsFile(source);

    // A sidecar is worth reading only when there is an upstream digest to
    // compare it against; a match means the file we hold was cut from the
    // current one.
    final stored = source.upstreamSha256;
    if (revalidate && stored != null) {
      final published = await _transport.fetchDigest(
        _sidecar(url),
        owner: owner,
      );
      if (published != null && published == stored) {
        return _confirmed(source.id);
      }
    }

    final download = await _blobs.createScratch();
    try {
      final result = await _transport.fetch(
        url,
        owner: owner,
        destination: download,
        etag: revalidate ? source.etag : null,
        lastModified: revalidate ? source.lastModified : null,
        onProgress: onProgress,
      );
      final outcome = switch (result) {
        GeoHttpNotModified() => await _confirmed(source.id),
        GeoHttpFailed(:final failure) => GeoTransportFailed(source.id, failure),
        GeoHttpTooLarge(:final bytes) => await _refuse(source.id, bytes),
        // Only a digest sidecar is read into memory, never a `.dat`.
        GeoHttpBody() => GeoTransportFailed(
          source.id,
          TransportFailure.unreachable,
        ),
        GeoHttpDownloaded() => await _store(source, kind, wanted, result),
      };
      switch (outcome) {
        case GeoTransportFailed() || GeoUnparseable():
          _transport.broughtNoFile(url);
        case GeoFetched() ||
            GeoNotModified() ||
            GeoRefusedTooLarge() ||
            GeoStoreFailed():
          break;
      }
      return outcome;
    } finally {
      await _blobs.discard(download);
    }
  }

  /// Whether the held file is on disk and whole: a row that names a blob swept
  /// away has nothing a "not modified" could stand for.
  Future<bool> _holdsFile(GeoSource source) async {
    final digest = source.sha256;
    return digest != null &&
        await _blobs.whole(digest, bytes: source.bytes) != null;
  }

  /// `Uri.fragment` and query ride along untouched; only the path grows the
  /// `.sha256` suffix, matching the file published beside the `.dat`.
  Uri _sidecar(Uri url) => url.replace(path: '${url.path}.sha256');

  /// Records the check, so a file the upstream still serves unchanged is next
  /// due after the usual interval rather than at every tick.
  Future<GeoFetchResult> _confirmed(int sourceId) async {
    final recorded = await _repository.markAttempted(sourceId, at: _now());
    return switch (recorded) {
      Err(:final failure) => GeoStoreFailed(sourceId, failure),
      Ok() => GeoNotModified(sourceId),
    };
  }

  Future<GeoFetchResult> _refuse(int sourceId, int bytes) async {
    final recorded = await _repository.markRefused(
      sourceId,
      bytes: bytes,
      at: _now(),
    );
    return switch (recorded) {
      Err(:final failure) => GeoStoreFailed(sourceId, failure),
      Ok() => GeoRefusedTooLarge(sourceId, bytes: bytes),
    };
  }

  /// Cuts the download to [wanted], keeps the cut as the held file and records
  /// it with the tag list in one write. The download is dropped by the caller
  /// whether or not this succeeds, and a failure here leaves the file held
  /// before and the row that names it.
  Future<GeoFetchResult> _store(
    GeoSource source,
    GeoTagKind kind,
    Set<String> wanted,
    GeoHttpDownloaded download,
  ) async {
    final sourceId = source.id;
    final held = await _blobs.createScratch();
    final GeoReduction reduction;
    try {
      reduction = await reduceGeoFile(
        source: download.file,
        destination: held,
        wanted: wanted,
        kind: kind,
      );
      if (source.refusedSha256 == reduction.sha256) {
        throw const GeoDatFailure('engine refused this file', 0);
      }
    } on GeoDatFailure {
      await _blobs.discard(held);
      final recorded = await _repository.markAttempted(sourceId, at: _now());
      return switch (recorded) {
        Err(:final failure) => GeoStoreFailed(sourceId, failure),
        Ok() => GeoUnparseable(sourceId),
      };
    } on Object catch (error) {
      await _blobs.discard(held);
      if (isDiskFull(error)) rethrow;
      return GeoStoreFailed(
        sourceId,
        const StoreUnavailable(StoreUnwritable()),
      );
    }

    final Result<bool, RepositoryFailure> recorded;
    try {
      recorded = await _blobs.inTurn(() async {
        await _blobs.adopt(held, reduction.sha256);
        return _repository.recordFetch(
          sourceId,
          sha256: reduction.sha256,
          bytes: reduction.bytes,
          upstreamSha256: download.sha256,
          upstreamBytes: download.bytes,
          at: _now(),
          etag: download.etag,
          lastModified: download.lastModified,
          tags: reduction.tags,
        );
      });
    } on FileSystemException catch (error) {
      await _blobs.discard(held);
      if (isDiskFull(error)) rethrow;
      return GeoStoreFailed(
        sourceId,
        const StoreUnavailable(StoreUnwritable()),
      );
    }
    return switch (recorded) {
      Err(:final failure) => GeoStoreFailed(sourceId, failure),
      Ok(value: false) => GeoUnparseable(sourceId),
      Ok() => GeoFetched(
        sourceId,
        sha256: reduction.sha256,
        bytes: reduction.bytes,
      ),
    };
  }
}
