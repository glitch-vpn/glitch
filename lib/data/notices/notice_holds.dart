// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

/// The providers whose notices wait for an update the person asked for to end,
/// so that one press is told once, however many of them it refused.
class NoticeHolds {
  final _held = <Set<int>>[];
  final _released = StreamController<void>.broadcast();

  Stream<void> get released => _released.stream;

  bool holds(int? providerId) =>
      _held.any((providerIds) => providerIds.contains(providerId));

  Future<T> during<T>(Set<int> providerIds, Future<T> Function() update) async {
    final held = {...providerIds};
    _held.add(held);
    try {
      return await update();
    } finally {
      _held.remove(held);
      if (!_released.isClosed) _released.add(null);
    }
  }

  void dispose() => unawaited(_released.close());
}
