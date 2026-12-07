// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/live_session.dart';

part 'link_lost.g.dart';

/// Whether the session is connected and the core reports its link down: the
/// core is resetting its server connections to bring it back, and Home with
/// Play says «Reconnecting». The core's stats carry the link's level every
/// second (`VpnStats.linkUp`, null until its first conclusive probe, which
/// reads Connected). A link that reads down is lost whether or not it was ever
/// up, so a server that never answers reads Reconnecting while the tunnel
/// holds.
///
/// Only stats that arrive after the session was connected count: the last
/// report of an earlier session says nothing of this one.
@riverpod
class LinkLost extends _$LinkLost {
  @override
  bool build() {
    if (ref.watch(connectionPhaseProvider) != ConnectionPhase.connected) {
      return false;
    }
    ref.listen(reportedStatsProvider, (_, stats) {
      final linkUp = stats?.linkUp;
      if (linkUp == null) return;
      state = !linkUp;
    });
    return false;
  }
}
