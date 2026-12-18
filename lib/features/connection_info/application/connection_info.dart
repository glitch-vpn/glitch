// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/db/app_database.dart';
import '../../../data/live_session.dart';
import '../../../data/vpn/vpn_service.dart';

part 'connection_info.g.dart';

/// What a family's address slot says when the core reports none.
enum AddressPhrase { pending, disabled, absent, failed }

sealed class AddressReading {
  const AddressReading();
}

final class AddressReported extends AddressReading {
  const AddressReported(this.value);

  final String value;
}

final class AddressUnavailable extends AddressReading {
  const AddressUnavailable(this.phrase);

  final AddressPhrase phrase;
}

AddressReading _readingOf(ExternalAddress address) => switch (address) {
  ExternalAddressReported(:final value) => AddressReported(value),
  ExternalAddressPending() => const AddressUnavailable(AddressPhrase.pending),
  ExternalAddressDisabled() => const AddressUnavailable(AddressPhrase.disabled),
  ExternalAddressAbsent() => const AddressUnavailable(AddressPhrase.absent),
  ExternalAddressFailed() => const AddressUnavailable(AddressPhrase.failed),
};

/// What the home has selected, which names the node while the tunnel is not up
/// and until the core's first report. The caller reads it from the home, since
/// a feature never imports another.
class ConnectionSelection {
  const ConnectionSelection({
    this.provider,
    this.server,
    this.balancerSelected = false,
  });

  static const none = ConnectionSelection();

  final ConfigProvider? provider;
  final SavedServer? server;
  final bool balancerSelected;

  @override
  bool operator ==(Object other) =>
      other is ConnectionSelection &&
      other.provider == provider &&
      other.server == server &&
      other.balancerSelected == balancerSelected;

  @override
  int get hashCode => Object.hash(provider, server, balancerSelected);
}

/// Everything K22 draws: the node, the phase, the session's figures while one
/// runs and each family's exit address.
class ConnectionInfo {
  const ConnectionInfo({
    required this.phase,
    required this.node,
    required this.stats,
    required this.ipv4,
    required this.ipv6,
  });

  final ConnectionPhase phase;

  /// Null when no server is selected.
  final LiveNode? node;

  /// Null until the core's first report of the session.
  final VpnStats? stats;
  final AddressReading ipv4;
  final AddressReading ipv6;

  bool get live => phase.carriesSession;
}

@riverpod
ConnectionInfo connectionInfo(Ref ref, ConnectionSelection selection) {
  final sessionPhase = ref.watch(connectionPhaseProvider);
  final phase = ref.watch(statusPhaseProvider);
  final addresses = ref.watch(externalAddressesControllerProvider);
  final quietSwitch =
      phase == ConnectionPhase.connected &&
      sessionPhase == ConnectionPhase.switching;

  return ConnectionInfo(
    phase: phase,
    node: liveNode(
      live:
          quietSwitch
              ? ref.watch(carriedConnectionProvider).live
              : ref.watch(displayedLiveConnectionProvider),
      selectedProvider: selection.provider,
      selectedServer: selection.server,
      balancerSelected: selection.balancerSelected,
    ),
    stats:
        sessionPhase.carriesSession ? ref.watch(reportedStatsProvider) : null,
    ipv4: _readingOf(addresses.ipv4),
    ipv6: _readingOf(addresses.ipv6),
  );
}
