// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:glitch/data/db/app_database.dart';

/// A store whose writes can be held on their way, so that a screen closes before
/// one lands, or refused.
class HeldWrites extends QueryInterceptor {
  late final AppDatabase database = AppDatabase(
    NativeDatabase.memory().interceptWith(this),
  );

  Completer<void>? _gate;
  int? _taken;

  void hold() => _gate = Completer();

  void release() {
    _gate!.complete();
    _gate = null;
  }

  /// Takes [count] more statements that write and refuses the rest.
  void refuseAfter(int count) => _taken = count;

  Future<T> _write<T>(Future<T> Function() run) async {
    await _gate?.future;
    if (_taken case final left?) {
      if (left == 0) throw StateError('the store takes no write');
      _taken = left - 1;
    }
    return run();
  }

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _write(() => executor.runInsert(statement, args));

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _write(() => executor.runUpdate(statement, args));

  @override
  Future<int> runDelete(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _write(() => executor.runDelete(statement, args));
}
