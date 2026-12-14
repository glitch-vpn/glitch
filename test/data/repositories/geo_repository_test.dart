// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/geo_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';

import '../../support/results.dart';

const _url = 'https://example.com/geoip.dat';

void main() {
  late AppDatabase db;
  late GeoRepository repository;

  setUp(() {
    db = AppDatabase.inMemory();
    repository = GeoRepository(db);
  });

  tearDown(() => db.close());

  Future<GeoSource> ensure([String url = _url]) async =>
      valueOf(await repository.ensureSource(url));

  group('a source', () {
    test('starts with nothing fetched', () async {
      final source = await ensure();

      expect(source.url, _url);
      expect(source.sha256, isNull);
      expect(source.fetchedAt, isNull);
      expect(source.refusedTooLarge, isFalse);
    });

    test('is the same row the second time it is asked for', () async {
      final first = await ensure();
      final again = await ensure();

      expect(again.id, first.id);
      expect(await db.select(db.geoSources).get(), hasLength(1));
    });

    test('is one row per address', () async {
      await ensure();
      await ensure('https://example.com/geosite.dat');

      expect(await db.select(db.geoSources).get(), hasLength(2));
    });
  });

  group('a source that was pruned mid-flight', () {
    test('refuses the download recorded against it', () async {
      final source = await ensure();
      await db.customStatement('DELETE FROM geo_sources');

      final failure = failureOf(
        await repository.recordFetch(
          source.id,
          sha256: 'abc123',
          bytes: 1000,
          at: DateTime(2026, 8, 5),
        ),
      );

      expect(failure, isA<GeoSourceMissing>());
      expect((failure as GeoSourceMissing).id, source.id);
      expect(await db.select(db.geoSources).get(), isEmpty);
    });

    test('refuses the refusal recorded against it', () async {
      final failure = failureOf(
        await repository.markRefused(
          4242,
          bytes: 60_000_000,
          at: DateTime(2026, 8, 5),
        ),
      );

      expect(failure, isA<GeoSourceMissing>());
      expect((failure as GeoSourceMissing).id, 4242);
    });
  });

  group('recording a download', () {
    test('stores the digest and the validators it came with', () async {
      final source = await ensure();
      final at = DateTime(2026, 8, 5);

      await repository.recordFetch(
        source.id,
        sha256: 'abc123',
        bytes: 21_712_000,
        at: at,
        etag: 'W/"v1"',
        lastModified: 'Wed, 05 Aug 2026 10:00:00 GMT',
      );

      final row = await db.select(db.geoSources).getSingle();
      expect(row.sha256, 'abc123');
      expect(row.bytes, 21_712_000);
      expect(row.etag, 'W/"v1"');
      expect(row.fetchedAt, at);
    });

    test('stores the file the address served beside the one held', () async {
      final source = await ensure();

      await repository.recordFetch(
        source.id,
        sha256: 'held',
        bytes: 1000,
        upstreamSha256: 'served',
        upstreamBytes: 150_000_000,
        at: DateTime(2026, 8, 5),
      );

      final row = await db.select(db.geoSources).getSingle();
      expect(row.sha256, 'held');
      expect(row.bytes, 1000);
      expect(row.upstreamSha256, 'served');
      expect(row.upstreamBytes, 150_000_000);
    });

    test('stamps the time the held file was fetched, which an attempt that '
        'gave nothing leaves alone', () async {
      final source = await ensure();
      final at = DateTime(2026, 8, 5);
      await repository.recordFetch(
        source.id,
        sha256: 'held',
        bytes: 10,
        at: at,
      );

      valueOf(
        await repository.markAttempted(source.id, at: DateTime(2026, 8, 9)),
      );

      final row = await db.select(db.geoSources).getSingle();
      expect(row.heldAt, at);
      expect(row.fetchedAt, DateTime(2026, 8, 9));
    });

    test('takes a file that was not cut as its own upstream', () async {
      final source = await ensure();

      await repository.recordFetch(
        source.id,
        sha256: 'whole',
        bytes: 1000,
        at: DateTime(2026, 8, 5),
      );

      final row = await db.select(db.geoSources).getSingle();
      expect(row.upstreamSha256, 'whole');
      expect(row.upstreamBytes, 1000);
    });

    test('replaces the tags in the same write, each held or not', () async {
      final source = await ensure();
      await repository.replaceTags(source.id, const [
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'old', entries: 1, bytes: 1),
      ]);

      await repository.recordFetch(
        source.id,
        sha256: 'held',
        bytes: 10,
        at: DateTime(2026, 8, 5),
        tags: const [
          GeoTagSpec(kind: GeoTagKind.ip, tag: 'ru', entries: 3, bytes: 10),
          GeoTagSpec(
            kind: GeoTagKind.ip,
            tag: 'us',
            entries: 9,
            bytes: 90,
            held: false,
          ),
        ],
      );

      final tags = await repository.tags(source.id);
      expect(
        {for (final tag in tags) tag.tag: tag.held},
        {'ru': true, 'us': false},
      );
    });

    test('leaves the tags alone when none are given', () async {
      final source = await ensure();
      await repository.replaceTags(source.id, const [
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'ru', entries: 1, bytes: 1),
      ]);

      await repository.recordFetch(
        source.id,
        sha256: 'held',
        bytes: 10,
        at: DateTime(2026, 8, 5),
      );

      expect(await repository.tags(source.id), hasLength(1));
    });

    test('lifts a refusal a smaller file cleared', () async {
      final source = await ensure();
      await repository.markRefused(
        source.id,
        bytes: 60_000_000,
        at: DateTime(2026, 8, 1),
      );

      await repository.recordFetch(
        source.id,
        sha256: 'abc123',
        bytes: 1000,
        at: DateTime(2026, 8, 5),
      );

      expect(
        (await db.select(db.geoSources).getSingle()).refusedTooLarge,
        isFalse,
      );
    });
  });

  group('the held file against what the rules read', () {
    Future<GeoSource> heldRuUs() async {
      final source = await ensure();
      await repository.recordFetch(
        source.id,
        sha256: 'held',
        bytes: 10,
        upstreamSha256: 'served',
        upstreamBytes: 100,
        at: DateTime(2026, 8, 5),
        tags: const [
          GeoTagSpec(kind: GeoTagKind.ip, tag: 'RU', entries: 1, bytes: 5),
          GeoTagSpec(kind: GeoTagKind.ip, tag: 'US', entries: 1, bytes: 5),
          GeoTagSpec(
            kind: GeoTagKind.ip,
            tag: 'DE',
            entries: 1,
            bytes: 5,
            held: false,
          ),
        ],
      );
      return source;
    }

    test('a category listed but not held is wanted-not-held', () async {
      final source = await heldRuUs();

      expect(
        await repository.wantedButNotHeld(source.id, {
          'ru',
          'de',
          'nowhere',
        }, kind: GeoTagKind.ip),
        {'de'},
      );
    });

    test('a listed record no engine reads is never wanted-not-held', () async {
      final source = await ensure();
      final tooLong = 'x' * 94;
      await repository.replaceTags(source.id, [
        GeoTagSpec(
          kind: GeoTagKind.ip,
          tag: tooLong,
          entries: 1,
          bytes: 5,
          held: false,
        ),
      ]);

      expect(
        await repository.wantedButNotHeld(source.id, {
          tooLong,
        }, kind: GeoTagKind.ip),
        isEmpty,
      );
    });

    test('a category held that no rule reads is held-not-wanted', () async {
      final source = await heldRuUs();

      expect(
        await repository.heldButNotWanted(source.id, {
          'ru',
        }, kind: GeoTagKind.ip),
        {'us'},
      );
    });

    test('shrinking records the new file and the tags it carries', () async {
      final source = await heldRuUs();

      valueOf(
        await repository.recordShrink(
          source.id,
          from: 'held',
          sha256: 'smaller',
          bytes: 5,
          kept: {'ru'},
        ),
      );

      final row = await db.select(db.geoSources).getSingle();
      expect(row.sha256, 'smaller');
      expect(row.bytes, 5);
      expect(row.upstreamSha256, 'served');
      expect(row.upstreamBytes, 100);
      final tags = await repository.tags(source.id);
      expect(
        {for (final tag in tags) tag.tag: tag.held},
        {'DE': false, 'RU': true, 'US': false},
      );
    });

    test(
      'shrinking a file a download has replaced since is left alone',
      () async {
        final source = await heldRuUs();

        final recorded = valueOf(
          await repository.recordShrink(
            source.id,
            from: 'not-the-held-one',
            sha256: 'smaller',
            bytes: 5,
            kept: {'ru'},
          ),
        );

        expect(recorded, isFalse);
        expect((await db.select(db.geoSources).getSingle()).sha256, 'held');
        final tags = await repository.tags(source.id);
        expect(tags.where((tag) => tag.held), hasLength(2));
      },
    );

    test('shrinking a source that was pruned fails', () async {
      final source = await heldRuUs();
      await db.customStatement('DELETE FROM geo_sources');

      expect(
        failureOf(
          await repository.recordShrink(
            source.id,
            from: 'held',
            sha256: 'smaller',
            bytes: 5,
            kept: {'ru'},
          ),
        ),
        isA<GeoSourceMissing>(),
      );
    });
  });

  test('a refused download records the size that refused it', () async {
    final source = await ensure();
    final at = DateTime(2026, 8, 5);

    await repository.markRefused(source.id, bytes: 60_000_000, at: at);

    final row = await db.select(db.geoSources).getSingle();
    expect(row.refusedTooLarge, isTrue);
    expect(row.upstreamBytes, 60_000_000);
    expect(row.bytes, isNull);
    expect(row.fetchedAt, at);
  });

  group('the tag inventory', () {
    test('replaces what the previous file listed', () async {
      final source = await ensure();
      await repository.replaceTags(source.id, const [
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'cn', entries: 10, bytes: 100),
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'ru', entries: 20, bytes: 200),
      ]);

      await repository.replaceTags(source.id, const [
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'cn', entries: 11, bytes: 110),
      ]);

      final tags = await repository.tags(source.id);
      expect(tags.map((t) => t.tag), ['cn']);
      expect(tags.single.entries, 11);
    });

    test('belongs to the source it was read from', () async {
      final geoip = await ensure();
      final geosite = await ensure('https://example.com/geosite.dat');
      await repository.replaceTags(geoip.id, const [
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'cn', entries: 10, bytes: 100),
      ]);
      await repository.replaceTags(geosite.id, const [
        GeoTagSpec(
          kind: GeoTagKind.site,
          tag: 'category-ads',
          entries: 30,
          bytes: 300,
        ),
      ]);

      expect(await repository.hasTag(geoip.id, GeoTagKind.ip, 'cn'), isTrue);
      expect(await repository.hasTag(geosite.id, GeoTagKind.ip, 'cn'), isFalse);
      expect(
        await repository.hasTag(geosite.id, GeoTagKind.site, 'category-ads'),
        isTrue,
      );
    });

    test('answers no for a tag the file does not list', () async {
      final source = await ensure();
      await repository.replaceTags(source.id, const [
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'cn', entries: 10, bytes: 100),
      ]);

      expect(await repository.hasTag(source.id, GeoTagKind.ip, 'ir'), isFalse);
      expect(
        await repository.hasTag(source.id, GeoTagKind.site, 'cn'),
        isFalse,
      );
    });

    test('goes with the source it was read from', () async {
      final source = await ensure();
      await repository.replaceTags(source.id, const [
        GeoTagSpec(kind: GeoTagKind.ip, tag: 'cn', entries: 10, bytes: 100),
      ]);

      await db.customStatement('DELETE FROM geo_sources');

      expect(await db.select(db.geoTags).get(), isEmpty);
    });
  });
}
