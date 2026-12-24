// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'chunked_sha256.dart';
import 'temp_suffix.dart';

/// The held `.dat` files named by their own SHA-256, so the same cut downloaded
/// for two providers lands on one blob. The digest is the address: a finished
/// scratch file is adopted under it, and a reader opens the file by it.
///
/// Only the interface writes and deletes here. A start from the tile, which can
/// run beside it, reads.
///
/// Lives in the app's cache. For an installed Windows copy this is LocalAppData,
/// which the LocalSystem service can reach and which does not roam.
class GeoBlobStore {
  GeoBlobStore(this._baseDirectory);

  final Future<Directory> Function() _baseDirectory;

  /// A refused cut stays out even if a press fetches the same bytes again.
  final Set<String> refusedDigests = {};

  Future<void> _lastTurn = Future.value();

  /// Names of the scratch files a download or a cut is filling right now, which
  /// a sweep leaves alone.
  final Set<String> _scratch = {};

  /// Runs [work] once the one before it is over. The bytes land before the row
  /// that names them, so whatever puts a blob in place holds a turn until its row
  /// is recorded, and whatever deletes one holds it from its reading of the rows
  /// to its last delete.
  Future<T> inTurn<T>(Future<T> Function() work) {
    final turn = _lastTurn.then((_) => work());
    _lastTurn = turn.then<void>((_) {}, onError: (Object _) {});
    return turn;
  }

  /// A new empty file in the blob folder for a stream to fill, a download or the
  /// cut of one. It is [adopt]ed once its digest is known and [discard]ed when
  /// the work fails; a sweep leaves it alone until then.
  Future<File> createScratch() async {
    final name = uniqueTempSuffix();
    final file = File(p.join((await _ensureBlobs()).path, '$name.tmp'));
    _scratch.add(name);
    try {
      await file.create();
    } on FileSystemException {
      _scratch.remove(name);
      rethrow;
    }
    return file;
  }

  /// Puts the finished [scratch] file in place as the blob named [digest], the
  /// digest of its content, over whatever lies there: that can be a damaged file
  /// nothing could delete. Called and followed by the record of its row in one
  /// turn ([inTurn]).
  Future<void> adopt(File scratch, String digest) async {
    final target = await fileFor(digest);
    try {
      await scratch.rename(target.path);
    } on FileSystemException {
      // A file another reader holds open cannot be replaced, and need not be
      // where it is whole.
      if (!await _hasLength(target, await scratch.length())) rethrow;
      await scratch.delete();
    } finally {
      _scratch.remove(_scratchName(scratch));
    }
  }

  Future<void> discard(File scratch) async {
    _scratch.remove(_scratchName(scratch));
    await _delete(scratch);
  }

  /// The blob named [digest] with the [bytes] recorded for it, null when it is
  /// gone or was cut short.
  Future<File?> whole(String digest, {required int? bytes}) async {
    final blob = await fileFor(digest);
    final stands =
        bytes == null ? await blob.exists() : await _hasLength(blob, bytes);
    return stands ? blob : null;
  }

  Future<bool> _hasLength(File file, int bytes) async {
    try {
      return await file.length() == bytes;
    } on PathNotFoundException {
      return false;
    }
  }

  /// The blob named [digest] where its content is what the name says: it can have
  /// been repaired since it was found damaged. A damaged one is deleted, in a
  /// turn ([inTurn]) with the row that names it.
  Future<File?> soundOrDropped(String digest) async {
    final path = (await fileFor(digest)).path;
    final sound = await Isolate.run(() {
      final blob = File(path);
      try {
        if (_digestOf(blob) == digest) return true;
        blob.deleteSync();
      } on FileSystemException {
        // Not there, or one that cannot be deleted and is replaced by the next
        // [adopt].
      }
      return false;
    });
    return sound ? File(path) : null;
  }

  static String _digestOf(File file) {
    final hasher = ChunkedSha256();
    final buffer = Uint8List(256 * 1024);
    final input = file.openSync();
    try {
      for (var read = -1; read != 0;) {
        read = input.readIntoSync(buffer);
        if (read > 0) hasher.add(Uint8List.sublistView(buffer, 0, read));
      }
    } finally {
      input.closeSync();
    }
    return hasher.close();
  }

  Future<void> _delete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Left for the next sweep.
    }
  }

  String _scratchName(File scratch) =>
      p.basename(scratch.path).split('.').first;

  Future<File> fileFor(String digest) async =>
      File(p.join((await _ensureBlobs()).path, '$digest.dat'));

  /// Drops every blob whose digest is not in [keep], and the scratch files a
  /// crash mid-write leaves behind, in a turn ([inTurn]) with the reading of the
  /// rows that [keep] comes from.
  ///
  /// Named by basename rather than by joining a caller's string into a path, so
  /// only this directory can be swept whatever the digests say. A file the OS
  /// holds is left for the next pass instead of aborting this one, and a
  /// directory cleared meanwhile has nothing left to sweep.
  Future<void> sweepExcept(Set<String> keep) async {
    final blobs = await _ensureBlobs();

    await for (final entry in listWhileThere(blobs)) {
      if (entry is! File) continue;

      // A scratch file belongs to the digest it was named after, so an in-flight
      // write keeps both its halves.
      final name = p.basename(entry.path);
      final digest = name.split('.').first;
      if (keep.contains(digest) || _scratch.contains(digest)) continue;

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

/// What [folder] holds, ending quietly where the system clears it meanwhile.
Stream<FileSystemEntity> listWhileThere(Directory folder) => folder
    .list()
    .handleError((_) {}, test: (error) => error is PathNotFoundException);
