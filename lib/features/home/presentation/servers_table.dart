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
import '../../../core/ui/server_row_actions.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/servers_table_column_widths.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/server_group.dart';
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
import 'held_server_order.dart';
import 'server_actions.dart';
import 'send_to_tv_from_options.dart';
import 'send_to_tv_step.dart' show serverSendChoice, subscriptionSendChoice;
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
      TableColumns.actionsCell(metrics) + metrics.spacingMd;

  @override
  ConsumerState<ServersTable> createState() => _ServersTableState();
}

class _ServersTableState extends ConsumerState<ServersTable>
    with HeldServerOrder<ServersTable> {
  String _query = '';
  int? _renamingProviderId;
  int? _renamingServerId;

  /// Favourites is folded in memory only: it has no row of its own to store it.
  bool _favouritesFolded = false;

  /// Servers unmarked in each group, kept by [membersKeepingUnmarked].
  final _unmarkedIds = <GroupKey, Set<int>>{};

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

  /// With no members left the head is inert and cannot be unfolded, so a fold
  /// is not taken then.
  void _toggleBuiltIn(ServerGroup group) => setState(() {
    _unmarkedIds.remove(group.key);
    _favouritesFolded = !_favouritesFolded && group.members.isNotEmpty;
  });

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

  /// A search shows the groups that hold a match. Otherwise every group shows,
  /// Favourites empty too, so its place after Auto stays; the group of the
  /// user's own configs has no head to draw until it holds one.
  bool _showsGroup(ServerGroup group, bool searching) =>
      searching
          ? group.servers.any((server) => serverMatchesQuery(server, _query))
          : group.kind != ServerGroupKind.user || group.members.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    final stored = ref.watch(serverGroupsProvider());

    if (stored case AsyncValue(:final error?)) {
      return Center(child: StoreFailureCard(error: error));
    }
    final groups = stored.value;
    if (groups == null) return const Center(child: GlitchLoader());
    final membersOf = {
      for (final group in groups)
        group.key: membersKeepingUnmarked(
          group,
          groups,
          _unmarkedIds[group.key] ?? const {},
        ),
    };

    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final home = ref.watch(homeControllerProvider);
    final preferences = ref.watch(preferencesProvider).value;
    final availableEngines =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};
    final searching = _query.trim().isNotEmpty;
    ref.listen(serverGroupsProvider(), (_, groups) {
      final favourites = groups.value?.firstWhere(
        (group) => group.key == GroupKey.favourites,
      );
      if (favourites != null &&
          favourites.members.isEmpty &&
          _favouritesFolded) {
        setState(() => _favouritesFolded = false);
      }
    });
    final serverCount = allServers(groups).length;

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
                          onChanged:
                              (query) => setState(() {
                                _query = query;
                                releaseHeldOrder();
                              }),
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
                                          allServers(groups),
                                        ),
                                        strategy: autoStrategyText(
                                          translations,
                                          preferences,
                                          autoPoolEngine(
                                            allServers(groups),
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
                              for (final group in groups)
                                if (_showsGroup(group, searching))
                                  Padding(
                                    padding: EdgeInsets.only(
                                      bottom: metrics.spacingXs,
                                    ),
                                    child: _GroupTable(
                                      group: group,
                                      members: membersOf[group.key]!,
                                      ranked: rankedMembers(
                                        group.key,
                                        membersOf[group.key]!,
                                        _query,
                                      ),
                                      subscriptions: subscriptions,
                                      folded:
                                          !searching &&
                                          (group.provider?.folded ??
                                              _favouritesFolded),
                                      renamingProvider:
                                          group.provider != null &&
                                          _renamingProviderId ==
                                              group.provider!.id,
                                      renamingServerId: _renamingServerId,
                                      onToggle:
                                          () => switch (group.provider) {
                                            final provider? => _toggle(
                                              provider,
                                            ),
                                            null => _toggleBuiltIn(group),
                                          },
                                      onKeepUnmarked:
                                          (id) => setState(
                                            () => _unmarkedIds
                                                .putIfAbsent(
                                                  group.key,
                                                  () => {},
                                                )
                                                .add(id),
                                          ),
                                      onPickBalancer:
                                          () => _pick(
                                            (controller) => controller
                                                .selectGroupAuto(group.key),
                                          ),
                                      onPickServer:
                                          (id) => _pick(
                                            (controller) =>
                                                controller.selectServer(
                                                  id,
                                                  pickedFrom: pickedFromOf(
                                                    group.key,
                                                  ),
                                                ),
                                          ),
                                      onStartRenameProvider: switch (group
                                          .provider) {
                                        final provider? =>
                                          () => setState(
                                            () =>
                                                _renamingProviderId =
                                                    provider.id,
                                          ),
                                        null => null,
                                      },
                                      onRenameProvider: switch (group
                                          .provider) {
                                        final provider? =>
                                          (name) => _renameProvider(
                                            provider.id,
                                            name,
                                          ),
                                        null => null,
                                      },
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

/// A group of servers: its head and, unfolded, its lines. A provider's group
/// and Favourites are this one widget; what differs is asked of the group's
/// kind. The group the tunnel runs through is told by its selected Automatic
/// chip alone.
class _GroupTable extends ConsumerWidget {
  const _GroupTable({
    required this.group,
    required this.members,
    required this.ranked,
    required this.subscriptions,
    required this.folded,
    required this.renamingProvider,
    required this.renamingServerId,
    required this.onToggle,
    required this.onKeepUnmarked,
    required this.onPickBalancer,
    required this.onPickServer,
    required this.onStartRenameProvider,
    required this.onRenameProvider,
    required this.onStartRenameServer,
    required this.onRenameServer,
    required this.onCancelRename,
  });

  final ServerGroup group;

  /// The group's members and the servers unstarred in this list.
  final List<GroupMember> members;

  /// [members] that match the search, fastest first.
  final List<GroupMember> ranked;
  final Map<int, SubscriptionWithProvider> subscriptions;
  final bool folded;
  final bool renamingProvider;
  final int? renamingServerId;
  final VoidCallback onToggle;
  final void Function(int serverId) onKeepUnmarked;
  final VoidCallback onPickBalancer;
  final ValueChanged<int> onPickServer;

  /// Null for a group with no row of its own to rename.
  final VoidCallback? onStartRenameProvider;
  final ValueChanged<String>? onRenameProvider;
  final ValueChanged<int> onStartRenameServer;
  final void Function(int serverId, String name) onRenameServer;
  final VoidCallback onCancelRename;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final provider = group.provider;
    final name = serverGroupTitle(translations, group);
    final subscription = provider == null ? null : subscriptions[provider.id];
    final empty = members.isEmpty;
    final inert = group.key.isBuiltIn && empty;
    final home = ref.watch(homeControllerProvider);

    return GlitchFocusGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GroupHeader(
            name: name,
            count:
                inert
                    ? translations.serverSelection.noFavourites
                    : translations.serverSelection.serverCount(
                      n: members.length,
                    ),
            folded: folded,
            inert: inert,
            rename: switch (onRenameProvider) {
              final onSubmitted? when renamingProvider => (
                onSubmitted: onSubmitted,
                onCancelled: onCancelRename,
              ),
              _ => null,
            },
            chipSelected: home.selectedGroupAuto == group.key,
            pingLabel:
                group.kind.labelsPingAll
                    ? translations.serverSelection.pingAll
                    : translations.serverSelection.summary.checkPing,
            measuring: home.pinging.contains(group.key),
            onMeasurePings:
                empty ? null : () => measureGroupPings(context, ref, group.key),
            refreshing:
                provider != null && home.refreshing.contains(provider.id),
            onRefresh:
                provider != null && group.kind.hasSubscription
                    ? () => refreshProvider(context, ref, provider.id)
                    : null,
            menuItems:
                provider == null
                    ? null
                    : providerMenu(
                      context,
                      provider: provider,
                      subscription: subscription,
                      onRename: onStartRenameProvider,
                      onDelete:
                          () => deleteProvider(context, ref, provider, name),
                      onDetails:
                          () => showSubscriptionDetails(context, provider.id),
                      onSendToTv:
                          () => showSendToTv(
                            context,
                            subscriptionSendChoice(
                              ref.read(subscriptionRepositoryProvider),
                              provider.id,
                              name,
                            ),
                          ),
                    ),
            onToggle: onToggle,
            onPickBalancer: group.servers.length > 1 ? onPickBalancer : null,
          ),
          LeftOutLine(
            servers: ref.watch(groupAutoLeftOutProvider(group.key)).servers,
            placement: LeftOutPlacement.table,
          ),
          if (!folded)
            for (final member in ranked)
              _ServerRow(
                server: member.server,
                group: group.key,
                owner: member.owner,
                subscription: subscriptions[member.owner.id],
                providerName:
                    group.kind.namesOwnerOnRows
                        ? providerDisplayName(translations, member.owner)
                        : null,
                renamingServerId: renamingServerId,
                onPickServer: onPickServer,
                onStartRenameServer: onStartRenameServer,
                onRenameServer: onRenameServer,
                onCancelRename: onCancelRename,
                onUnmarking:
                    member.isReference
                        ? () => onKeepUnmarked(member.server.id)
                        : null,
                heldUnstarred: member.heldUnstarred,
              ),
        ],
      ),
    );
  }
}

