// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:glitch/data/db/app_database.dart';

/// A store whose reads of the rule groups can be held once they have their
/// rows, so that a write lands between the rows and the reader, or refused while
/// [refuses] is set. The reads and the writes of the settings can be refused
/// too, and their writes held.
class HeldRuleReads extends QueryInterceptor {
  late final AppDatabase database = AppDatabase(
    NativeDatabase.memory().interceptWith(this),
  );

  bool refuses = false;
  bool refusesSettings = false;
  bool refusesSettingsWrites = false;

  /// Holds the next write of the settings until it completes.
  Completer<void>? settingsWriteGate;

  /// Holds the next read of the settings, once it has its rows, until it
  /// completes.
  Completer<void>? settingsReadGate;

  /// Runs once each read of the rule groups has its rows, before the reader has
  /// them.
  Future<void> Function()? onGroupsRead;

  Completer<void>? _gate;
  var _held = 0;

  /// How many reads wait for [release].
  int get held => _held;

  void hold() => _gate = Completer();

  void release() {
    _gate!.complete();
    _gate = null;
    _held = 0;
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final readsGroups =
        statement.contains('FROM "rule_groups"') && statement.contains('JOIN');
    if (refuses && readsGroups) throw StateError('no rule groups');
    if (refusesSettings && statement.contains('FROM "app_settings"')) {
      throw StateError('no settings');
    }
    final rows = await executor.runSelect(statement, args);
    if (statement.contains('FROM "app_settings"')) {
      final gate = settingsReadGate;
      settingsReadGate = null;
      await gate?.future;
    }
    if (readsGroups) await onGroupsRead?.call();
    final gate = _gate;
    if (gate != null && readsGroups) {
      _held++;
      await gate.future;
    }
    return rows;
  }

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (statement.contains('"app_settings"')) {
      if (refusesSettingsWrites) throw StateError('settings not written');
      final gate = settingsWriteGate;
      settingsWriteGate = null;
      await gate?.future;
    }
    return executor.runUpdate(statement, args);
  }
}
