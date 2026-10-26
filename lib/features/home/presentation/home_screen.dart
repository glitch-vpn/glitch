// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../../app/shell/bottom_bar.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/result.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connect_button.dart';
import '../../../core/ui/connection_info_panel.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/no_servers_card.dart';
import '../../../core/ui/provider_card.dart';
import '../../../core/ui/retry_card.dart';
import '../../../core/ui/server_row.dart';
import '../../../core/utils/open_url.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/sources/import_link.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'add_config_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(configGroupsProvider);
    final tokens = context.tokens;
    final translations = context.t;

    final connect = _ConnectSection(
      onAddConfig: () => showAddConfig(context, ref),
    );
    // A stream that fails before its first value leaves the provider loading
    // with the error attached, which `when` reads as loading and never draws.
    final list = switch (groups) {
      AsyncValue(:final error?) => RetryCard(
        title: translations.storeFailure.title,
        message: storeFailureOf(error).localized(translations),
        actionLabel: translations.storeFailure.retry,
        onRetry: () => ref.invalidate(appDatabaseProvider),
      ),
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

Future<void> showAddConfig(BuildContext context, WidgetRef ref) async {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;
  final report = repositoryFailureReporter(context);

  await showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder:
        (panelContext) => GlitchPanelContent(
          title: translations.addConfig.title,
          icon: panelContext.tokens.icons.vpnLock,
          body: AddConfigSheet(
            onSubmit: (blob) async {
              void close() => closeGlitchPanel(panelContext);

              final controller = ref.read(homeControllerProvider.notifier);

              switch (await readImportedLink(blob)) {
                case ImportedEncrypted():
                  close();
                  toasts?.show(
                    type: GlitchToastType.warning,
                    message: translations.addConfig.cryptUnsupported,
                  );

                case ImportedUnreadable() || ImportedRoutingProfile():
                  close();
                  toasts?.show(
                    type: GlitchToastType.warning,
                    message: translations.addConfig.linkUnreadable,
                  );

                case ImportedSubscription(:final url):
                  final result = await controller.addSubscription(url);
                  close();
                  report(result);

                case ImportedConfigs(:final blob):
                  final outcome = await controller.addConfigs(blob);
                  close();

                  final parts = <String>[
                    if (outcome.added > 0)
                      translations.addConfig.added(count: outcome.added),
                    if (outcome.duplicates > 0)
                      translations.addConfig.duplicates(
                        count: outcome.duplicates,
                      ),
                    if (outcome.rejected.isNotEmpty)
                      translations.addConfig.rejected(
                        count: outcome.rejected.length,
                      ),
                    if (outcome.unstored.isNotEmpty)
                      translations.addConfig.unstored(
                        count: outcome.unstored.length,
                      ),
                  ];
                  if (parts.isEmpty) return;
                  toasts?.show(
                    type:
                        outcome.added > 0
                            ? GlitchToastType.success
                            : GlitchToastType.warning,
                    message: parts.join(' · '),
                  );
              }
            },
          ),
        ),
  );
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
        SizedBox(height: context.tokens.metrics.spacingMd),
        _ConnectionInfo(
          live: live,
          provider: selectedGroup?.provider,
          server: selected,
          phase: phase,
        ),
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
            formatBytes(stats.downloadBytes),
          ),
          ConnectionInfoValue(labels.uploaded, formatBytes(stats.uploadBytes)),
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

class _Groups extends ConsumerStatefulWidget {
  const _Groups({required this.groups});

  final List<ProviderWithServers> groups;

  @override
  ConsumerState<_Groups> createState() => _GroupsState();
}

class _GroupsState extends ConsumerState<_Groups> {
  int? _editingServerId;
  int? _editingProviderId;

  void _edit({int? serverId, int? providerId}) => setState(() {
    _editingServerId = serverId;
    _editingProviderId = providerId;
  });

  Future<void> _commit(
    Future<Result<void, RepositoryFailure>> Function() write,
  ) async {
    final report = repositoryFailureReporter(context);
    _edit();
    report(await write());
  }

