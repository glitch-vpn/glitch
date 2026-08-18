// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/geo/geo_blob_store.dart';
import 'package:glitch_vpn/data/geo/geo_fetch_result.dart';
import 'package:glitch_vpn/data/geo/geo_fetcher.dart';
import 'package:glitch_vpn/data/geo/geo_transport.dart';
import 'package:glitch_vpn/data/net/response_policy.dart';
import 'package:glitch_vpn/data/repositories/geo_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/store_failure.dart';

import '../../support/results.dart';

/// A scripted transport: it hands back the results the test set and records what
/// it was asked, so a test can assert both the outcome and that a rung of the
/// revalidation ladder was skipped.
class _FakeGeoTransport implements GeoTransport {
  GeoHttpResult result = const GeoHttpNotModified();
  String? sidecarDigest;

  bool fetchCalled = false;
  Uri? fetchedUrl;
  String? sentEtag;
  String? sentLastModified;

  bool digestCalled = false;
  Uri? digestUrl;

  @override
  Future<GeoHttpResult> fetch(
    Uri url, {
    String? etag,
    String? lastModified,
    void Function(int received, int total)? onProgress,
  }) async {
    fetchCalled = true;
    fetchedUrl = url;
    sentEtag = etag;
    sentLastModified = lastModified;
    return result;
  }

  @override
  Future<String?> fetchDigest(Uri url) async {
    digestCalled = true;
    digestUrl = url;
    return sidecarDigest;
  }

  @override
  void close() {}
}

/// A store that returns a scripted digest and remembers what it was handed, or
/// throws when told to, standing in for a disk that will not take the bytes.
class _FakeGeoBlobStore implements GeoBlobStore {
  String digest = 'f' * 64;
  Object? throwOnWrite;

  final List<Uint8List> written = [];

  @override
  Future<String> write(Uint8List bytes) async {
    final failure = throwOnWrite;
    if (failure != null) throw failure;
    written.add(bytes);
    return digest;
  }

  @override
  Future<Uint8List?> read(String digest) async => null;

  @override
  Future<File> fileFor(String digest) async => throw UnimplementedError();

  @override
  Future<void> sweepExcept(Set<String> keep) async => swept.add(keep);

  final List<Set<String>> swept = [];
}