/// A server's line with its options: the menu of its favourite, its ping and,
/// for one the user pasted, Rename, Share and Delete. [providerName] follows
/// the name where the line stands outside its own group; [onUnmarking] runs
/// before the star of a favourite held by reference is pressed. [group] is the
/// list the line stands in: the choice remembers it, and only that list marks
/// the server chosen.
class _ServerRow extends ConsumerWidget {
  const _ServerRow({
    required this.server,
    required this.group,
    required this.owner,
    required this.subscription,
    required this.renamingServerId,
    required this.onPickServer,
    required this.onStartRenameServer,
    required this.onRenameServer,
    required this.onCancelRename,
    this.providerName,
    this.onUnmarking,
    this.heldUnstarred = false,
  });

  final SavedServer server;
  final GroupKey group;
  final ConfigProvider owner;
  final SubscriptionWithProvider? subscription;
  final int? renamingServerId;
  final ValueChanged<int> onPickServer;
  final ValueChanged<int> onStartRenameServer;
  final void Function(int serverId, String name) onRenameServer;
  final VoidCallback onCancelRename;
  final String? providerName;
  final VoidCallback? onUnmarking;
  final bool heldUnstarred;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ownConfigs = owner.kind == ProviderKind.manual;
    void toggleFavourite() =>
        toggleServerFavourite(context, ref, server, onUnmarking: onUnmarking);

