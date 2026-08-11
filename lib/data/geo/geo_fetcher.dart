// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../net/response_policy.dart';
import '../repositories/geo_repository.dart';
import '../repositories/repository_failure.dart';
import '../repositories/store_failure.dart';
import 'geo_blob_store.dart';
import 'geo_fetch_result.dart';
import 'geo_transport.dart';

/// Fetches or refreshes one geo source, skipping the transfer when nothing
/// changed. The revalidation ladder runs cheapest first: a published digest
/// sidecar, then a conditional GET, then the download itself.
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

  Future<GeoFetchResult> fetch(
    GeoSource source, {
    void Function(int received, int total)? onProgress,
  }) async {
    final url = Uri.tryParse(source.url);
    if (url == null || !(url.isScheme('https') || url.isScheme('http'))) {
      return GeoTransportFailed(source.id, TransportFailure.unreachable);
    }

    // A sidecar is worth reading only when there is a stored digest to compare
    // it against; a match means the file we already hold is current.
    final stored = source.sha256;
    if (stored != null) {
      final published = await _transport.fetchDigest(_sidecar(url));
      if (published != null && published == stored) {
        return GeoNotModified(source.id);
      }
    }

    final result = await _transport.fetch(
      url,
      etag: source.etag,
      lastModified: source.lastModified,
      onProgress: onProgress,
    );
    switch (result) {
      case GeoHttpNotModified():
        return GeoNotModified(source.id);
      case GeoHttpFailed(:final failure):
        return GeoTransportFailed(source.id, failure);
      case GeoHttpTooLarge(:final bytes):
        return _refuse(source.id, bytes);
      case GeoHttpBody(:final bytes, :final etag, :final lastModified):
        return _store(source.id, bytes, etag, lastModified);
    }
  }

  /// `Uri.fragment` and query ride along untouched; only the path grows the
  /// `.sha256` suffix, matching the file published beside the `.dat`.
  Uri _sidecar(Uri url) => url.replace(path: '${url.path}.sha256');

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

  Future<GeoFetchResult> _store(
    int sourceId,
    Uint8List bytes,
    String? etag,
    String? lastModified,
  ) async {
    final String digest;
    try {
      digest = await _blobs.write(bytes);
    } on Object {
      return GeoStoreFailed(
        sourceId,
        const StoreUnavailable(StoreUnwritable()),
      );
    }

    final recorded = await _repository.recordFetch(
      sourceId,
      sha256: digest,
      bytes: bytes.length,
      at: _now(),
      etag: etag,
      lastModified: lastModified,
    );
    return switch (recorded) {
      Err(:final failure) => GeoStoreFailed(sourceId, failure),
      Ok() => GeoFetched(sourceId, sha256: digest, bytes: bytes.length),
    };
  }
}
