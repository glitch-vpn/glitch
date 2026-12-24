// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show GeoTagKind;
import '../net/update_routes.dart' show UpdateOwner;
import '../repositories/geo_repository.dart';
import '../repositories/repository_failure.dart';
import '../repositories/rule_repository.dart';
import '../repositories/store_failure.dart';
import 'geo_blob_store.dart';
import 'geo_dat.dart';
import 'geo_downloads.dart';
import 'geo_fetch_result.dart';
import 'geo_fetcher.dart';
import 'geo_file_tags.dart';
import 'geo_file_waits.dart' show waitsForGeoFile;
import 'geo_reduction.dart';
import 'geo_refresh_failure.dart';
import 'geo_transport.dart' show maximumGeoBytes;
import 'geo_wanted_tags.dart';
import 'temp_suffix.dart';

/// What the files of a version folder look like, in its name: raised whenever
/// what is written changes, so a folder of an earlier build is never reused.
const _writtenFormat = 2;

/// The on-disk geoip/geosite pair `connect(geoAssetsDir:)` points at: the
/// absolute [directory] holding them and which halves it holds. A half is
/// absent when its URL was not supplied — the directory is still complete for
/// what the rules reference.
final class GeoAssets {
  const GeoAssets({
    required this.directory,
    required this.hasGeoip,
    required this.hasGeosite,
    this.geoipFiles = const [],
    this.geositeFiles = const [],
  });

  final String directory;
  final bool hasGeoip;
  final bool hasGeosite;

  /// For each file asked for, in the order asked, what the written file holds of
  /// it.
  final List<GeoFileSlice> geoipFiles;
  final List<GeoFileSlice> geositeFiles;
}

/// Why a sliced pair could not be produced, one case per real cause. A source is
/// named by its `sourceId`, never its URL: a geo URL can carry a token that
/// authorises the fetch, so it is treated as key material, and the id is what a
/// failure carries for the UI to resolve a name from.
sealed class GeoPipelineFailure {
  const GeoPipelineFailure();
}

/// Why a body that was fetched is not held, which a person is told in words.
sealed class GeoStoringFailure extends GeoPipelineFailure {
  const GeoStoringFailure();
}

/// The store would not resolve or record the source. Carries the typed
/// repository failure — itself a coarse kind, never a raw store error — and no
/// id, because the source could not be resolved to one.
final class GeoSourceUnavailable extends GeoStoringFailure {
  const GeoSourceUnavailable(this.failure);

  final RepositoryFailure failure;
}

/// The source was resolved but never fetched — its row carries no digest — so a
/// geo rule naming it cannot be honoured and is reported rather than dropped.
final class GeoSourceNotFetched extends GeoPipelineFailure {
  const GeoSourceNotFetched(this.sourceId);

  final int sourceId;
}

/// The source records a digest, but the blob it addresses is gone from the
/// cache — evicted or never written.
final class GeoBlobMissing extends GeoPipelineFailure {
  const GeoBlobMissing(this.sourceId);

  final int sourceId;
}

/// The stored bytes are not a well-formed geo list and could not be parsed or
/// sliced.
final class GeoDatUnparseable extends GeoStoringFailure {
  const GeoDatUnparseable(this.sourceId);

  final int sourceId;
}

/// The merged slice re-read to a tag set other than the one the slices hold.
/// mihomo cannot match in such a file, so it is never served.
final class GeoSliceUnsound extends GeoPipelineFailure {
  const GeoSliceUnsound(this.sourceId);

  final int sourceId;
}

/// The sliced pair could not be written to disk — the staging build or the swap
/// into place was refused, notably on Windows where the service may hold the
/// destination. Not tied to one source, and coarse by design: no path, no id and
/// no raw error.
final class GeoAssetsUnwritable extends GeoPipelineFailure {
  const GeoAssetsUnwritable();
}

/// What [GeoPipeline.settleHeld] found the held file of an address to be, against
/// the categories the rules read from it now.
enum GeoHold {
  /// It carries every category asked for and nothing else.
  current,

  /// It carried categories no rule reads any more and was cut down in place.
  shrunk,

