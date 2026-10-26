// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connect_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/sources/parsed_server.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'add_config_panel.dart';
import 'advanced_details.dart';
import 'connect_press.dart';
import 'servers_table.dart';

/// SP1 and SP2: the servers table on the left, the mascot and the connection
/// details on the right. The table is the picker, so advanced has none of its
/// own.
class AdvancedHome extends ConsumerWidget {
  const AdvancedHome({this.animateMascot = true, this.mascotSeed, super.key});

  /// The live mascot is a glitch animation; a golden holds it still and seeded.
  final bool animateMascot;
  final int? mascotSeed;

  /// The table's column.
  static const tableWidth = 672.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final phase = ref.watch(connectionPhaseProvider);
    final groups = ref.watch(configGroupsProvider).value ?? const [];
    final hasServers = groups.any((group) => group.servers.isNotEmpty);

    return Padding(
      padding: EdgeInsets.only(left: metrics.spacingXs),
      child: Row(
        children: [
          SizedBox(
            width: tableWidth * metrics.scale,
            // The column's right rule is drawn over its edge and takes no
            // width from the table.
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: tokens.colors.border,
                    width: metrics.scale,
                  ),
                ),
              ),
              child: const ServersTable(),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(metrics.spacingMd),
              child: Column(
                spacing: metrics.spacingLg,
                children: [
                  ConnectButton(
                    phase: phase,
                    dimmed: !hasServers,
                    animate: animateMascot,
                    mascotSeed: mascotSeed,
                    label: visorLabel(context.t, phase),
                    onPressed:
                        () => pressConnect(
                          context,
                          ref,
                          onAddConfig: () => showAddConfig(context, ref),
                        ),
                  ),
                  const ConnectedDetails(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// K5's details for the live connection, or for none.
class ConnectedDetails extends ConsumerWidget {
  const ConnectedDetails({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final connected =
        ref.watch(connectionPhaseProvider) == ConnectionPhase.connected;
    if (!connected) return const AdvancedDetails(place: null);

    final home = ref.watch(homeControllerProvider);
    final groups = ref.watch(configGroupsProvider).value ?? const [];
    final selected =
        groups
            .expand((group) => group.servers)
            .where((server) => server.id == home.selectedServerId)
            .firstOrNull;
    final stats = ref.watch(vpnStatsProvider).value;
    final addresses = ref.watch(externalAddressesControllerProvider);
    final units = translations.notification.units;

    final (
      String? place,
      ServerProtocol? protocol,
      String? transport,
    ) = switch (ref.watch(liveConnectionProvider)) {
      LiveSavedServer(:final server) => (
        server.name,
        server.protocol,
        server.transport,
      ),
      LiveUnsavedServer(:final name, :final protocol) => (name, protocol, null),
      LiveBalancedPool(:final count) => (
        translations.connectionInfo.live.balancing(count: count),
        null,
        null,
      ),
      LiveUnreported() || null => switch (selected) {
        final server? => (server.name, server.protocol, server.transport),
        null when home.selectedBalancerProviderId != null => (
          translations.home.balancer,
          null,
          null,
        ),
        null => (null, null, null),
      },
    };

    return AdvancedDetails(
      place: place,
      session: SessionDetails(
        duration: stats == null ? null : formatDuration(stats.durationMs),
        protocol: protocol,
        transport: transport,
        downloaded:
            stats == null ? null : formatBytes(stats.downloadBytes, units),
        uploaded: stats == null ? null : formatBytes(stats.uploadBytes, units),
        ipv4: addresses.ipv4,
        ipv6: addresses.ipv6,
      ),
    );
  }
}
