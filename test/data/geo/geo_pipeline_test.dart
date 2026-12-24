// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_fetcher.dart';
import 'package:glitch/data/geo/geo_file_owner.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:path/path.dart' as p;

import '../../support/fixtures.dart';
import '../../support/geo_dat_fixtures.dart';
import '../../support/results.dart';

/// A fetcher whose result is scripted per call, standing in for the network.
class _FakeGeoFetcher implements GeoFetcher {
  GeoFetchResult Function(GeoSource source) onFetch =
      (source) => GeoNotModified(source.id);

  final List<GeoSource> calls = [];
  final List<Set<String>> wantedCalls = [];
  final List<UpdateOwner> owners = [];

  /// Holds every fetch until it completes, to keep one in flight.
  Future<void>? gate;

  /// The `(received, total)` pairs each fetch reports before it waits on [gate].
  List<(int, int)> progress = const [];

  @override
  Future<GeoFetchResult> fetch(
    GeoSource source, {
    required UpdateOwner owner,
    required GeoTagKind kind,
    required Set<String> wanted,
    void Function(int received, int total)? onProgress,
  }) async {
    calls.add(source);
    owners.add(owner);
    wantedCalls.add(wanted);
    for (final (received, total) in progress) {
      onProgress?.call(received, total);
    }
    await gate;
    return onFetch(source);
  }
}

class _PathOnlyBlobStore extends GeoBlobStore {
  _PathOnlyBlobStore(super.baseDirectory);

  Future<String> seed(Uint8List bytes) async {
    final digest = sha256.convert(bytes).toString();
    await (await fileFor(digest)).writeAsBytes(bytes);
    return digest;
  }
}

class _UnreadableVersions extends GeoRepository {
  _UnreadableVersions(super.db);

  @override
  Future<({GeoSource source, Set<String> held, Set<String> waiting})?>
  heldVersion(
    String url,
    Set<String> wanted, {
    required GeoTagKind kind,
  }) async => throw const StoreUnreadable();
}

/// Has something happen between the first reading of a row and that of its file.
class _InterruptedVersions extends GeoRepository {
  _InterruptedVersions(super.db, this._interrupt);

  final Future<void> Function() _interrupt;
  bool _interrupted = false;

  @override
  Future<({GeoSource source, Set<String> held, Set<String> waiting})?>
  heldVersion(
    String url,
    Set<String> wanted, {
    required GeoTagKind kind,
  }) async {
    final version = await super.heldVersion(url, wanted, kind: kind);
    if (!_interrupted) {
      _interrupted = true;
      await _interrupt();
    }
    return version;
  }
}

class _RefusesToForget extends GeoRepository {
  _RefusesToForget(super.db);

  @override
  Future<Result<void, RepositoryFailure>> forgetHeld(
    int sourceId, {
    required String sha256,
  }) async => const Err(StoreUnavailable(StoreUnwritable()));
}