  /// It lacks a category asked for, or there is no file to read: only a
  /// download settles this.
  needsDownload,
}

/// Turns fetched geo sources into a versioned, sliced on-disk pair `connect`
/// can point at. The heavy parse and slice run off the main isolate; the
/// directory is named by its content so identical inputs reuse it and any
/// change lands under a fresh path, because mihomo memoises geo matchers per
/// directory and clears that cache only when the path changes.
class GeoPipeline {
  GeoPipeline({
    required GeoFetcher fetcher,
    required GeoBlobStore blobStore,
    required GeoRepository repository,
    required RuleRepository rules,
    required Future<Directory> Function() cacheDirectory,
  }) : _fetcher = fetcher,
       _blobs = blobStore,
       _repository = repository,
       _rules = rules,
       _cacheDirectory = cacheDirectory;

  final GeoFetcher _fetcher;
  final GeoBlobStore _blobs;
  final GeoRepository _repository;
  final RuleRepository _rules;
  final Future<Directory> Function() _cacheDirectory;

  /// The job running on each address, which a second one waits for.
  final Map<String, Future<void>> _running = {};

  /// The progress and the outcome of every [refreshSource], by address.
  final GeoDownloads downloads = GeoDownloads();

  /// Fetches [url] and, on a fresh body, cuts it to the categories the rules
  /// read from that address and records the cut with the file's whole tag list.
  /// An honest fetch outcome — fetched, not-modified, refused for size or a
  /// transport failure — is returned as `Ok`; a pipeline cause is an `Err`.
  /// [GeoNotModified] leaves the held file and its tags standing, as does a
  /// failure. [downloads] shows it while it runs and how it ended. [owner] is
  /// whose servers may carry the download when Standard falls back through one:
  /// the provider's for an address its group names, the user's for the rest.
  Future<Result<GeoFetchResult, GeoStoringFailure>> refreshSource(
    String url,
    GeoTagKind kind, {
    required UpdateOwner owner,
  }) => _exclusive(url, () async {
    downloads.progress(url, const GeoTransfer(received: 0));
    GeoRefreshFailure? failure;
    try {
      final result = await _refresh(url, kind, owner);
      if (geoRefreshOutcome(result) case Err(failure: final cause)) {
        failure = cause;
      }
      return result;
    } finally {
      downloads.finish(url, failure: failure);
    }
  });

  Future<Result<GeoFetchResult, GeoStoringFailure>> _refresh(
    String url,
    GeoTagKind kind,
    UpdateOwner owner,
  ) async {
    final ensured = await _repository.ensureSource(url);
    final GeoSource source;
    switch (ensured) {
      case Err(:final failure):
        return Err(GeoSourceUnavailable(failure));
      case Ok(:final value):
        source = value;
    }

    final result = await _fetcher.fetch(
      source,
      owner: owner,
      kind: kind,
      wanted: await _wantedFrom(url),
      onProgress:
          (received, total) => downloads.progress(
            url,
            GeoTransfer(received: received, total: total < 0 ? null : total),
          ),
    );
    return switch (result) {
      GeoNotModified() ||
      GeoTransportFailed() ||
      GeoRefusedTooLarge() ||
      GeoFetched() => Ok(result),
      GeoUnparseable(:final sourceId) => Err(GeoDatUnparseable(sourceId)),
      GeoStoreFailed(:final failure) => Err(GeoSourceUnavailable(failure)),
    };
  }

  /// The stored source of [url]. One whose bytes are gone from the cache is
  /// forgotten, so its rules wait for a download as if it had never been fetched.
  Future<GeoSource?> heldSource(String url) async {
    final source = await _repository.sourceByUrl(url);
    if (source?.sha256 == null || await _bytesOf(source!) != null) {
      return source;
    }
    return null;
  }

  /// The held file of [source], null when it holds none or, the source being
  /// forgotten then, when its bytes are gone.
  Future<File?> _bytesOf(GeoSource source) async {
    final held = source.sha256;
    if (held == null) return null;
    final blob = await _blobs.fileFor(held);
    if (await blob.exists()) return blob;
    await _repository.forgetHeld(source.id, sha256: held);
    return null;
  }

