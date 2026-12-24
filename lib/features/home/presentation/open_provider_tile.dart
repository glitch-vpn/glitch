// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'open_provider_tile.g.dart';

/// The provider whose servers a Home with a list on its page shows (the
/// tablet's, Home with Play's): a provider's group key or Auto's id, null while
/// the page follows the choice in force. It lives
/// beside the page rather than in it, so a window that turns to the phone's
/// shell and back finds the tile still open.
@Riverpod(keepAlive: true)
class OpenProviderTile extends _$OpenProviderTile {
  @override
  Object? build() => null;

  void open(Object? id) => state = id;
}

/// The text of the desktop's search across every server, whose results stand in
/// the place of the open provider's head and servers.
@riverpod
class EveryServerSearch extends _$EveryServerSearch {
  @override
  String build() => '';

  void search(String query) => state = query;
}
