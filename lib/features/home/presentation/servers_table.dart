// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/balancer_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/ping_badge.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/inline_name_field.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/server_choice.dart';
import 'add_config_panel.dart';
import 'choice_rows.dart';
import 'server_actions.dart';
import 'server_selection_panel.dart';

/// K12's columns, which the head and every line share. The column's width is
/// fixed, so a ping stays under «Ping» whatever the name.
class _Columns {
  static const server = 240.0;
  static const ping = 56.0;
  static const protocol = 120.0;
  static const updated = 80.0;
}

/// The advanced home's left column: the search across every server, K5's head
/// and K12's groups under it. A fold is the user's and stays across restarts.
class ServersTable extends ConsumerStatefulWidget {
  const ServersTable({super.key});

  /// The in-use panel reaches this far outside the columns.
  static const inUsePanelPadding = 8.0;

  @override
  ConsumerState<ServersTable> createState() => _ServersTableState();
}

class _ServersTableState extends ConsumerState<ServersTable> {
  String _query = '';
  int? _renamingProviderId;
  int? _renamingServerId;

  Future<void> _toggle(ConfigProvider provider) async {
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(configRepositoryProvider)
          .setProviderFolded(provider.id, !provider.folded),
    );
  }

  void _stopRenaming() => setState(() {
    _renamingProviderId = null;
    _renamingServerId = null;
  });

  Future<void> _renameProvider(int providerId, String name) {
    _stopRenaming();
    return renameProvider(context, ref, providerId, name);
  }

  Future<void> _renameServer(int serverId, String name) {
    _stopRenaming();
    return renameServer(context, ref, serverId, name);
  }

  Future<void> _pick(
    Future<Result<void, ConnectFailure>> Function(HomeController controller)
    select,
  ) async {
    final report = connectFailureReporter(context);
    final controller = ref.read(homeControllerProvider.notifier);
    report(await select(controller));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    final groups = ref.watch(providersByLastUseProvider);

    if (groups case AsyncValue(:final error?)) {
      return Center(child: StoreFailureCard(error: error));
    }
    final loaded = groups.value;
    if (loaded == null) return const Center(child: GlitchLoader());

    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final home = ref.watch(homeControllerProvider);
    final searching = _query.trim().isNotEmpty;
    final serverCount = loaded.fold(
      0,
      (sum, group) => sum + group.servers.length,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            metrics.spacingSm,
            metrics.spacingSm,
            metrics.spacingSm,
            metrics.spacingMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingMd,
            children: [
              GlitchSearchField(
                placeholder: translations.serverSelection.search.all(
                  n: serverCount,
                ),
                onChanged: (query) => setState(() => _query = query),
              ),
              const ServersTableHead(),
            ],
          ),
        ),
        Expanded(
          child:
              serverCount == 0
                  ? Center(
                    child: EmptyState(
                      title: translations.home.empty.title,
                      description: translations.home.empty.description,
                      actionLabel: translations.home.empty.action,
                      mode: context.shellMode,
                      onAction: () => showAddConfig(context, ref),
                    ),
                  )
                  : ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          metrics.spacingSm -
                          ServersTable.inUsePanelPadding * metrics.scale,
                    ),
                    children: [
                      if (!searching && serverCount > 1)
                        Padding(
                          padding: EdgeInsets.only(
                            left:
                                ServersTable.inUsePanelPadding * metrics.scale,
                            right:
                                ServersTable.inUsePanelPadding * metrics.scale,
                            bottom: metrics.spacingMd,
                          ),
                          child: _AutoLine(
                            servers: serversByPing([
                              for (final group in loaded) ...group.servers,
                            ]),
                            strategy:
                                ref
                                    .watch(preferencesProvider)
                                    .value
                                    ?.allProvidersBalancerStrategy,
                            selected: home.selectedAllProviders,
                            menuItems: allProvidersStrategyMenu(
                              context,
                              ref,
                              loaded,
                            ),
                            onTap:
                                () => _pick(
                                  (controller) =>
                                      controller.selectAllProviders(),
                                ),
                          ),
                        ),
                      for (final group in loaded)
                        if (searching
                            ? group.servers.any(
                              (server) => serverMatchesQuery(server, _query),
                            )
                            // The group of own configs has no header of its
                            // own to draw until it holds one.
                            : group.provider.kind != ProviderKind.manual ||
                                group.servers.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(bottom: metrics.spacingMd),
                            child: _GroupTable(
                              group: group,
                              subscription: subscriptions[group.provider.id],
                              servers: serversByPing([
                                for (final server in group.servers)
                                  if (serverMatchesQuery(server, _query))
                                    server,
                              ]),
                              folded: !searching && group.provider.folded,
                              inUse:
                                  home.selectedBalancerProviderId ==
                                      group.provider.id ||
                                  group.servers.any(
                                    (server) =>
                                        server.id == home.selectedServerId,
                                  ),
                              balancerSelected:
                                  home.selectedBalancerProviderId ==
                                  group.provider.id,
                              selectedServerId: home.selectedServerId,
                              renamingProvider:
                                  _renamingProviderId == group.provider.id,
                              renamingServerId: _renamingServerId,
                              onToggle: () => _toggle(group.provider),
                              onPickBalancer:
                                  () => _pick(
                                    (controller) => controller.selectBalancer(
                                      group.provider.id,
                                    ),
                                  ),
                              onPickServer:
                                  (id) => _pick(
                                    (controller) => controller.selectServer(id),
                                  ),
                              onStartRenameProvider:
                                  () => setState(
                                    () =>
                                        _renamingProviderId = group.provider.id,
                                  ),
                              onRenameProvider:
                                  (name) =>
                                      _renameProvider(group.provider.id, name),
                              onStartRenameServer:
                                  (id) =>
                                      setState(() => _renamingServerId = id),
                              onRenameServer: _renameServer,
                              onCancelRename: _stopRenaming,
                            ),
                          ),
                    ],
                  ),
        ),
      ],
    );
  }
}