  /// A held file that does not parse is forgotten as one whose bytes are gone.
  Future<Result<void, RepositoryFailure>> _forgetDamaged(
    int sourceId, {
    required String sha256,
  }) async {
    await _blobs.dropDamaged(sha256);
    return _repository.forgetHeld(sourceId, sha256: sha256);
  }

  /// Brings the held file of [url] in line with what the rules read from it
  /// without touching the network: a category no rule reads any more is cut out
  /// of the file in place, and one it lacks is reported for a download to bring.
  /// The file the address served is not kept, so a category once cut out comes
  /// back only through a download.
  Future<GeoHold> settleHeld(
    String url,
    GeoTagKind kind, {
    required List<RuleGroupWithRules> groups,
  }) => _exclusive(url, () => _settle(url, kind, groups: groups));

  Future<GeoHold> _settle(
    String url,
    GeoTagKind kind, {
    required List<RuleGroupWithRules> groups,
  }) async {
    final source = await heldSource(url);
    final held = source?.sha256;
    if (source == null || held == null) {
      return _refusedBeyondCeiling(source)
          ? GeoHold.current
          : GeoHold.needsDownload;
    }
    if (source.refusedTooLarge && !_refusedBeyondCeiling(source)) {
      return GeoHold.needsDownload;
    }
    // A rule recorded before its group's address was known to be the held one's
    // would wait for a file that is there.
    if (groups.any((entry) => entry.rules.any(waitsForGeoFile))) {
      await _repository.recheckRules(url);
    }

    final wanted = geoTagsWantedByUrl(groups)[url] ?? const <String>{};
    if ((await _repository.wantedButNotHeld(
      source.id,
      wanted,
      kind: kind,
    )).isNotEmpty) {
      return GeoHold.needsDownload;
    }
    if ((await _repository.heldButNotWanted(
      source.id,
      wanted,
      kind: kind,
    )).isEmpty) {
      return GeoHold.current;
    }

    final scratch = await _blobs.createScratch();
    try {
      final reduction = await reduceGeoFile(
        source: await _blobs.fileFor(held),
        destination: scratch,
        wanted: wanted,
        kind: kind,
      );
      await _blobs.adopt(scratch, reduction.sha256);
      final Result<bool, RepositoryFailure> recorded;
      try {
        recorded = await _repository.recordShrink(
          source.id,
          from: held,
          sha256: reduction.sha256,
          bytes: reduction.bytes,
          kept: {
            for (final tag in reduction.tags)
              if (tag.held) tag.tag.toLowerCase(),
          },
        );
      } finally {
        _blobs.release(reduction.sha256);
      }
      return switch (recorded) {
        Ok(value: true) => GeoHold.shrunk,
        Ok(value: false) || Err() => GeoHold.current,
      };
    } on GeoDatFailure {
      await _forgetDamaged(source.id, sha256: held);
      return GeoHold.needsDownload;
    } on Object {
      return GeoHold.needsDownload;
    } finally {
      await _blobs.discard(scratch);
    }
  }

  /// Runs [work] once no other job on [url] is running: a refresh, a manual one
  /// included, and a settle never overlap on one address.
  Future<T> _exclusive<T>(String url, Future<T> Function() work) async {
    for (var active = _running[url]; active != null; active = _running[url]) {
      await active;
    }
    final finished = Completer<void>();
    _running[url] = finished.future;
    try {
      return await work();
    } finally {
      _running.remove(url);
      finished.complete();
    }
  }

  bool _refusedBeyondCeiling(GeoSource? source) =>
      source != null &&
      source.refusedTooLarge &&
      (source.upstreamBytes ?? 0) > maximumGeoBytes;

  Future<Set<String>> _wantedFrom(String url) async =>
      geoTagsWantedByUrl(await _rules.loadGroups())[url] ?? const {};

