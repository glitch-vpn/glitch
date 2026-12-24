// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:collection/collection.dart' show SetEquality;
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:path/path.dart' as p;

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show GeoTagKind;
import '../net/update_routes.dart' show DownloadPermission, UpdateOwner;
import '../repositories/geo_repository.dart';
import '../repositories/repository_failure.dart';
import '../repositories/rule_repository.dart';
import '../repositories/store_failure.dart';
import 'disk_full.dart';
import 'geo_blob_store.dart';
import 'geo_defaults.dart';
import 'geo_downloads.dart';
import 'geo_fetch_result.dart';
import 'geo_fetcher.dart';
import 'geo_file_owner.dart';
import 'geo_file_tags.dart';
import 'geo_file_waits.dart' show waitsForGeoFile;
import 'geo_packing.dart';
import 'geo_reduction.dart';
import 'geo_refresh_failure.dart';
import 'geo_transport.dart' show maximumGeoBytes;
import 'geo_wanted_tags.dart';
import 'renewed_geo_file.dart';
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
    this.unprepared,
    this.reused = false,
  });

  final String directory;
  final bool hasGeoip;
  final bool hasGeosite;

  /// For each file asked for, in the order asked, what the written file holds of
  /// it.
  final List<GeoFileSlice> geoipFiles;
  final List<GeoFileSlice> geositeFiles;

  /// Why a file the app carries, or a half, is missing here, null when all could
  /// be prepared.
  final GeoPipelineFailure? unprepared;

  /// Whether an earlier session's folder serves this one.
  final bool reused;

  /// The namespace of every file here.
  Set<String> get namespaces =>
      [
        ...geoipFiles,
        ...geositeFiles,
      ].map((file) => file.namespace).nonNulls.toSet();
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

/// The source was never fetched — it has no row, or one with no digest — so a
/// geo rule naming it cannot be honoured and is reported rather than dropped.
final class GeoSourceNotFetched extends GeoPipelineFailure {
  const GeoSourceNotFetched(this.sourceId);

  /// Null when no row stands for the address yet.
  final int? sourceId;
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

/// A file the app carries, or the half it belongs to, could not be made ready.
final class GeoFileNotPrepared extends GeoStoringFailure {
  const GeoFileNotPrepared(this.fault);

  final GeoPreparationFault fault;
}

enum GeoPreparationFault {
  /// The disk or the store takes nothing: no room is left on the device.
  storage,

  /// The app's own copy of the file is gone or damaged.
  installation,
}

/// The merged slice re-read to a tag set other than the one the slices hold.
/// mihomo cannot match in such a file, so it is never served.
final class GeoSliceUnsound extends GeoPipelineFailure {
  const GeoSliceUnsound();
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

  /// The store would not answer, which a download would meet too. Why is noted in
  /// [GeoPipeline.downloads].
  unsettled,
}

/// Turns fetched geo sources into a versioned, sliced on-disk pair `connect`
/// can point at. The heavy parse and slice run off the main isolate; the
/// directory is named by its content so identical inputs reuse it and any
/// change lands under a fresh path, because mihomo memoises geo matchers per
/// directory and clears that cache only when the path changes.
///
/// The engine a start from the tile runs in ([GeoFileOwner.systemStart]) only
/// reads what is fetched and its rows, and writes its version folders and which
/// engine refused a file: the interface, which can be up beside it, is the one
/// that writes the rest.
class GeoPipeline {
  GeoPipeline({
    required GeoFetcher fetcher,
    required GeoBlobStore blobStore,
    required GeoRepository repository,
    required RuleRepository rules,
    required Future<Directory> Function() cacheDirectory,
    required Future<Directory> Function() supportDirectory,
    GeoFileOwner owner = GeoFileOwner.interface,
    Future<ByteData> Function(String asset)? loadAsset,
  }) : _fetcher = fetcher,
       _blobs = blobStore,
       _repository = repository,
       _rules = rules,
       _cacheDirectory = cacheDirectory,
       _supportDirectory = supportDirectory,
       _owner = owner,
       _loadAsset = loadAsset ?? rootBundle.load;

  final GeoFetcher _fetcher;
  final GeoBlobStore _blobs;
  final GeoRepository _repository;
  final RuleRepository _rules;
  final Future<Directory> Function() _cacheDirectory;
  final Future<Directory> Function() _supportDirectory;
  final GeoFileOwner _owner;
  final Future<ByteData> Function(String asset) _loadAsset;

