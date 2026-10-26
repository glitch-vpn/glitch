// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/bottom_bar.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connect_button.dart';
import '../../../core/ui/connection_info_panel.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'add_config_panel.dart';
import 'server_selection_panel.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(configGroupsProvider);
    final tokens = context.tokens;

    final connect = _ConnectSection(
      onAddConfig: () => showAddConfig(context, ref),
    );
    // A stream that fails before its first value leaves the provider loading
    // with the error attached, which `when` reads as loading and never draws.
    final list = switch (groups) {
      AsyncValue(:final error?) => StoreFailureCard(error: error),
      AsyncValue(:final value?) => _Groups(groups: value),
      _ => const Center(child: GlitchLoader()),
    };

    if (context.shellMode.isDesktop) {
      return Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingMd),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Align(alignment: Alignment.topCenter, child: connect),
            ),
            SizedBox(width: tokens.metrics.spacingMd),
            Expanded(child: SingleChildScrollView(child: list)),
          ],
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.metrics.spacingMd,
        tokens.metrics.spacingMd,
        tokens.metrics.spacingMd,
        GlitchBottomBar.clearance * tokens.metrics.scale,
      ),
      children: [
        Center(child: connect),
        SizedBox(height: tokens.metrics.spacingMd),
        list,
      ],
    );
  }
}

class _ConnectSection extends ConsumerWidget {
  const _ConnectSection({required this.onAddConfig});

  final VoidCallback onAddConfig;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(connectionPhaseProvider);
    final home = ref.watch(homeControllerProvider);
    final controller = ref.read(homeControllerProvider.notifier);
    final translations = context.t;
    final live = ref.watch(liveConnectionProvider);

    final groups = ref.watch(configGroupsProvider).value ?? const [];
    final hasServers = groups.any((group) => group.servers.isNotEmpty);

    final selectedGroup =
        groups
            .where(
              (group) =>
                  group.provider.id == home.selectedBalancerProviderId ||
                  group.servers.any(
                    (server) => server.id == home.selectedServerId,
                  ),
            )
            .firstOrNull;
    final selected =
        selectedGroup?.servers
            .where((server) => server.id == home.selectedServerId)
            .firstOrNull;
    final balancer = home.selectedBalancerProviderId != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConnectButton(
          phase: phase,
          dimmed: !hasServers,
          label: switch (phase) {
            ConnectionPhase.connected => translations.connect.disconnect,
            ConnectionPhase.error => translations.connect.error,
            _ => translations.connect.connect,
          },
          selectedServer: _connectLabel(
            live: live,
            balancer: balancer,
            selected: selected,
            translations: translations,
          ),
          onPressed: () async {
            if (phase == ConnectionPhase.connected) {
              await controller.disconnect();
              return;
            }
            if (home.selection == null) {
              if (hasServers) {
                GlitchToastMessenger.maybeOf(context)?.show(
                  type: GlitchToastType.warning,
                  title: translations.connectionInfo.notSelected,
                );
              } else {
                onAddConfig();
              }
              return;
            }
            final report = connectFailureReporter(context);
            report(await controller.connect());
          },
        ),
        if (hasServers) ...[
          SizedBox(height: context.tokens.metrics.spacingMd),
          _ConnectionInfo(
            live: live,
            provider: selectedGroup?.provider,
            server: selected,
            phase: phase,
          ),
        ],
      ],
    );
  }
}

/// A live tunnel names the node it is on rather than the one the button was
/// pressed over: a balancer moves its own pick, and a reconnect onto a new
/// selection lands before the app is told. Until the session's first report
/// arrives the selection is the better answer, being what the core was handed.
SelectedServerLabel? _connectLabel({
  required LiveConnection? live,
  required bool balancer,
  required SavedServer? selected,
  required Translations translations,
}) => switch (live) {
  LiveSavedServer(:final server) => SelectedServerLabel(
    name: server.name,
    countryCode: server.countryCode,
  ),
  LiveUnsavedServer(:final name) => SelectedServerLabel(name: name),
  LiveBalancedPool() => SelectedServerLabel(
    name: translations.home.balancer,
    balancer: true,
  ),
  LiveUnreported() || null => switch ((balancer, selected)) {
    (true, _) => SelectedServerLabel(
      name: translations.home.balancer,
      balancer: true,
    ),
    (_, final SavedServer server) => SelectedServerLabel(
      name: server.name,
      countryCode: server.countryCode,
    ),
    _ => null,
  },
};

