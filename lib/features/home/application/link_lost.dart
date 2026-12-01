// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/live_session.dart';

part 'link_lost.g.dart';

/// Whether the session is connected and its link, which was up, now reads down:
/// the core is bringing it back, and Home with Play says «Reconnecting». The
/// core's stats carry the link's level every second (`VpnStats.linkUp`, null
/// until its first conclusive probe); a link that was never seen up is not
/// lost, so a tunnel that is up on a dead network reads as it did before.
///
/// Only stats that arrive after the session was connected count: the last
/// report of an earlier session says nothing of this one.
@riverpod
class LinkLost extends _$LinkLost {
  bool _wasUp = false;

  @override
  bool build() {
    _wasUp = false;
    if (ref.watch(connectionPhaseProvider) != ConnectionPhase.connected) {
      return false;
    }
    ref.listen(reportedStatsProvider, (_, stats) {
      final linkUp = stats?.linkUp;
      if (linkUp == null) return;
      if (linkUp) _wasUp = true;
      state = _wasUp && !linkUp;
    });
    return false;
  }
}