  /// Slices each supplied half to the tags it references and writes the pair to
  /// a content-versioned directory, creating it before returning so the Windows
  /// service — which refuses to create a caller-supplied path — finds it there.
  /// A half is the files listed for it, in the order the router reads them,
  /// merged into one: a tag two files both carry comes from the earlier file.
  /// A file that was never fetched or whose bytes are gone is left out, its
  /// [GeoFileSlice] skipped, so one missing file does not take the rules of the
  /// others with it; the rules of the group naming it are left out of the
  /// session. When no file of either half can be read the build fails with the
  /// first such cause.
  ///
  /// A file is sliced to the requested tags it holds; a requested tag it lacks
  /// is absent from its [GeoFileSlice.tags]. A file that will not parse is
  /// forgotten and left out as one never fetched.
  ///
  /// It never throws, since the start of a session waits for it.
  ///
  /// Each file's tags are renamed into the file's own namespace
  /// ([geoNamespaceOf]), so no tag of one file is the tag of another, and are
  /// written upper-case. Both halves carry a plain `cn`, the empty one injected,
  /// because mihomo validates a geo file by loading that list.
  Future<Result<GeoAssets, GeoPipelineFailure>> buildAssets({
    List<GeoFileTags> geoipFiles = const [],
    List<GeoFileTags> geositeFiles = const [],
  }) async {
    try {
      while (true) {
        final built = await _buildFromHeld(geoipFiles, geositeFiles);
        // That file is forgotten, so the next pass goes without it.
        if (built case Err(failure: GeoDatUnparseable())) continue;
        return built;
      }
    } on StoreFailure catch (failure) {
      return Err(GeoSourceUnavailable(StoreUnavailable(failure)));
    } on Object {
      return const Err(GeoAssetsUnwritable());
    }
  }

  Future<Result<GeoAssets, GeoPipelineFailure>> _buildFromHeld(
    List<GeoFileTags> geoipFiles,
    List<GeoFileTags> geositeFiles,
  ) async {
    final geoip = await _resolveHalf(geoipFiles, GeoTagKind.ip);
    if (geoip case Err(:final failure)) return Err(failure);
    final geosite = await _resolveHalf(geositeFiles, GeoTagKind.site);
    if (geosite case Err(:final failure)) return Err(failure);
    final geoipResolved =
        (geoip as Ok<_ResolvedHalf, GeoPipelineFailure>).value;
    final geositeResolved =
        (geosite as Ok<_ResolvedHalf, GeoPipelineFailure>).value;
    final geoipHalf = geoipResolved.files;
    final geositeHalf = geositeResolved.files;
    if (geoipHalf.isEmpty && geositeHalf.isEmpty) {
      final skipped =
          geoipResolved.firstSkipped ?? geositeResolved.firstSkipped;
      if (skipped != null) return Err(skipped);
    }
    final hasGeoip = geoipHalf.isNotEmpty;
    final hasGeosite = geositeHalf.isNotEmpty;

    final version = _version(geoipHalf, geositeHalf);

    final versions = Directory(
      p.join((await _cacheDirectory()).path, 'geo', 'versions'),
    );
    final dir = Directory(p.join(versions.path, version));
    final geoipFile = File(p.join(dir.path, 'geoip.dat'));
    final geositeFile = File(p.join(dir.path, 'geosite.dat'));

    if (await dir.exists() &&
        (!hasGeoip || await geoipFile.exists()) &&
        (!hasGeosite || await geositeFile.exists())) {
      final reused = await _reusedTags(
        hasGeoip ? (file: geoipFile, files: geoipResolved.files) : null,
        hasGeosite ? (file: geositeFile, files: geositeResolved.files) : null,
      );
      if (reused != null) {
        return Ok(
          GeoAssets(
            directory: dir.path,
            hasGeoip: hasGeoip,
            hasGeosite: hasGeosite,
            geoipFiles: _slicesOf(geoipResolved, reused.geoip),
            geositeFiles: _slicesOf(geositeResolved, reused.geosite),
          ),
        );
      }
    }

    // Built in a sibling staging directory and swapped into place, so a reused
    // version is always a complete pair: a crash mid-build leaves only the
    // staging directory, which a later prune removes.
    final staging = Directory(
      p.join(versions.path, '$version.${uniqueTempSuffix()}.tmp'),
    );
    var geoipTags = const <String>{};
    var geositeTags = const <String>{};
    try {
      await staging.create(recursive: true);
      if (hasGeoip) {
        switch (await _writeHalf(
          geoipHalf,
          GeoTagKind.ip,
          p.join(staging.path, 'geoip.dat'),
        )) {
          case Err(:final failure):
            return Err(failure);
          case Ok(:final value):
            geoipTags = value;
        }
      }
      if (hasGeosite) {
        switch (await _writeHalf(
          geositeHalf,
          GeoTagKind.site,
          p.join(staging.path, 'geosite.dat'),
        )) {
          case Err(:final failure):
            return Err(failure);
          case Ok(:final value):
            geositeTags = value;
        }
      }

      if (await dir.exists()) await dir.delete(recursive: true);
      await staging.rename(dir.path);
    } on Object {
      return const Err(GeoAssetsUnwritable());
    } finally {
      try {
        if (await staging.exists()) await staging.delete(recursive: true);
      } on Object {
        // Best-effort: a later prune removes a leftover staging directory.
      }
    }

    return Ok(
      GeoAssets(
        directory: dir.path,
        hasGeoip: hasGeoip,
        hasGeosite: hasGeosite,
        geoipFiles: _slicesOf(geoipResolved, geoipTags),
        geositeFiles: _slicesOf(geositeResolved, geositeTags),
      ),
    );
  }

