import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../db/database_key.dart';

/// Why the local store could not be reached. The server list is fed by a stream
/// that fails for reasons outside any query — a keychain that never answers, a
/// database that will not open — and the exception behind it can carry a file
/// path or a fragment of what the app stores, so it never reaches the UI.
sealed class StoreFailure {
  const StoreFailure();
}

final class StoreKeyUnavailable extends StoreFailure {
  const StoreKeyUnavailable();
}

final class StoreUnreadable extends StoreFailure {
  const StoreUnreadable();
}

final class StoreUnwritable extends StoreFailure {
  const StoreUnwritable();
}

StoreFailure reportReadFailure(Object error, StackTrace stackTrace) =>
    _report(error, stackTrace, const StoreUnreadable());

StoreFailure reportWriteFailure(Object error, StackTrace stackTrace) =>
    _report(error, stackTrace, const StoreUnwritable());

/// Riverpod hands a stream error back as an `Object`, so the family the
/// repository streams raise is recovered here rather than at every reader.
StoreFailure storeFailureOf(Object error) => switch (error) {
  StoreFailure() => error,
  _ => const StoreUnreadable(),
};

StoreFailure _report(
  Object error,
  StackTrace stackTrace,
  StoreFailure refused,
) {
  debugPrint('local store unavailable: ${_describe(error)}\n$stackTrace');
  return error is DatabaseKeyUnavailable
      ? const StoreKeyUnavailable()
      : refused;
}

/// A store error stringifies with the statement that raised it and the values
/// bound to it — for this database, the `PRAGMA key` literal and whole config
/// links. `debugPrint` is not stripped from a release build and lands in
/// logcat, so only the type and sqlite's own result code may go through it.
String _describe(Object error) => switch (error) {
  SqliteException(:final extendedResultCode) =>
    'SqliteException($extendedResultCode)',
  DatabaseKeyRejected() => '$error',
  _ => '${error.runtimeType}',
};
