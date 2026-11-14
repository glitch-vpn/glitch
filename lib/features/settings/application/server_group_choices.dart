// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';

part 'server_group_choices.g.dart';

/// A group of servers a routing group of the user's own can be applied to: the
/// user's own servers or one provider.
class ServerGroupChoice {
  const ServerGroupChoice(this.provider);

  final ConfigProvider provider;

  int get providerId => provider.id;

  /// The user's own servers, which the app names unless the user renamed them.
  bool get isOwn => provider.kind == ProviderKind.manual;
}

/// Every server group, the user's own servers first and then the providers in
/// their order; empty while the stored groups load.
@riverpod
List<ServerGroupChoice> serverGroupChoices(Ref ref) {
  final groups = ref.watch(configGroupsProvider).value ?? const [];
  final choices = [
    for (final group in groups) ServerGroupChoice(group.provider),
  ];
  return [
    ...choices.where((choice) => choice.isOwn),
    ...choices.where((choice) => !choice.isOwn),
  ];
}
