// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/home/application/link_lost.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import 'fake_vpn_service.dart';
import 'fake_windows_kill_switch.dart';

/// The Windows kill switch on with no VPN up, in a test's hands. The test runs
/// as Windows. [supported]: the service knows how to let one download through.
/// [carriesRelays]: it opens relays past the switch.
class KillSwitchHold {
  KillSwitchHold({
    bool supported = true,
    bool carriesRelays = false,
    ConnectionPhase phase = ConnectionPhase.disconnected,
    this.linkLost = false,
    this.address = 'https://panel.example.com/sub',
    this.addressRead,
  }) : _phase = _Phase(phase),
       vpn = FakeVpnService(engines: {...VpnEngine.values})
         ..supportsFetchPass = supported,
       killSwitch = FakeWindowsKillSwitch(
         WindowsKillSwitchState(
           service: WindowsServicePresence.running,
           on: true,
           linkRelay: carriesRelays,
           reported: true,
         ),
       );

  final bool linkLost;

  /// What the store gives as any subscription's address.
  final String address;

  /// What the store's read of [address] waits for.
  final Future<void>? addressRead;
  final FakeVpnService vpn;
  final _Phase _phase;
  final FakeWindowsKillSwitch killSwitch;

  set phase(ConnectionPhase phase) => _phase.phase = phase;

  late final List<Override> overrides = [
    vpnServiceProvider.overrideWithValue(vpn),
    ...stateOverrides,
  ];

  /// [overrides] for a tree whose own overrides are given [vpn].
  late final List<Override> stateOverrides = [
    subscriptionRepositoryProvider.overrideWith(
      (ref) => OneAddressStore(
        ref.watch(appDatabaseProvider),
        address,
        until: addressRead,
      ),
    ),
    windowsKillSwitchProvider.overrideWith(() => killSwitch),
    connectionPhaseProvider.overrideWith((ref) => ref.watch(_phaseProvider)),
    connectedTunnelProvider.overrideWith(
      (ref) => ref.watch(_phaseProvider) == ConnectionPhase.connected,
    ),
    linkLostProvider.overrideWithBuild((ref, _) => linkLost),
  ];

  late final _phaseProvider = NotifierProvider<_Phase, ConnectionPhase>(
    () => _phase,
  );
}

class _Phase extends Notifier<ConnectionPhase> {
  _Phase(this._initial);

  final ConnectionPhase _initial;

  @override
  ConnectionPhase build() => _initial;

  set phase(ConnectionPhase phase) => state = phase;
}

/// The store of subscriptions, which gives [_address] as the address of any.
class OneAddressStore extends SubscriptionRepository {
  OneAddressStore(super.db, this._address, {this.until});

  final String _address;

  /// What each read of the address waits for.
  final Future<void>? until;

  @override
  Future<String> subscriptionUrl(int providerId) async {
    await until;
    return _address;
  }
}