  /// The job running on each address, which a second one waits for.
  final Map<String, Future<void>> _running = {};

  /// The progress and the outcome of every [refreshSource], by address.
  final GeoDownloads downloads = GeoDownloads();

  /// The names of the staging folders a build is filling, which a sweep leaves
  /// alone.
  final Set<String> _staging = {};

  /// Fetches [url] and, on a fresh body, cuts it to the categories the rules
  /// read from that address and records the cut with the file's whole tag list.
  /// An honest fetch outcome — fetched, not-modified, refused for size or a
  /// transport failure — is returned as `Ok`; a pipeline cause is an `Err`.
  /// [GeoNotModified] leaves the held file and its tags standing, as does a
  /// failure. [downloads] shows it while it runs and how it ended. [owner] is
  /// whose servers may carry the download when Standard falls back through one:
  /// the provider's for an address its group names, the user's for the rest.
  ///
  /// It can wait for other work on the address, so [mayBegin] is asked right
  /// before the first request. Null says that it was not begun.
  Future<Result<GeoFetchResult, GeoStoringFailure>?> refreshSource(
    String url,
    GeoTagKind kind, {
    required UpdateOwner owner,
    DownloadPermission? mayBegin,
  }) => _exclusive(url, () async {
    if (mayBegin != null && !await mayBegin()) return null;
    downloads.progress(url, const GeoTransfer(received: 0));
    Result<GeoFetchResult, GeoStoringFailure> result;
    try {
      result = await _refresh(url, kind, owner);
    } on Object catch (error) {
      result = Err(
        isDiskFull(error)
            ? const GeoFileNotPrepared(GeoPreparationFault.storage)
            : _storeRefusal(error),
      );
    }
    downloads.finish(
      url,
      failure: switch (geoRefreshOutcome(result)) {
        Err(:final failure) => failure,
        Ok() => null,
      },
    );
    return result;
  });

  GeoSourceUnavailable _storeRefusal(Object error) => GeoSourceUnavailable(
    StoreUnavailable(error is StoreFailure ? error : const StoreUnwritable()),
  );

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

  /// The stored source of [url]. One whose bytes are gone from the cache or cut
  /// short is forgotten, so its rules wait for a download as if it had never been
  /// fetched. Throws the [StoreFailure] of a store that would not forget it.
  Future<GeoSource?> heldSource(String url) async {
    final source = await _repository.sourceByUrl(url);
    if (source?.sha256 == null || await _bytesOf(source!) != null) {
      return source;
    }
    return null;
  }

  /// The held file of [source], null when it holds none or, the source being
  /// forgotten then, when its bytes are gone or fewer than were recorded.
  Future<File?> _bytesOf(GeoSource source) async {
    final held = source.sha256;
    if (held == null) return null;
    final blob = await _blobs.whole(held, bytes: source.bytes);
    return blob ?? await _forgetDamaged(source.id, sha256: held);
  }

  /// Forgets a held file that is damaged as one whose bytes are gone. The file
  /// where it was not: one repaired since the damage was met stays.
  Future<File?> _forgetDamaged(int sourceId, {required String sha256}) async {
    if (_owner != GeoFileOwner.interface) return null;
    return _blobs.inTurn(() async {
      final sound = await _blobs.soundOrDropped(sha256);
      if (sound == null) await _forget(sourceId, sha256: sha256);
      return sound;
    });
  }

  Future<void> _forget(int sourceId, {required String sha256}) async {
    final forgotten = await _repository.forgetHeld(sourceId, sha256: sha256);
    if (forgotten case Err(failure: StoreUnavailable(:final failure))) {
      throw failure;
    }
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
  }) => _exclusive(url, () async {
    try {
      return await _settle(url, kind, groups: groups);
    } on FileSystemException {
      return GeoHold.needsDownload;
    } on StoreFailure catch (failure) {
      downloads.finish(
        url,
        failure: GeoRefreshPipelineFailed(_storeRefusal(failure)),
      );
      return GeoHold.unsettled;
    }
  });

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
    final blob = await _bytesOf(source);
    if (blob == null) return GeoHold.needsDownload;

