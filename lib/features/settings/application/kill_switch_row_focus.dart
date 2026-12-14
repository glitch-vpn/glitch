// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'kill_switch_row_focus.g.dart';

/// A request to put the keyboard on the kill switch's row. Zero is none; the
/// row that takes it sets it back to zero, so a later visit to Settings does
/// not land there again.
@Riverpod(keepAlive: true)
class KillSwitchRowFocus extends _$KillSwitchRowFocus {
  @override
  int build() => 0;

  void request() => state++;

  void clear() => state = 0;
}
