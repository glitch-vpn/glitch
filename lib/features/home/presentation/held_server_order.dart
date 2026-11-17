// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/server_choice.dart';
import '../application/home_notifier.dart';

/// A list of servers ranked by ping that does not move when one server's ping
/// lands: «Check ping» leaves the row under the finger or the pointer where it
/// is, during the measure and after it (flow S, step 18).
///
/// [rankedByPing] is the one place a list takes its order from. It remembers the
/// order each list was drawn in; when one server's ping starts, that order is
/// held for the lists that were drawn. A measure of a whole provider or of every
/// provider ranks them again, and so does [releaseHeldOrder], which a search
/// calls. A list is told apart by its [rankedByPing] key.
mixin HeldServerOrder<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  final _drawn = <Object?, List<int>>{};
  Map<Object?, List<int>>? _held;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      homeControllerProvider.select((state) => state.pingingServers.isNotEmpty),
      (_, pinging) => _held ??= pinging ? {..._drawn} : null,
    );
    ref.listenManual(
      homeControllerProvider.select(
        (state) => state.pinging.isNotEmpty || state.pingingEveryProvider,
      ),
      (_, measuring) {
        if (measuring) _held = null;
      },
    );
  }

  /// Ranks the list called [key] again from the next build on.
  void releaseHeldOrder() => _held = null;

  /// [servers] fastest first, or in the order held for [key]; a server that was
  /// not in it follows.
  List<SavedServer> rankedByPing(Object? key, List<SavedServer> servers) {
    final ranked = serversByPing(servers);
    final held = _held?[key];
    if (held == null) {
      _drawn[key] = [for (final server in ranked) server.id];
      return ranked;
    }

    final byId = {for (final server in ranked) server.id: server};
    return [
      for (final id in held)
        if (byId.remove(id) case final server?) server,
      ...byId.values,
    ];
  }
}
