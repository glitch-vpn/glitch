// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tablet_open_tile.g.dart';

/// The shelf tile whose servers the tablet's Home lists: a provider's group key
/// or Auto's id, null while the page follows the choice in force. It lives
/// beside the page rather than in it, so a window that turns to the phone's
/// shell and back finds the tile still open.
@Riverpod(keepAlive: true)
class TabletOpenTile extends _$TabletOpenTile {
  @override
  Object? build() => null;

  void open(Object? id) => state = id;
}
