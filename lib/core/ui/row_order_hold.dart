// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';

/// What keeps a list of servers in the order it is drawn in while somebody is
/// at a row: a finger down on it, a list that still scrolls, an open menu of a
/// row or its name being edited. A new order waits until nothing does.
class RowOrderHold extends ChangeNotifier {
  RowOrderHold._();

  static final instance = RowOrderHold._();

  final _holders = <Object>{};

  bool get isHeld => _holders.isNotEmpty;

  void hold(Object holder) => _holders.add(holder);

  /// May be called while the tree is being taken down: who listens waits for
  /// the frame's end before building.
  void release(Object holder) {
    if (_holders.remove(holder) && _holders.isEmpty) notifyListeners();
  }
}