void main() {
  const url = 'https://example.com/geoip.dat';
  final now = DateTime(2026, 8, 9);

  late AppDatabase db;
  late GeoRepository repository;
  late _FakeGeoTransport transport;
  late _FakeGeoBlobStore blobs;
  late GeoFetcher fetcher;

  setUp(() {
    db = AppDatabase.inMemory();
    repository = GeoRepository(db);
    transport = _FakeGeoTransport();
    blobs = _FakeGeoBlobStore();
    fetcher = GeoFetcher(
      transport: transport,
      blobStore: blobs,
      repository: repository,
      now: () => now,
    );
  });

  tearDown(() => db.close());

  Future<GeoSource> ensure([String address = url]) async =>
      valueOf(await repository.ensureSource(address));

  Future<GeoSource> row() => db.select(db.geoSources).getSingle();

  group('a url the transport will not dial', () {
    test(
      'a non-http(s) scheme is a transport failure that never dials',
      () async {
        final source = await ensure('ftp://example.com/geoip.dat');

        final result = await fetcher.fetch(source);

        expect(result, isA<GeoTransportFailed>());
        expect(
          (result as GeoTransportFailed).failure,
          TransportFailure.unreachable,
        );
        expect(result.sourceId, source.id);
        expect(transport.digestCalled, isFalse);
        expect(transport.fetchCalled, isFalse);
      },
    );
  });

  group('the digest sidecar shortcut', () {
    test(
      'a published digest matching the stored one skips the download',
      () async {
        final source = (await ensure()).copyWith(sha256: Value('a' * 64));
        transport.sidecarDigest = 'a' * 64;

        final result = await fetcher.fetch(source);

        expect(result, isA<GeoNotModified>());
        expect(result.sourceId, source.id);
        expect(transport.fetchCalled, isFalse);
        expect(transport.digestUrl, Uri.parse('$url.sha256'));
      },
    );

    test('a published digest that differs falls through to a fetch', () async {
      final source = (await ensure()).copyWith(sha256: Value('a' * 64));
      transport.sidecarDigest = 'b' * 64;

      await fetcher.fetch(source);

      expect(transport.digestCalled, isTrue);
      expect(transport.fetchCalled, isTrue);
    });

    test('an absent sidecar falls through to a fetch', () async {
      final source = (await ensure()).copyWith(sha256: Value('a' * 64));
      transport.sidecarDigest = null;

      await fetcher.fetch(source);

      expect(transport.digestCalled, isTrue);
      expect(transport.fetchCalled, isTrue);
    });

    test(
      'a source with nothing stored is fetched without reading the sidecar',
      () async {
        final source = await ensure();

        await fetcher.fetch(source);

        expect(transport.digestCalled, isFalse);
        expect(transport.fetchCalled, isTrue);
        expect(transport.sentEtag, isNull);
        expect(transport.sentLastModified, isNull);
      },
    );
  });

  group('what the transport returns', () {
    test('a 304 is reported as not modified', () async {
      final source = await ensure();
      transport.result = const GeoHttpNotModified();

      final result = await fetcher.fetch(source);

      expect(result, isA<GeoNotModified>());
      expect(result.sourceId, source.id);
    });

    test(
      'a body is stored, recorded with its digest and validators, then reported as fetched',
      () async {
        final source = (await ensure()).copyWith(
          sha256: Value('a' * 64),
          etag: Value('W/"old"'),
          lastModified: Value('Wed, 05 Aug 2026 10:00:00 GMT'),
        );
        transport.sidecarDigest = null;
        transport.result = GeoHttpBody(
          bytes: Uint8List.fromList(const [1, 2, 3, 4]),
          etag: '"new"',
          lastModified: 'Thu, 06 Aug 2026 10:00:00 GMT',
        );
        blobs.digest = 'c' * 64;

        final result = await fetcher.fetch(source);

        expect(result, isA<GeoFetched>());
        final fetched = result as GeoFetched;
        expect(fetched.sourceId, source.id);
        expect(fetched.sha256, 'c' * 64);
        expect(fetched.bytes, 4);

        // The conditional request carries the validators the source already held.
        expect(transport.sentEtag, 'W/"old"');
        expect(transport.sentLastModified, 'Wed, 05 Aug 2026 10:00:00 GMT');

        expect(blobs.written.single, const [1, 2, 3, 4]);

        // recordFetch persisted the blob's digest, the byte count and the body's
        // own validators, and cleared any prior refusal.
        final stored = await row();
        expect(stored.sha256, 'c' * 64);
        expect(stored.bytes, 4);
        expect(stored.etag, '"new"');
        expect(stored.lastModified, 'Thu, 06 Aug 2026 10:00:00 GMT');
        expect(stored.fetchedAt, now);
        expect(stored.refusedTooLarge, isFalse);
      },
    );

    test(
      'an oversized body is refused and the size that refused it is recorded',
      () async {
        final source = await ensure();
        transport.result = const GeoHttpTooLarge(60_000_000);

        final result = await fetcher.fetch(source);

        expect(result, isA<GeoRefusedTooLarge>());
        expect((result as GeoRefusedTooLarge).bytes, 60_000_000);
        expect(result.sourceId, source.id);
        expect(blobs.written, isEmpty);

        final stored = await row();
        expect(stored.refusedTooLarge, isTrue);
        expect(stored.bytes, 60_000_000);
        expect(stored.sha256, isNull);
        expect(stored.fetchedAt, now);
      },
    );

    test('a transport failure is carried through', () async {
      final source = await ensure();
      transport.result = const GeoHttpFailed(TransportFailure.timeout);

      final result = await fetcher.fetch(source);

      expect(result, isA<GeoTransportFailed>());
      expect((result as GeoTransportFailed).failure, TransportFailure.timeout);
      expect(result.sourceId, source.id);
    });
  });

  group('a store that will not take the bytes', () {
    test(
      'a blob write that throws is a store failure and records nothing',
      () async {
        final source = await ensure();
        transport.result = GeoHttpBody(
          bytes: Uint8List.fromList(const [1, 2, 3]),
        );
        blobs.throwOnWrite = const FileSystemException('disk full');

        final result = await fetcher.fetch(source);

        expect(result, isA<GeoStoreFailed>());
        final failure = (result as GeoStoreFailed).failure;
        expect(failure, isA<StoreUnavailable>());
        expect((failure as StoreUnavailable).failure, isA<StoreUnwritable>());
        expect(result.sourceId, source.id);

        // The bytes never reached a recorded row.
        expect((await row()).sha256, isNull);
      },
    );

    test(
      'a source pruned before the record lands is a store failure',
      () async {
        final source = await ensure();
        await db.customStatement('DELETE FROM geo_sources');
        transport.result = GeoHttpBody(
          bytes: Uint8List.fromList(const [1, 2, 3]),
        );

        final result = await fetcher.fetch(source);

        expect(result, isA<GeoStoreFailed>());
        final failure = (result as GeoStoreFailed).failure;
        expect(failure, isA<GeoSourceMissing>());
        expect((failure as GeoSourceMissing).id, source.id);
      },
    );

    test('a source pruned before a refusal lands is a store failure', () async {
      final source = await ensure();
      await db.customStatement('DELETE FROM geo_sources');
      transport.result = const GeoHttpTooLarge(60_000_000);

      final result = await fetcher.fetch(source);

      expect(result, isA<GeoStoreFailed>());
      expect((result as GeoStoreFailed).failure, isA<GeoSourceMissing>());
    });
  });
}
