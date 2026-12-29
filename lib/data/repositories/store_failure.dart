// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show CouldNotRollBackException;
import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart' show SqlError, SqliteException;

import '../../core/result.dart';
import '../db/database_key.dart';
import 'repository_failure.dart';

/// Why the local store could not be reached. The server list is fed by a stream
/// that fails for reasons outside any query — a keychain that never answers, a
/// database that will not open — and the exception behind it can carry a file
/// path or a fragment of what the app stores, so it never reaches the UI.
sealed class StoreFailure {
  const StoreFailure();
}

final class StoreKeyUnavailable extends StoreFailure {
  const StoreKeyUnavailable({
    this.reset,
    this.windowsPassword = false,
    this.canReturn = false,
  });

  final Future<bool> Function()? reset;
  final bool windowsPassword;
  final bool canReturn;
}

final class StoreUnreadable extends StoreFailure {
  const StoreUnreadable({this.reset});

  /// Deletes the store. Only for one SQLite calls damaged, whose servers may
  /// still be readable; after any other failure they are expected back.
  final Future<bool> Function()? reset;
}

final class StoreUnwritable extends StoreFailure {
  const StoreUnwritable();
}

/// The disk has no room for the write.
final class StoreFull extends StoreFailure {
  const StoreFull();
}

StoreFailure reportReadFailure(Object error, StackTrace stackTrace) =>
    _report(error, stackTrace, const StoreUnreadable());

StoreFailure reportWriteFailure(Object error, StackTrace stackTrace) => _report(
  error,
  stackTrace,
  _isDiskFull(error) ? const StoreFull() : const StoreUnwritable(),
);

/// SQLite rolls a transaction back itself when the disk is full, so drift's own
/// rollback then fails and wraps the error that caused it.
bool _isDiskFull(Object error) => switch (error) {
  SqliteException(:final resultCode) => resultCode == SqlError.SQLITE_FULL,
  CouldNotRollBackException(:final cause) => _isDiskFull(cause),
  _ => false,
};

/// Riverpod hands a stream error back as an `Object`, so the family the
/// repository streams raise is recovered here rather than at every reader.
StoreFailure storeFailureOf(Object error) => switch (error) {
  StoreFailure() => error,
  _ => const StoreUnreadable(),
};

/// The stream form of a query reports a failure by erroring, so a one-shot read
/// of the same rows raises the typed failure rather than returning it.
///
/// A failure reported deeper down keeps the label it was given: a write nested
/// inside a read is still a write, and only its own step knows that.
Future<T> guardedRead<T>(Future<T> Function() query) async {
  try {
    return await query();
  } on StoreFailure {
    rethrow;
  } on Object catch (error, stackTrace) {
    throw reportReadFailure(error, stackTrace);
  }
}

Future<Result<T, RepositoryFailure>> guardedWrite<T>(
  Future<Result<T, RepositoryFailure>> Function() change,
) async {
  try {
    return await change();
  } on StoreFailure catch (failure) {
    return Err(StoreUnavailable(failure));
  } on Object catch (error, stackTrace) {
    return Err(StoreUnavailable(reportWriteFailure(error, stackTrace)));
  }
}

extension ReadFailureReporting<T> on Stream<T> {
  /// Riverpod pauses and resumes this stream while a provider over it rebuilds,
  /// and drift reads again on a resume without rows. After a failed read a pause
  /// therefore stays here: passed on, each failure would start the next read at
  /// once, and the interface would never get a frame.
  Stream<T> reportingReadFailures() => Stream.multi((controller) {
    var failed = false;
    final reads = listen(
      (rows) {
        failed = false;
        controller.addSync(rows);
      },
      onError: (Object error, StackTrace stackTrace) {
        failed = true;
        controller.addErrorSync(
          reportReadFailure(error, stackTrace),
          stackTrace,
        );
      },
      onDone: controller.closeSync,
    );
    controller
      ..onPause = () {
        if (!failed) reads.pause();
      }
      ..onResume = () {
        if (reads.isPaused) reads.resume();
      }
      ..onCancel = reads.cancel;
  }, isBroadcast: isBroadcast);
}

StoreFailure _report(
  Object error,
  StackTrace stackTrace,
  StoreFailure refused,
) {
  debugPrint('local store unavailable: ${_describe(error)}\n$stackTrace');
  return switch (error) {
    DatabaseKeyLost(:final reset, :final windowsPassword, :final canReturn) =>
      StoreKeyUnavailable(
        reset: reset,
        windowsPassword: windowsPassword,
        canReturn: canReturn,
      ),
    DatabaseDamaged(:final reset) => StoreUnreadable(reset: reset),
    DatabaseKeyUnavailable() => const StoreKeyUnavailable(),
    _ => refused,
  };
}

/// A store error stringifies with the statement that raised it and the values
/// bound to it — for this database, the `PRAGMA key` literal and whole config
/// links. `debugPrint` is not stripped from a release build and lands in
/// logcat, so only the type, sqlite's own result code, why the key did not
/// come, the name of a refused schema step and sqlite's sentence naming a
/// missing column or table may go through it. That sentence comes from
/// sqlite's `message`, never from `toString()`, and only when the whole message
/// is one of those sentences around bare identifiers.
String _describe(Object error) => switch (error) {
  SqliteException(:final extendedResultCode, :final message) =>
    'SqliteException($extendedResultCode${_missingSchemaObject(message)})',
  DatabaseKeyUnavailable() ||
  DatabaseKeyRejected() ||
  DatabaseDamaged() ||
  DatabaseStepFailed() => '$error',
  _ => '${error.runtimeType}',
};

const _identifier = '[A-Za-z_][A-Za-z0-9_.]*';

final _missingSchemaObjectMessage = RegExp(
  '^(?:no such (?:column|table): $_identifier'
  '|table $_identifier has no column named $_identifier)\$',
);

String _missingSchemaObject(String message) =>
    _missingSchemaObjectMessage.hasMatch(message) ? ': $message' : '';
