// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/disk_full.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_fetcher.dart';
import 'package:glitch/data/geo/geo_transport.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:path/path.dart' as p;

import '../../support/geo_dat_fixtures.dart';
import '../../support/results.dart';

/// A scripted transport: it writes the bytes the test set into the file it is
/// asked to fill and records what it was asked, so a test can assert both the
/// outcome and that a rung of the revalidation ladder was skipped.
class _FakeGeoTransport implements GeoTransport {
  GeoHttpResult? result;
  Uint8List? body;
  String? etag;
  String? lastModified;
  String? sidecarDigest;

  bool fetchCalled = false;
  Uri? fetchedUrl;
  final owners = <UpdateOwner>[];
  String? sentEtag;
  String? sentLastModified;

  bool digestCalled = false;
  Uri? digestUrl;

  /// The addresses whose route brought no file.
  final broughtNothing = <Uri>[];

  @override
  void broughtNoFile(Uri url) => broughtNothing.add(url);

  @override
  Future<GeoHttpResult> fetch(
    Uri url, {
    required UpdateOwner owner,
    required File destination,
    String? etag,
    String? lastModified,
    void Function(int received, int total)? onProgress,
    DownloadPermission? permission,
  }) async {
    fetchCalled = true;
    fetchedUrl = url;
    owners.add(owner);
    sentEtag = etag;
    sentLastModified = lastModified;
    final scripted = result;
    if (scripted != null) return scripted;
    final bytes = body;
    if (bytes == null) return const GeoHttpNotModified();
    await destination.writeAsBytes(bytes);
    return GeoHttpDownloaded(
      file: destination,
      bytes: bytes.length,
      sha256: sha256.convert(bytes).toString(),
      etag: this.etag,
      lastModified: this.lastModified,
    );
  }

  @override
  Future<String?> fetchDigest(
    Uri url, {
    required UpdateOwner owner,
    DownloadPermission? permission,
  }) async {
    digestCalled = true;
    owners.add(owner);
    digestUrl = url;
    return sidecarDigest;
  }

  @override
  void close() {}
}

/// Has no room left when a finished cut is put in place.
class _FullBlobStore extends GeoBlobStore {
  _FullBlobStore(super.baseDirectory);

  @override
  Future<void> adopt(File scratch, String digest) async =>
      throw FileSystemException(
        'full',
        scratch.path,
        OSError('', Platform.isWindows ? 112 : 28),
      );
}

