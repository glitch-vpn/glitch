// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'key_protection.dart';

class DatabaseKeyUnavailable implements Exception {
  const DatabaseKeyUnavailable([this.reason]);

  /// An error code or the name of an exception's type, safe to log.
  final String? reason;

  @override
  String toString() =>
      reason == null
          ? 'DatabaseKeyUnavailable'
          : 'DatabaseKeyUnavailable($reason)';
}

class DatabaseCipherMissing implements Exception {
  const DatabaseCipherMissing();

  @override
  String toString() => 'DatabaseCipherMissing';
}

/// Replaces whatever sqlite raised while applying the key. A `SqliteException`
/// stringifies with the statement that caused it, and that statement is the one
/// place the key exists in cleartext — so it must not travel.
class DatabaseKeyRejected implements Exception {
  const DatabaseKeyRejected(this.resultCode);

  final int resultCode;

  @override
  String toString() => 'DatabaseKeyRejected($resultCode)';
}

/// Names the step of the open that sqlite refused, since a `SqliteException`
/// carries its statement and may not be logged: a schema step and the pragma
/// after it fail with the same generic result code, and only the step tells
/// them apart.
class DatabaseStepFailed implements Exception {
  const DatabaseStepFailed(this.step, this.resultCode);

  final String step;
  final int resultCode;

  @override
  String toString() => 'DatabaseStepFailed($step, $resultCode)';
}

/// The key of an installed copy's database: sealed by the system in the folder
/// `database_key` beside it. It is written once and never replaced, and a read
/// that fails changes nothing, since that key is the only one that opens the
/// database. Several engines of one Android process can ask at the same time.
class DatabaseKey {
  const DatabaseKey(this._protection);

  static const _keyBytes = 32;

  final KeyProtection _protection;

  /// Makes the key only when no key and no [database] exist. Everything that
  /// goes wrong is a [DatabaseKeyUnavailable], and the next call tries again.
  Future<String> obtain({required File database}) async {
    final directory = database.parent;
    final keyFile = File(p.join(directory.path, 'database_key', 'sealed'));
    try {
      if (await _sealedKey(keyFile, directory) case final key?) return key;

      // Another engine may have written the key and made the database since the
      // first look. The key comes before the database.
      final databaseExists = await _exists(database);
      if (await _sealedKey(keyFile, directory) case final key?) return key;
      if (databaseExists) throw const DatabaseKeyUnavailable('missing');
      return await _store(_generate(), database, keyFile);
    } on DatabaseKeyUnavailable {
      rethrow;
    } on Object catch (error) {
      throw DatabaseKeyUnavailable(_reasonOf(error));
    }
  }

  Future<String?> _sealedKey(File keyFile, Directory directory) async {
    final sealed = await _readUnlessAbsent(keyFile, within: directory);
    return sealed == null ? null : await _open(sealed);
  }

  /// Returns the key [keyFile] holds afterwards, which is another one when
  /// another attempt wrote it first. Writes nothing once [database] is there.
  Future<String> _store(String key, File database, File keyFile) async {
    final directory = database.parent;
    final sealed = await _protection.seal(utf8.encode(key));
    if (await _open(sealed) != key) {
      throw const KeyProtectionFailure('read back');
    }
    // Sealing takes time, and a database that came during it has its own key.
    if (await _exists(database)) {
      return await _sealedKey(keyFile, directory) ??
          (throw const DatabaseKeyUnavailable('missing'));
    }
    if (await _publish(sealed, keyFile, directory)) return key;
    return _open(await keyFile.readAsBytes());
  }

  /// False when [keyFile] is already there. The folder is renamed rather than
  /// the file, since no system renames a folder over one that is not empty.
  static Future<bool> _publish(
    Uint8List sealed,
    File keyFile,
    Directory directory,
  ) async {
    final folder = keyFile.parent;
    final part = await directory.createTemp('database_key.part');
    try {
      final partFile = await File(
        p.join(part.path, p.basename(keyFile.path)),
      ).writeAsBytes(sealed, flush: true);
      if (!listEquals(await partFile.readAsBytes(), sealed)) {
        throw const KeyProtectionFailure('read back');
      }
      for (var attempt = 1; ; attempt++) {
        try {
          await part.rename(folder.path);
          return true;
        } on FileSystemException {
          if (await _readUnlessAbsent(keyFile, within: directory) != null) {
            return false;
          }
          // On Windows a virus scanner still reading the file blocks it.
          if (attempt == 20) rethrow;
          await _removeIfEmpty(folder);
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }
    } finally {
      try {
        await part.delete(recursive: true);
      } on FileSystemException {
        // Renamed.
      }
    }
  }

  /// Windows renames no folder over an empty one either, and a sync client can
  /// leave one. The system refuses to delete a folder that holds anything.
  static Future<void> _removeIfEmpty(Directory folder) async {
    try {
      await folder.delete();
    } on FileSystemException {
      // Not there, or not empty.
    }
  }

  Future<String> _open(Uint8List sealed) async {
    final key = utf8.decode(await _protection.open(sealed));
    _requireKey(key);
    return key;
  }

  /// Null only when the system says that [file] is not there: any other error is
  /// thrown, so a file that cannot be read is never taken for a missing one.
  static Future<Uint8List?> _readUnlessAbsent(
    File file, {
    required Directory within,
  }) async {
    try {
      return await file.readAsBytes();
    } on PathNotFoundException catch (error) {
      if (await _isAbsence(error, within: within)) return null;
      rethrow;
    }
  }

  static Future<bool> _exists(File file) async {
    try {
      await (await file.open()).close();
      return true;
    } on PathNotFoundException catch (error) {
      if (await _isAbsence(error, within: file.parent)) return false;
      rethrow;
    }
  }

  /// On Windows a [PathNotFoundException] also stands for a network path that
  /// does not answer and a name too long, and "path not found" for a missing
  /// drive. So the code has to name the file or its folder, and [within], the
  /// app's data folder, has to be there.
  static Future<bool> _isAbsence(
    PathNotFoundException error, {
    required Directory within,
  }) async {
    const fileNotFound = 2;
    const windowsPathNotFound = 3;
    final code = error.osError?.errorCode;
    return (code == fileNotFound ||
            Platform.isWindows && code == windowsPathNotFound) &&
        await within.exists();
  }

  /// Never the error's own text, which can quote what was being read.
  static String _reasonOf(Object error) => switch (error) {
    KeyProtectionFailure(:final code) => code,
    PlatformException(:final code) => code,
    FileSystemException(:final osError?) => 'file ${osError.errorCode}',
    _ => '${error.runtimeType}',
  };

  /// Base64 has no single quote, which keeps the key safe to inline into the
  /// `PRAGMA key` statement that sqlite3 accepts only as a literal.
  static void _requireKey(String key) {
    if (!_base64Key.hasMatch(key)) throw const KeyProtectionFailure('no key');
  }

  static final _base64Key = RegExp(r'^[A-Za-z0-9+/]+=*$');

  static String _generate() {
    final random = Random.secure();
    final bytes = List<int>.generate(_keyBytes, (_) => random.nextInt(256));
    return base64.encode(bytes);
  }
}