/// K5's head: the columns' captions over a `border` rule.
class ServersTableHead extends StatelessWidget {
  const ServersTableHead({super.key});

  static const height = 24.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final translations = context.t;
    final style = tokens.typography.overline.copyWith(
      color: tokens.colors.mutedFg,
    );

    Widget caption(String text, double width, {bool right = false}) => SizedBox(
      width: width * scale,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: style,
      ),
    );

    return SizedBox(
      height: height * scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: tokens.colors.border, width: scale),
          ),
        ),
        child: Padding(
          // The head ends where the ⋮ slot and the line's end padding begin.
          padding: EdgeInsets.only(
            left: metrics.spacingXs,
            right:
                ChoiceRow.trailingSlot * scale +
                metrics.spacingLg +
                metrics.spacingMd,
          ),
          child: Row(
            spacing: metrics.spacingLg,
            children: [
              caption(
                translations.serverSelection.table.server,
                _Columns.server,
              ),
              caption(
                translations.serverSelection.table.ping,
                _Columns.ping,
                right: true,
              ),
              caption(translations.connectionInfo.protocol, _Columns.protocol),
              caption(
                translations.serverSelection.table.updated,
                _Columns.updated,
                right: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A provider's group: its header and, unfolded, its lines. The group the
/// tunnel runs through sits in a green panel.
class _GroupTable extends ConsumerWidget {
  const _GroupTable({
    required this.group,
    required this.subscription,
    required this.servers,
    required this.folded,
    required this.inUse,
    required this.balancerSelected,
    required this.selectedServerId,
    required this.renamingProvider,
    required this.renamingServerId,
    required this.onToggle,
    required this.onPickBalancer,
    required this.onPickServer,
    required this.onStartRenameProvider,
    required this.onRenameProvider,
    required this.onStartRenameServer,
    required this.onRenameServer,
    required this.onCancelRename,
  });

  final ProviderWithServers group;
  final SubscriptionWithProvider? subscription;
  final List<SavedServer> servers;
  final bool folded;
  final bool inUse;
  final bool balancerSelected;
  final int? selectedServerId;
  final bool renamingProvider;
  final int? renamingServerId;
  final VoidCallback onToggle;
  final VoidCallback onPickBalancer;
  final ValueChanged<int> onPickServer;
  final VoidCallback onStartRenameProvider;
  final ValueChanged<String> onRenameProvider;
  final ValueChanged<int> onStartRenameServer;
  final void Function(int serverId, String name) onRenameServer;
  final VoidCallback onCancelRename;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final provider = group.provider;
    final name = providerDisplayName(translations, provider);
    final ownConfigs = provider.kind == ProviderKind.manual;

    final lines = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GroupHeader(
          name: name,
          count: translations.serverSelection.serverCount(
            n: group.servers.length,
          ),
          folded: folded,
          renaming: renamingProvider,
          showChip: group.servers.length > 1,
          chipSelected: balancerSelected,
          menuItems: providerMenu(
            context,
            provider: provider,
            subscription: subscription,
            name: name,
            onRename: onStartRenameProvider,
            onDelete: () => deleteProvider(context, ref, provider, name),
            onRefresh: () => refreshProvider(context, ref, provider.id),
          ),
          onToggle: onToggle,
          onPickBalancer: onPickBalancer,
          onRenamed: onRenameProvider,
          onRenameCancelled: onCancelRename,
        ),
        if (!folded)
          for (final server in servers)
            _ServerLine(
              server: server,
              updated:
                  ownConfigs ? server.addedAt : subscription?.lastSuccessAt,
              ground: inUse ? colors.accentBgGreen : colors.bg,
              selected: selectedServerId == server.id,
              renaming: renamingServerId == server.id,
              menuItems:
                  ownConfigs
                      ? ownServerMenu(
                        context,
                        onRename: () => onStartRenameServer(server.id),
                        onDelete: () => deleteServer(context, ref, server),
                      )
                      : const [],
              onTap: () => onPickServer(server.id),
              onRenamed: (renamed) => onRenameServer(server.id, renamed),
              onRenameCancelled: onCancelRename,
            ),
      ],
    );

    final reach = ServersTable.inUsePanelPadding * metrics.scale;
    if (!inUse) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: reach),
        child: lines,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.accentBgGreen,
        borderRadius: BorderRadius.circular(metrics.roundCard),
        boxShadow: [
          BoxShadow(color: colors.accentGreen, spreadRadius: metrics.scale),
        ],
      ),
      child: Padding(padding: EdgeInsets.all(reach), child: lines),
    );
  }
}