  @override
  Widget build(BuildContext context) {
    final groups = widget.groups;
    final home = ref.watch(homeControllerProvider);
    final controller = ref.read(homeControllerProvider.notifier);
    final tokens = context.tokens;
    // The projection is keyed by provider and carries no address, so a card
    // reads only what it draws — usage, expiry, state, the openable links.
    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};

    final populated = groups.where((g) => g.servers.isNotEmpty).toList();
    if (populated.isEmpty) {
      return NoServersCard(
        title: context.t.home.noServers,
        subtitle: context.t.home.addConfiguration,
        onAdd: () => showAddConfig(context, ref),
        onPaste: () => showAddConfig(context, ref),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in populated) ...[
          if (group != populated.first)
            SizedBox(height: tokens.metrics.spacingSm),
          ProviderCard(
            title: group.provider.name,
            expanded: home.isExpanded(group.provider.id),
            layout: home.layoutOf(group.provider.id),
            kind: switch (group.provider.kind) {
              ProviderKind.manual => ProviderCardKind.manual,
              ProviderKind.subscription => ProviderCardKind.subscription,
            },
            subscription: subscriptions[group.provider.id],
            expired: _hasExpired(subscriptions[group.provider.id]),
            updatedLabel: _updatedLabel(
              context,
              subscriptions[group.provider.id],
            ),
            onOpenLink: openExternalUrl,
            onToggleExpanded:
                () => controller.toggleExpanded(group.provider.id),
            onToggleLayout: () => controller.toggleLayout(group.provider.id),
            onRefresh:
                () => _refreshSubscription(context, ref, group.provider.id),
            onMeasurePings: () async {
              final report = repositoryFailureReporter(context);
              report(await controller.measurePings(group.provider.id));
            },
            refreshing: home.refreshing.contains(group.provider.id),
            measuring: home.pinging.contains(group.provider.id),
            balancerLabel:
                group.servers.length > 1 ? context.t.home.balancer : null,
            balancerSelected:
                home.selectedBalancerProviderId == group.provider.id,
            onBalancerTap: () async {
              final report = connectFailureReporter(context);
              report(await controller.selectBalancer(group.provider.id));
            },
            servers: [
              for (final server in group.servers)
                ProviderCardServer(
                  id: server.id,
                  selected: home.selectedServerId == server.id,
                  data: ServerRowData(
                    name: server.name,
                    protocol: server.protocol,
                    transport: server.transport,
                    countryCode: server.countryCode,
                    pingMs: server.lastPingMs,
                  ),
                ),
            ],
            onServerTap: (serverId) async {
              final report = connectFailureReporter(context);
              report(await controller.selectServer(serverId));
            },
            editingTitle: _editingProviderId == group.provider.id,
            onTitleRenamed:
                (name) => _commit(
                  () => ref
                      .read(configRepositoryProvider)
                      .renameProvider(group.provider.id, name),
                ),
            onTitleRenameCancelled: _edit,
            editingServerId: _editingServerId,
            onServerRenamed:
                (serverId, name) => _commit(
                  () => ref
                      .read(configRepositoryProvider)
                      .renameServer(serverId, name),
                ),
            onServerRenameCancelled: _edit,
            menuItems: _groupMenu(
              context,
              ref,
              group.provider,
              () => _edit(providerId: group.provider.id),
            ),
            balancerMenuItems: _balancerMenu(
              context,
              ref,
              group.provider,
              group.servers,
            ),
            serverMenuItems:
                group.provider.kind == ProviderKind.manual
                    ? (serverId) => _serverMenu(
                      context,
                      ref,
                      serverId,
                      () => _edit(serverId: serverId),
                    )
                    : null,
          ),
        ],
      ],
    );
  }
}

/// The server-list toolbar's "updated" line, from the last successful fetch of
/// a subscription group. Null for a manual group and before a first fetch.
String? _updatedLabel(
  BuildContext context,
  SubscriptionWithProvider? subscription,
) {
  final at = subscription?.lastSuccessAt;
  return at == null
      ? null
      : context.t.home.updated(date: formatDate(at.toLocal()));
}

/// The plan's own date, against the clock. What the provider still answers with
/// is not part of it: a date in the past reads as expired either way.
bool _hasExpired(SubscriptionWithProvider? subscription) {
  final at = subscription?.expiresAt;
  return at != null && at.isBefore(DateTime.now());
}

