// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'repository_failure.dart';
import 'store_failure.dart';

/// One automatic start as the log reads it. [reason] is null when [connected].
class AutomaticStart {
  const AutomaticStart.connected({required this.at, required this.trigger})
    : connected = true,
      reason = null;

  const AutomaticStart.declined({
    required this.at,
    required this.trigger,
    required String this.reason,
  }) : connected = false;

  final DateTime at;
  final AutomaticStartTrigger trigger;
  final bool connected;
  final String? reason;

  String get message {
    if (connected) return 'connected by itself: ${trigger.phrase}';
    final why = reason;
    if (why == null || why.isEmpty) {
      return 'did not connect by itself (${trigger.phrase})';
    }
    return 'did not connect by itself (${trigger.phrase}): $why';
  }
}

/// The last [AutomaticStarts.kept] automatic starts. Both the interface and a
/// system start's own container read this, so a start with no screen still
/// lands in the log.
class AutomaticStartRepository {
  AutomaticStartRepository(this._db, {DateTime Function() clock = DateTime.now})
    : _clock = clock;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Oldest first, so a reader can merge them with the core's lines by time.
  Stream<List<AutomaticStart>> watch() =>
      (_db.select(_db.automaticStarts)..orderBy([
            (row) => OrderingTerm.asc(row.at),
            (row) => OrderingTerm.asc(row.id),
          ]))
          .watch()
          .map((rows) => [for (final row in rows) _start(row)])
          .reportingReadFailures();

  Future<Result<void, RepositoryFailure>> recordConnected(
    AutomaticStartTrigger trigger,
  ) => _record(trigger, connected: true, reason: null);

  Future<Result<void, RepositoryFailure>> recordDeclined(
    AutomaticStartTrigger trigger,
    String reason,
  ) => _record(trigger, connected: false, reason: reason);

  Future<Result<void, RepositoryFailure>> _record(
    AutomaticStartTrigger trigger, {
    required bool connected,
    required String? reason,
  }) => guardedWrite(() async {
    await _db.transaction(() async {
      await _db
          .into(_db.automaticStarts)
          .insert(
            AutomaticStartsCompanion.insert(
              at: _clock().toUtc().millisecondsSinceEpoch,
              trigger: trigger,
              connected: connected,
              reason: Value(reason),
            ),
          );
      await _db.customStatement(
        'DELETE FROM automatic_starts WHERE id NOT IN ('
        'SELECT id FROM automatic_starts ORDER BY id DESC LIMIT ?)',
        [AutomaticStarts.kept],
      );
    });
    return const Ok(null);
  });

  AutomaticStart _start(AutomaticStartRow row) {
    final at = DateTime.fromMillisecondsSinceEpoch(row.at, isUtc: true);
    if (row.connected) {
      return AutomaticStart.connected(at: at, trigger: row.trigger);
    }
    return AutomaticStart.declined(
      at: at,
      trigger: row.trigger,
      reason: row.reason ?? '',
    );
  }
}