    return _ServerLine(
      key: ValueKey(server.id),
      server: server,
      providerName: providerName,
      updated: ownConfigs ? server.addedAt : subscription?.lastSuccessAt,
      selected: ref.watch(
        homeControllerProvider.select(
          (home) => home.choosesServerIn(group, server.id),
        ),
      ),
      renaming: renamingServerId == server.id,
      pinging: ref.watch(
        homeControllerProvider.select(
          (home) => home.pingingServers.contains(server.id),
        ),
      ),
      menuItems: serverMenu(
        context,
        favourite: server.favourite,
        onToggleFavourite: toggleFavourite,
        onCheckPing: () => measureServerPing(context, ref, server),
        onRename: ownConfigs ? () => onStartRenameServer(server.id) : null,
        onShare: ownConfigs ? () => showShareServer(context, server) : null,
        onSendToTv:
            ownConfigs
                ? () => showSendToTv(context, serverSendChoice(server))
                : null,
        onDelete: ownConfigs ? () => deleteServer(context, ref, server) : null,
      ),
      onTap: () => onPickServer(server.id),
      onToggleFavourite: toggleFavourite,
      heldUnstarred: heldUnstarred,
      onRenamed: (renamed) => onRenameServer(server.id, renamed),
      onRenameCancelled: onCancelRename,
    );
  }
}