void main() {
  const url = 'https://example.com/geoip.dat';
  final now = DateTime(2026, 8, 9);

  late AppDatabase db;
  late GeoRepository repository;
  late _FakeGeoTransport transport;
  late Directory cache;
  late GeoBlobStore blobs;
  late GeoFetcher fetcher;

  setUp(() async {
    db = AppDatabase.inMemory();
    repository = GeoRepository(db);
    transport = _FakeGeoTransport();
    cache = await Directory.systemTemp.createTemp('geo_fetcher_test');
    blobs = GeoBlobStore(() async => cache);
    fetcher = GeoFetcher(
      transport: transport,
      blobStore: blobs,
      repository: repository,
      now: () => now,
    );
  });

  tearDown(() async {
    await db.close();
    await cache.delete(recursive: true);
  });

  Future<GeoSource> ensure([String address = url]) async =>
      valueOf(await repository.ensureSource(address));

  Future<GeoSource> row() => db.select(db.geoSources).getSingle();

  Future<GeoFetchResult> fetch(
    GeoSource source, {
    Set<String> wanted = const {},
    UpdateOwner owner = const UserOwner(),
  }) => fetcher.fetch(
    source,
    owner: owner,
    kind: GeoTagKind.site,
    wanted: wanted,
  );

  List<String> blobNames() =>
      Directory(
          p.join(cache.path, 'geo', 'blobs'),
        ).listSync().map((entry) => p.basename(entry.path)).toList()
        ..sort();

  /// A fetched source holding only `ru` of an upstream that also listed `us`.
  Future<GeoSource> heldRu() async {
    final upstream = datOf([
      record('ru', entries: 2),
      record('us', entries: 3),
    ]);
    transport.body = upstream;
    transport.etag = '"v1"';
    final source = await ensure();
    expect(await fetch(source, wanted: {'ru'}), isA<GeoFetched>());
    transport
      ..body = null
      ..etag = null
      ..fetchCalled = false;
    return row();
  }

  group('a url the transport will not dial', () {
    test(
      'a non-http(s) scheme is a transport failure that never dials',
      () async {
        final source = await ensure('ftp://example.com/geoip.dat');

        final result = await fetch(source);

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

  group('whose servers may carry the download', () {
    test(
      'are the owner the caller named, for the file and its digest',
      () async {
        final source = (await ensure()).copyWith(
          sha256: Value('b' * 64),
          upstreamSha256: Value('a' * 64),
        );
        await _holdFile(blobs, source);
        transport
          ..sidecarDigest = 'c' * 64
          ..body = datOf([record('ru', entries: 2)]);

        await fetch(source, owner: const ProviderOwner(4));

        expect(transport.owners, [
          const ProviderOwner(4),
          const ProviderOwner(4),
        ]);
      },
    );
  });

  group('the digest sidecar shortcut', () {
    test(
      'a published digest matching the upstream one skips the download',
      () async {
        final source = (await ensure()).copyWith(
          sha256: Value('b' * 64),
          upstreamSha256: Value('a' * 64),
        );
        await _holdFile(blobs, source);
        transport.sidecarDigest = 'a' * 64;

        final result = await fetch(source);

        expect(result, isA<GeoNotModified>());
        expect(result.sourceId, source.id);
        expect(transport.fetchCalled, isFalse);
        expect(transport.digestUrl, Uri.parse('$url.sha256'));
      },
    );

    test('the digest of the held file is not the one compared', () async {
      final source = (await ensure()).copyWith(
        sha256: Value('a' * 64),
        upstreamSha256: Value('b' * 64),
      );
      await _holdFile(blobs, source);
      transport.sidecarDigest = 'a' * 64;

      await fetch(source);

      expect(transport.fetchCalled, isTrue);
    });

    test('a published digest that differs falls through to a fetch', () async {
      final source = (await ensure()).copyWith(
        sha256: Value('a' * 64),
        upstreamSha256: Value('a' * 64),
      );
      await _holdFile(blobs, source);
      transport.sidecarDigest = 'b' * 64;

      await fetch(source);

      expect(transport.digestCalled, isTrue);
      expect(transport.fetchCalled, isTrue);
    });

    test('an absent sidecar falls through to a fetch', () async {
      final source = (await ensure()).copyWith(
        sha256: Value('a' * 64),
        upstreamSha256: Value('a' * 64),
      );
      await _holdFile(blobs, source);

      await fetch(source);

      expect(transport.digestCalled, isTrue);
      expect(transport.fetchCalled, isTrue);
    });

    test(
      'a source with nothing stored is fetched without reading the sidecar',
      () async {
        final source = await ensure();

        await fetch(source);

        expect(transport.digestCalled, isFalse);
        expect(transport.fetchCalled, isTrue);
        expect(transport.sentEtag, isNull);
        expect(transport.sentLastModified, isNull);
      },
    );
  });

  group('what the transport returns', () {
    for (final (answer, script, brought) in [
      (
        'a refusing status',
        (_FakeGeoTransport transport) =>
            transport.result = const GeoHttpFailed(
              TransportFailure.unreachable,
            ),
        false,
      ),
      (
        'a page in the file\'s place',
        (_FakeGeoTransport transport) =>
            transport.body = Uint8List.fromList(
              '<html>blocked</html>'.codeUnits,
            ),
        false,
      ),
      (
        'the file',
        (_FakeGeoTransport transport) =>
            transport.body = datOf([record('ru', entries: 2)]),
        true,
      ),
      (
        'an unchanged file',
        (_FakeGeoTransport transport) =>
            transport.result = const GeoHttpNotModified(),
        true,
      ),
    ]) {
      test(
        '$answer ${brought ? 'keeps the route' : 'is told to the '
                'routes'}',
        () async {
          script(transport);

          await fetch(await ensure(), wanted: {'ru'});

          expect(
            transport.broughtNothing,
            brought ? isEmpty : [Uri.parse(url)],
          );
        },
      );
    }

    test('a 304 is reported as not modified', () async {
      final source = await ensure();
      transport.result = const GeoHttpNotModified();

      final result = await fetch(source);

      expect(result, isA<GeoNotModified>());
      expect(result.sourceId, source.id);
    });

    test(
      'a 304 stamps the check so the file is not due again at once',
      () async {
        final source = await ensure();
        expect(source.fetchedAt, isNull);
        transport.result = const GeoHttpNotModified();

        await fetch(source);

        expect((await repository.sourceByUrl(source.url))!.fetchedAt, now);
      },
    );

    test('a matching digest sidecar stamps the check too', () async {
      final source = (await ensure()).copyWith(
        sha256: Value('b' * 64),
        upstreamSha256: Value('a' * 64),
      );
      await _holdFile(blobs, source);
      transport.sidecarDigest = 'a' * 64;

      await fetch(source);

      expect((await repository.sourceByUrl(source.url))!.fetchedAt, now);
    });

    test(
      'a body is cut to the wanted records and recorded with both digests',
      () async {
        final ru = record('ru', entries: 2);
        final upstream = datOf([record('us', entries: 3), ru]);
        transport
          ..body = upstream
          ..etag = '"new"'
          ..lastModified = 'Thu, 06 Aug 2026 10:00:00 GMT';
        final source = await ensure();

        final result = await fetch(source, wanted: {'ru'});

        expect(result, isA<GeoFetched>());
        final fetched = result as GeoFetched;
        expect(fetched.sha256, sha256.convert(ru).toString());
        expect(fetched.bytes, ru.length);

        final stored = await row();
        expect(stored.sha256, fetched.sha256);
        expect(stored.bytes, ru.length);
        expect(stored.upstreamSha256, sha256.convert(upstream).toString());
        expect(stored.upstreamBytes, upstream.length);
        expect(stored.etag, '"new"');
        expect(stored.lastModified, 'Thu, 06 Aug 2026 10:00:00 GMT');
        expect(stored.fetchedAt, now);
        expect(stored.refusedTooLarge, isFalse);

        expect(await (await blobs.fileFor(fetched.sha256)).readAsBytes(), ru);
        final tags = await repository.tags(source.id);
        expect(
          {for (final tag in tags) tag.tag: tag.held},
          {'ru': true, 'us': false},
        );
      },
    );

    test(
      'the download is dropped once cut, leaving only the held file',
      () async {
        transport.body = datOf([record('ru'), record('us')]);
        final source = await ensure();

        final result = await fetch(source, wanted: {'ru'});

        expect(blobNames(), ['${(result as GeoFetched).sha256}.dat']);
      },
    );

    test(
      'an oversized body is refused and the size that refused it is recorded',
      () async {
        final source = await ensure();
        transport.result = const GeoHttpTooLarge(160_000_000);

        final result = await fetch(source);

        expect(result, isA<GeoRefusedTooLarge>());
        expect((result as GeoRefusedTooLarge).bytes, 160_000_000);
        expect(result.sourceId, source.id);

        final stored = await row();
        expect(stored.refusedTooLarge, isTrue);
        expect(stored.bytes, isNull);
        expect(stored.upstreamBytes, 160_000_000);
        expect(stored.sha256, isNull);
        expect(stored.fetchedAt, now);
      },
    );

    test('a transport failure is carried through', () async {
      final source = await ensure();
      transport.result = const GeoHttpFailed(TransportFailure.timeout);

      final result = await fetch(source);

      expect(result, isA<GeoTransportFailed>());
      expect((result as GeoTransportFailed).failure, TransportFailure.timeout);
      expect(result.sourceId, source.id);
    });
  });

  group('a category a rule reads that the held file lacks', () {
    test('is fetched even when the upstream digest has not moved', () async {
      final held = await heldRu();
      transport
        ..sidecarDigest = held.upstreamSha256
        ..body = datOf([record('ru', entries: 2), record('us', entries: 3)]);

      final result = await fetch(held, wanted: {'ru', 'us'});

      expect(result, isA<GeoFetched>());
      expect(transport.digestCalled, isFalse);
      expect(transport.fetchCalled, isTrue);
      expect(transport.sentEtag, isNull);
      final tags = await repository.tags(held.id);
      expect(tags.every((tag) => tag.held), isTrue);
    });

    test(
      'a category the upstream never listed does not force a download',
      () async {
        final held = await heldRu();
        transport.sidecarDigest = held.upstreamSha256;

        final result = await fetch(held, wanted: {'ru', 'nowhere'});

        expect(result, isA<GeoNotModified>());
        expect(transport.fetchCalled, isFalse);
      },
    );

    test(
      'a file that is held and wanted keeps its conditional request',
      () async {
        final held = await heldRu();

        await fetch(held, wanted: {'ru'});

        expect(transport.sentEtag, '"v1"');
      },
    );

    test('a blob swept from disk is fetched again, not revalidated', () async {
      final held = await heldRu();
      await blobs.sweepExcept(const {});

      await fetch(held, wanted: {'ru'});

      expect(transport.sentEtag, isNull);
    });
  });

  test('a held file cut short is fetched again, not revalidated', () async {
    final held = await heldRu();
    await (await blobs.fileFor(held.sha256!)).writeAsBytes(const []);

    await fetch(held, wanted: {'ru'});

    expect(transport.sentEtag, isNull);
  });

  test('a refused file stays out until its content changes', () async {
    final source = await ensure();
    final refused = record('ru', entries: 1);
    final digest = sha256.convert(refused).toString();
    valueOf(
      await repository.recordFetch(
        source.id,
        sha256: digest,
        bytes: refused.length,
        at: now,
      ),
    );
    valueOf(await repository.refuseFile(url, digest));
    transport.body = refused;
    expect(await fetch(await row(), wanted: {'ru'}), isA<GeoUnparseable>());
    expect((await row()).sha256, isNull);
    expect(blobNames(), isEmpty);
    // The request can also have started before the refusal was recorded.
    expect(await fetch(source, wanted: {'ru'}), isA<GeoUnparseable>());
    expect((await row()).sha256, isNull);

    transport.body = record('ru', entries: 2);
    expect(await fetch(source, wanted: {'ru'}), isA<GeoFetched>());
    expect((await row()).sha256, isNotNull);
  });

  test('a Go regexp in an update replaces the held file', () async {
    final held = await heldRu();
    final expression = r'(?i)^ads\.'.codeUnits;
    transport.body = recordWithEntry('ru', [
      8,
      1,
      18,
      expression.length,
      ...expression,
    ]);
    expect(await fetch(held, wanted: {'ru'}), isA<GeoFetched>());
    expect((await row()).sha256, isNot(held.sha256));
  });

  group('a download that fails leaves the held file', () {
    test(
      'a malformed replacement leaves the usable category in place',
      () async {
        final held = await heldRu();
        transport.body = recordWithEntry('ru', [18, 2, 97]);
        expect(await fetch(held, wanted: {'ru'}), isA<GeoUnparseable>());
        expect((await row()).sha256, held.sha256);
        expect(
          await (await blobs.fileFor(held.sha256!)).readAsBytes(),
          record('ru', entries: 2),
        );
      },
    );

    test('a transport failure keeps the row and the blob', () async {
      final held = await heldRu();
      transport.result = const GeoHttpFailed(TransportFailure.timeout);

      await fetch(held, wanted: {'ru', 'us'});

      final stored = await row();
      expect(stored.sha256, held.sha256);
      expect(await (await blobs.fileFor(held.sha256!)).exists(), isTrue);
      expect(
        (await repository.tags(held.id)).where((t) => t.held),
        hasLength(1),
      );
    });

    test(
      'a download that is not a geo list keeps the row and the blob',
      () async {
        final held = await heldRu();
        transport.body = Uint8List.fromList('<html>blocked</html>'.codeUnits);

        final result = await fetch(held, wanted: {'ru', 'us'});

        expect(result, isA<GeoUnparseable>());
        expect(result.sourceId, held.id);
        expect((await row()).sha256, held.sha256);
        expect(await (await blobs.fileFor(held.sha256!)).exists(), isTrue);
        expect(blobNames(), ['${held.sha256}.dat']);
      },
    );

    test('a download that is not a geo list is recorded as an attempt that '
        'keeps the validators', () async {
      final held = await heldRu();
      await db.customStatement('UPDATE geo_sources SET fetched_at = 0');
      transport.body = Uint8List.fromList('<html>blocked</html>'.codeUnits);

      await fetch(held, wanted: {'ru', 'us'});

      final stored = await row();
      expect(stored.fetchedAt, now);
      expect(stored.etag, held.etag);
      expect(stored.lastModified, held.lastModified);
      expect(stored.upstreamSha256, held.upstreamSha256);
    });

    test(
      'a source pruned before the record lands is a store failure',
      () async {
        final source = await ensure();
        await db.customStatement('DELETE FROM geo_sources');
        transport.body = datOf([record('ru')]);

        final result = await fetch(source, wanted: {'ru'});

        expect(result, isA<GeoStoreFailed>());
        final failure = (result as GeoStoreFailed).failure;
        expect(failure, isA<GeoSourceMissing>());
        expect((failure as GeoSourceMissing).id, source.id);
      },
    );

    test('a source pruned before a refusal lands is a store failure', () async {
      final source = await ensure();
      await db.customStatement('DELETE FROM geo_sources');
      transport.result = const GeoHttpTooLarge(160_000_000);

      final result = await fetch(source);

      expect(result, isA<GeoStoreFailed>());
      expect((result as GeoStoreFailed).failure, isA<GeoSourceMissing>());
    });
  });

  test('a disk with no room for the cut is thrown as that, and leaves no '
      'scratch file', () async {
    transport.body = datOf([record('ru')]);
    final full = GeoFetcher(
      transport: transport,
      blobStore: _FullBlobStore(() async => cache),
      repository: repository,
      now: () => now,
    );

    await expectLater(
      full.fetch(
        await ensure(),
        owner: const UserOwner(),
        kind: GeoTagKind.site,
        wanted: const {'ru'},
      ),
      throwsA(isA<FileSystemException>().having(isDiskFull, 'full', isTrue)),
    );

    expect(blobNames(), isEmpty);
    expect(transport.broughtNothing, isEmpty);
  });

  group('a file refused for size', () {
    test('is fetched without validators, whatever digest it carries', () async {
      final source = (await ensure()).copyWith(
        upstreamSha256: Value('a' * 64),
        etag: Value('"old"'),
        refusedTooLarge: true,
      );
      transport.sidecarDigest = 'a' * 64;
      transport.body = datOf([record('ru')]);

      final result = await fetch(source, wanted: {'ru'});

      expect(result, isA<GeoFetched>());
      expect(transport.digestCalled, isFalse);
      expect(transport.sentEtag, isNull);
      expect((await row()).refusedTooLarge, isFalse);
    });
  });
}

/// Puts a file on disk under the digest [source] names as held, so a row that
/// claims a blob has the blob.
Future<void> _holdFile(GeoBlobStore blobs, GeoSource source) async {
  final file = await blobs.fileFor(source.sha256!);
  await file.writeAsBytes(const [0]);
}
