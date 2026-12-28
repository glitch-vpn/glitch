// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/vpn_traffic_block_channel.dart';

/// What the Windows service holds for the kill switch, from event 601.
class TrafficBlockReport {
  const TrafficBlockReport({
    required this.on,
    required this.localNetworks,
    required this.error,
    required this.awaitingKeep,
    required this.trial,
    required this.notKept,
    this.linkRelay = false,
  });

  factory TrafficBlockReport.fromPlugin(TrafficBlockEvent event) =>
      TrafficBlockReport(
        on: event.on,
        localNetworks: event.localNetworks,
        error: event.error,
        awaitingKeep: event.awaitingKeep,
        trial: event.trial,
        notKept: event.notKept,
        linkRelay: event.linkRelay,
      );

  final bool on;
  final bool localNetworks;

  /// The core's reason when a change could not be applied. Null when it sent
  /// none.
  final String? error;

  /// Seconds left on the service's clock while a turn-on waits to be kept.
  /// Null when it is not waiting.
  final int? awaitingKeep;

  /// The id a keep sends back. Null when there is none.
  final int? trial;

  /// A turn-on the service put back, on this one report.
  final bool notKept;

  /// Whether this service can open relays past the block.
  final bool linkRelay;
}

/// The core's answer to a kill-switch change.
enum TrafficBlockAnswer {
  applied,
  failed,
  badRequest,
  unsupported,
  noService,
  needsRestart,
  notAutomatic;

  static TrafficBlockAnswer fromPlugin(TrafficBlockResult result) =>
      switch (result) {
        TrafficBlockResult.applied => applied,
        TrafficBlockResult.failed => failed,
        TrafficBlockResult.badRequest => badRequest,
        TrafficBlockResult.unsupported => unsupported,
        TrafficBlockResult.noService => noService,
        TrafficBlockResult.needsRestart => needsRestart,
        TrafficBlockResult.notAutomatic => notAutomatic,
      };
}
