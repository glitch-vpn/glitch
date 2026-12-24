// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'every_server_search.g.dart';

/// The text of the desktop's search across every server, whose results stand in
/// the place of the open provider's head and servers.
@riverpod
class EveryServerSearch extends _$EveryServerSearch {
  @override
  String build() => '';

  void search(String query) => state = query;
}
