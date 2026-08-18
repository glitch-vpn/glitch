// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'temp_suffix.dart';

/// Raw `.dat` bytes named by their own SHA-256, so the same file downloaded for
/// two providers lands on one blob. The digest is the address: writing returns
/// it and reading takes it, and a second write of the same content is a no-op.
///
/// Lives under [getApplicationCacheDirectory] on the app — LocalAppData on
/// Windows, which the LocalSystem service can reach and which does not roam.
/// The directory resolver is injected so the store carries no plugin channel of
/// its own and a test can point it at a scratch directory.
class GeoBlobStore {
  GeoBlobStore(this._baseDirectory);

  final Future<Directory> Function() _baseDirectory;

  Directory? _blobs;

  /// Digests being written right now. The bytes land before the row that names
  /// them, so a sweep that ran in between would delete a file its owner is about
  /// to record — and [write] would report success for a blob that is gone.
  final Set<String> _writing = {};

  /// Stores [bytes] and returns their digest. A blob whose content is already
  /// present is not rewritten, so two providers naming one file cost one write.
  Future<String> write(Uint8List bytes) async {
    final digest = sha256.convert(bytes).toString();
    final blobs = await _ensureBlobs();
    final target = File(p.join(blobs.path, '$digest.dat'));
    if (await target.exists()) return digest;

    _writing.add(digest);
    try {
      // Written under a scratch name and renamed into place, so a crash
      // mid-write never leaves a truncated blob standing under a digest it does
      // not hash to.
      final temp = File('${target.path}.${uniqueTempSuffix()}.tmp');
      await temp.writeAsBytes(bytes, flush: true);
      try {
        await temp.rename(target.path);
      } on FileSystemException {
        // A racing writer won the name; its content is this content.
        if (await temp.exists()) await temp.delete();
      }
      return digest;
    } finally {
      _writing.remove(digest);
    }
  }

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
    final spared = {...keep, ..._writing};

    await for (final entry in blobs.list()) {
      if (entry is! File) continue;

      // A scratch file belongs to the digest it was named after, so an in-flight
      // write keeps both its halves.
      final name = p.basename(entry.path);
      final digest = name.split('.').first;
      if (spared.contains(digest)) continue;

      try {
        await entry.delete();
      } on FileSystemException {
        continue;
      }
    }
  }

  Future<Directory> _ensureBlobs() async {
    final existing = _blobs;
    if (existing != null) return existing;
    final base = await _baseDirectory();
    final dir = Directory(p.join(base.path, 'geo', 'blobs'));
    await dir.create(recursive: true);
    return _blobs = dir;
  }
}