  /// Drops every download no rule group names any more, rows and bytes alike.
  ///
  /// A geo file runs to tens of megabytes, so a source nothing points at is not
  /// worth keeping against the chance that the same address comes back. The rows
  /// go first, then the blob directory is swept against what survived: a blob is
  /// kept only while a live row names its digest, which also collects the bytes
  /// left behind by a write whose row never landed, and the scratch files a
  /// crash mid-write leaves.
  ///
  /// A fetch writes its bytes before the row that names them — and a re-fetch
  /// still names the old digest — so the store spares whatever it is writing.
  /// Holding the whole pass back on an unrecorded digest instead would starve it:
  /// a URL that never fetches leaves a row with no digest for the life of the
  /// install.
  Future<void> pruneUnreferencedSources(Set<String> urlsInUse) async {
    final sources = await _repository.sources();
    for (final source in sources) {
      if (urlsInUse.contains(source.url)) continue;
      await _repository.deleteSource(source.id);
    }

    final surviving = await _repository.sources();
    await _blobs.sweepExcept({
      for (final source in surviving)
        if (source.sha256 case final digest?) digest,
    });
  }

  /// Deletes every version directory except [keep] — its basename or full path
  /// — so an inactive version stops occupying disk. A staging directory younger
  /// than an hour can belong to a build under way, here or in another isolate,
  /// and is left. Safe before any pair has been built.
  ///
  /// The sweep ends once [stillCurrent] says no: a later start can take up any
  /// folder. It is asked before each delete, and the delete runs in the same
  /// turn, so no start comes between them. A folder that is in use or gone by
  /// then is passed over.
  Future<void> pruneStale({String? keep, bool Function()? stillCurrent}) async {
    final versions = Directory(
      p.join((await _cacheDirectory()).path, 'geo', 'versions'),
    );
    if (!await versions.exists()) return;

    final kept = keep == null ? null : p.basename(keep);
    await for (final entry in versions.list()) {
      if (entry is! Directory) continue;
      final name = p.basename(entry.path);
      if (name == kept || isTempNameWithin(const Duration(hours: 1), name)) {
        continue;
      }
      if (stillCurrent != null && !stillCurrent()) return;
      try {
        entry.deleteSync(recursive: true);
      } on FileSystemException {
        continue;
      }
    }
  }

