// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/result.dart';
import '../db/app_database.dart';
import '../net/background_download_gate.dart';
import '../net/update_routes.dart' show UserOwner;
import '../repositories/geo_repository.dart';
import '../repositories/repository_failure.dart';
import '../repositories/rule_repository.dart';
import '../repositories/store_failure.dart';
import 'disk_full.dart';
import 'geo_defaults.dart';
import 'geo_downloads.dart';
import 'geo_packing.dart';
import 'geo_pipeline.dart';
import 'geo_reduction.dart';
import 'geo_refresh_failure.dart';
import 'geo_transport.dart';
import 'geo_wanted_tags.dart';
import 'renewed_geo_file.dart';
import 'temp_suffix.dart';

/// How long nobody but a person looks for a newer release again after a look that
/// did not come to its end, over a new start of the app too.
const geoRenewalRetryInterval = Duration(days: 1);

/// Fetches newer releases of the files the app carries, each whole, and keeps the
/// last one of each beside the database. A connect chooses between it and the
/// carried one ([renewedServes]).
///
/// Only the interface runs it, so these files have one writer. When the next look
/// is due is written down before the first request. A look nobody asked for is
/// quiet: neither its coming nor its failure is told.
class BuiltInGeoRenewal {
  BuiltInGeoRenewal({
    required GeoTransport transport,
    required GeoRepository repository,
    required RuleRepository rules,
    required GeoDownloads downloads,
    required Future<Directory> Function() supportDirectory,
    required DateTime Function() nowUtc,
    BackgroundDownloadGate? backgroundAllowed,
    bool Function()? windowsAutomaticTrafficAllowed,
  }) : _transport = transport,
       _repository = repository,
       _rules = rules,
       _downloads = downloads,
       _supportDirectory = supportDirectory,
       _nowUtc = nowUtc,
       _backgroundAllowed = backgroundAllowed,
       _windowsAutomaticTrafficAllowed = windowsAutomaticTrafficAllowed;

  final GeoTransport _transport;
  final GeoRepository _repository;
  final RuleRepository _rules;
  final GeoDownloads _downloads;
  final Future<Directory> Function() _supportDirectory;
  final DateTime Function() _nowUtc;
  final BackgroundDownloadGate? _backgroundAllowed;
  final bool Function()? _windowsAutomaticTrafficAllowed;

  final Map<BuiltInGeoFile, _Look> _underWay = {};

  /// What a look that was cut off left behind goes before the first one.
  late final Future<void> _swept = _sweepAll();

  /// Looks for a newer release of each file that a rule reads and whose time has
  /// come.
  Future<void> renewDue() async {
    for (final file in builtInGeoFiles) {
      try {
        await _swept;
        if (await _allowed(asked: false) && await _isDue(file)) {
          await (_underWay[file] ?? _begin(file, asked: false)).over;
        }
      } on Object {
        // Nobody waits for the answer, and the next tick asks again.
      }
    }
  }

  /// Looks for a newer release of [file] at once, whenever the last look was. One
  /// under way is shown from now on.
  Future<void> refresh(BuiltInGeoFile file) {
    final look = _underWay[file] ?? _begin(file, asked: true);
    if (!look.asked) {
      look.asked = true;
      _downloads.progress(file.url, const GeoTransfer(received: 0));
    }
    return look.over;
  }

  _Look _begin(BuiltInGeoFile file, {required bool asked}) {
    final look = _underWay[file] = _Look(asked: asked);
    look.over = _run(file, look);
    return look;
  }

  Future<void> _run(BuiltInGeoFile file, _Look look) async {
    if (look.asked) {
      _downloads.progress(file.url, const GeoTransfer(received: 0));
    }
    GeoRefreshFailure? failure;
    try {
      await _swept;
      failure = await _renew(file, look);
    } on StoreFailure catch (cause) {
      failure = _notStored(StoreUnavailable(cause));
    } on FileSystemException catch (cause) {
      failure =
          isDiskFull(cause)
              ? const GeoRefreshPipelineFailed(
                GeoFileNotPrepared(GeoPreparationFault.storage),
              )
              : _notStored(const StoreUnavailable(StoreUnwritable()));
    } finally {
      _underWay.remove(file);
    }
    if (failure == null || look.asked) {
      _downloads.finish(file.url, failure: failure);
    }
  }

  static GeoRefreshFailure _notStored(RepositoryFailure failure) =>
      GeoRefreshPipelineFailed(GeoSourceUnavailable(failure));

  Future<bool> _allowed({required bool asked}) async =>
      (asked || (await _backgroundAllowed?.call() ?? true)) &&
      (_windowsAutomaticTrafficAllowed?.call() ?? true);

  /// A time further ahead than any look sets was written by a clock that was
  /// wrong.
  Future<bool> _isDue(BuiltInGeoFile file) async {
    if ((await _askedOf(file)).isEmpty) return false;
    final next = (await _repository.sourceByUrl(file.url))?.nextTryAt;
    if (next == null) return true;
    final now = _nowUtc();
    return !next.isAfter(now) || next.isAfter(now.add(file.renewEvery));
  }

  /// The categories the rules that are on read from [file].
  Future<Set<String>> _askedOf(BuiltInGeoFile file) async =>
      geoTagsWantedByUrl(await _rules.loadGroups())[file.url] ?? const {};

