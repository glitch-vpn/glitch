// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../data/repositories/repository_failure.dart';

/// Holds a picker's presses against the choice it has asked the store for,
/// which the selection it draws follows only some time after the write: a press
/// on the same one again writes nothing, and a press back writes. The row calls
/// [shown] with the selection it draws.
mixin AskedChoice<T, W extends ConsumerStatefulWidget> on ConsumerState<W> {
  /// The last one asked for, while a write is out.
  T? _asked;
  int _writing = 0;

  /// The last one written that the page does not draw yet, and what it drew
  /// when that was asked for.
  T? _written;
  T? _drawn;

  /// Forgets the written choice once the page has moved: to it, or to another.
  void shown(T inForce) {
    if (_writing == 0 && (inForce == _written || inForce != _drawn)) {
      _written = null;
    }
  }

  /// Writes [choice] unless it is the one in force: the one being written, the
  /// one written last, or with neither, [inForce].
  Future<void> ask(
    T choice, {
    required T inForce,
    required Future<Result<void, RepositoryFailure>> Function() write,
  }) async {
    if (choice == (_writing > 0 ? _asked : _written ?? inForce)) return;
    _asked = choice;
    _drawn = inForce;
    _writing++;
    final report = repositoryFailureReporter(context);
    final result = await write();
    _writing--;
    if (result is Ok) _written = choice;
    report(result);
  }
}
