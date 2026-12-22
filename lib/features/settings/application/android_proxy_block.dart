// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';

part 'android_proxy_block.g.dart';

/// Whether Android's «Block connections without VPN» holds a proxy's traffic:
/// the app's network reports blocked, or the last VPN session saw lockdown on.
/// A block that lifts takes that memory with it, until a tunnel answers again.
@Riverpod(keepAlive: true)
class AndroidProxyBlock extends _$AndroidProxyBlock {
  var _networkBlocked = false;
  var _lifted = false;

  @override
  bool build() {
    final killSwitch = ref.watch(systemKillSwitchProvider);
    final tunnels = killSwitch.onTunnelChanged.listen(
      (_) => unawaited(_readLockdown()),
    );
    final network = killSwitch.onNetworkBlocked.listen((blocked) {
      if (_networkBlocked && !blocked) _lifted = true;
      _networkBlocked = blocked;
      // A tunnel coming up under lockdown lifts the block as well, and only
      // the tunnel's own answer tells the two apart.
      unawaited(_readLockdown());
    });
    ref.onDispose(tunnels.cancel);
    ref.onDispose(network.cancel);
    unawaited(_readLockdown());
    return killSwitch.sawLockdown;
  }

  Future<void> _readLockdown() async {
    final killSwitch = ref.read(systemKillSwitchProvider);
    final answer = await killSwitch.isOn();
    if (!ref.mounted) return;
    if (answer != null) _lifted = false;
    state = _networkBlocked || (killSwitch.sawLockdown && !_lifted);
  }
}
