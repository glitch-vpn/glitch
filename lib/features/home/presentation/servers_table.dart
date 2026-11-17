// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../data/server_display_name.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_motion.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_picked.dart';
import '../../../core/ui/glitch_table_head_label.dart';
import '../../../core/ui/badges/ping_badge.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_focus_group.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/inline_name_field.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/servers_table_column_widths.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/auto_left_out.dart';
import '../application/home_notifier.dart';
import '../application/live_node.dart';
import '../../../data/server_choice.dart';
import 'add_config_panel.dart';
import '../../../core/ui/choice_rows.dart';
import 'every_provider_actions.dart';
import 'left_out_line.dart';
import 'server_actions.dart';
import 'share_server.dart';
import 'subscription_details_body.dart';
import 'table_columns.dart';

/// The advanced home's left column: the search across every server, K5's head
/// and K12's groups under it. A fold is the user's and stays across restarts.
class ServersTable extends ConsumerStatefulWidget {
  const ServersTable({super.key});

  /// The table's width at which its columns still fit; the advanced home hands
  /// the details column no more than what this leaves.
  static double minimumWidth(GlitchMetrics metrics) =>
      TableColumns.fixedWidth(metrics) +
      (TableColumns.serverMinimum +
              TableColumns.ping +
              TableColumns.protocol +
              TableColumns.updated) *
          metrics.scale;

  /// The head ends where the ⋮ slot and the line's end padding begin.
  static double _headEndPadding(GlitchMetrics metrics) =>
      TableColumns.menuCell(metrics) + metrics.spacingMd;

  @override
  ConsumerState<ServersTable> createState() => _ServersTableState();
}

class _ServersTableState extends ConsumerState<ServersTable> {
  String _query = '';
  int? _renamingProviderId;
  int? _renamingServerId;

  /// The widths while a column is being dragged, and until the store holds
  /// them: the lines follow the pointer without a write for every move.
  ServersTableColumnWidths? _liveWidths;

  ServersTableColumnWidths get _storedWidths =>
      ref.read(serversTableColumnWidthsProvider).value ??
      const ServersTableColumnWidths();

  void _resizeColumn((ServersTableColumn, double) resize) {
    final (column, width) = resize;
    setState(
      () =>
          _liveWidths = (_liveWidths ?? _storedWidths).withWidth(
            column,
            width.roundToDouble(),
          ),
    );
  }

  /// Writes the dragged widths. A column left at its default width holds no
  /// entry, so it follows the default again if that ever changes.
  Future<void> _endResize(ServersTableColumn column) async {
    final live = _liveWidths;
    if (live == null) return;
    final width = live.of(column);
    final settled =
        width == TableColumns.defaultWidth(column)
            ? live.withWidth(column, null)
            : live;
    setState(() => _liveWidths = settled);
    await _store(settled);
  }

  Future<void> _resetColumn(ServersTableColumn column) async {
    final reset = (_liveWidths ?? _storedWidths).withWidth(column, null);
    setState(() => _liveWidths = reset);
    await _store(reset);
  }

  Future<void> _store(ServersTableColumnWidths widths) async {
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(settingsRepositoryProvider)
        .setServersTableColumnWidths(widths);
    if (!mounted) return;
    report(result);
    if (result is Err || _liveWidths == _storedWidths) {
      setState(() => _liveWidths = null);
    }
  }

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
    final groups = ref.watch(configGroupsProvider);