List<GlitchMenuItem> _serverMenu(
  BuildContext context,
  WidgetRef ref,
  int serverId,
  VoidCallback onRename,
) {
  final tokens = context.tokens;
  final translations = context.t;

  return [
    GlitchMenuItem(
      icon: tokens.icons.rename,
      label: translations.home.rename,
      onSelected: onRename,
    ),
    GlitchMenuItem(
      icon: tokens.icons.delete,
      label: translations.home.delete,
      danger: true,
      onSelected: () => _deleteServer(context, ref, serverId),
    ),
  ];
}

Future<void> _deleteServer(
  BuildContext context,
  WidgetRef ref,
  int serverId,
) async {
  final controller = ref.read(homeControllerProvider.notifier);
  final translations = context.t;
  final toasts = GlitchToastMessenger.maybeOf(context);
  final report = repositoryFailureReporter(context);
  final result = await controller.deleteServer(serverId);

  switch (result) {
    case Err():
      report(result);
    case Ok(value: final server):
      toasts?.show(
        type: GlitchToastType.success,
        title: translations.home.deleteServer.title,
        countdown:
            (seconds) => translations.home.deleteServer.countdown(
              n: seconds,
              name: server.name,
            ),
        actionLabel: translations.home.deleteServer.undo,
        onAction: () async => report(await controller.restoreServer(server)),
      );
  }
}

Future<void> _refreshSubscription(
  BuildContext context,
  WidgetRef ref,
  int providerId,
) async {
  final controller = ref.read(homeControllerProvider.notifier);
  final translations = context.t;
  final toasts = GlitchToastMessenger.maybeOf(context);
  final report = repositoryFailureReporter(context);
  final result = await controller.refreshSubscription(providerId);

  report(result);
  if (result case Ok(:final value) when value.isNotEmpty) {
    toasts?.show(
      type: GlitchToastType.warning,
      // The toast cuts its tail, so what matters most comes first: how many
      // entries were refused, then the profile, then as many entries as fit.
      message: [
        if (value.refused.isNotEmpty)
          translations.addConfig.rejected(count: value.refused.length),
        if (value.profileRefused case final profile?)
          profile.localized(translations),
        for (final failure in value.refused)
          translations.addConfig.rejectedEntry(
            entry: failure.entry,
            reason: failure.localized(translations),
          ),
      ].join(' · '),
    );
  }
}

List<GlitchMenuItem> _groupMenu(
  BuildContext context,
  WidgetRef ref,
  ConfigProvider provider,
  VoidCallback onRename,
) {
  final tokens = context.tokens;
  final translations = context.t;

  return [
    if (provider.kind == ProviderKind.manual)
      GlitchMenuItem(
        icon: tokens.icons.rename,
        label: translations.home.rename,
        onSelected: onRename,
      ),
    if (provider.deletable)
      GlitchMenuItem(
        icon: tokens.icons.delete,
        label: translations.home.delete,
        danger: true,
        onSelected: () async {
          final report = repositoryFailureReporter(context);
          report(
            await ref
                .read(homeControllerProvider.notifier)
                .deleteProvider(provider.id),
          );
        },
      ),
  ];
}

/// The core reports a different strategy set per engine and rejects a name it
/// does not know, so the menu is built from what the selected engine accepts
/// rather than from a list of our own.
List<GlitchMenuItem> _balancerMenu(
  BuildContext context,
  WidgetRef ref,
  ConfigProvider provider,
  List<SavedServer> servers,
) {
  final translations = context.t;
  final available = ref.watch(availableEnginesProvider).value ?? const {};
  final engine = engineForGroup(
    protocols: servers.map((server) => server.protocol),
    available: available,
  );
  final strategies = <String?>[
    null,
    if (engine != null) ...balancerStrategiesFor(engine),
  ];

  return [
    for (final strategy in strategies)
      GlitchMenuItem(
        label: balancerStrategyText(strategy, translations),
        checked: provider.balancerStrategy == strategy,
        onSelected: () async {
          final report = repositoryFailureReporter(context);
          report(
            await ref
                .read(configRepositoryProvider)
                .setBalancerStrategy(provider.id, strategy),
          );
        },
      ),
  ];
}
