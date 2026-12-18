// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch/data/vpn/system_kill_switch.dart';

/// A system whose lockdown answer is fixed, counting taps that open its settings.
class FakeSystemKillSwitch implements SystemKillSwitch {
  FakeSystemKillSwitch(this.on, {bool? sawLockdown})
    : _sawLockdown = sawLockdown;

  bool? on;

  /// Set when a test wants the warning after a session the fake no longer
  /// answers for. Null follows [on].
  bool? _sawLockdown;

  int settingsOpened = 0;

  @override
  Stream<void> get onTunnelChanged => const Stream.empty();

  @override
  Stream<bool> get onNetworkBlocked => const Stream.empty();

  @override
  bool get sawLockdown => _sawLockdown ?? on == true;

  @override
  Future<bool?> isOn() async {
    if (on != null) _sawLockdown = on;
    return on;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}