    if (groups case AsyncValue(:final error?)) {
      return Center(child: StoreFailureCard(error: error));
    }
    final loaded = groups.value;
    if (loaded == null) return const Center(child: GlitchLoader());

    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final home = ref.watch(homeControllerProvider);
    final preferences = ref.watch(preferencesProvider).value;
    final availableEngines =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};
    final searching = _query.trim().isNotEmpty;
    final serverCount = loaded.fold(
      0,
      (sum, group) => sum + group.servers.length,
    );

    ref.listen(serversTableColumnWidthsProvider, (_, stored) {
      if (stored.value == _liveWidths) setState(() => _liveWidths = null);
    });
    final storedWidths =
        ref.watch(serversTableColumnWidthsProvider).value ??
        const ServersTableColumnWidths();

    // The search and the body take explicit places: by position alone, rows
    // scrolled above the search field would come before it.
    final table = FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FocusTraversalOrder(
            order: const NumericFocusOrder(0),
            child: Padding(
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
                  Row(
                    spacing: metrics.spacingXs,
                    children: [
                      Expanded(
                        child: GlitchSearchField(
                          placeholder: translations.serverSelection.search.all,
                          onChanged: (query) => setState(() => _query = query),
                        ),
                      ),
                      if (serverCount > 0)
                        EveryProviderActions(spacing: metrics.spacingXs),
                    ],
                  ),
                  const ServersTableHead(),
                ],
              ),
            ),
          ),
          Expanded(
            child: FocusTraversalOrder(
              order: const NumericFocusOrder(1),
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
                      : GlitchRevealKeyboardFocus(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: metrics.spacingSm,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!searching && serverCount > 1)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: metrics.spacingXs,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: metrics.spacing2xs,
                                    children: [
                                      _AutoLine(
                                        servers: serversByPing(
                                          allServers(loaded),
                                        ),
                                        strategy: autoStrategyText(
                                          translations,
                                          preferences,
                                          autoPoolEngine(
                                            allServers(loaded),
                                            preferences?.engineMode ??
                                                EngineMode.auto,
                                            available: availableEngines,
                                          ),
                                        ),
                                        selected: home.selectedAllProviders,
                                        onTap:
                                            () => _pick(
                                              (controller) =>
                                                  controller
                                                      .selectAllProviders(),
                                            ),
                                      ),
                                      if (home.selectedAllProviders)
                                        LeftOutLine(
                                          servers:
                                              ref
                                                  .watch(autoLeftOutProvider)
                                                  .servers,
                                          placement: LeftOutPlacement.table,
                                        ),
                                    ],
                                  ),
                                ),
                              for (final group in loaded)
                                if (searching
                                    ? group.servers.any(
                                      (server) =>
                                          serverMatchesQuery(server, _query),
                                    )
                                    // The group of own configs has no header of its
                                    // own to draw until it holds one.
                                    : group.provider.kind !=
                                            ProviderKind.manual ||
                                        group.servers.isNotEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      bottom: metrics.spacingXs,
                                    ),
                                    child: _GroupTable(
                                      group: group,
                                      subscription:
                                          subscriptions[group.provider.id],
                                      servers: serversByPing([
                                        for (final server in group.servers)
                                          if (serverMatchesQuery(
                                            server,
                                            _query,
                                          ))
                                            server,
                                      ]),
                                      folded:
                                          !searching && group.provider.folded,
                                      balancerSelected:
                                          home.selectedBalancerProviderId ==
                                          group.provider.id,
                                      selectedServerId: home.selectedServerId,
                                      renamingProvider:
                                          _renamingProviderId ==
                                          group.provider.id,
                                      renamingServerId: _renamingServerId,
                                      onToggle: () => _toggle(group.provider),
                                      onPickBalancer:
                                          () => _pick(
                                            (controller) =>
                                                controller.selectBalancer(
                                                  group.provider.id,
                                                ),
                                          ),
                                      onPickServer:
                                          (id) => _pick(
                                            (controller) =>
                                                controller.selectServer(id),
                                          ),
                                      onStartRenameProvider:
                                          () => setState(
                                            () =>
                                                _renamingProviderId =
                                                    group.provider.id,
                                          ),
                                      onRenameProvider:
                                          (name) => _renameProvider(
                                            group.provider.id,
                                            name,
                                          ),
                                      onStartRenameServer:
                                          (id) => setState(
                                            () => _renamingServerId = id,
                                          ),
                                      onRenameServer: _renameServer,
                                      onCancelRename: _stopRenaming,
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder:
          (context, constraints) => ServersTableColumnsScope(
            columns: ServersTableColumns.resolve(
              widths: _liveWidths ?? storedWidths,
              tableWidth: constraints.maxWidth,
              metrics: metrics,
              onResize: _resizeColumn,
              onResizeEnd: _endResize,
              onReset: _resetColumn,
            ),
            child: table,
          ),
    );
  }
}