  Future<GeoRefreshFailure?> _renew(BuiltInGeoFile file, _Look look) async {
    // The last rule on the file can go while a look is on its way.
    Future<bool> permission() async =>
        (look.asked || (await _askedOf(file)).isNotEmpty) &&
        await _allowed(asked: look.asked);

    final GeoSource source;
    switch (await _repository.claimRenewal(
      file,
      nextTryAt: _nowUtc().add(geoRenewalRetryInterval),
    )) {
      case Err(:final failure):
        return _notStored(failure);
      case Ok(:final value):
        source = value;
    }

    GeoHttpFailed? digestFailure;
    final published = await _transport.fetchDigest(
      file.publishedDigest,
      onFailure: (failure) => digestFailure = failure,
      owner: const UserOwner(),
      permission: permission,
    );
    if (published == null) {
      _transport.broughtNoFile(file.publishedDigest);
      return GeoRefreshUnreachable(chosenRoute: digestFailure?.chosenRoute);
    }
    final support = await _supportDirectory();
    final isFetched =
        published == source.sha256 &&
        await renewedGeoFile(support, file, published).exists();
    if (isFetched || published == file.sha256) {
      final now = _nowUtc();
      final settled = await _repository.settleRenewal(
        source.id,
        nextTryAt: now.add(file.renewEvery),
        confirmedAt: isFetched ? now : null,
      );
      return switch (settled) {
        Ok() => null,
        Err(:final failure) => _notStored(failure),
      };
    }

    final folder = await renewedGeoFolder(support).create(recursive: true);
    final scratch = File(p.join(folder.path, _scratchName(file)));
    try {
      final url = Uri.parse(file.url);
      final result = await _transport.fetch(
        url,
        owner: const UserOwner(),
        destination: scratch,
        permission: permission,
        onProgress: (received, total) {
          if (!look.asked) return;
          _downloads.progress(
            file.url,
            GeoTransfer(received: received, total: total < 0 ? null : total),
          );
        },
      );
      switch (result) {
        case GeoHttpTooLarge():
          return const GeoRefreshTooLarge();
        case GeoHttpDownloaded(:final sha256, :final bytes)
            when sha256 == published:
          return await _keep(file, source.id, scratch, sha256, bytes);
        case GeoHttpDownloaded():
          _transport.broughtNoFile(url);
          return GeoRefreshPipelineFailed(GeoDatUnparseable(source.id));
        case GeoHttpBody() || GeoHttpNotModified() || GeoHttpFailed():
          _transport.broughtNoFile(url);
          return GeoRefreshUnreachable(
            chosenRoute: result is GeoHttpFailed ? result.chosenRoute : null,
          );
      }
    } finally {
      await _delete(scratch);
    }
  }

  /// Puts the release in [unpacked] in the place of the one fetched before. The
  /// file lands before the row that names it.
  Future<GeoRefreshFailure?> _keep(
    BuiltInGeoFile file,
    int sourceId,
    File unpacked,
    String sha256,
    int bytes,
  ) async {
    final List<GeoTagSpec> tags;
    try {
      tags = await listGeoFile(unpacked, file.kind);
    } on GeoDatFailure {
      _transport.broughtNoFile(Uri.parse(file.url));
      return GeoRefreshPipelineFailed(GeoDatUnparseable(sourceId));
    }

    final support = await _supportDirectory();
    final packed = File(
      p.join(renewedGeoFolder(support).path, _scratchName(file)),
    );
    try {
      await packGeoFile(unpacked, packed);
      await packed.rename(renewedGeoFile(support, file, sha256).path);
    } finally {
      await _delete(packed);
    }

    final now = _nowUtc();
    final recorded = await _repository.recordRenewal(
      sourceId,
      file,
      sha256: sha256,
      bytes: bytes,
      at: now,
      nextTryAt: now.add(file.renewEvery),
      tags: tags,
      asked: () => _askedOf(file),
    );
    await _sweep(file);
    return switch (recorded) {
      // A release that lacks a category a rule reads is as one that is not there.
      Ok() => null,
      Err(:final failure) => _notStored(failure),
    };
  }

  String _scratchName(BuiltInGeoFile file) =>
      '${renewedGeoFilePrefix(file)}${uniqueTempSuffix()}.tmp';

  Future<void> _sweepAll() async {
    for (final file in builtInGeoFiles) {
      await _sweep(file);
    }
  }

  /// Deletes every file of [file]'s kind but the one its row names.
  Future<void> _sweep(BuiltInGeoFile file) async {
    try {
      final support = await _supportDirectory();
      final folder = renewedGeoFolder(support);
      if (!await folder.exists()) return;
      final digest = (await _repository.sourceByUrl(file.url))?.sha256;
      final kept =
          digest == null ? null : renewedGeoFile(support, file, digest).path;
      await for (final entry in folder.list()) {
        if (entry is File &&
            p.basename(entry.path).startsWith(renewedGeoFilePrefix(file)) &&
            (kept == null || !p.equals(entry.path, kept))) {
          await _delete(entry);
        }
      }
    } on StoreFailure {
      // Which one to keep is not known.
    } on FileSystemException {
      // The next look sweeps again.
    }
  }

  static Future<void> _delete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Left for the next sweep.
    }
  }
}

/// One look for a newer release. [asked] says that a person waits for it.
class _Look {
  _Look({required this.asked});

  bool asked;
  late final Future<void> over;
}