/// K12's group header: the fold chevron, the name and its count, a rule
/// across what is left, the «Automatic» chip and the group's menu.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.name,
    required this.count,
    required this.folded,
    required this.renaming,
    required this.showChip,
    required this.chipSelected,
    required this.menuItems,
    required this.onToggle,
    required this.onPickBalancer,
    required this.onRenamed,
    required this.onRenameCancelled,
  });

  static const height = 48.0;
  static const chevronBox = 32.0;
  final String name;
  final String count;
  final bool folded;
  final bool renaming;
  final bool showChip;
  final bool chipSelected;
  final List<GlitchMenuItem> menuItems;
  final VoidCallback onToggle;
  final VoidCallback onPickBalancer;
  final ValueChanged<String> onRenamed;
  final VoidCallback onRenameCancelled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    final chevron = GlyphSlot(
      icon: folded ? tokens.icons.expand : tokens.icons.chevronDown,
      size: GlitchMetrics.chevronGlyphSize,
      box: chevronBox,
      color: colors.fg,
    );

    return SizedBox(
      height: height * metrics.scale,
      child: Padding(
        padding: EdgeInsets.only(right: metrics.spacingMd),
        child: Row(
          spacing: metrics.spacingSm,
          children: [
            if (renaming) ...[
              chevron,
              Expanded(
                child: InlineNameField(
                  initialValue: name,
                  onSubmitted: onRenamed,
                  onCancelled: onRenameCancelled,
                ),
              ),
            ] else ...[
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onToggle,
                  borderRadius: BorderRadius.circular(metrics.roundControl),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: metrics.spacingSm,
                    children: [
                      chevron,
                      Text(
                        name,
                        maxLines: 1,
                        style: tokens.typography.label.copyWith(
                          color: colors.strongMuted,
                        ),
                      ),
                      Text(
                        count,
                        maxLines: 1,
                        style: tokens.typography.bodyS.copyWith(
                          color: colors.mutedFg,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SizedBox(
                  height: metrics.scale,
                  child: ColoredBox(color: colors.border),
                ),
              ),
            ],
            if (showChip)
              _AutoChip(selected: chipSelected, onTap: onPickBalancer),
            MenuSlot(items: menuItems),
          ],
        ),
      ),
    );
  }
}

/// K12's «Automatic»: the tunnel follows this group's balancer when it is
/// selected.
class _AutoChip extends StatelessWidget {
  const _AutoChip({required this.selected, required this.onTap});