/// K12's group header: the fold chevron, the name and its count, a rule
/// across what is left, then what the group has of the pulse, the refresh, the
/// «Automatic» chip and the menu. A group without a provider's row, Favourites,
/// leaves out what belongs to a provider and names its pulse «Ping all»; with
/// nothing to show it is [inert]: no chevron and no press.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.name,
    required this.count,
    required this.folded,
    required this.measuring,
    required this.pingLabel,
    required this.onToggle,
    required this.onMeasurePings,
    this.inert = false,
    this.rename,
    this.chipSelected = false,
    this.refreshing = false,
    this.onRefresh,
    this.menuItems,
    this.onPickBalancer,
  });

  static const chevronBox = 32.0;
  final String name;
  final String count;
  final bool folded;
  final bool inert;

  /// The inline name field replaces the label and the rule while this is set.
  final ({ValueChanged<String> onSubmitted, VoidCallback onCancelled})? rename;

  /// Where the «Automatic» chip is lit; the chip itself shows with
  /// [onPickBalancer].
  final bool chipSelected;
  final bool measuring;
  final String pingLabel;

  final bool refreshing;

  /// Null for a group that has no subscription to fetch and so no button.
  final VoidCallback? onRefresh;

  /// Null for a group with no menu, which leaves no slot for one.
  final List<GlitchMenuItem>? menuItems;
  final VoidCallback onToggle;

  /// Null for a group with no balancer to pick: it shows no chip.
  final VoidCallback? onPickBalancer;

  /// Null where there is nothing to measure.
  final VoidCallback? onMeasurePings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    final chevron = GlyphSlot(
      icon: folded ? tokens.icons.expand : tokens.icons.chevronDown,
      size: GlitchMetrics.chevronGlyphSize,
      box: chevronBox,
      color: inert ? Colors.transparent : colors.fg,
    );
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacingSm,
      children: [
        chevron,
        Text(
          name,
          maxLines: 1,
          style: tokens.typography.label.copyWith(color: colors.strongMuted),
        ),
        Text(
          count,
          maxLines: 1,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      ],
    );

    return SizedBox(
      height: metrics.listRow,
      child: Padding(
        padding: EdgeInsets.only(right: metrics.spacingMd),
        child: Row(
          spacing: metrics.spacingSm,
          children: [
            if (rename case final rename?) ...[
              chevron,
              Expanded(
                child: InlineNameField(
                  initialValue: name,
                  onSubmitted: rename.onSubmitted,
                  onCancelled: rename.onCancelled,
                ),
              ),
            ] else ...[
              if (inert)
                label
              else
                GlitchTapTarget(
                  focus: GlitchSurfaceFocus.outside,
                  radius: metrics.roundControl,
                  onTap: onToggle,
                  child: label,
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
            if (onMeasurePings case final onMeasurePings?)
              Tooltip(
                message: pingLabel,
                child: GlitchButton.icon(
                  icon: tokens.icons.measurePing,
                  semanticLabel: pingLabel,
                  loading: measuring,
                  onPressed: onMeasurePings,
                ),
              ),
            if (onPickBalancer case final onPickBalancer?)
              _AutoChip(selected: chipSelected, onTap: onPickBalancer),
            if (menuItems case final menuItems?) MenuSlot(items: menuItems),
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
      selected: selected,
      onTap: onTap,
    );
  }
}

/// K12's server line: no ring at rest, and every column, the actions cell
/// included, holds the head's width. The star and the ⋮ show while the line is
/// lit (under the pointer, in keyboard focus, while its menu is open) and a
/// favourite's filled star stays; a right click opens the same menu.
class _ServerLine extends StatefulWidget {
  const _ServerLine({
    required this.server,
    required this.providerName,
    required this.updated,
    required this.selected,
    required this.renaming,
    required this.pinging,
    required this.menuItems,
    required this.onTap,
    required this.onToggleFavourite,
    required this.heldUnstarred,
    required this.onRenamed,
    required this.onRenameCancelled,
    super.key,
  });

  final SavedServer server;

  /// The provider the server belongs to, after its name, in Favourites.
  final String? providerName;

  /// When the server's list was last fetched, or when the user added it.
  final DateTime? updated;

  final bool selected;
  final bool renaming;

  /// The server's own ping runs: the loader stands in its ping slot.
  final bool pinging;
  final List<GlitchMenuItem> menuItems;
  final VoidCallback onTap;
  final VoidCallback onToggleFavourite;

  /// The line stays in Favourites after its star was removed, until the list
  /// is left.
  final bool heldUnstarred;
  final ValueChanged<String> onRenamed;
  final VoidCallback onRenameCancelled;

  @override
  State<_ServerLine> createState() => _ServerLineState();
}

class _ServerLineState extends State<_ServerLine> {
  final _menu = GlitchMenuController();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final server = widget.server;
    final name = serverDisplayName(server);

    final nameText =
        widget.providerName == null
            ? Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.rowTitle.copyWith(color: colors.fg),
            )
            : Text.rich(
              TextSpan(
                text: name,
                style: tokens.typography.rowTitle.copyWith(color: colors.fg),
                children: [
                  WidgetSpan(child: SizedBox(width: tokens.metrics.spacingXs)),
                  TextSpan(
                    text: widget.providerName,
                    style: tokens.typography.bodyS.copyWith(
                      color: colors.mutedFg,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );

    return _TableLine(
      height: tokens.metrics.control,
      leadCell: Row(
        spacing: tokens.metrics.spacingXs,
        children: [
          CountryFlag.row(countryCode: server.countryCode),
          Expanded(
            child:
                widget.renaming
                    ? InlineNameField(
                      initialValue: name,
                      onSubmitted: widget.onRenamed,
                      onCancelled: widget.onRenameCancelled,
                    )
                    : nameText,
          ),
        ],
      ),
      spanned: widget.renaming,
      pingMilliseconds: server.lastPingMs,
      pinging: widget.pinging,
      protocol: ProtocolLine(
        protocol: server.protocol,
        rawLink: server.rawLink,
        transport: server.transport,
        compact: true,
      ),
      updated:
          widget.updated == null ? '-' : formatDate(widget.updated!.toLocal()),
      actions: ServerRowActions(
        favourite: server.favourite,
        dense: true,
        outlineAtRest: widget.heldUnstarred,
        menuItems: widget.menuItems,
        menu: _menu,
        onToggleFavourite: widget.onToggleFavourite,
      ),
      selected: widget.selected,
      onTap: widget.renaming ? null : widget.onTap,
      onSecondaryTap: _menu.open,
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
    required this.selected,
    required this.onTap,
    this.onSecondaryTap,
    this.actions,
    this.pinging = false,
    this.spanned = false,
  });

  /// The line's height, already scaled.
  final double height;

  /// What fills the server column.
  final Widget leadCell;
  final int? pingMilliseconds;

  /// The loader stands in the ping column while one server's ping runs.
  final bool pinging;
  final Widget? protocol;
  final String updated;

  /// The cell that ends the line, [TableColumns.actionsWidth] wide; Auto's is
  /// empty.
  final Widget? actions;

  /// [leadCell] takes the Server through Updated columns, for the rename field:
  /// a name is not edited in the narrow Server column.
  final bool spanned;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onSecondaryTap;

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
        onSecondaryTap: onSecondaryTap,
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
                if (!spanned) ...[
                  SizedBox(
                    width: columns.widthOf(ServersTableColumn.ping),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child:
                          pinging
                              ? GlitchLoader(
                                bars: 3,
                                height: PingBadge.loaderHeight * metrics.scale,
                              )
                              : PingBadge(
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
                ],
                SizedBox(
                  width: TableColumns.actionsWidth(metrics),
                  child: actions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