  Future<Result<_ResolvedHalf, GeoPipelineFailure>> _resolveHalf(
    List<GeoFileTags> files,
    GeoTagKind kind,
  ) async {
    GeoPipelineFailure? firstSkipped;
    final requested = <_ResolvedFile?>[];
    for (final file in files) {
      final ensured = await _repository.ensureSource(file.url);
      final int sourceId;
      switch (ensured) {
        case Err(:final failure):
          return Err(GeoSourceUnavailable(failure));
        case Ok(:final value):
          sourceId = value.id;
      }

      final wanted = {for (final tag in file.tags) tag.toLowerCase()};
      final version = await _repository.heldVersion(
        sourceId,
        wanted,
        kind: kind,
      );
      // The source is gone: no rule names its address.
      if (version == null) {
        firstSkipped ??= GeoSourceNotFetched(sourceId);
        requested.add(null);
        continue;
      }

      final (:source, :waiting) = version;
      final sha = source.sha256;
      if (sha == null) {
        firstSkipped ??= GeoSourceNotFetched(source.id);
        requested.add(null);
        continue;
      }

      final blob = await _bytesOf(source);
      if (blob == null) {
        firstSkipped ??= GeoBlobMissing(source.id);
        requested.add(null);
        continue;
      }

      final resolvedFile = _ResolvedFile(
        namespace: geoNamespaceOf(sha),
        sourceId: source.id,
        path: blob.path,
        sha256: sha,
        tags: file.tags,
        waiting: waiting,
      );
      requested.add(resolvedFile);
    }

    return Ok(_ResolvedHalf(requested: requested, firstSkipped: firstSkipped));
  }

  /// A file that does not parse is forgotten before [GeoDatUnparseable] names it.
  Future<Result<Set<String>, GeoPipelineFailure>> _writeHalf(
    List<_ResolvedFile> half,
    GeoTagKind kind,
    String destination,
  ) async {
    final written = await _sliceHalf(half, kind, destination);
    if (written case Err(failure: GeoDatUnparseable(:final sourceId))) {
      final damaged = half.firstWhere((file) => file.sourceId == sourceId);
      final forgotten = await _forgetDamaged(sourceId, sha256: damaged.sha256);
      if (forgotten case Err(:final failure)) {
        return Err(GeoSourceUnavailable(failure));
      }
    }
    return written;
  }

  static Future<Result<Set<String>, GeoPipelineFailure>> _sliceHalf(
    List<_ResolvedFile> half,
    GeoTagKind kind,
    String destination,
  ) => Isolate.run(() => _sliceAndMerge(half, kind, destination));

  static Result<Set<String>, GeoPipelineFailure> _sliceAndMerge(
    List<_ResolvedFile> half,
    GeoTagKind kind,
    String destination,
  ) {
    final clash = indexOfNamespaceClash([
      for (final file in half) (namespace: file.namespace, sha256: file.sha256),
    ]);
    if (clash != null) return Err(GeoSliceUnsound(half[clash].sourceId));

    final slices = <Uint8List>[];
    final held = <Set<String>>[];
    for (final file in half) {
      final Uint8List bytes;
      try {
        bytes = File(file.path).readAsBytesSync();
      } on PathNotFoundException {
        return Err(GeoBlobMissing(file.sourceId));
      } on FileSystemException {
        return const Err(GeoAssetsUnwritable());
      }

      try {
        final inventory = _inventoryTags(bytes, kind);
        final requested = file.tags.where(isGeoCodeTag).toSet();
        final wanted = {for (final tag in requested) tag.toLowerCase()};
        slices.add(
          geoPrefixTags(
            geoSlice(bytes, requested, ensureCn: false),
            file.namespace,
          ),
        );
        held.add({
          for (final tag in inventory.intersection(wanted))
            '${file.namespace}$tag',
        });
      } on Object {
        return Err(GeoDatUnparseable(file.sourceId));
      }
    }

    final expected = {for (final tags in held) ...tags};
    final merged = geoMerge(slices, ensureCn: true);
    if (geoSliceIsSound(merged, expected, ensureCn: true)) {
      File(destination).writeAsBytesSync(merged, flush: true);
      return Ok({...expected, 'cn'});
    }

    // The file whose slice re-reads to other than the tags it holds is named.
    final unsound = [
      for (var i = 0; i < half.length; i++)
        if (!geoSliceIsSound(slices[i], held[i], ensureCn: false)) half[i],
    ];
    return Err(GeoSliceUnsound((unsound.firstOrNull ?? half.first).sourceId));
  }