  static const height = 24.0;

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return GlitchSurface(
      calm: selected ? colors.accentBgGreen : colors.bg,
      hovered: selected ? colors.accentBgGreen : colors.surface,
      pressed: colors.accentBgGreen,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundControl),
            boxShadow: [
              BoxShadow(
                color: selected ? colors.accentGreen : colors.strongMuted,
                spreadRadius: metrics.scale,
              ),
            ],
          ),
      child: SizedBox(
        height: height * metrics.scale,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingXs),
          child: Center(
            widthFactor: 1,
            child: Text(
              context.t.serverSelection.auto.chip,
              maxLines: 1,
              style: tokens.typography.labelS.copyWith(
                color: selected ? colors.accentGreen : colors.strongMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// K12's Auto line across every provider: «Auto» over the strategy it runs
/// under, the best ping, the protocol of the server it starts on and the
/// strategy menu. [servers] is every server, fastest first.
class _AutoLine extends StatelessWidget {
  const _AutoLine({
    required this.servers,
    required this.strategy,
    required this.selected,
    required this.menuItems,
    required this.onTap,
  });

  static const height = 56.0;

  final List<SavedServer> servers;
  final String? strategy;
  final bool selected;
  final List<GlitchMenuItem> menuItems;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final translations = context.t;
    final first = servers.firstOrNull;

    return GlitchSurface(
      calm: colors.bg,
      hovered: colors.surface,
      pressed: colors.surface2,
      picked: selected,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundCard),
            boxShadow:
                selected
                    ? [
                      BoxShadow(color: colors.accentGreen, spreadRadius: scale),
                    ]
                    : null,
          ),
      child: SizedBox(
        height: height * scale,
        child: Padding(
          padding: EdgeInsets.only(
            left: metrics.spacingXs,
            right: metrics.spacingMd,
          ),
          child: Row(
            spacing: metrics.spacingLg,
            children: [
              SizedBox(
                width: _Columns.server * scale,
                child: Row(
                  spacing: metrics.spacingXs,
                  children: [
                    GlyphSlot(
                      icon: tokens.icons.vpnLock,
                      size: AutoChoiceRow.leadGlyphSize,
                      box: AutoChoiceRow.flagWidth,
                      color: colors.fg,
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: metrics.spacing2xs,
                        children: [
                          Text(
                            translations.serverSelection.auto.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.typography.label.copyWith(
                              color: colors.fg,
                            ),
                          ),
                          Text(
                            translations.serverSelection.auto
                                .strategyAllProviders(
                                  strategy: balancerStrategyText(
                                    strategy,
                                    translations,
                                  ),
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.typography.bodyS.copyWith(
                              color: colors.mutedFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: _Columns.ping * scale,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: PingBadge(
                    milliseconds: bestPingOf(servers),
                    showUnit: false,
                  ),
                ),
              ),
              SizedBox(
                width: _Columns.protocol * scale,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child:
                      first == null
                          ? null
                          : ProtocolLine(
                            protocol: first.protocol,
                            transport: first.transport,
                          ),
                ),
              ),
              SizedBox(
                width: _Columns.updated * scale,
                child: Text(
                  '-',
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: tokens.typography.codeS.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
              ),
              MenuSlot(items: menuItems),
            ],
          ),
        ),
      ),
    );
  }
}

/// K12's server line: no ring at rest, and every column, the ⋮ slot included,
/// holds the head's width.
class _ServerLine extends StatelessWidget {
  const _ServerLine({
    required this.server,
    required this.ground,
    required this.updated,
    required this.selected,
    required this.renaming,
    required this.menuItems,
    required this.onTap,
    required this.onRenamed,
    required this.onRenameCancelled,
  });

  static const height = 40.0;

  final SavedServer server;

  /// When the server's list was last fetched, or when the user added it.
  final DateTime? updated;

  /// What the line rests on: `bg`, or the green of the in-use panel.
  final Color ground;
  final bool selected;
  final bool renaming;
  final List<GlitchMenuItem> menuItems;
  final VoidCallback onTap;
  final ValueChanged<String> onRenamed;
  final VoidCallback onRenameCancelled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;

    return GlitchSurface(
      calm: ground,
      hovered: colors.surface,
      pressed: colors.surface2,
      picked: selected,
      onTap: renaming ? null : onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundCard),
            boxShadow:
                selected
                    ? [
                      BoxShadow(color: colors.accentGreen, spreadRadius: scale),
                    ]
                    : null,
          ),
      child: SizedBox(
        height: height * scale,
        child: Padding(
          padding: EdgeInsets.only(
            left: metrics.spacingXs,
            right: metrics.spacingMd,
          ),
          child: Row(
            spacing: metrics.spacingLg,
            children: [
              SizedBox(
                width: _Columns.server * scale,
                child: Row(
                  spacing: metrics.spacingXs,
                  children: [
                    CountryFlag.row(countryCode: server.countryCode),
                    Expanded(
                      child:
                          renaming
                              ? InlineNameField(
                                initialValue: server.name,
                                onSubmitted: onRenamed,
                                onCancelled: onRenameCancelled,
                              )
                              : Text(
                                server.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.typography.label.copyWith(
                                  color: colors.fg,
                                ),
                              ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: _Columns.ping * scale,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: PingBadge(
                    milliseconds: server.lastPingMs,
                    showUnit: false,
                  ),
                ),
              ),
              SizedBox(
                width: _Columns.protocol * scale,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ProtocolLine(
                    protocol: server.protocol,
                    transport: server.transport,
                  ),
                ),
              ),
              SizedBox(
                width: _Columns.updated * scale,
                child: Text(
                  updated == null ? '-' : formatDate(updated!.toLocal()),
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: tokens.typography.codeS.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
              ),
              MenuSlot(items: menuItems),
            ],
          ),
        ),
      ),
    );
  }
}
