// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';

/// The newest [capacity] items, oldest first. Adding past the cap drops the
/// oldest without sliding the rest along; [toList] is the copy a reader takes.
class RecordRing<T> {
  RecordRing(this.capacity)
    : assert(capacity > 0),
      _slots = List<T?>.filled(capacity, null);

  final int capacity;
  final List<T?> _slots;
  var _start = 0;
  var _length = 0;

  int get length => _length;

  bool get isEmpty => _length == 0;

  /// A cleared ring drops the entries, so length alone cannot show one still held.
  @visibleForTesting
  bool get retainsEntries => _slots.any((entry) => entry != null);

  void add(T item) {
    if (_length < capacity) {
      _slots[(_start + _length) % capacity] = item;
      _length++;
      return;
    }
    _slots[_start] = item;
    _start = (_start + 1) % capacity;
  }

  void clear() {
    _slots.fillRange(0, capacity, null);
    _start = 0;
    _length = 0;
  }

  List<T> toList() => [
    for (var index = 0; index < _length; index++)
      _slots[(_start + index) % capacity] as T,
  ];
}
