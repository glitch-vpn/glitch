// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../data/repositories/repository_failure.dart';

/// Holds a picker's presses against the choice it has asked the store for,
/// which the selection it draws follows only once that is written: a press on
/// the same one again writes nothing, and a press back writes.
mixin AskedChoice<T, W extends ConsumerStatefulWidget> on ConsumerState<W> {
  T? _asked;
  int _writes = 0;

  /// Writes [choice] unless it is the one being written or, with none, [inForce].
  Future<void> ask(
    T choice, {
    required T inForce,
    required Future<Result<void, RepositoryFailure>> Function() write,
  }) async {
    if (choice == (_asked ?? inForce)) return;
    _asked = choice;
    final latest = ++_writes;
    final report = repositoryFailureReporter(context);
    final result = await write();
    if (latest == _writes) _asked = null;
    report(result);
  }
}
