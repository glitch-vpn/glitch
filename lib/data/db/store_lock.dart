// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show Database, sqlite3;

/// SQLite coordinates connections within one Android process as well as
/// separate Windows processes. A Dart file lock on Android is process-wide.
/// The lock file stays empty and is never renamed or removed.
final class StoreLock extends QueryInterceptor {
  StoreLock._(this._lock);

  final Database _lock;

  factory StoreLock(File file, {bool exclusive = false}) {
    final lock = sqlite3.open('${file.path}.lock');
    try {
      if (exclusive) {
        lock.execute('BEGIN EXCLUSIVE');
      } else {
        lock.execute('BEGIN');
        lock.select('SELECT count(*) FROM sqlite_master');
      }
      return StoreLock._(lock);
    } catch (_) {
      lock.close();
      rethrow;
    }
  }

  void release() => _lock.close();

  @override
  Future<void> close(QueryExecutor inner) async {
    await inner.close();
    release();
  }
}
