// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selected_routing_group.g.dart';

/// The group whose content the Routing page shows beside the list; null until
/// the user picks one, which reads as the default group.
@riverpod
class SelectedRoutingGroup extends _$SelectedRoutingGroup {
  @override
  int? build() => null;

  void select(int groupId) => state = groupId;
}
