// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch/data/vpn/traffic_block.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';

/// One kill-switch state a test can replace. [turnOff] records the request
/// and answers applied, so a row can be driven without the service.
class FakeWindowsKillSwitch extends WindowsKillSwitch {
  FakeWindowsKillSwitch(this.held);

  WindowsKillSwitchState held;
  bool turnedOff = false;

  @override
  WindowsKillSwitchState build() => held;

  void report(WindowsKillSwitchState next) => state = held = next;

  void setOn(bool on) {
    held = WindowsKillSwitchState(
      service: held.service,
      on: on,
      localNetworks: held.localNetworks,
      error: held.error,
      awaitingKeep: held.awaitingKeep,
      trial: held.trial,
      notKept: held.notKept,
      linkRelay: held.linkRelay,
      reported: held.reported,
      startedWithoutReport: held.startedWithoutReport,
    );
    state = held;
  }

  /// What a stopped service reports once it is started; null where it does not
  /// start.
  WindowsKillSwitchState? onStart;
  int starts = 0;

  @override
  Future<void> startStoppedService() async {
    if (!state.on || state.service != WindowsServicePresence.stopped) return;
    starts++;
    if (onStart case final reported?) report(reported);
  }

  @override
  Future<TrafficBlockAnswer> turnOff() async {
    turnedOff = true;
    return TrafficBlockAnswer.applied;
  }

  /// The test holds the service. A read here would ask the missing channel and
  /// report it absent, which hides the row.
  @override
  Future<void> refreshServicePresence() async {}
}
