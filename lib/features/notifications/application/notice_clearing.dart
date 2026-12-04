// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_clearing.g.dart';

/// The notices Clear all is hiding while its Undo is on offer. They leave the
/// list at once and are dismissed for good once [undoWindow] has passed, since
/// a dismissal is not taken back in the store.
@Riverpod(keepAlive: true)
class NoticeClearing extends _$NoticeClearing {
  static const undoWindow = Duration(seconds: 5);

  Timer? _timer;
  Future<void> Function()? _commit;

  @override
  Set<int> build() {
    ref.onDispose(() => _timer?.cancel());
    return const {};
  }

  /// Hides [ids]; [commit] dismisses them once the window ends. A second clear
  /// settles the first at once, so only one is ever pending.
  Future<void> hide(Set<int> ids, Future<void> Function() commit) async {
    await settle();
    _commit = commit;
    state = ids;
    _timer = Timer(undoWindow, settle);
  }

  /// Puts the hidden notices back.
  void undo() {
    _timer?.cancel();
    _commit = null;
    state = const {};
  }

  /// Dismisses what is pending now.
  Future<void> settle() async {
    _timer?.cancel();
    final commit = _commit;
    _commit = null;
    if (commit == null) return;
    await commit();
    state = const {};
  }
}