  /// The tags of a pair already on disk, or null when one of its files no
  /// longer reads or does not carry exactly the namespaces of the files asked
  /// for, so the pair is built again.
  Future<({Set<String> geoip, Set<String> geosite})?> _reusedTags(
    ({File file, List<_ResolvedFile> files})? geoip,
    ({File file, List<_ResolvedFile> files})? geosite,
  ) async {
    try {
      final geoipTags =
          geoip == null
              ? <String>{}
              : await _tagsIn(geoip.file.path, GeoTagKind.ip);
      final geositeTags =
          geosite == null
              ? <String>{}
              : await _tagsIn(geosite.file.path, GeoTagKind.site);
      if (geoip != null && !_carriesNamespaces(geoipTags, geoip.files)) {
        return null;
      }
      if (geosite != null && !_carriesNamespaces(geositeTags, geosite.files)) {
        return null;
      }
      return (geoip: geoipTags, geosite: geositeTags);
    } on Object {
      return null;
    }
  }

  /// Whether [tags] hold the empty `cn`, every namespace of [files] and nothing
  /// outside them. A file written before tags were namespaced, or by another
  /// build, fails this and is not served.
  bool _carriesNamespaces(Set<String> tags, List<_ResolvedFile> files) {
    final namespaces = {for (final file in files) file.namespace};
    final foreign = tags.any(
      (tag) => tag != 'cn' && !namespaces.any(tag.startsWith),
    );
    final missing = namespaces.any(
      (namespace) => !tags.any((tag) => tag.startsWith(namespace)),
    );
    return tags.contains('cn') && !foreign && !missing;
  }

  static Future<Set<String>> _tagsIn(String path, GeoTagKind kind) =>
      Isolate.run(() => _inventoryTags(File(path).readAsBytesSync(), kind));

  /// The lower-cased tags of [bytes] a code can be written for; a record whose
  /// raw tag the engines could not seek is not counted.
  static Set<String> _inventoryTags(Uint8List bytes, GeoTagKind kind) => {
    for (final spec in geoInventory(bytes, kind))
      if (isGeoCodeTag(spec.tag)) spec.tag.toLowerCase(),
  };

  List<GeoFileSlice> _slicesOf(_ResolvedHalf half, Set<String> written) => [
    for (final file in half.requested)
      if (file == null)
        const GeoFileSlice.skipped()
      else
        GeoFileSlice(
          namespace: file.namespace,
          tags: {
            for (final tag in written)
              if (tag.startsWith(file.namespace)) tag,
          },
          waiting: file.waiting,
        ),
  ];

  String _version(List<_ResolvedFile> geoip, List<_ResolvedFile> geosite) {
    String half(List<_ResolvedFile> files) => [
      for (final file in files) '${file.sha256}:${_sortedLower(file.tags)}',
    ].join(';');
    final canonical = [
      'format:$_writtenFormat',
      half(geoip),
      half(geosite),
    ].join('\n');
    return sha256.convert(utf8.encode(canonical)).toString();
  }

  String _sortedLower(Set<String> tags) =>
      (tags.map((tag) => tag.toLowerCase()).toSet().toList()..sort()).join(',');
}

class _ResolvedHalf {
  const _ResolvedHalf({required this.requested, required this.firstSkipped});

  /// One per file asked for, null where the file was skipped.
  final List<_ResolvedFile?> requested;

  List<_ResolvedFile> get files => [
    for (final file in requested)
      if (file != null) file,
  ];

  /// Why the first skipped file was skipped, or null when none was.
  final GeoPipelineFailure? firstSkipped;
}

class _ResolvedFile {
  const _ResolvedFile({
    required this.namespace,
    required this.sourceId,
    required this.path,
    required this.sha256,
    required this.tags,
    required this.waiting,
  });

  /// What its tags are called in the merged file ([geoNamespaceOf]).
  final String namespace;
  final int sourceId;
  final String path;
  final String sha256;
  final Set<String> tags;

  /// The lower-cased codes asked for that the source lists and this file lacks.
  final Set<String> waiting;
}
