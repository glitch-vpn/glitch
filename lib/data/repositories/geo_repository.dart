// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/sql_chunks.dart';
import '../db/tables.dart';
import '../geo/geo_defaults.dart' show BuiltInGeoFile;
import '../geo/geo_file_tags.dart'
    show GeoFileRefusal, geoNamespaceOf, isGeoCodeTag;
import '../geo/geo_rule_validation.dart';
import 'repository_failure.dart';
import 'store_failure.dart';

class GeoTagSpec {
  const GeoTagSpec({
    required this.kind,
    required this.tag,
    required this.entries,
    required this.bytes,
    this.held = true,
  });

  final GeoTagKind kind;
  final String tag;
  final int entries;
  final int bytes;

  /// Whether the held file carries this record.
  final bool held;
}

class GeoRepository {
  GeoRepository(this._db);

  final AppDatabase _db;

  /// One row per address, shared by every group that names it, so a database
  /// downloaded for one provider is not downloaded again for the next.
  Future<Result<GeoSource, RepositoryFailure>> ensureSource(String url) =>
      guardedWrite(
        () => _db.transaction<Result<GeoSource, RepositoryFailure>>(() async {
          final existing = await _findSourceByUrl(url);
          if (existing != null) return Ok(existing);

          return Ok(
            await _db
                .into(_db.geoSources)
                .insertReturning(GeoSourcesCompanion.insert(url: url)),
          );
        }),
      );

