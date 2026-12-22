// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DatabaseKeyUnavailable implements Exception {
  const DatabaseKeyUnavailable();

  @override
  String toString() => 'DatabaseKeyUnavailable';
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

class DatabaseKey {
  const DatabaseKey(this._storage);

  static const _storageKey = 'glitch_database_key';
  static const _keyBytes = 32;

  final FlutterSecureStorage _storage;

  /// Makes the key when there is neither one nor a [database] file yet. With a
  /// database there, a missing key is reported and nothing is written: Windows'
  /// storage answers null for a failed read too, and a new key would replace the
  /// only one that opens the file.
  Future<String> obtain({required File database}) async {
    final existing = await _storage.read(key: _storageKey);
    if (existing != null && existing.isNotEmpty) return existing;
    if (database.existsSync()) throw const DatabaseKeyUnavailable();

    final generated = _generate();
    await _storage.write(key: _storageKey, value: generated);
    return generated;
  }

  /// Base64 has no single quote, which keeps the key safe to inline into the
  /// `PRAGMA key` statement that sqlite3 accepts only as a literal.
  static String _generate() {
    final random = Random.secure();
    final bytes = List<int>.generate(_keyBytes, (_) => random.nextInt(256));
    return base64.encode(bytes);
  }
}
