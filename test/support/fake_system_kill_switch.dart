// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn/data/vpn/system_kill_switch.dart';

/// A system whose lockdown answer is fixed, counting taps that open its settings.
class FakeSystemKillSwitch implements SystemKillSwitch {
  FakeSystemKillSwitch(this.on);

  bool? on;
  int settingsOpened = 0;

  @override
  Stream<void> get onTunnelChanged => const Stream.empty();

  @override
  Future<bool?> isOn() async => on;

  @override
  Future<void> openSettings() async => settingsOpened++;
}