void main() {
  const geoipUrl = 'https://example.com/geoip.dat';
  const geositeUrl = 'https://example.com/geosite.dat';
  const otherGeoipUrl = 'https://other.example.com/geoip.dat';
  final now = DateTime.utc(2026, 8, 9);

  late AppDatabase db;
  late GeoRepository repository;
  late _FakeGeoFetcher fetcher;
  late _PathOnlyBlobStore blobs;
  late Directory cache;
  late GeoPipeline pipeline;

  setUp(() async {
    db = AppDatabase.inMemory();
    repository = GeoRepository(db);
    fetcher = _FakeGeoFetcher();
    cache = await Directory.systemTemp.createTemp('geo_pipeline_');
    blobs = _PathOnlyBlobStore(() async => cache);
    pipeline = GeoPipeline(
      fetcher: fetcher,
      blobStore: blobs,
      repository: repository,
      rules: RuleRepository(db),
      cacheDirectory: () async => cache,
      supportDirectory: () async => cache,
    );
  });

  tearDown(() async {
    await db.close();
    if (await cache.exists()) await cache.delete(recursive: true);
  });

  Directory versionsDir() => Directory(p.join(cache.path, 'geo', 'versions'));

  List<Directory> versionDirs() =>
      versionsDir().existsSync()
          ? versionsDir().listSync().whereType<Directory>().toList()
          : const [];

  /// The lower-cased tags a written file holds, as the pipeline reports them.
  Set<String> tagsIn(Uint8List bytes) =>
      recordsOf(bytes).map((s) => s.tag.toLowerCase()).toSet();

  final namespaces = <String, String>{};

  /// The tags the pair holds of the files asked for, the injected `cn` apart.
  Set<String> heldTags(GeoAssets assets) => {
    for (final file in assets.geoipFiles) ...file.tags,
  };

  List<String?> namespacesOf(GeoAssets assets) => [
    for (final file in assets.geoipFiles) file.namespace,
  ];

  /// The namespace the pipeline gives the file fetched from [url].
  String ns(String url) => namespaces[url]!;

  /// Records a fetched source with its [listed] tags, those of [content] where
  /// left out, and puts its content in the blob store, the state the pipeline
  /// needs before it can slice.
  Future<int> fetched(
    String url,
    Uint8List content, {
    List<String>? listed,
  }) async {
    final source = valueOf(await repository.ensureSource(url));
    final sha = await blobs.seed(content);
    namespaces[url] = geoNamespaceOf(sha);
    valueOf(
      await repository.recordFetch(
        source.id,
        sha256: sha,
        bytes: content.length,
        at: now,
        tags: [
          for (final tag
              in listed ?? recordsOf(content).map((record) => record.tag))
            GeoTagSpec(
              kind: url == geositeUrl ? GeoTagKind.site : GeoTagKind.ip,
              tag: tag,
              entries: 1,
              bytes: 1,
            ),
        ],
      ),
    );
    return source.id;
  }

  group('refreshSource', () {
    Future<void> readsFrom(String url, RuleKind kind, String value) async {
      final rules = RuleRepository(db);
      final groupId = await rules.defaultGroupId();
      valueOf(
        await rules.setUserGeoUrls(geoipUrl: url, geositeUrl: geositeUrl),
      );
      valueOf(
        await rules.addRule(
          groupId: groupId,
          kind: kind,
          value: value,
          outcome: RuleOutcome.direct,
        ),
      );
    }

    test('asks for the categories the rules read from that address', () async {
      await readsFrom(geoipUrl, RuleKind.geoip, 'RU');
      fetcher.onFetch = (s) => GeoNotModified(s.id);

      await pipeline.refreshSource(
        geoipUrl,
        GeoTagKind.ip,
        owner: const UserOwner(),
      );
      await pipeline.refreshSource(
        geositeUrl,
        GeoTagKind.site,
        owner: const UserOwner(),
      );

      expect(fetcher.wantedCalls, [
        {'ru'},
        <String>{},
      ]);
    });

    test(
      'hands the owner of each download to the fetch as the caller named it',
      () async {
        await pipeline.refreshSource(
          geoipUrl,
          GeoTagKind.ip,
          owner: const UserOwner(),
        );
        await pipeline.refreshSource(
          geoipUrl,
          GeoTagKind.ip,
          owner: const ProviderOwner(3),
        );

        expect(fetcher.owners, [const UserOwner(), const ProviderOwner(3)]);
      },
    );

    test('a fetched cut is passed on as it is', () async {
      final source = valueOf(await repository.ensureSource(geoipUrl));
      fetcher.onFetch = (s) => GeoFetched(s.id, sha256: 'a' * 64, bytes: 7);

      final result = valueOf(
        (await pipeline.refreshSource(
          geoipUrl,
          GeoTagKind.ip,
          owner: const UserOwner(),
        ))!,
      );

      expect(result, isA<GeoFetched>());
      expect(result.sourceId, source.id);
    });

    test('a second job on one address waits for the one in flight', () async {
      valueOf(await repository.ensureSource(geoipUrl));
      final release = Completer<void>();
      fetcher.gate = release.future;
      final first = pipeline.refreshSource(
        geoipUrl,
        GeoTagKind.ip,
        owner: const UserOwner(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      var settled = false;
      final second = pipeline
          .settleHeld(geoipUrl, GeoTagKind.ip, groups: const [])
          .then((_) => settled = true);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(settled, isFalse);

      release.complete();
      await first;
      await second;
      expect(settled, isTrue);
    });

    test('a second refresh on one address waits and its listener sees the '
        'first transfer\'s bytes', () async {
      valueOf(await repository.ensureSource(geoipUrl));
      final release = Completer<void>();
      fetcher
        ..gate = release.future
        ..progress = const [(8, 32), (20, 32)];
      final first = pipeline.refreshSource(
        geoipUrl,
        GeoTagKind.ip,
        owner: const UserOwner(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final seen = <GeoTransfer?>[];
      final subscription = pipeline.downloads
          .watch(geoipUrl)
          .map((file) => file.transfer)
          .listen(seen.add);
      var secondSettled = false;
      final second = pipeline
          .refreshSource(geoipUrl, GeoTagKind.ip, owner: const UserOwner())
          .then((_) => secondSettled = true);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(secondSettled, isFalse);
      expect(fetcher.calls, hasLength(1));
      expect(seen.last!.received, 20);
      expect(seen.last!.total, 32);

      fetcher.progress = const [];
      release.complete();
      await first;
      await second;
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();
      expect(seen.last, isNull);
    });

    test(
      'a listener that arrives mid-transfer starts from its bytes',
      () async {
        valueOf(await repository.ensureSource(geoipUrl));
        final release = Completer<void>();
        fetcher
          ..gate = release.future
          ..progress = const [(5, -1)];
        final running = pipeline.refreshSource(
          geoipUrl,
          GeoTagKind.ip,
          owner: const UserOwner(),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        final seen = <GeoTransfer?>[];
        final subscription = pipeline.downloads
            .watch(geoipUrl)
            .map((file) => file.transfer)
            .listen(seen.add);

        await Future<void>.delayed(Duration.zero);
        expect(seen, hasLength(1));
        expect(seen.single!.received, 5);
        expect(seen.single!.total, isNull);

        release.complete();
        await running;
        await subscription.cancel();
      },
    );

    test('an address with no transfer running reports none, and each address '
        'its own', () async {
      valueOf(await repository.ensureSource(geoipUrl));
      final release = Completer<void>();
      fetcher
        ..gate = release.future
        ..progress = const [(3, 9)];
      final running = pipeline.refreshSource(
        geoipUrl,
        GeoTagKind.ip,
        owner: const UserOwner(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final other = <GeoTransfer?>[];
      final subscription = pipeline.downloads
          .watch(geositeUrl)
          .map((file) => file.transfer)
          .listen(other.add);
      await Future<void>.delayed(Duration.zero);
      expect(other, [isNull]);

      release.complete();
      await running;
      await subscription.cancel();
      expect(
        await pipeline.downloads
            .watch(geoipUrl)
            .map((file) => file.transfer)
            .first,
        isNull,
      );
    });

    test('a refresh that throws says so and clears its transfer', () async {
      valueOf(await repository.ensureSource(geoipUrl));
      fetcher
        ..progress = const [(1, 2)]
        ..onFetch = (_) => throw StateError('boom');

      expect(
        failureOf(
          (await pipeline.refreshSource(
            geoipUrl,
            GeoTagKind.ip,
            owner: const UserOwner(),
          ))!,
        ),
        isA<GeoSourceUnavailable>(),
      );

      final download = pipeline.downloads.of(geoipUrl);
      expect(download.transfer, isNull);
      expect(download.failure, isA<GeoRefreshPipelineFailed>());
    });

    test('a not-modified response is passed on', () async {
      fetcher.onFetch = (s) => GeoNotModified(s.id);

      final result = valueOf(
        (await pipeline.refreshSource(
          geoipUrl,
          GeoTagKind.ip,
          owner: const UserOwner(),
        ))!,
      );

      expect(result, isA<GeoNotModified>());
    });

    test('a download that is not a geo list is unparseable', () async {
      final source = valueOf(await repository.ensureSource(geoipUrl));
      fetcher.onFetch = (s) => GeoUnparseable(s.id);

      final result =
          (await pipeline.refreshSource(
            geoipUrl,
            GeoTagKind.ip,
            owner: const UserOwner(),
          ))!;

      final failure = failureOf(result);
      expect(failure, isA<GeoDatUnparseable>());
      expect((failure as GeoDatUnparseable).sourceId, source.id);
    });
  });

  group('buildAssets', () {
    test(
      'a held category with a broken entry leaves the other file in force',
      () async {
        await fetched(
          geoipUrl,
          recordWithEntry('ru', [10, 3, 104, 16, 132, 16, 24]),
        );
        await fetched(otherGeoipUrl, record('de', addresses: true, entries: 1));
        final assets = valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: geoipUrl, tags: {'ru'}),
              GeoFileTags(url: otherGeoipUrl, tags: {'de'}),
            ],
          ),
        );
        expect(assets.geoipFiles.first.namespace, isNull);
        expect(assets.geoipFiles.last.tags, {'${ns(otherGeoipUrl)}de'});
      },
    );

    test('a system start remembers a refused cut when the app opens', () async {
      final content = record('ru', addresses: true, entries: 1);
      await fetched(geoipUrl, content);
      final system = GeoPipeline(
        fetcher: fetcher,
        blobStore: GeoBlobStore(() async => cache),
        repository: GeoRepository(db),
        rules: RuleRepository(db),
        cacheDirectory: () async => cache,
        supportDirectory: () async => cache,
        owner: GeoFileOwner.systemStart,
      );
      final files = [
        GeoFileTags(url: geoipUrl, tags: {'ru'}),
      ];
      final assets = valueOf(await system.buildAssets(geoipFiles: files));
      await assets.onRefused!((kind: GeoTagKind.ip, namespace: ns(geoipUrl)));
      expect((await repository.sourceByUrl(geoipUrl))?.sha256, isNull);
      expect(await pipeline.buildAssets(geoipFiles: files), isA<Err>());
    });

    test(
      'a refusal names one cut and a replacement at its address still serves',
      () async {
        final first = record('ru', addresses: true, entries: 1);
        await fetched(geoipUrl, first);
        await fetched(otherGeoipUrl, record('de', addresses: true, entries: 1));
        Future<GeoAssets> build() async => valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: geoipUrl, tags: {'ru'}),
              GeoFileTags(url: otherGeoipUrl, tags: {'de'}),
            ],
          ),
        );
        final assets = await build();
        final refused = assets.geoipFiles.first.namespace!;
        await assets.onRefused!((kind: GeoTagKind.ip, namespace: null));
        expect(namespacesOf(await build()), [refused, ns(otherGeoipUrl)]);
        await assets.onRefused!((kind: GeoTagKind.ip, namespace: refused));
        await fetched(geoipUrl, first);
        final next = await build();
        expect(next.geoipFiles.first.namespace, isNull);
        expect(next.geoipFiles.last.namespace, ns(otherGeoipUrl));
        await fetched(geoipUrl, record('ru', addresses: true, entries: 2));
        await assets.onRefused!((kind: GeoTagKind.ip, namespace: refused));
        final repaired = await build();
        expect(repaired.geoipFiles.first.namespace, ns(geoipUrl));
        expect(repaired.geoipFiles.first.namespace, isNot(refused));
      },
    );

    test('writes a versioned pair whose slices carry the named tags', () async {
      await fetched(
        geoipUrl,
        datOf([
          record('cn', addresses: true, entries: 1),
          record('ru'),
          record('us'),
        ]),
      );
      await fetched(
        geositeUrl,
        datOf([record('google'), record('cn'), record('netflix')]),
      );

      final assets = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru'}),
          ],
          geositeFiles: [
            GeoFileTags(url: geositeUrl, tags: {'google'}),
          ],
        ),
      );

      expect(p.isAbsolute(assets.directory), isTrue);
      expect(Directory(assets.directory).existsSync(), isTrue);
      expect(assets.hasGeoip, isTrue);
      expect(assets.hasGeosite, isTrue);

      final geoip =
          File(p.join(assets.directory, 'geoip.dat')).readAsBytesSync();
      final geosite =
          File(p.join(assets.directory, 'geosite.dat')).readAsBytesSync();
      expect(tagsIn(geoip), {'${ns(geoipUrl)}ru', 'cn'});
      expect(tagsIn(geosite), {'${ns(geositeUrl)}google', 'cn'});
    });

    group('two files of one half', () {
      Future<Uint8List> mergedGeoip(List<GeoFileTags> files) async {
        final assets = valueOf(await pipeline.buildAssets(geoipFiles: files));
        return File(p.join(assets.directory, 'geoip.dat')).readAsBytesSync();
      }

      test('hold the tags of both in one file', () async {
        await fetched(geoipUrl, datOf([record('ru'), record('us')]));
        await fetched(otherGeoipUrl, datOf([record('de'), record('fr')]));

        final merged = await mergedGeoip([
          GeoFileTags(url: geoipUrl, tags: {'ru'}),
          GeoFileTags(url: otherGeoipUrl, tags: {'de'}),
        ]);

        expect(tagsIn(merged), {
          '${ns(geoipUrl)}ru',
          '${ns(otherGeoipUrl)}de',
          'cn',
        });
      });

      test('keep a tag both carry apart, each file its own', () async {
        await fetched(
          geoipUrl,
          datOf([record('ru', addresses: true, entries: 1)]),
        );
        await fetched(
          otherGeoipUrl,
          datOf([record('ru', addresses: true, entries: 3)]),
        );

        final listedFirst = await mergedGeoip([
          GeoFileTags(url: geoipUrl, tags: {'ru'}),
          GeoFileTags(url: otherGeoipUrl, tags: {'ru'}),
        ]);
        final listedSecond = await mergedGeoip([
          GeoFileTags(url: otherGeoipUrl, tags: {'ru'}),
          GeoFileTags(url: geoipUrl, tags: {'ru'}),
        ]);

        int entriesOf(Uint8List bytes, String tag) =>
            recordsOf(
              bytes,
            ).where((s) => s.tag == tag.toUpperCase()).single.entries;
        for (final merged in [listedFirst, listedSecond]) {
          expect(entriesOf(merged, '${ns(geoipUrl)}RU'), 1);
          expect(entriesOf(merged, '${ns(otherGeoipUrl)}RU'), 3);
        }
      });

      test('never take a tag from the later file for the earlier', () async {
        await fetched(geoipUrl, datOf([record('us')]));
        await fetched(
          otherGeoipUrl,
          datOf([record('ru', addresses: true, entries: 2)]),
        );

        final assets = valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: geoipUrl, tags: {'us', 'ru'}),
              GeoFileTags(url: otherGeoipUrl, tags: {'ru'}),
            ],
          ),
        );

        expect(heldTags(assets), {
          '${ns(geoipUrl)}us',
          '${ns(otherGeoipUrl)}ru',
        });
      });

      test('build without one that does not parse, which is '
          'forgotten', () async {
        await fetched(geoipUrl, datOf([record('ru')]));
        await fetched(otherGeoipUrl, truncatedGeoFile, listed: const ['ru']);

        final assets = valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: geoipUrl, tags: {'ru'}),
              GeoFileTags(url: otherGeoipUrl, tags: {'de'}),
            ],
          ),
        );

        expect(namespacesOf(assets), [ns(geoipUrl), null]);
        expect((await repository.sourceByUrl(otherGeoipUrl))?.sha256, isNull);
      });

      test(
        'build from the files that can be read and skip the others',
        () async {
          await fetched(geoipUrl, datOf([record('ru'), record('de')]));
          valueOf(await repository.ensureSource(otherGeoipUrl));
          await fetched('https://example.com/gone.dat', datOf([record('us')]));
          final gone = valueOf(
            await repository.ensureSource('https://example.com/gone.dat'),
          );
          await (await blobs.fileFor(gone.sha256!)).delete();

          final result = await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: geoipUrl, tags: {'ru', 'de'}),
              GeoFileTags(url: otherGeoipUrl, tags: {'ru'}),
              GeoFileTags(url: 'https://example.com/gone.dat', tags: {'de'}),
            ],
          );

          final assets = valueOf(result);
          expect(assets.hasGeoip, isTrue);
          final geoip = File(p.join(assets.directory, 'geoip.dat'));
          expect(tagsIn(geoip.readAsBytesSync()), {
            '${ns(geoipUrl)}ru',
            '${ns(geoipUrl)}de',
            'cn',
          });
          expect(namespacesOf(assets), [ns(geoipUrl), null, null]);
        },
      );

      test('build without a skipped file whatever tag it was to '
          'supply', () async {
        await fetched(geoipUrl, datOf([record('ru'), record('de')]));
        valueOf(await repository.ensureSource(otherGeoipUrl));

        final assets = valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: geoipUrl, tags: {'ru'}),
              GeoFileTags(url: otherGeoipUrl, tags: {'us'}),
            ],
          ),
        );

        expect(heldTags(assets), {'${ns(geoipUrl)}ru'});
        expect(namespacesOf(assets), [ns(geoipUrl), null]);
      });

      group('a file that was never fetched', () {
        Future<GeoAssets> buildWithSkippedFile() async {
          await fetched(geoipUrl, datOf([record('ru'), record('de')]));
          valueOf(await repository.ensureSource(otherGeoipUrl));

          return valueOf(
            await pipeline.buildAssets(
              geoipFiles: [
                GeoFileTags(url: geoipUrl, tags: {'ru', 'de'}),
                GeoFileTags(url: otherGeoipUrl, tags: {'de'}),
              ],
            ),
          );
        }

        test('the pair is built without it', () async {
          final assets = await buildWithSkippedFile();

          expect(namespacesOf(assets), [ns(geoipUrl), null]);
        });

        test('leaves its tags out of what the other file holds', () async {
          final assets = await buildWithSkippedFile();

          expect(heldTags(assets), {'${ns(geoipUrl)}ru', '${ns(geoipUrl)}de'});
        });
      });

      test('fail only when no file of any half can be read', () async {
        final source = valueOf(await repository.ensureSource(otherGeoipUrl));

        final failure = failureOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: otherGeoipUrl, tags: {'ru'}),
            ],
          ),
        );

        expect((failure as GeoSourceNotFetched).sourceId, source.id);
      });
    });

    test('keeps a real cn in its file\'s namespace beside the empty plain '
        'one', () async {
      await fetched(
        geoipUrl,
        datOf([record('cn', addresses: true, entries: 4), record('ru')]),
      );

      final assets = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru', 'cn'}),
          ],
        ),
      );

      expect(assets.hasGeosite, isFalse);
      expect(
        File(p.join(assets.directory, 'geosite.dat')).existsSync(),
        isFalse,
      );
      final geoip =
          File(p.join(assets.directory, 'geoip.dat')).readAsBytesSync();
      final specs = recordsOf(geoip);
      expect(
        specs
            .firstWhere((s) => s.tag == '${ns(geoipUrl)}cn'.toUpperCase())
            .entries,
        4,
      );
      expect(specs.firstWhere((s) => s.tag == 'CN').entries, 0);
    });

    test('identical inputs reuse the directory without rewriting', () async {
      await fetched(geoipUrl, datOf([record('ru'), record('us')]));

      final first = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru'}),
          ],
        ),
      );

      // Replace the written file with another well-formed one; a reuse leaves
      // the sentinel, a rewrite would restore the real slice.
      final sentinel = datOf([
        record('${ns(geoipUrl)}ru', addresses: true, entries: 7),
        record('CN'),
      ]);
      final file = File(p.join(first.directory, 'geoip.dat'));
      file.writeAsBytesSync(sentinel);

      final second = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru'}),
          ],
        ),
      );

      expect(second.directory, first.directory);
      expect(file.readAsBytesSync(), sentinel);
      expect(heldTags(second), {'${ns(geoipUrl)}ru'});
      expect(versionDirs(), hasLength(1));
    });

    group('a folder that does not carry what the build would write', () {
      final request = GeoFileTags(url: geoipUrl, tags: {'ru'});

      Future<GeoAssets> build() async =>
          valueOf(await pipeline.buildAssets(geoipFiles: [request]));

      Set<String> builtTags(GeoAssets assets) =>
          tagsIn(File(p.join(assets.directory, 'geoip.dat')).readAsBytesSync());

      test('written before tags were namespaced is not reused', () async {
        final content = datOf([record('ru'), record('us')]);
        await fetched(geoipUrl, content);
        final sha = sha256.convert(content).toString();
        // The name the previous build gave a folder for these sources and tags.
        final oldName = sha256.convert(utf8.encode('$sha:ru\n')).toString();
        final oldDirectory = Directory(p.join(versionsDir().path, oldName))
          ..createSync(recursive: true);
        File(
          p.join(oldDirectory.path, 'geoip.dat'),
        ).writeAsBytesSync(datOf([record('ru'), record('cn')]));

        final assets = await build();

        expect(p.basename(assets.directory), isNot(oldName));
        expect(heldTags(assets), {'${ns(geoipUrl)}ru'});
      });

      test('whose records lack an expected namespace is rebuilt', () async {
        await fetched(geoipUrl, datOf([record('ru'), record('us')]));
        final first = await build();
        final file = File(p.join(first.directory, 'geoip.dat'));
        file.writeAsBytesSync(datOf([record('ru'), record('CN')]));

        final second = await build();

        expect(heldTags(second), {'${ns(geoipUrl)}ru'});
        expect(builtTags(second), {'${ns(geoipUrl)}ru', 'cn'});
      });

      test('with a record of another namespace is rebuilt', () async {
        await fetched(geoipUrl, datOf([record('ru'), record('us')]));
        final first = await build();
        final file = File(p.join(first.directory, 'geoip.dat'));
        file.writeAsBytesSync(
          datOf([
            record('${ns(geoipUrl)}ru'),
            record('g${'0' * 32}_ru'),
            record('CN'),
          ]),
        );

        final second = await build();

        expect(builtTags(second), {'${ns(geoipUrl)}ru', 'cn'});
      });
    });

    test('a different tag set yields a new directory', () async {
      await fetched(geoipUrl, datOf([record('ru'), record('us')]));

      final ru = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru'}),
          ],
        ),
      );
      final us = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'us'}),
          ],
        ),
      );

      expect(us.directory, isNot(ru.directory));
      expect(versionDirs(), hasLength(2));
    });

    test('a changed source digest yields a new directory', () async {
      await fetched(geoipUrl, datOf([record('ru')]));
      final before = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru'}),
          ],
        ),
      );

      // Same URL, new content and digest — the file changed under the rule.
      await fetched(
        geoipUrl,
        datOf([record('ru', addresses: true, entries: 2)]),
      );
      final after = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru'}),
          ],
        ),
      );

      expect(after.directory, isNot(before.directory));
    });

    test(
      'a file is named by its content, whatever its place in the list',
      () async {
        await fetched(
          geoipUrl,
          datOf([record('ru', addresses: true, entries: 1)]),
        );
        await fetched(
          otherGeoipUrl,
          datOf([record('ru', addresses: true, entries: 3)]),
        );

        final listedFirst = valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: geoipUrl, tags: {'ru'}),
              GeoFileTags(url: otherGeoipUrl, tags: {'ru'}),
            ],
          ),
        );
        final listedSecond = valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: otherGeoipUrl, tags: {'ru'}),
              GeoFileTags(url: geoipUrl, tags: {'ru'}),
            ],
          ),
        );

        expect(namespacesOf(listedFirst), [ns(geoipUrl), ns(otherGeoipUrl)]);
        expect(namespacesOf(listedSecond), [ns(otherGeoipUrl), ns(geoipUrl)]);
        expect(ns(geoipUrl), matches(RegExp(r'^g[0-9a-f]{32}_$')));
        expect(ns(geoipUrl), isNot(ns(otherGeoipUrl)));
      },
    );

    group('every code of a written file', () {
      Future<List<String>> writtenCodes() async {
        await fetched(
          geoipUrl,
          datOf([record('ru'), record('Cn', addresses: true, entries: 2)]),
        );
        final assets = valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: geoipUrl, tags: {'ru', 'cn'}),
            ],
          ),
        );
        final written =
            File(p.join(assets.directory, 'geoip.dat')).readAsBytesSync();
        return [for (final spec in recordsOf(written)) spec.tag];
      }

      test('is upper-case', () async {
        expect(
          await writtenCodes(),
          everyElement(predicate<String>((code) => code == code.toUpperCase())),
        );
      });

      test('is under 128 bytes', () async {
        expect(
          (await writtenCodes()).every((code) => code.length < 128),
          isTrue,
        );
      });
    });

    test('a record whose raw tag is not a code is neither sliced nor counted, '
        'whatever it lower-cases to', () async {
      // U+212A KELVIN SIGN lower-cases to a plain k.
      await fetched(geoipUrl, datOf([record('ru'), record('\u212Ax')]));

      final assets = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru', 'kx'}),
          ],
        ),
      );

      expect(heldTags(assets), {'${ns(geoipUrl)}ru'});
      final written =
          File(p.join(assets.directory, 'geoip.dat')).readAsBytesSync();
      expect(tagsIn(written), {'${ns(geoipUrl)}ru', 'cn'});
    });

    test('a tag outside letters, digits, _, ! and - is not sliced', () async {
      final tooLong = 'a' * 94;
      await fetched(
        geoipUrl,
        datOf([record('ru'), record('bad.tag'), record(tooLong)]),
      );

      final assets = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru', 'bad.tag', tooLong}),
          ],
        ),
      );

      expect(heldTags(assets), {'${ns(geoipUrl)}ru'});
    });

    group('two files of which the second lacks a requested tag', () {
      final firstGroup = ruleGroupWithRules(
        id: 1,
        geoipUrl: geoipUrl,
        rules: [routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.direct)],
      );
      final secondGroup = ruleGroupWithRules(
        id: 2,
        provider: true,
        geoipUrl: otherGeoipUrl,
        rules: [
          routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.direct),
          routingRule(3, RuleKind.geoip, 'de', RuleOutcome.reject),
        ],
      );

      Future<({GeoAssets assets, List<RuleGroupWithRules> kept})>
      buildAndResolve() async {
        await fetched(geoipUrl, datOf([record('ru'), record('us')]));
        await fetched(
          otherGeoipUrl,
          datOf([record('ru', addresses: true, entries: 2), record('us')]),
        );
        final groups = [firstGroup, secondGroup];
        final inputs = resolveGeoInputs(groups);
        final assets = valueOf(
          await pipeline.buildAssets(geoipFiles: inputs.geoip),
        );
        final kept = resolveGeoRules(
          groups,
          inputs: inputs,
          geoipFiles: assets.geoipFiles,
          geositeFiles: assets.geositeFiles,
        );
        return (assets: assets, kept: kept);
      }

      test('slices each file to what it holds', () async {
        final built = await buildAndResolve();

        final written =
            File(p.join(built.assets.directory, 'geoip.dat')).readAsBytesSync();
        expect(tagsIn(written), {
          '${ns(geoipUrl)}ru',
          '${ns(otherGeoipUrl)}ru',
          'cn',
        });
      });

      test(
        'leaves the lacked tag out of the second file\'s own tags',
        () async {
          final built = await buildAndResolve();

          expect(built.assets.geoipFiles[1].tags, {'${ns(otherGeoipUrl)}ru'});
        },
      );

      test('drops the rule naming it on the second file\'s group', () async {
        final built = await buildAndResolve();

        expect(built.kept[1].rules.map((rule) => rule.value), [
          '${ns(otherGeoipUrl)}ru',
        ]);
      });
    });

    group('a requested tag the file lacks', () {
      Future<GeoAssets> buildWithLackedTag() async {
        await fetched(geoipUrl, datOf([record('ru'), record('us')]));
        return valueOf(
          await pipeline.buildAssets(
            geoipFiles: [
              GeoFileTags(url: geoipUrl, tags: {'ru', 'de'}),
            ],
          ),
        );
      }

      test('is left out of the slice', () async {
        final assets = await buildWithLackedTag();

        final written =
            File(p.join(assets.directory, 'geoip.dat')).readAsBytesSync();
        expect(tagsIn(written), {'${ns(geoipUrl)}ru', 'cn'});
      });

      test('is left out of the tags the file holds', () async {
        final assets = await buildWithLackedTag();

        expect(heldTags(assets), {'${ns(geoipUrl)}ru'});
      });

      test('does not stop the pair being built and reused', () async {
        final first = await buildWithLackedTag();
        final reused = await buildWithLackedTag();

        expect(reused.directory, first.directory);
        expect(heldTags(reused), {'${ns(geoipUrl)}ru'});
        expect(versionDirs(), hasLength(1));
      });
    });

    test('a held file that does not parse is as one never fetched, its bytes '
        'deleted', () async {
      await fetched(geoipUrl, datOf([record('cn')]));
      final digest = (await repository.sourceByUrl(geoipUrl))!.sha256!;
      final damaged = await blobs.fileFor(digest);
      await damaged.writeAsBytes(List.filled(await damaged.length(), 0xFF));

      final result = await pipeline.buildAssets(
        geoipFiles: [
          GeoFileTags(url: geoipUrl, tags: {'cn'}),
        ],
      );

      expect(failureOf(result), isA<GeoSourceNotFetched>());
      expect(await (await blobs.fileFor(digest)).exists(), isFalse);
      expect(versionDirs(), isEmpty);
    });

    for (final (damage, left) in [
      ('cut short between two records', datOf([record('cn')])),
      ('emptied', Uint8List(0)),
    ]) {
      test('a held file $damage is as one never fetched', () async {
        await fetched(geoipUrl, datOf([record('cn'), record('ru')]));
        final digest = (await repository.sourceByUrl(geoipUrl))!.sha256!;
        await (await blobs.fileFor(digest)).writeAsBytes(left);

        final result = await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'cn', 'ru'}),
          ],
        );

        expect(failureOf(result), isA<GeoBlobMissing>());
        expect((await repository.sourceByUrl(geoipUrl))?.sha256, isNull);
      });
    }

    group('answers and does not throw', () {
      Future<GeoPipelineFailure> failureWith({
        GeoRepository? store,
        GeoBlobStore? blobStore,
        Future<Directory> Function()? cacheDirectory,
      }) async => failureOf(
        await GeoPipeline(
          fetcher: fetcher,
          blobStore: blobStore ?? blobs,
          repository: store ?? repository,
          rules: RuleRepository(db),
          cacheDirectory: cacheDirectory ?? () async => cache,
          supportDirectory: () async => cache,
        ).buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru'}),
          ],
        ),
      );
      Future<Directory> closed() async =>
          throw const FileSystemException('closed');

      setUp(() => fetched(geoipUrl, datOf([record('ru')])));

      test('where the store cannot be read', () async {
        expect(
          await failureWith(store: _UnreadableVersions(db)),
          isA<GeoSourceUnavailable>(),
        );
      });

      test('where the held files cannot be reached', () async {
        expect(
          await failureWith(blobStore: GeoBlobStore(closed)),
          isA<GeoAssetsUnwritable>(),
        );
      });

      test('where the cache cannot be opened', () async {
        expect(
          await failureWith(cacheDirectory: closed),
          isA<GeoAssetsUnwritable>(),
        );
      });

      test('where the store refuses to forget a file that does not '
          'parse', () async {
        await fetched(geoipUrl, truncatedGeoFile, listed: const ['ru']);

        expect(
          await failureWith(store: _RefusesToForget(db)),
          isA<GeoSourceUnavailable>(),
        );
      });
    });

    test('a version that holds none of the tags asked for is reused, not '
        'replaced', () async {
      final id = await fetched(geoipUrl, datOf([record('us')]));
      valueOf(
        await repository.replaceTags(id, const [
          GeoTagSpec(kind: GeoTagKind.ip, tag: 'us', entries: 1, bytes: 6),
        ]),
      );
      Future<String> build() async =>
          valueOf(
            await pipeline.buildAssets(
              geoipFiles: [
                GeoFileTags(url: geoipUrl, tags: {'ru'}),
              ],
            ),
          ).directory;

      expect(await build(), await build());
      expect(versionDirs(), hasLength(1));
    });

    test('a source that was never fetched is reported by its id', () async {
      final source = valueOf(await repository.ensureSource(geoipUrl));

      final result = await pipeline.buildAssets(
        geoipFiles: [
          GeoFileTags(url: geoipUrl, tags: {'ru'}),
        ],
      );

      final failure = failureOf(result);
      expect(failure, isA<GeoSourceNotFetched>());
      expect((failure as GeoSourceNotFetched).sourceId, source.id);
      expect(versionDirs(), isEmpty);
    });

    test('a fetched source whose blob is gone is reported by its id', () async {
      final source = valueOf(await repository.ensureSource(geositeUrl));
      valueOf(
        await repository.recordFetch(
          source.id,
          sha256: 'a' * 64,
          bytes: 10,
          at: now,
        ),
      );

      final result = await pipeline.buildAssets(
        geositeFiles: [
          GeoFileTags(url: geositeUrl, tags: {'google'}),
        ],
      );

      final failure = failureOf(result);
      expect(failure, isA<GeoBlobMissing>());
      expect((failure as GeoBlobMissing).sourceId, source.id);
    });

    test(
      'a filesystem failure building the pair is reported as unwritable',
      () async {
        await fetched(geoipUrl, datOf([record('ru'), record('us')]));
        // Make the versions directory a plain file, so creating the staging
        // directory under it throws rather than the pipeline letting the
        // FileSystemException escape.
        File(versionsDir().path).createSync();

        final result = await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru'}),
          ],
        );

        expect(failureOf(result), isA<GeoAssetsUnwritable>());
      },
    );
  });

  for (final owner in GeoFileOwner.values) {
    test('a cut replaced between its row and its bytes is read by the row '
        'again, ${owner.name}', () async {
      final before = datOf([record('ru')]);
      await fetched(geoipUrl, before);
      final reading = GeoPipeline(
        fetcher: fetcher,
        blobStore: blobs,
        repository: _InterruptedVersions(db, () async {
          await fetched(geoipUrl, datOf([record('ru'), record('us')]));
          await (await blobs.fileFor(
            sha256.convert(before).toString(),
          )).delete();
        }),
        rules: RuleRepository(db),
        cacheDirectory: () async => cache,
        supportDirectory: () async => cache,
        owner: owner,
      );

      final assets = valueOf(
        await reading.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru'}),
          ],
        ),
      );

      expect(assets.geoipFiles.single.tags, {'${ns(geoipUrl)}ru'});
    });
  }

  for (final length in [60, 93]) {
    test('a category of $length characters runs, and the others of its '
        'file', () async {
      final long = 'c' * length;
      await fetched(geositeUrl, datOf([record(long), record('ru')]));
      final files = [
        GeoFileTags(url: geositeUrl, tags: {long, 'ru'}),
      ];

      for (final reused in [false, true]) {
        final assets = valueOf(await pipeline.buildAssets(geositeFiles: files));
        expect(assets.reused, reused);
        expect(assets.geositeFiles.single.tags, {
          '${ns(geositeUrl)}$long',
          '${ns(geositeUrl)}ru',
        });
      }
    });
  }

  test('a disk that fills during a download is told as that', () async {
    fetcher.onFetch =
        (_) =>
            throw FileSystemException(
              'full',
              'geo',
              OSError('', Platform.isWindows ? 112 : 28),
            );

    final result = await pipeline.refreshSource(
      geoipUrl,
      GeoTagKind.ip,
      owner: const UserOwner(),
    );

    expect(
      failureOf(result!),
      isA<GeoFileNotPrepared>().having(
        (failure) => failure.fault,
        'fault',
        GeoPreparationFault.storage,
      ),
    );
    expect(
      pipeline.downloads.of(geoipUrl).failure,
      isA<GeoRefreshPipelineFailed>(),
    );
  });

  group('pruneUnreferencedSources', () {
    /// Has the default group name these addresses alone.
    Future<void> name({String? geoip, String? geosite}) async => valueOf(
      await RuleRepository(
        db,
      ).setUserGeoUrls(geoipUrl: geoip, geositeUrl: geosite),
    );

    test('keeps a source that a group names again before its turn', () async {
      final content = datOf([record('ru')]);
      await fetched(geoipUrl, content);
      final earlierTurn = Completer<void>();
      unawaited(blobs.inTurn(() => earlierTurn.future));

      final sweeping = pipeline.pruneUnreferencedSources();
      await pumpEventQueue();
      await name(geoip: geoipUrl);
      earlierTurn.complete();
      await sweeping;

      expect(await repository.sourceByUrl(geoipUrl), isNotNull);
      final blob = await blobs.fileFor(sha256.convert(content).toString());
      expect(await blob.exists(), isTrue);
    });

    test('drops a source no group names, rows and bytes together', () async {
      final content = datOf([record('ru'), record('us')]);
      final id = await fetched(geoipUrl, content);
      final digest = sha256.convert(content).toString();
      final blob = await blobs.fileFor(digest);
      expect(await blob.exists(), isTrue);

      await pipeline.pruneUnreferencedSources();

      expect(await repository.sourceByUrl(geoipUrl), isNull);
      expect(await blob.exists(), isFalse);
      expect(await repository.tags(id), isEmpty);
    });

    test('sweeps even while a source has no digest recorded', () async {
      final content = datOf([record('ru')]);
      await fetched(geoipUrl, content);
      // A named-but-never-fetched source: the row exists with no digest, which
      // must not hold the pass back for the life of the install.
      valueOf(await repository.ensureSource(geositeUrl));
      final digest = sha256.convert(content).toString();

      await name(geosite: geositeUrl);
      await pipeline.pruneUnreferencedSources();

      expect(await repository.sourceByUrl(geoipUrl), isNull);
      expect(await (await blobs.fileFor(digest)).exists(), isFalse);
    });

    test('keeps a source that is still named', () async {
      final content = datOf([record('ru'), record('us')]);
      await fetched(geoipUrl, content);

      await name(geoip: geoipUrl);
      await pipeline.pruneUnreferencedSources();

      expect(await repository.sourceByUrl(geoipUrl), isNotNull);
      final blob = await blobs.fileFor(sha256.convert(content).toString());
      expect(await blob.exists(), isTrue);
    });

    test('leaves bytes a surviving source shares', () async {
      final content = datOf([record('ru'), record('us')]);
      await fetched(geoipUrl, content);
      await fetched(geositeUrl, content);
      final digest = sha256.convert(content).toString();

      await name(geosite: geositeUrl);
      await pipeline.pruneUnreferencedSources();

      expect(await repository.sourceByUrl(geoipUrl), isNull);
      expect(await repository.sourceByUrl(geositeUrl), isNotNull);
      expect(await (await blobs.fileFor(digest)).exists(), isTrue);
    });
  });

  group('pruneStale', () {
    Directory makeVersion(String name) =>
        Directory(p.join(versionsDir().path, name))
          ..createSync(recursive: true);

    test('deletes every version but the one kept', () async {
      makeVersion('aaa');
      final keep = makeVersion('bbb');
      makeVersion('ccc');

      await pipeline.pruneStale(keep: keep.path);

      expect(versionDirs().map((d) => p.basename(d.path)), ['bbb']);
    });

    test('accepts a bare basename as the one kept', () async {
      makeVersion('aaa');
      makeVersion('bbb');

      await pipeline.pruneStale(keep: 'bbb');

      expect(versionDirs().map((d) => p.basename(d.path)), ['bbb']);
    });

    test('clears a folder a crash left half built', () async {
      final keep = makeVersion('bbb');
      makeVersion('aaa.1-0.tmp');

      await pipeline.pruneStale(keep: keep.path);

      expect(versionDirs().map((d) => p.basename(d.path)), ['bbb']);
    });

    test('leaves a folder another start is building', () async {
      await fetched(geoipUrl, datOf([record('ru')]));
      final building = pipeline.buildAssets(
        geoipFiles: [
          GeoFileTags(url: geoipUrl, tags: {'ru'}),
        ],
      );
      var swept = 0;
      while (!versionsDir().existsSync() || versionDirs().isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }
      await pipeline.pruneStale(
        stillCurrent: () => swept++ == 0 && versionDirs().isEmpty,
      );

      expect(valueOf(await building).hasGeoip, isTrue);
    });

    test('stops once a later start has taken over', () async {
      final keep = makeVersion('bbb');
      makeVersion('aaa');
      makeVersion('ccc');
      var asked = 0;

      await pipeline.pruneStale(
        keep: keep.path,
        stillCurrent: () => asked++ == 0,
      );

      expect(versionDirs(), hasLength(2));
    });

    test('a null keep clears them all', () async {
      makeVersion('aaa');
      makeVersion('bbb');

      await pipeline.pruneStale();

      expect(versionDirs(), isEmpty);
    });

    test('is a no-op when no versions directory exists', () async {
      expect(versionsDir().existsSync(), isFalse);
      await pipeline.pruneStale(keep: 'anything');
      expect(versionsDir().existsSync(), isFalse);
    });

    test('passes over a version that is gone by its turn', () async {
      final version = makeVersion('aaa');

      await pipeline.pruneStale(
        stillCurrent: () {
          version.deleteSync();
          return true;
        },
      );

      expect(versionDirs(), isEmpty);
    });
  });

  group('a code the source lists but the held file lacks', () {
    Future<void> heldRuWaitingUs() async {
      final id = await fetched(geoipUrl, datOf([record('ru')]));
      valueOf(
        await repository.replaceTags(id, const [
          GeoTagSpec(kind: GeoTagKind.ip, tag: 'ru', entries: 1, bytes: 6),
          GeoTagSpec(
            kind: GeoTagKind.ip,
            tag: 'us',
            entries: 1,
            bytes: 6,
            held: false,
          ),
        ]),
      );
    }

    test('is left out of the file and does not stop the build', () async {
      await heldRuWaitingUs();

      final assets = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru', 'us'}),
          ],
        ),
      );

      expect(assets.geoipFiles.single.waiting, {'us'});
      expect(assets.geoipFiles.single.tags, {'${ns(geoipUrl)}ru'});
    });

    test('a code the source never listed is not waiting', () async {
      await heldRuWaitingUs();

      final assets = valueOf(
        await pipeline.buildAssets(
          geoipFiles: [
            GeoFileTags(url: geoipUrl, tags: {'ru', 'nowhere'}),
          ],
        ),
      );

      expect(assets.geoipFiles.single.waiting, isEmpty);
    });
  });
}
