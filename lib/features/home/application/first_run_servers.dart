// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';

part 'first_run_servers.g.dart';

/// Whether the first run is open with no server in yet, so that the adding
/// screens' way back leads to it and not to Home (K44).
@riverpod
bool firstRunAwaitsServer(Ref ref) =>
    ref.watch(firstRunDoneProvider) == false &&
    !(ref
            .watch(configGroupsProvider)
            .value
            ?.any((group) => group.servers.isNotEmpty) ??
        false);

/// Set as the television's first run ends on its first server, until Home has
/// opened that server's group (TV177).
@Riverpod(keepAlive: true)
class FirstServerArrival extends _$FirstServerArrival {
  @override
  bool build() => false;

  void announce() => state = true;

  void taken() => state = false;
}
