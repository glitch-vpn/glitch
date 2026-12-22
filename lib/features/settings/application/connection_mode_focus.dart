// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connection_mode_focus.g.dart';

/// Counts the requests to put the keyboard on the chosen connection mode,
/// which takes the focus from the kill switch's row when that row leaves.
@Riverpod(keepAlive: true)
class ConnectionModeFocus extends _$ConnectionModeFocus {
  @override
  int build() => 0;

  void request() => state++;
}