  /// Records a fetch: the held file ([sha256], [bytes]), the file the address
  /// served ([upstreamSha256], [upstreamBytes], the held file's own when it was
  /// not cut) and, when given, the tag list of that file, in one write.
  Future<Result<void, RepositoryFailure>> recordFetch(
    int sourceId, {
    required String sha256,
    required int bytes,
    String? upstreamSha256,
    int? upstreamBytes,
    required DateTime at,
    String? etag,
    String? lastModified,
    List<GeoTagSpec>? tags,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final source = await _findSource(sourceId);
      if (source == null) return Err(GeoSourceMissing(sourceId));

      final upstream = upstreamSha256 ?? sha256;
      await _update(
        sourceId,
        GeoSourcesCompanion(
          sha256: Value(sha256),
          bytes: Value(bytes),
          // Another cut of the refused file is as broken.
          refusedBy:
              upstream == source.upstreamSha256
                  ? const Value.absent()
                  : const Value(null),
          upstreamSha256: Value(upstream),
          upstreamBytes: Value(upstreamBytes ?? bytes),
          etag: Value(etag),
          lastModified: Value(lastModified),
          fetchedAt: Value(at),
          heldAt: Value(at),
          refusedTooLarge: const Value(false),
        ),
      );
      if (tags != null) await _replaceTags(sourceId, tags);
      return const Ok(null);
    }),
  );

  /// Records on every source holding the file of [refusal] that its engine does
  /// not start over it. A file fetched in its place since is not blamed.
  Future<Result<void, RepositoryFailure>> recordRefusal(
    GeoFileRefusal refusal,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      for (final source in await _db.select(_db.geoSources).get()) {
        final held = source.sha256;
        if (held == null || geoNamespaceOf(held) != refusal.namespace) continue;
        await _setRefusedBy(source, refusal.engine);
      }
      return const Ok(null);
    }),
  );

  /// Records that a session of [takenBy] is up on the held files in
  /// [namespaces], which the other engine may have refused.
  Future<Result<void, RepositoryFailure>> withdrawRefusals(
    Set<String> namespaces, {
    required VpnEngine takenBy,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final refused =
          await (_db.select(_db.geoSources)..where(
            (source) =>
                source.refusedBy.isNotNull() &
                source.refusedBy.equalsValue(takenBy).not(),
          )).get();
      for (final source in refused) {
        if (namespaces.contains(geoNamespaceOf(source.sha256!))) {
          await _setRefusedBy(source, null);
        }
      }
      return const Ok(null);
    }),
  );

  Future<void> _setRefusedBy(GeoSource source, VpnEngine? engine) async {
    await _update(source.id, GeoSourcesCompanion(refusedBy: Value(engine)));
    await recordGeoTagChecks(_db, sourceUrl: source.url);
  }

  /// Records that [at] the address was checked and gave nothing to keep, a
  /// download that was no geo list or an answer that the file is unchanged,
  /// leaving the held file and the validators as they were, so the address is
  /// next due after the usual interval.
  Future<Result<void, RepositoryFailure>> markAttempted(
    int sourceId, {
    required DateTime at,
  }) => guardedWrite(() async {
    if (await _findSource(sourceId) == null) {
      return Err(GeoSourceMissing(sourceId));
    }

    await _update(sourceId, GeoSourcesCompanion(fetchedAt: Value(at)));
    return const Ok(null);
  });

  /// Notes, before anything is asked of the address, that the file the app
  /// carries is not looked for again until [nextTryAt], and gives its row.
  Future<Result<GeoSource, RepositoryFailure>> claimRenewal(
    BuiltInGeoFile file, {
    required DateTime nextTryAt,
  }) async {
    final ensured = await ensureSource(file.url);
    if (ensured case Ok(value: final source)) {
      final claimed = await settleRenewal(source.id, nextTryAt: nextTryAt);
      if (claimed case Err(:final failure)) return Err(failure);
    }
    return ensured;
  }

  /// Ends a look for a newer release that left the files as they were.
  /// [confirmedAt] says that the fetched one was still the latest then.
  Future<Result<void, RepositoryFailure>> settleRenewal(
    int sourceId, {
    required DateTime nextTryAt,
    DateTime? confirmedAt,
  }) => guardedWrite(() async {
    await _update(
      sourceId,
      GeoSourcesCompanion(
        nextTryAt: Value(nextTryAt),
        fetchedAt: Value.absentIfNull(confirmedAt),
      ),
    );
    return const Ok(null);
  });

  /// Records the release of [file] with [sha256] and [bytes], unpacked, in place
  /// of the one fetched before, its [tags] with it. Whether it was: not when it
  /// lacks a category that [asked] says a rule reads and that the carried file or
  /// the one before has.
  Future<Result<bool, RepositoryFailure>> recordRenewal(
    int sourceId,
    BuiltInGeoFile file, {
    required String sha256,
    required int bytes,
    required DateTime at,
    required DateTime nextTryAt,
    required List<GeoTagSpec> tags,
    required Future<Set<String>> Function() asked,
  }) => guardedWrite(
    () => _db.transaction<Result<bool, RepositoryFailure>>(() async {
      final wanted = await asked();
      final had = {
        ...file.codes,
        ...await wantedAndHeld(sourceId, wanted, kind: file.kind),
      };
      final has = {
        for (final tag in tags)
          if (tag.held) tag.tag.toLowerCase(),
      };
      if (wanted.intersection(had).difference(has).isNotEmpty) {
        await _update(
          sourceId,
          GeoSourcesCompanion(nextTryAt: Value(nextTryAt)),
        );
        return const Ok(false);
      }

      await _update(
        sourceId,
        GeoSourcesCompanion(
          sha256: Value(sha256),
          bytes: Value(bytes),
          refusedBy: const Value(null),
          fetchedAt: Value(at),
          nextTryAt: Value(nextTryAt),
        ),
      );
      await _replaceTags(sourceId, tags);
      return const Ok(true);
    }),
  );

  /// Forgets the fetched release at [url] while [sha256] is still the one its row
  /// names, since its file cannot be read. When the next look is due stays.
  Future<Result<void, RepositoryFailure>> forgetRenewal(
    String url, {
    required String sha256,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final source = await _findSourceByUrl(url);
      if (source == null || source.sha256 != sha256) return const Ok(null);
      await _update(
        source.id,
        const GeoSourcesCompanion(
          sha256: Value(null),
          bytes: Value(null),
          fetchedAt: Value(null),
        ),
      );
      await _replaceTags(source.id, const []);
      return const Ok(null);
    }),
  );

  /// Records that the held file [from] was cut down again without a download:
  /// its new digest and size, and the tags of [kept] (lower-cased) as the only
  /// ones it carries. The file the address served is untouched. Whether it was
  /// recorded: false when the row no longer names [from], since a download has
  /// replaced it and the cut belongs to a file nothing holds.
  Future<Result<bool, RepositoryFailure>> recordShrink(
    int sourceId, {
    required String from,
    required String sha256,
    required int bytes,
    required Set<String> kept,
  }) => guardedWrite(
    () => _db.transaction<Result<bool, RepositoryFailure>>(() async {
      final source = await _findSource(sourceId);
      if (source == null) return Err(GeoSourceMissing(sourceId));
      if (source.sha256 != from) return const Ok(false);

      await _update(
        sourceId,
        GeoSourcesCompanion(sha256: Value(sha256), bytes: Value(bytes)),
      );
      final keptLower = [for (final tag in kept) tag.toLowerCase()];
      if (keptLower.isEmpty) {
        await (_db.update(_db.geoTags)..where(
          (t) => t.sourceId.equals(sourceId) & t.held.equals(true),
        )).write(const GeoTagsCompanion(held: Value(false)));
      } else if (keptLower.length <= sqlInClauseChunkSize) {
        await (_db.update(_db.geoTags)..where(
          (t) =>
              t.sourceId.equals(sourceId) &
              t.held.equals(true) &
              t.tag.lower().isNotIn(keptLower),
        )).write(const GeoTagsCompanion(held: Value(false)));
      } else {
        final keptSet = keptLower.toSet();
        final heldRows =
            await (_db.select(_db.geoTags)..where(
              (t) => t.sourceId.equals(sourceId) & t.held.equals(true),
            )).get();
        final dropIds = [
          for (final tag in heldRows)
            if (!keptSet.contains(tag.tag.toLowerCase())) tag.id,
        ];
        for (final chunk in chunksOf(dropIds)) {
          await (_db.update(_db.geoTags)..where(
            (t) => t.id.isIn(chunk),
          )).write(const GeoTagsCompanion(held: Value(false)));
        }
      }
      return const Ok(true);
    }),
  );

  Future<Result<void, RepositoryFailure>> markRefused(
    int sourceId, {
    required int bytes,
    required DateTime at,
  }) => guardedWrite(() async {
    if (await _findSource(sourceId) == null) {
      return Err(GeoSourceMissing(sourceId));
    }

    await _update(
      sourceId,
      GeoSourcesCompanion(
        upstreamBytes: Value(bytes),
        fetchedAt: Value(at),
        refusedTooLarge: const Value(true),
      ),
    );
    return const Ok(null);
  });

  Future<Result<void, RepositoryFailure>> replaceTags(
    int sourceId,
    List<GeoTagSpec> tags,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      await _replaceTags(sourceId, tags);
      return const Ok(null);
    }),
  );

  Future<void> _replaceTags(int sourceId, List<GeoTagSpec> tags) async {
    await (_db.delete(_db.geoTags)
      ..where((t) => t.sourceId.equals(sourceId))).go();

    await _db.batch((batch) {
      batch.insertAll(_db.geoTags, [
        for (final tag in tags)
          GeoTagsCompanion.insert(
            sourceId: sourceId,
            kind: tag.kind,
            tag: tag.tag,
            entries: tag.entries,
            bytes: tag.bytes,
            held: Value(tag.held),
          ),
      ]);
    });

    final source = await _findSource(sourceId);
    if (source != null) {
      await recordGeoTagChecks(_db, sourceUrl: source.url);
    }
  }

  /// Records again whether the rules that read [url] find their category in the
  /// file held for it.
  Future<Result<void, RepositoryFailure>> recheckRules(String url) =>
      guardedWrite(
        () => _db.transaction<Result<void, RepositoryFailure>>(() async {
          await recordGeoTagChecks(_db, sourceUrl: url);
          return const Ok(null);
        }),
      );

  Future<List<GeoTag>> tags(int sourceId) => guardedRead(() => _tags(sourceId));

  Future<List<GeoTag>> _tags(int sourceId) =>
      (_db.select(_db.geoTags)
            ..where((t) => t.sourceId.equals(sourceId))
            ..orderBy([(t) => OrderingTerm.asc(t.tag)]))
          .get();

  /// The codes of [wanted] (lower-cased) the source's file lists but the held
  /// file lacks: what a download would add. A code the file never listed is not
  /// one, since no download gives it, nor is a listed one no engine reads
  /// (`isGeoCodeTag`), which no cut ever keeps.
  Future<Set<String>> wantedButNotHeld(
    int sourceId,
    Set<String> wanted, {
    required GeoTagKind kind,
  }) => _listed(sourceId, wanted, kind: kind, held: false);

  /// The codes of [wanted] (lower-cased) the held file carries.
  Future<Set<String>> wantedAndHeld(
    int sourceId,
    Set<String> wanted, {
    required GeoTagKind kind,
  }) => _listed(sourceId, wanted, kind: kind, held: true);

  Future<Set<String>> _listed(
    int sourceId,
    Set<String> wanted, {
    required GeoTagKind kind,
    required bool held,
  }) => guardedRead(() async {
    final wantedLower = [
      for (final tag in wanted)
        if (isGeoCodeTag(tag)) tag.toLowerCase(),
    ];
    if (wantedLower.isEmpty) return const {};

    final listed = <String>{};
    for (final chunk in chunksOf(wantedLower)) {
      final rows =
          await (_db.select(_db.geoTags)..where(
            (t) =>
                t.sourceId.equals(sourceId) &
                t.kind.equalsValue(kind) &
                t.tag.lower().isIn(chunk) &
                t.held.equals(held),
          )).get();
      for (final row in rows) {
        if (isGeoCodeTag(row.tag)) listed.add(row.tag.toLowerCase());
      }
    }
    return listed;
  });

  /// The source of [url] with what its held file has and lacks of [wanted]
  /// ([wantedAndHeld], [wantedButNotHeld]), read as one: a download that lands
  /// cannot pair the bytes of one version with the inventory of another. Null
  /// when there is none.
  Future<({GeoSource source, Set<String> held, Set<String> waiting})?>
  heldVersion(String url, Set<String> wanted, {required GeoTagKind kind}) =>
      guardedRead(
        () => _db.transaction(() async {
          final source = await _findSourceByUrl(url);
          if (source == null) return null;
          return (
            source: source,
            held: await wantedAndHeld(source.id, wanted, kind: kind),
            waiting: await wantedButNotHeld(source.id, wanted, kind: kind),
          );
        }),
      );

  /// The codes the held file carries that none of [wanted] (lower-cased) reads.
  Future<Set<String>> heldButNotWanted(
    int sourceId,
    Set<String> wanted, {
    required GeoTagKind kind,
  }) => guardedRead(() async {
    final wantedLower = {for (final tag in wanted) tag.toLowerCase()};
    final rows =
        await (_db.select(_db.geoTags)..where((t) {
          final base =
              t.sourceId.equals(sourceId) &
              t.kind.equalsValue(kind) &
              t.held.equals(true);
          if (wantedLower.isNotEmpty &&
              wantedLower.length <= sqlInClauseChunkSize) {
            return base & t.tag.lower().isNotIn(wantedLower);
          }
          return base;
        })).get();
    return {
      for (final tag in rows)
        if (!wantedLower.contains(tag.tag.toLowerCase())) tag.tag.toLowerCase(),
    };
  });

  Future<bool> hasTag(int sourceId, GeoTagKind kind, String tag) => guardedRead(
    () async =>
        await (_db.select(_db.geoTags)
              ..where(
                (t) =>
                    t.sourceId.equals(sourceId) &
                    t.kind.equalsValue(kind) &
                    t.tag.equals(tag),
              )
              ..limit(1))
            .getSingleOrNull() !=
        null,
  );

  /// The source row for [url], or null when none is stored. Guarded like every
  /// other read so a store error surfaces as a typed failure rather than a raw
  /// exception carrying the statement.
  Future<List<GeoSource>> sources() =>
      guardedRead(() => _db.select(_db.geoSources).get());

  /// Drops the source [sourceId] while [sha256] is still the file it holds: that
  /// file cannot be read, so the rules that read it wait for a download.
  Future<Result<void, RepositoryFailure>> forgetHeld(
    int sourceId, {
    required String sha256,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final current = await _findSource(sourceId);
      if (current == null || current.sha256 != sha256) return const Ok(null);
      await (_db.delete(_db.geoSources)
        ..where((s) => s.id.equals(sourceId))).go();
      await recordGeoTagChecks(_db, sourceUrl: current.url);
      return const Ok(null);
    }),
  );

  /// Drops every source whose address [inUse] does not name and, by cascade, the
  /// tags indexed from it. The addresses are read in the same transaction, so one
  /// a group comes to name meanwhile keeps its source or comes after the delete.
  /// The bytes are the blob store's to remove, since a source that stays may name
  /// the same digest.
  Future<Result<void, RepositoryFailure>> deleteSourcesExcept(
    Future<Set<String>> Function() inUse,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final named = await inUse();
      for (final source in await _db.select(_db.geoSources).get()) {
        if (named.contains(source.url)) continue;
        await (_db.delete(_db.geoSources)
          ..where((s) => s.id.equals(source.id))).go();
      }
      return const Ok(null);
    }),
  );

  Future<GeoSource?> sourceByUrl(String url) =>
      guardedRead(() => _findSourceByUrl(url));

  Future<GeoSource?> _findSourceByUrl(String url) =>
      (_db.select(_db.geoSources)
        ..where((s) => s.url.equals(url))).getSingleOrNull();

  Future<GeoSource?> _findSource(int id) =>
      (_db.select(_db.geoSources)
        ..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<void> _update(int sourceId, GeoSourcesCompanion values) =>
      (_db.update(_db.geoSources)
        ..where((s) => s.id.equals(sourceId))).write(values);
}