/// K5's head: the columns' captions over a `border` rule, and the handle at the
/// left edge of each resizable column.
class ServersTableHead extends StatelessWidget {
  const ServersTableHead({super.key});

  static const height = 24.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final translations = context.t;
    final columns = ServersTableColumnsScope.of(context);

    Widget caption(ServersTableColumn column, String text) => SizedBox(
      width: columns.widthOf(column),
      child: GlitchTableHeadLabel(
        text,
        textAlign:
            column == ServersTableColumn.protocol
                ? TextAlign.left
                : TextAlign.right,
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
          padding: EdgeInsets.only(
            left: metrics.spacingXs,
            right: ServersTable._headEndPadding(metrics),
          ),
          child: Row(
            children: [
              Expanded(
                child: GlitchTableHeadLabel(
                  translations.serverSelection.table.server,
                ),
              ),
              _ColumnHandle(column: ServersTableColumn.ping, columns: columns),
              caption(
                ServersTableColumn.ping,
                translations.serverSelection.table.ping,
              ),
              _ColumnHandle(
                column: ServersTableColumn.protocol,
                columns: columns,
              ),
              caption(
                ServersTableColumn.protocol,
                translations.connectionInfo.protocol,
              ),
              _ColumnHandle(
                column: ServersTableColumn.updated,
                columns: columns,
              ),
              caption(
                ServersTableColumn.updated,
                translations.serverSelection.table.updated,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The edge of a resizable column, in the gap before it: a hairline that the
/// user drags to the left to widen the column, or double clicks to put its
/// default width back. The pointer holds the column's left edge, which the
/// server column gives way to.
class _ColumnHandle extends StatefulWidget {
  const _ColumnHandle({required this.column, required this.columns});

  final ServersTableColumn column;
  final ServersTableColumns columns;

  @override
  State<_ColumnHandle> createState() => _ColumnHandleState();
}

class _ColumnHandleState extends State<_ColumnHandle> {
  bool _hovered = false;
  bool _dragging = false;
  double _startWidth = 0;
  double _startX = 0;

  void _start(DragStartDetails details) {
    _startWidth = widget.columns.widthOf(widget.column);
    _startX = details.globalPosition.dx;
    setState(() => _dragging = true);
  }

  void _update(DragUpdateDetails details) {
    final scale = context.tokens.metrics.scale;
    final scaledWidth = _startWidth - (details.globalPosition.dx - _startX);
    widget.columns.onResize?.call((
      widget.column,
      widget.columns.clamp(widget.column, scaledWidth / scale),
    ));
  }

  void _end() {
    setState(() => _dragging = false);
    widget.columns.onResizeEnd?.call(widget.column);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final hairline = switch ((_dragging, _hovered)) {
      (true, _) => colors.fg,
      (_, true) => colors.mutedFg,
      _ => colors.border,
    };

    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: _start,
        onHorizontalDragUpdate: _update,
        onHorizontalDragEnd: (_) => _end(),
        onHorizontalDragCancel: _end,
        onDoubleTap: () => widget.columns.onReset?.call(widget.column),
        child: SizedBox(
          width: TableColumns.gutter(metrics),
          height: ServersTableHead.height * metrics.scale,
          child: Center(
            child: AnimatedContainer(
              duration: GlitchMotion.stateDuration,
              curve: GlitchMotion.stateCurve,
              color: hairline,
              width: metrics.scale,
              height: _hairlineHeight * metrics.scale,
            ),
          ),
        ),
      ),
    );
  }

  /// K12's handle.
  static const _hairlineHeight = 12.0;
}

/// A provider's group: its header and, unfolded, its lines. The group the
/// tunnel runs through is told by its selected Automatic chip alone.
class _GroupTable extends ConsumerWidget {
  const _GroupTable({
    required this.group,
    required this.subscription,
    required this.servers,
    required this.folded,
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
    final translations = context.t;
    final provider = group.provider;
    final name = providerDisplayName(translations, provider);
    final ownConfigs = provider.kind == ProviderKind.manual;

    return GlitchFocusGroup(
      child: Column(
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
            measuring: ref.watch(
              homeControllerProvider.select(
                (home) => home.pinging.contains(provider.id),
              ),
            ),
            onMeasurePings:
                () => measureProviderPings(context, ref, provider.id),
            refreshing: ref.watch(
              homeControllerProvider.select(
                (home) => home.refreshing.contains(provider.id),
              ),
            ),
            onRefresh:
                ownConfigs
                    ? null
                    : () => refreshProvider(context, ref, provider.id),
            menuItems: providerMenu(
              context,
              provider: provider,
              subscription: subscription,
              name: name,
              onRename: onStartRenameProvider,
              onDelete: () => deleteProvider(context, ref, provider, name),
              onDetails: () => showSubscriptionDetails(context, provider.id),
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
                selected: selectedServerId == server.id,
                renaming: renamingServerId == server.id,
                menuItems:
                    ownConfigs
                        ? serverMenu(
                          context,
                          ref,
                          server: server,
                          onRename: () => onStartRenameServer(server.id),
                          onShare: () => showShareServer(context, server),
                          onDelete: () => deleteServer(context, ref, server),
                        )
                        : const [],
                onTap: () => onPickServer(server.id),
                onRenamed: (renamed) => onRenameServer(server.id, renamed),
                onRenameCancelled: onCancelRename,
              ),
        ],
      ),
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
    required this.measuring,
    required this.refreshing,
    required this.onRefresh,
    required this.menuItems,
    required this.onToggle,
    required this.onPickBalancer,
    required this.onMeasurePings,
    required this.onRenamed,
    required this.onRenameCancelled,
  });

  static const chevronBox = 32.0;
  final String name;
  final String count;
  final bool folded;
  final bool renaming;
  final bool showChip;
  final bool chipSelected;
  final bool measuring;

  final bool refreshing;

  /// Null for the group of the user's own configs, which has no subscription
  /// to fetch and so no button.
  final VoidCallback? onRefresh;
  final List<GlitchMenuItem> menuItems;
  final VoidCallback onToggle;
  final VoidCallback onPickBalancer;
  final VoidCallback onMeasurePings;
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
      height: metrics.listRow,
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
              GlitchTapTarget(
                focus: GlitchSurfaceFocus.outside,
                radius: metrics.roundControl,
                onTap: onToggle,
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
              Expanded(
                child: SizedBox(
                  height: metrics.scale,
                  child: ColoredBox(color: colors.border),
                ),
              ),
            ],
            if (onRefresh case final onRefresh?)
              Tooltip(
                message: context.t.accessibility.update,
                child: GlitchButton.icon(
                  icon: tokens.icons.refresh,
                  semanticLabel: context.t.accessibility.update,
                  loading: refreshing,
                  onPressed: onRefresh,
                ),
              ),
            Tooltip(
              message: context.t.serverSelection.summary.checkPing,
              child: GlitchButton.icon(
                icon: tokens.icons.measurePing,
                semanticLabel: context.t.serverSelection.summary.checkPing,
                loading: measuring,
                onPressed: onMeasurePings,
              ),
            ),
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
    final picked = GlitchPicked(colors);

    return GlitchSurface(
      calm: selected ? picked.fill : colors.bg,
      hovered: selected ? picked.fill : colors.surface,
      pressed: picked.fill,
      onTap: onTap,
      ring: selected ? picked.ring : colors.strongMuted,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundControl),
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
                color: selected ? picked.text : colors.strongMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// K12's Auto line across every provider: «Auto» over the strategy it runs
/// under, the best ping and the protocol of the server it starts on, with an
/// empty ⋮ slot. [servers] is every server, fastest first.
class _AutoLine extends StatelessWidget {
  const _AutoLine({
    required this.servers,
    required this.strategy,
    required this.selected,
    required this.onTap,
  });

  final List<SavedServer> servers;
  final String strategy;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final first = servers.firstOrNull;

    return _TableLine(
      height: tokens.metrics.listRowTall,
      leadCell: Row(
        spacing: tokens.metrics.spacingXs,
        children: [
          GlyphSlot(
            icon: tokens.icons.vpnLock,
            size: AutoChoiceRow.leadGlyphSize,
            box: CountryFlag.rowWidth,
            color: colors.fg,
          ),
          ChoiceTwoLines(
            title: translations.serverSelection.auto.title,
            subtitle: ChoiceCaption(
              text: translations.serverSelection.auto.strategyAllProviders(
                strategy: strategy,
              ),
            ),
          ),
        ],
      ),
      pingMilliseconds: bestPingOf(servers),
      protocol:
          first == null
              ? null
              : ProtocolLine(
                protocol: first.protocol,
                rawLink: first.rawLink,
                compact: true,
                transport: first.transport,
              ),
      updated: '-',
      menuItems: const [],
      selected: selected,
      onTap: onTap,
    );
  }
}

/// K12's server line: no ring at rest, and every column, the ⋮ slot included,
/// holds the head's width.
class _ServerLine extends StatelessWidget {
  const _ServerLine({
    required this.server,
    required this.updated,
    required this.selected,
    required this.renaming,
    required this.menuItems,
    required this.onTap,
    required this.onRenamed,
    required this.onRenameCancelled,
  });

  final SavedServer server;

  /// When the server's list was last fetched, or when the user added it.
  final DateTime? updated;

  final bool selected;
  final bool renaming;
  final List<GlitchMenuItem> menuItems;
  final VoidCallback onTap;
  final ValueChanged<String> onRenamed;
  final VoidCallback onRenameCancelled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return _TableLine(
      height: tokens.metrics.control,
      leadCell: Row(
        spacing: tokens.metrics.spacingXs,
        children: [
          CountryFlag.row(countryCode: server.countryCode),
          Expanded(
            child:
                renaming
                    ? InlineNameField(
                      initialValue: serverDisplayName(server),
                      onSubmitted: onRenamed,
                      onCancelled: onRenameCancelled,
                    )
                    : Text(
                      serverDisplayName(server),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.rowTitle.copyWith(
                        color: tokens.colors.fg,
                      ),
                    ),
          ),
        ],
      ),
      pingMilliseconds: server.lastPingMs,
      protocol: ProtocolLine(
        protocol: server.protocol,
        rawLink: server.rawLink,
        transport: server.transport,
        compact: true,
      ),
      updated: updated == null ? '-' : formatDate(updated!.toLocal()),
      menuItems: menuItems,
      selected: selected,
      onTap: renaming ? null : onTap,
    );
  }
}

/// The columns K12's Auto and server lines share, in the head's widths.
class _TableLine extends StatelessWidget {
  const _TableLine({
    required this.height,
    required this.leadCell,
    required this.pingMilliseconds,
    required this.protocol,
    required this.updated,
    required this.menuItems,
    required this.selected,
    required this.onTap,
  });

  /// The line's height, already scaled.
  final double height;

  /// What fills the server column.
  final Widget leadCell;
  final int? pingMilliseconds;
  final Widget? protocol;
  final String updated;
  final List<GlitchMenuItem> menuItems;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final columns = ServersTableColumnsScope.of(context);

    return GlitchFocusGroup(
      child: GlitchSurface(
        calm: colors.bg,
        hovered: colors.surface,
        pressed: colors.surface2,
        selected: selected,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(metrics.roundCard),
            ),
        child: SizedBox(
          height: height,
          child: Padding(
            padding: TableColumns.linePadding(metrics),
            child: Row(
              spacing: TableColumns.gutter(metrics),
              children: [
                Expanded(child: leadCell),
                SizedBox(
                  width: columns.widthOf(ServersTableColumn.ping),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: PingBadge(
                      milliseconds: pingMilliseconds,
                      showUnit: false,
                    ),
                  ),
                ),
                SizedBox(
                  width: columns.widthOf(ServersTableColumn.protocol),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: protocol,
                  ),
                ),
                SizedBox(
                  width: columns.widthOf(ServersTableColumn.updated),
                  child: Text(
                    updated,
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
      ),
    );
  }
}
