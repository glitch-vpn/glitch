// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/live_session.dart';
import '../../../data/vpn/service_resume.dart';
import '../../../data/vpn/windows_kill_switch.dart';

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
///
/// A session lost with its service or its tunnel is lost too while the app
/// connects it again ([ServiceResume]).
@riverpod
class LinkLost extends _$LinkLost {
  @override
  bool build() {
    final phase = ref.watch(connectionPhaseProvider);
    if (phase != ConnectionPhase.connected) {
      return phase == ConnectionPhase.connecting &&
          ref.watch(serviceResumeProvider) == ServiceResumeState.waiting;
    }
    ref.listen(reportedStatsProvider, (_, stats) {
      final linkUp = stats?.linkUp;
      if (linkUp == null) return;
      state = !linkUp;
    });
    return false;
  }
}

/// The Windows session is being restored with the kill switch off.
@riverpod
bool tunnelGone(Ref ref) {
  if (ref.watch(connectionPhaseProvider) != ConnectionPhase.connecting ||
      ref.watch(serviceResumeProvider) == ServiceResumeState.none) {
    return false;
  }
  final block = ref.watch(windowsKillSwitchProvider);
  return block.known && !block.on;
}