    final scratch = await _blobs.createScratch();
    try {
      final reduction = await reduceGeoFile(
        source: blob,
        destination: scratch,
        wanted: wanted,
        kind: kind,
      );
      final recorded = await _blobs.inTurn(() async {
        await _blobs.adopt(scratch, reduction.sha256);
        return _repository.recordShrink(
          source.id,
          from: held,
          sha256: reduction.sha256,
          bytes: reduction.bytes,
          kept: {
            for (final tag in reduction.tags)
              if (tag.held) tag.tag.toLowerCase(),
          },
        );
      });
      return switch (recorded) {
        Ok(value: true) => GeoHold.shrunk,
        Ok(value: false) || Err() => GeoHold.current,
      };
    } on GeoDatFailure {
      await _forgetDamaged(source.id, sha256: held);
      return GeoHold.needsDownload;
    } on StoreFailure {
      rethrow;
    } on Object {
      return GeoHold.needsDownload;
    } finally {
      await _blobs.discard(scratch);
    }
  }

  /// Runs [work] once no other job under [name] is running: a refresh, a manual
  /// one included, and a settle never overlap on one address.
  Future<T> _exclusive<T>(String name, Future<T> Function() work) async {
    for (var active = _running[name]; active != null; active = _running[name]) {
      await active;
    }
    final finished = Completer<void>();
    _running[name] = finished.future;
    try {
      return await work();
    } finally {
      _running.remove(name);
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
  /// session. A half that cannot be written is left out whole, and the other one
  /// built. When no file of either half can be read the build fails with the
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
  ///
  /// Of a file the app carries, the release that [renewedServes] says is unpacked
  /// beside the pair and cut, with no network and without waiting for a renewal.
  /// One that is damaged gives way to the other.
  ///
  /// A file in [refused], the namespaces the start has already failed over, is
  /// left out as one never fetched, and so is one the session's own engine
  /// refused in an earlier start. [engine] is asked only where some engine has.
  /// Null, or no answer, leaves the file out.
  Future<Result<GeoAssets, GeoPipelineFailure>> buildAssets({
    List<GeoFileTags> geoipFiles = const [],
    List<GeoFileTags> geositeFiles = const [],
    Set<String> refused = const {},
    Future<VpnEngine?> Function()? engine,
  }) async {
    final duration = Stopwatch()..start();
    final leftOut = _LeftOut(refused, engine);
    try {
      // Each pass that ends without an answer has left one more file or half out.
      while (true) {
        final built = await _build(geoipFiles, geositeFiles, leftOut);
        if (built == null) continue;
        if (built case Ok(:final value)) {
          debugPrint(
            'Geo files ${value.reused ? 'reused' : 'prepared'} '
            'in ${duration.elapsedMilliseconds} ms',
          );
        }
        return built;
      }
    } on StoreFailure catch (failure) {
      return Err(GeoSourceUnavailable(StoreUnavailable(failure)));
    } on FileSystemException catch (error) {
      return Err(_unwritten(error));
    } on Object {
      return const Err(GeoAssetsUnwritable());
    }
  }

  /// Why a file of a version folder could not be written.
  static GeoPipelineFailure _unwritten(FileSystemException error) =>
      isDiskFull(error)
          ? const GeoFileNotPrepared(GeoPreparationFault.storage)
          : const GeoAssetsUnwritable();

  Future<Directory> _versions() async => Directory(
    p.join((await _cacheDirectory()).path, _owner.folder, 'versions'),
  );

  /// One pass over what [leftOut] leaves, null when it has added to it.
  Future<Result<GeoAssets, GeoPipelineFailure>?> _build(
    List<GeoFileTags> geoipFiles,
    List<GeoFileTags> geositeFiles,
    _LeftOut leftOut,
  ) async {
    final geoipResolved = await _resolveHalf(
      geoipFiles,
      GeoTagKind.ip,
      leftOut,
    );
    final geositeResolved = await _resolveHalf(
      geositeFiles,
      GeoTagKind.site,
      leftOut,
    );
    final geoipHalf = geoipResolved.files;
    final geositeHalf = geositeResolved.files;
    final unprepared = geoipResolved.unprepared ?? geositeResolved.unprepared;
    if (geoipHalf.isEmpty && geositeHalf.isEmpty) {
      final skipped =
          unprepared ??
          geoipResolved.firstSkipped ??
          geositeResolved.firstSkipped;
      if (skipped != null) return Err(skipped);
    }
    final hasGeoip = geoipHalf.isNotEmpty;
    final hasGeosite = geositeHalf.isNotEmpty;

    final version = _version(geoipHalf, geositeHalf);

    final versions = await _versions();
    var dir = Directory(p.join(versions.path, version));
    final geoipFile = File(p.join(dir.path, 'geoip.dat'));
    final geositeFile = File(p.join(dir.path, 'geosite.dat'));

    Future<GeoAssets?> published() async {
      if (!await dir.exists() ||
          (hasGeoip && !await geoipFile.exists()) ||
          (hasGeosite && !await geositeFile.exists())) {
        return null;
      }
      final reused = await _reusedTags(
        hasGeoip ? (file: geoipFile, files: geoipResolved.files) : null,
        hasGeosite ? (file: geositeFile, files: geositeResolved.files) : null,
      );
      if (reused == null) return null;
      return GeoAssets(
        directory: dir.path,
        hasGeoip: hasGeoip,
        hasGeosite: hasGeosite,
        geoipFiles: _slicesOf(geoipResolved, reused.geoip),
        geositeFiles: _slicesOf(geositeResolved, reused.geosite),
        unprepared: unprepared,
        reused: true,
      );
    }

    if (await published() case final assets?) return Ok(assets);

    // Built in a sibling staging directory and renamed into place, so a reused
    // version is always a complete pair: a crash mid-build leaves only the
    // staging directory, which a later prune removes.
    final staging = Directory(
      p.join(versions.path, '$version.${uniqueTempSuffix()}.tmp'),
    );
    final stagingName = p.basename(staging.path);
    _staging.add(stagingName);
    var geoipTags = const <String>{};
    var geositeTags = const <String>{};
    try {
      await staging.create(recursive: true);
      if (hasGeoip) {
        final written = await _writeHalf(
          geoipHalf,
          GeoTagKind.ip,
          p.join(staging.path, 'geoip.dat'),
          leftOut,
        );
        if (written == null) return null;
        geoipTags = written;
      }
      if (hasGeosite) {
        final written = await _writeHalf(
          geositeHalf,
          GeoTagKind.site,
          p.join(staging.path, 'geosite.dat'),
          leftOut,
        );
        if (written == null) return null;
        geositeTags = written;
      }

      try {
        // Refused where the version is there: one another start has built, which
        // a session can be reading, or a damaged one. Neither is ever replaced.
        if (await dir.exists()) throw const FileSystemException();
        await staging.rename(dir.path);
      } on FileSystemException {
        if (await published() case final assets?) return Ok(assets);
        dir = Directory('${dir.path}-${uniqueTempSuffix()}');
        await staging.rename(dir.path);
      }
    } finally {
      _staging.remove(stagingName);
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
        unprepared: unprepared,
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
  /// The rows of the files the app carries stay, whoever reads them: they say when
  /// the next look for a newer release is due. A start from the tile sweeps
  /// nothing.
  Future<void> pruneUnreferencedSources() async {
    if (_owner != GeoFileOwner.interface) return;
    await _blobs.inTurn(() async {
      await _repository.deleteSourcesExcept(_rules.geoUrlsInUse);
      final surviving = await _repository.sources();
      await _blobs.sweepExcept({
        for (final source in surviving)
          if (source.sha256 case final digest?) digest,
      });
    });
  }

  /// Deletes every version directory except [keep] — its basename or full path
  /// — so an inactive version stops occupying disk. The other [GeoFileOwner]'s
  /// are its own to delete, and one a build is filling is left. Safe before any
  /// pair has been built.
  ///
  /// The sweep ends once [stillCurrent] says no: a later start can take up any
  /// folder. It is asked before each delete, and the delete runs in the same
  /// turn, so no start comes between them. A folder that is in use or gone by
  /// then is passed over.
  Future<void> pruneStale({String? keep, bool Function()? stillCurrent}) async {
    final versions = await _versions();
    if (!await versions.exists()) return;

    final kept = keep == null ? null : p.basename(keep);
    await for (final entry in listWhileThere(versions)) {
      if (entry is! Directory) continue;
      final name = p.basename(entry.path);
      if (name == kept || _staging.contains(name)) continue;
      if (stillCurrent != null && !stillCurrent()) return;
      try {
        entry.deleteSync(recursive: true);
      } on FileSystemException {
        continue;
      }
    }
  }

  Future<_ResolvedHalf> _resolveHalf(
    List<GeoFileTags> files,
    GeoTagKind kind,
    _LeftOut leftOut,
  ) async {
    GeoPipelineFailure? unprepared;
    GeoPipelineFailure? firstSkipped;
    final requested = <_ResolvedFile?>[];
    for (final file in files) {
      final asked = {for (final tag in file.tags) tag.toLowerCase()};
      final resolved = switch ((
        leftOut.halves[kind],
        builtInGeoFileAt(file.url),
      )) {
        (final failure?, _) => Err<_ResolvedFile, GeoPipelineFailure>(failure),
        (null, final builtIn?) => await _resolveBuiltIn(
          builtIn,
          asked,
          leftOut,
        ),
        (null, null) => await _resolveHeld(file.url, asked, kind, leftOut),
      };
      switch (resolved) {
        case Ok(:final value):
          requested.add(value);
        case Err(:final failure):
          // What a download brings is waited for, not told of.
          if (failure is! GeoSourceNotFetched && failure is! GeoBlobMissing) {
            unprepared ??= failure;
          }
          firstSkipped ??= failure;
          requested.add(null);
      }
    }
    return _ResolvedHalf(
      requested: requested,
      unprepared: unprepared,
      firstSkipped: firstSkipped,
    );
  }

  /// The release of [file] that serves the categories [asked], as it is now.
  Future<Result<_ResolvedFile, GeoPipelineFailure>> _resolveBuiltIn(
    BuiltInGeoFile file,
    Set<String> asked,
    _LeftOut leftOut,
  ) async {
    final carried = _ResolvedFile(
      url: file.url,
      path: file.asset,
      sha256: file.sha256,
      tags: asked,
      held: file.codes.intersection(asked),
      packed: (bytes: file.bytes, load: () => _loadAsset(file.asset)),
    );
    final carriedFailure =
        leftOut.refused.contains(carried.namespace)
            ? const GeoFileNotPrepared(GeoPreparationFault.installation)
            : leftOut.files[carried.path];

    final row = await _repository.heldVersion(file.url, asked, kind: file.kind);
    if (row case (
      :final source,
      :final held,
      waiting: _,
    ) when source.sha256 != null && !await _isRefused(source, leftOut)) {
      final packed = renewedGeoFile(
        await _supportDirectory(),
        file,
        source.sha256!,
      );
      final serves =
          carriedFailure != null ||
          renewedServes(
            carried: carried.held,
            renewed: held,
            renewedIsNewer: renewedIsNewer(source, file),
          );
      if (serves && !leftOut.files.containsKey(packed.path)) {
        return Ok(
          _ResolvedFile(
            url: file.url,
            sourceId: source.id,
            path: packed.path,
            sha256: source.sha256!,
            tags: asked,
            held: held,
            packed: (
              bytes: source.bytes!,
              load:
                  () async => ByteData.sublistView(await packed.readAsBytes()),
            ),
          ),
        );
      }
    }
    return carriedFailure == null ? Ok(carried) : Err(carriedFailure);
  }

  /// The held file of [url], or why there is none to read. One whose bytes are
  /// gone can have been replaced since its row was read, so the row is read once
  /// more.
  Future<Result<_ResolvedFile, GeoPipelineFailure>> _resolveHeld(
    String url,
    Set<String> asked,
    GeoTagKind kind,
    _LeftOut leftOut,
  ) async {
    GeoBlobMissing? missing;
    while (true) {
      final version = await _repository.heldVersion(url, asked, kind: kind);
      final sha = version?.source.sha256;
      if (version == null || sha == null) {
        return Err(missing ?? GeoSourceNotFetched(version?.source.id));
      }
      final (:source, :held, :waiting) = version;
      if (await _isRefused(source, leftOut)) {
        return Err(GeoSourceNotFetched(source.id));
      }
      final blob = await _bytesOf(source);
      if (blob == null) {
        if (missing != null) return Err(missing);
        missing = GeoBlobMissing(source.id);
        continue;
      }
      if (leftOut.files[blob.path] case final failure?) return Err(failure);

      return Ok(
        _ResolvedFile(
          url: url,
          sourceId: source.id,
          path: blob.path,
          sha256: sha,
          tags: asked,
          held: held,
          waiting: waiting,
        ),
      );
    }
  }

  /// Whether the session goes without the held file of [source]. One that only
  /// another engine refused serves, and its rules read as working again.
  Future<bool> _isRefused(GeoSource source, _LeftOut leftOut) async {
    if (leftOut.refused.contains(geoNamespaceOf(source.sha256!))) return true;
    if (source.refusedBy == null) return false;
    final engine = await leftOut.engine?.call();
    if (engine == null || engine == source.refusedBy) return true;
    await _repository.withdrawRefusal(source);
    return false;
  }

  /// Writes [half] to [destination] and gives its tags, or null once what stood
  /// in the way is in [leftOut].
  Future<Set<String>?> _writeHalf(
    List<_ResolvedFile> half,
    GeoTagKind kind,
    String destination,
    _LeftOut leftOut,
  ) async {
    // One each: a half reads both files the app carries where a group names the
    // address of one for the other kind.
    final unpacked = <_ResolvedFile, File>{};
    try {
      for (final (index, file) in half.indexed) {
        final packed = file.packed;
        if (packed == null) continue;
        final scratch = unpacked[file] = File('$destination.$index.unpacked');
        if (!await _unpack(packed, scratch)) {
          await _leaveOutDamaged(file, leftOut);
          return null;
        }
      }

      switch (await _mergeHalf([
        for (final file in half)
          (
            path: unpacked[file]?.path ?? file.path,
            namespace: file.namespace,
            sha256: file.sha256,
            held: file.held,
          ),
      ], destination)) {
        case Ok(:final value):
          return value;
        case Err(failure: (:final file?, ofHalf: _)):
          await _leaveOutDamaged(half[file], leftOut);
        case Err(failure: (file: null, :final ofHalf)):
          leftOut.halves[kind] = ofHalf ?? const GeoAssetsUnwritable();
      }
    } on FileSystemException catch (error) {
      leftOut.halves[kind] = _unwritten(error);
    } finally {
      for (final scratch in unpacked.values) {
        try {
          if (await scratch.exists()) await scratch.delete();
        } on FileSystemException {
          // It goes with the folder.
        }
      }
    }
    return null;
  }

  /// Whether [packed] was whole and is in [destination] now.
  Future<bool> _unpack(_PackedFile packed, File destination) async {
    final ByteData content;
    try {
      content = await packed.load();
    } on Object {
      return false;
    }
    try {
      await unpackGeoFile(content, destination, bytes: packed.bytes);
      return true;
    } on FormatException {
      return false;
    }
  }

  /// Goes on without [file], whose bytes are gone or damaged. The interface
  /// forgets a fetched one, so its row does not go on naming it.
  Future<void> _leaveOutDamaged(_ResolvedFile file, _LeftOut leftOut) async {
    final sourceId = file.sourceId;
    if (sourceId == null) {
      leftOut.files[file.path] = const GeoFileNotPrepared(
        GeoPreparationFault.installation,
      );
      return;
    }
    final writes = _owner == GeoFileOwner.interface;
    if (file.packed != null) {
      if (writes) {
        await _repository.forgetRenewal(file.url, sha256: file.sha256);
      }
    } else if (await _forgetDamaged(sourceId, sha256: file.sha256) != null) {
      // One repaired while it was read is read again. One that then still does
      // not parse was held so.
      if (leftOut.readAgain.add(file.path)) return;
      if (writes) await _forget(sourceId, sha256: file.sha256);
    }
    leftOut.files[file.path] = GeoSourceNotFetched(sourceId);
  }

  static Future<Result<Set<String>, _MergeFailure>> _mergeHalf(
    List<_FileToMerge> half,
    String destination,
  ) => Isolate.run(() => _merge(half, File(destination)));

  static Result<Set<String>, _MergeFailure> _merge(
    List<_FileToMerge> half,
    File destination,
  ) {
    Err<Set<String>, _MergeFailure> failed(GeoPipelineFailure failure) =>
        Err((file: null, ofHalf: failure));

    final clash = indexOfNamespaceClash([
      for (final file in half) (namespace: file.namespace, sha256: file.sha256),
    ]);
    if (clash != null) return failed(const GeoSliceUnsound());

    final expected = {'cn'};
    try {
      final merged = GeoMergeWriter(destination);
      try {
        for (final (index, file) in half.indexed) {
          try {
            expected.addAll(
              merged.add(File(file.path), file.held, prefix: file.namespace),
            );
          } on PathNotFoundException {
            return Err((file: index, ofHalf: null));
          } on GeoDatFailure {
            return Err((file: index, ofHalf: null));
          }
        }
        merged.finish();
      } finally {
        merged.close();
      }

      final written = geoCodesIn(destination);
      return written.length == expected.length && written.containsAll(expected)
          ? Ok(expected)
          : failed(const GeoSliceUnsound());
    } on GeoDatFailure {
      return failed(const GeoSliceUnsound());
    } on FileSystemException catch (error) {
      return failed(_unwritten(error));
    }
  }

  /// The tags of a pair already on disk, or null when one of its files no
  /// longer reads or does not carry exactly the empty `cn` and what the files
  /// asked for have to give, each under its namespace, so another is built.
  Future<({Set<String> geoip, Set<String> geosite})?> _reusedTags(
    ({File file, List<_ResolvedFile> files})? geoip,
    ({File file, List<_ResolvedFile> files})? geosite,
  ) async {
    Future<Set<String>?> tagsOf(
      ({File file, List<_ResolvedFile> files})? half,
    ) async {
      if (half == null) return const {};
      final tags = await _tagsIn(half.file.path);
      return const SetEquality<String>().equals(tags, {
            'cn',
            for (final file in half.files)
              for (final code in file.held) '${file.namespace}$code',
          })
          ? tags
          : null;
    }

    try {
      final geoipTags = await tagsOf(geoip);
      final geositeTags = await tagsOf(geosite);
      return geoipTags == null || geositeTags == null
          ? null
          : (geoip: geoipTags, geosite: geositeTags);
    } on Object {
      return null;
    }
  }

  static Future<Set<String>> _tagsIn(String path) =>
      Isolate.run(() => geoCodesIn(File(path)));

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

/// What the passes of one build go without, and why.
class _LeftOut {
  _LeftOut(this.refused, this.engine);

  /// The namespaces of the files the engine has refused this start over.
  final Set<String> refused;
  final Future<VpnEngine?> Function()? engine;

  /// By [_ResolvedFile.path].
  final Map<String, GeoPipelineFailure> files = {};
  final Map<GeoTagKind, GeoPipelineFailure> halves = {};

  /// The files found damaged and then whole, each read a second time.
  final Set<String> readAgain = {};
}

/// Why a half was not merged: the index of a [file] whose bytes are gone or
/// damaged, or what stood in the way of the whole of it.
typedef _MergeFailure = ({int? file, GeoPipelineFailure? ofHalf});

class _ResolvedHalf {
  const _ResolvedHalf({
    required this.requested,
    required this.unprepared,
    required this.firstSkipped,
  });

  /// One per file asked for, null where the file was skipped.
  final List<_ResolvedFile?> requested;

  List<_ResolvedFile> get files => [
    for (final file in requested)
      if (file != null) file,
  ];

  /// Why a file was skipped that no download brings, null when none was.
  final GeoPipelineFailure? unprepared;

  /// Why the first skipped file was skipped, or null when none was.
  final GeoPipelineFailure? firstSkipped;
}

/// A whole release of a file the app carries: its size unpacked, and its bytes.
typedef _PackedFile = ({int bytes, Future<ByteData> Function() load});

/// What the worker isolate that merges a half is given of each file.
typedef _FileToMerge =
    ({String path, String namespace, String sha256, Set<String> held});

class _ResolvedFile {
  const _ResolvedFile({
    required this.url,
    this.sourceId,
    required this.path,
    required this.sha256,
    required this.tags,
    required this.held,
    this.waiting = const {},
    this.packed,
  });

  final String url;

  /// Null for the release the app carries.
  final int? sourceId;

  /// Where it lies, the name of the asset for the release the app carries.
  final String path;
  final String sha256;

  /// The lower-cased codes asked for.
  final Set<String> tags;

  /// The ones of them that the file has.
  final Set<String> held;

  /// The ones of them that the source lists and the file lacks.
  final Set<String> waiting;

  /// Null for a cut, which is read as it lies.
  final _PackedFile? packed;

  /// What its tags are called in the merged file ([geoNamespaceOf]).
  String get namespace => geoNamespaceOf(sha256);
}