List<ConnectionInfoEntry> _identityEntries({
  required LiveConnection? live,
  required ConfigProvider? selectedProvider,
  required SavedServer? selectedServer,
  required Translations translations,
}) {
  final labels = translations.connectionInfo;

  return switch (live) {
    LiveSavedServer(:final provider, :final server) => _savedEntries(
      translations,
      provider,
      server,
    ),
    LiveUnsavedServer(:final name, :final protocol) => [
      ConnectionInfoName(labels.serverName, name),
      if (protocol != null)
        ConnectionInfoProtocol(labels.protocol, protocol, null),
    ],
    LiveBalancedPool(:final count) => [
      ConnectionInfoName(
        labels.serverName,
        labels.live.balancing(count: count),
      ),
    ],
    LiveUnreported() ||
    null => _savedEntries(translations, selectedProvider, selectedServer),
  };
}

List<ConnectionInfoEntry> _savedEntries(
  Translations translations,
  ConfigProvider? provider,
  SavedServer? server,
) {
  final labels = translations.connectionInfo;

  return [
    if (provider != null) ConnectionInfoValue(labels.provider, provider.name),
    if (server != null) ...[
      ConnectionInfoName(labels.serverName, server.name),
      if (server.countryCode != null)
        ConnectionInfoCountry(
          labels.country,
          server.countryCode!,
          server.countryCode,
        ),
      ConnectionInfoProtocol(
        labels.protocol,
        server.protocol,
        server.transport,
      ),
    ],
  ];
}

class _ConnectionInfo extends ConsumerStatefulWidget {
  const _ConnectionInfo({
    required this.live,
    required this.provider,
    required this.server,
    required this.phase,
  });

  final LiveConnection? live;
  final ConfigProvider? provider;
  final SavedServer? server;
  final ConnectionPhase phase;

  @override
  ConsumerState<_ConnectionInfo> createState() => _ConnectionInfoState();
}

class _ConnectionInfoState extends ConsumerState<_ConnectionInfo> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final translations = context.t;
    final labels = translations.connectionInfo;
    // The design draws the addresses and the traffic counters only while the
    // tunnel is up; before that the core has neither to report.
    final connected = widget.phase == ConnectionPhase.connected;
    final stats = connected ? ref.watch(vpnStatsProvider).value : null;
    final addresses =
        connected ? ref.watch(externalAddressesControllerProvider) : null;

    return ConnectionInfoPanel(
      status: _status(context),
      emptyMessage: labels.notSelected,
      expanded: _expanded,
      onToggle: () => setState(() => _expanded = !_expanded),
      entries: [
        ..._identityEntries(
          live: widget.live,
          selectedProvider: widget.provider,
          selectedServer: widget.server,
          translations: translations,
        ),
        if (addresses != null) ...[
          ConnectionInfoValue(
            labels.ipv4,
            addresses.ipv4.localized(translations),
          ),
          ConnectionInfoValue(
            labels.ipv6,
            addresses.ipv6.localized(translations),
          ),
        ],
        if (stats != null) ...[
          ConnectionInfoValue(
            labels.downloaded,
            formatBytes(stats.downloadBytes, translations.notification.units),
          ),
          ConnectionInfoValue(
            labels.uploaded,
            formatBytes(stats.uploadBytes, translations.notification.units),
          ),
          ConnectionInfoValue(
            labels.duration,
            formatDuration(stats.durationMs),
          ),
        ],
      ],
    );
  }

  String _status(BuildContext context) {
    final state = context.t.connectionInfo.state;
    return switch (widget.phase) {
      ConnectionPhase.connected => state.connected,
      ConnectionPhase.connecting => state.connecting,
      ConnectionPhase.disconnecting => state.disconnecting,
      ConnectionPhase.disconnected => state.disconnected,
      ConnectionPhase.error => state.error,
    };
  }
}

/// The way into the provider choice. The home screen holds nothing else of the
/// list: the servers are chosen in the container.
class _Groups extends ConsumerWidget {
  const _Groups({required this.groups});

  final List<ProviderWithServers> groups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (groups.every((group) => group.servers.isEmpty)) {
      return Center(
        child: EmptyState(
          title: context.t.home.empty.title,
          description: context.t.home.empty.description,
          actionLabel: context.t.home.empty.action,
          mode: context.shellMode,
          onAction: () => showAddConfig(context, ref),
        ),
      );
    }

    return GlitchButton.secondary(
      label: context.t.serverSelection.change,
      block: true,
      onPressed: () => showServerSelection(context),
    );
  }
}
