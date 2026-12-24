// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'temp_suffix.dart';

/// The held `.dat` files named by their own SHA-256, so the same cut downloaded
/// for two providers lands on one blob. The digest is the address: a finished
/// scratch file is adopted under it and reading takes it, and adopting content
/// already there is a no-op.
///
/// Lives in the app's cache. For an installed Windows copy this is LocalAppData,
/// which the LocalSystem service can reach and which does not roam.
class GeoBlobStore {
  GeoBlobStore(this._baseDirectory);

  final Future<Directory> Function() _baseDirectory;

  /// Digests adopted and not yet released, each with how many holders it has.
  /// The bytes land before the row that names them, so a sweep that ran in
  /// between would delete a file its owner is about to record.
  final Map<String, int> _holding = {};

  /// Names of the scratch files a download or a cut is filling right now, which
  /// a sweep leaves alone.
  final Set<String> _scratch = {};

  /// A new empty file in the blob folder for a stream to fill, a download or the
  /// cut of one. It is [adopt]ed once its digest is known and [discard]ed when
  /// the work fails; a sweep leaves it alone until then.
  Future<File> createScratch() async {
    final name = uniqueTempSuffix();
    final file = File(p.join((await _ensureBlobs()).path, '$name.tmp'));
    _scratch.add(name);
    await file.create();
    return file;
  }

  /// Puts the finished [scratch] file in place as the blob named [digest], the
  /// digest of its content. A blob already there has the same content, so the
  /// scratch file is dropped instead. The blob is spared by [sweepExcept] until
  /// [release] is called for it, which the caller does once the row naming it is
  /// recorded or the attempt is given up.
  Future<void> adopt(File scratch, String digest) async {
    final target = await fileFor(digest);
    _holding[digest] = (_holding[digest] ?? 0) + 1;
    try {
      if (await target.exists()) {
        await scratch.delete();
        return;
      }
      try {
        await scratch.rename(target.path);
      } on FileSystemException {
        // A racing writer won the name; its content is this content.
        if (await target.exists()) {
          await scratch.delete();
        } else {
          rethrow;
        }
      }
    } catch (_) {
      release(digest);
      rethrow;
    } finally {
      _scratch.remove(_scratchName(scratch));
    }
  }

  /// Ends the protection [adopt] gave the blob named [digest].
  void release(String digest) {
    final remaining = (_holding[digest] ?? 0) - 1;
    if (remaining > 0) {
      _holding[digest] = remaining;
    } else {
      _holding.remove(digest);
    }
  }

  Future<void> discard(File scratch) async {
    _scratch.remove(_scratchName(scratch));
    await _delete(scratch);
  }

  /// Deletes the blob named [digest], whose bytes are not what the name says.
  /// Left in place, it would be taken for the next download of that content.
  Future<void> dropDamaged(String digest) async =>
      _delete(await fileFor(digest));

  Future<void> _delete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Left for the next sweep.
    }
  }

  String _scratchName(File scratch) =>
      p.basename(scratch.path).split('.').first;

  Future<Uint8List?> read(String digest) async {
    final file = File(p.join((await _ensureBlobs()).path, '$digest.dat'));
    return await file.exists() ? await file.readAsBytes() : null;
  }

  Future<File> fileFor(String digest) async =>
      File(p.join((await _ensureBlobs()).path, '$digest.dat'));

  /// Drops every stored blob whose digest is not in [keep], and the scratch files
  /// a crash mid-write leaves behind.
  ///
  /// Named by basename rather than by joining a caller's string into a path, so
  /// only this directory can be swept whatever the digests say. A file the OS
  /// holds is left for the next pass instead of aborting this one.
  Future<void> sweepExcept(Set<String> keep) async {
    final blobs = await _ensureBlobs();
    final spared = {...keep, ..._holding.keys};

    await for (final entry in blobs.list()) {
      if (entry is! File) continue;

      // A scratch file belongs to the digest it was named after, so an in-flight
      // write keeps both its halves.
      final name = p.basename(entry.path);
      final digest = name.split('.').first;
      if (spared.contains(digest) || _scratch.contains(digest)) continue;

      try {
        await entry.delete();
      } on FileSystemException {
        continue;
      }
    }
  }

  /// Made again each time, since the system can clear the cache while the app
  /// runs.
  Future<Directory> _ensureBlobs() async {
    final base = await _baseDirectory();
    final dir = Directory(p.join(base.path, 'geo', 'blobs'));
    return dir.create(recursive: true);
  }
}
