// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/server_display_name.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_picked.dart';
import '../../../core/ui/glitch_table_head.dart';
import '../../../core/ui/glitch_table_head_label.dart';
import '../../../core/ui/resizable_table.dart';
import '../../../core/ui/table_column_layout.dart';
import '../../../core/ui/badges/ping_badge.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_focus_group.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_lazy_sliver.dart';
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
import '../../../data/data_providers.dart';
import '../../../data/repositories/table_column_widths.dart';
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
import 'edit_config_panel.dart';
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

  /// The table's width at which its columns still fit.
  static double minimumWidth(GlitchMetrics metrics) =>
      TableColumns.reservedWidth(metrics) +
      TableColumns.columns.fold<double>(
            0,
            (total, column) => total + column.minimumWidth,
          ) *
          metrics.scale;

  /// The width the table needs for its default columns.
  static double preferredWidth(GlitchMetrics metrics) =>
      TableColumns.reservedWidth(metrics) +
      TableColumns.columns.fold<double>(
            0,
            (total, column) => total + column.defaultWidth,
          ) *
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

  /// [membersKeepingUnmarked] kept until the group, the groups or the
  /// unmarked ids change.
  final _keptMembers = <GroupKey, _KeptMembers>{};

  /// [rankedMembers] kept until the members, the query or the held order change.
  final _keptRanked = <GroupKey, _KeptRanked>{};

  /// Every server and the groups that show for the query, kept until the
  /// groups or the query change: a build asks for both, and a search scans
  /// each group's servers to tell.
  List<ServerGroup>? _readGroups;
  String? _readQuery;
  List<SavedServer> _servers = const [];
  List<ServerGroup> _shownGroups = const [];

  /// The lines of the body, kept until the rows they draw change.
  List<_BodyLine>? _keptLines;
  List<Object?>? _lineStamp;

  /// Sections whose left-out servers are open. The line widget unmounts when
  /// its row leaves the cache, so the open section lives here.
  bool _autoLeftOutOpen = false;
  final _openGroups = <GroupKey>{};

  void _toggleAutoLeftOut() =>
      setState(() => _autoLeftOutOpen = !_autoLeftOutOpen);

  void _toggleGroupLeftOut(GroupKey key) => setState(() {
    if (!_openGroups.add(key)) _openGroups.remove(key);
  });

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
  bool _showsGroup(ServerGroup group, List<String> words) =>
      words.isNotEmpty
          ? group.servers.any((server) => serverMatchesQuery(server, words))
          : group.kind != ServerGroupKind.user || group.members.isNotEmpty;

  void _readServers(List<ServerGroup> groups, List<String> words) {
    if (identical(_readGroups, groups) && _readQuery == _query) return;
    _readGroups = groups;
    _readQuery = _query;
    _servers = allServers(groups);
    _shownGroups = [
      for (final group in groups)
        if (_showsGroup(group, words)) group,
    ];
  }

  List<GroupMember> _membersOf(ServerGroup group, List<ServerGroup> groups) {
    final unmarked = _unmarkedIds[group.key];
    final cached = _keptMembers[group.key];
    if (cached != null &&
        identical(cached.group, group) &&
        identical(cached.groups, groups) &&
        _sameUnmarked(cached.unmarked, unmarked)) {
      return cached.members;
    }
    final ids = unmarked ?? const <int>{};
    final members = membersKeepingUnmarked(group, groups, ids);
    _keptMembers[group.key] = _KeptMembers(
      group: group,
      groups: groups,
      unmarked: unmarked == null ? const <int>{} : Set<int>.of(unmarked),
      members: members,
    );
    return members;
  }

  /// A folded group's rows are not drawn, so they are not ranked.
  List<GroupMember> _rankedOf(GroupKey key, List<GroupMember> members) {
    final held = heldServerOrder;
    final cached = _keptRanked[key];
    if (cached != null &&
        identical(cached.members, members) &&
        cached.query == _query &&
        identical(cached.held, held)) {
      return cached.ranked;
    }
    final ranked = rankedMembers(key, members, _query);
    _keptRanked[key] = _KeptRanked(
      members: members,
      query: _query,
      held: held,
      ranked: ranked,
    );
    return ranked;
  }

  void _dropStaleGroups(Iterable<GroupKey> keys) {
    final live = keys.toSet();
    _keptMembers.removeWhere((key, _) => !live.contains(key));
    _keptRanked.removeWhere((key, _) => !live.contains(key));
  }

  bool _sameUnmarked(Set<int> cached, Set<int>? current) {
    if (current == null) return cached.isEmpty;
    return cached.length == current.length && cached.containsAll(current);
  }

  List<_BodyLine> _bodyLines({
    required Map<GroupKey, List<GroupMember>> membersOf,
    required Map<GroupKey, List<SavedServer>> leftOutByGroup,
    required GlitchMetrics metrics,
    required bool searching,
    required List<SavedServer> servers,
    required bool selectedAll,
    required List<SavedServer> leftOut,
    required Map<int, SubscriptionWithProvider> subscriptions,
  }) {
    final showAuto = !searching && servers.length > 1;
    final showAutoLeftOut = showAuto && selectedAll && leftOut.isNotEmpty;
    final stamp = <Object?>[
      showAuto,
      showAutoLeftOut,
      _autoLeftOutOpen,
      selectedAll,
      leftOut,
      subscriptions,
      _query,
      _renamingServerId,
      _renamingProviderId,
      _favouritesFolded,
      _openGroups.length,
      metrics.scale,
      metrics.density,
      heldServerOrder,
      for (final group in _shownGroups) ...[
        group,
        membersOf[group.key],
        leftOutByGroup[group.key],
        _openGroups.contains(group.key),
      ],
    ];
    final kept = _keptLines;
    final previous = _lineStamp;
    if (kept != null &&
        previous != null &&
        previous.length == stamp.length &&
        _sameStamp(previous, stamp)) {
      return kept;
    }

    final lines = <_BodyLine>[];
    final rowExtent = metrics.control;
    final leftOutExtent = LeftOutLine.height * metrics.scale;
    if (showAuto) {
      final autoExtent =
          rowExtent +
          (selectedAll ? metrics.spacing2xs : 0) +
          (showAutoLeftOut ? leftOutExtent : 0) +
          (_autoLeftOutOpen && showAutoLeftOut ? 0 : metrics.spacingXs);
      lines.add(
        _BodyLine(const ValueKey('auto'), autoExtent, (context) {
          return _AutoBlock(
            servers: servers,
            selected: selectedAll,
            leftOut: leftOut,
            expanded: _autoLeftOutOpen,
            onToggleLeftOut: _toggleAutoLeftOut,
            padBottom: !(_autoLeftOutOpen && showAutoLeftOut),
            onTap: () => _pick((controller) => controller.selectAllProviders()),
          );
        }),
      );
      if (_autoLeftOutOpen && showAutoLeftOut) {
        _addLeftOutRows(
          lines,
          leftOut,
          extent: leftOutExtent,
          padLast: metrics.spacingXs,
          keyOf: (server) => ValueKey(('auto-left-out', server.id)),
        );
      }
    }
    for (final group in _shownGroups) {
      final members = membersOf[group.key]!;
      final folded =
          !searching && (group.provider?.folded ?? _favouritesFolded);
      final ranked =
          folded ? const <GroupMember>[] : _rankedOf(group.key, members);
      final provider = group.provider;
      final groupLeftOut = leftOutByGroup[group.key] ?? const <SavedServer>[];
      final leftOutOpen =
          groupLeftOut.isNotEmpty && _openGroups.contains(group.key);
      final headerLast = ranked.isEmpty && !leftOutOpen;
      final headerExtent =
          metrics.listRow +
          (groupLeftOut.isNotEmpty ? leftOutExtent : 0) +
          (headerLast ? metrics.spacingXs : 0);
      lines.add(
        _BodyLine(ValueKey(('head', group.key)), headerExtent, (context) {
          return _GroupTable(
            group: group,
            members: members,
            leftOut: groupLeftOut,
            expanded: leftOutOpen,
            onToggleLeftOut: () => _toggleGroupLeftOut(group.key),
            subscriptions: subscriptions,
            folded: folded,
            padBottom: headerLast,
            renamingProvider:
                provider != null && _renamingProviderId == provider.id,
            onToggle:
                () => switch (provider) {
                  final provider? => _toggle(provider),
                  null => _toggleBuiltIn(group),
                },
            onPickBalancer:
                () => _pick(
                  (controller) => controller.selectGroupAuto(group.key),
                ),
            onStartRenameProvider: switch (provider) {
              final provider? =>
                () => setState(() => _renamingProviderId = provider.id),
              null => null,
            },
            onRenameProvider: switch (provider) {
              final provider? => (name) => _renameProvider(provider.id, name),
              null => null,
            },
            onCancelRename: _stopRenaming,
          );
        }),
      );
      if (leftOutOpen) {
        _addLeftOutRows(
          lines,
          groupLeftOut,
          extent: leftOutExtent,
          padLast: ranked.isEmpty ? metrics.spacingXs : 0,
          keyOf: (server) => ValueKey(('left-out', group.key, server.id)),
        );
      }
      for (var index = 0; index < ranked.length; index++) {
        final member = ranked[index];
        final last = index == ranked.length - 1;
        lines.add(
          _BodyLine(
            ValueKey((group.key, member.server.id)),
            rowExtent + (last ? metrics.spacingXs : 0),
            (context) {
              final row = _ServerRow(
                server: member.server,
                group: group.key,
                owner: member.owner,
                subscription: subscriptions[member.owner.id],
                providerName:
                    group.kind.namesOwnerOnRows
                        ? providerDisplayName(context.t, member.owner)
                        : null,
                renamingServerId: _renamingServerId,
                onPickServer:
                    (id) => _pick(
                      (controller) => controller.selectServer(
                        id,
                        pickedFrom: pickedFromOf(group.key),
                      ),
                    ),
                onStartRenameServer:
                    (id) => setState(() => _renamingServerId = id),
                onRenameServer: _renameServer,
                onCancelRename: _stopRenaming,
                onUnmarking:
                    member.isReference
                        ? () => setState(
                          () => _unmarkedIds
                              .putIfAbsent(group.key, () => {})
                              .add(member.server.id),
                        )
                        : null,
                heldUnstarred: member.heldUnstarred,
              );
              if (!last) return row;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: context.tokens.metrics.spacingXs,
                ),
                child: row,
              );
            },
          ),
        );
      }
    }
    _keptLines = lines;
    _lineStamp = stamp;
    return lines;
  }

  bool _sameStamp(List<Object?> previous, List<Object?> stamp) {
    for (var index = 0; index < stamp.length; index++) {
      final kept = previous[index];
      final next = stamp[index];
      if (!identical(kept, next) && kept != next) return false;
    }
    return true;
  }

  void _addLeftOutRows(
    List<_BodyLine> lines,
    List<SavedServer> servers, {
    required double extent,
    required double padLast,
    required LocalKey Function(SavedServer server) keyOf,
  }) {
    for (var index = 0; index < servers.length; index++) {
      final server = servers[index];
      final last = index == servers.length - 1;
      final pad = last ? padLast : 0.0;
      lines.add(
        _BodyLine(keyOf(server), extent + pad, focusable: false, (context) {
          final row = LeftOutServerRow(
            server: server,
            placement: LeftOutPlacement.table,
          );
          if (pad == 0) return row;
          return Padding(padding: EdgeInsets.only(bottom: pad), child: row);
        }),
      );
    }
  }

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
    _dropStaleGroups([for (final group in groups) group.key]);
    final membersOf = {
      for (final group in groups) group.key: _membersOf(group, groups),
    };

    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final selectedAll = ref.watch(
      homeControllerProvider.select((home) => home.selectedAllProviders),
    );
    final words = queryWords(_query);
    final searching = words.isNotEmpty;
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
    _readServers(groups, words);
    final servers = _servers;
    final serverCount = servers.length;
    final leftOut =
        selectedAll
            ? ref.watch(autoLeftOutProvider).servers
            : const <SavedServer>[];
    final leftOutByGroup = {
      for (final group in groups)
        group.key: ref.watch(groupAutoLeftOutProvider(group.key)).servers,
    };
    final lines =
        serverCount == 0
            ? const <_BodyLine>[]
            : _bodyLines(
              membersOf: membersOf,
              leftOutByGroup: leftOutByGroup,
              metrics: metrics,
              searching: searching,
              servers: servers,
              selectedAll: selectedAll,
              leftOut: leftOut,
              subscriptions: subscriptions,
            );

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
                        child: CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.symmetric(
                                horizontal: metrics.spacingSm,
                              ),
                              sliver: GlitchLazySliver(
                                itemCount: lines.length,
                                gap: 0,
                                itemExtentAt: (index) => lines[index].extent,
                                itemFocusable:
                                    (index) => lines[index].focusable,
                                wrapsBeforeRows: false,
                                itemKey: (index) => lines[index].key,
                                itemBuilder:
                                    (context, index) =>
                                        lines[index].build(context),
                              ),
                            ),
                          ],
                        ),
                      ),
            ),
          ),
        ],
      ),
    );

    return ResizableTable(
      table: StoredTable.servers,
      columns: TableColumns.columns,
      reservedWidth: TableColumns.reservedWidth(metrics),
      child: table,
    );
  }
}

/// The servers table's captions, and the padding that ends its head where
/// a line's actions begin.
class ServersTableHead extends StatelessWidget {
  const ServersTableHead({super.key});

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final translations = context.t;

    return GlitchTableHead(
      gap: TableColumns.gutter(metrics),
      padding: EdgeInsets.only(
        left: metrics.spacingXs,
        right: ServersTable._headEndPadding(metrics),
      ),
      captions: {
        TableColumns.serverId: GlitchTableHeadLabel(
          translations.serverSelection.table.server,
        ),
        ServersTableColumn.ping.name: GlitchTableHeadLabel(
          translations.serverSelection.table.ping,
          textAlign: TextAlign.right,
        ),
        ServersTableColumn.protocol.name: GlitchTableHeadLabel(
          translations.connectionInfo.protocol,
        ),
        ServersTableColumn.updated.name: GlitchTableHeadLabel(
          translations.serverSelection.table.updated,
          textAlign: TextAlign.right,
        ),
      },
    );
  }
}

/// A group's head. Its lines are built beside it, so a long group builds the
/// ones in view. A provider's group and Favourites are this one widget; what
/// differs is asked of the group's kind. The group the tunnel runs through is
/// told by its selected Automatic chip alone.
class _GroupTable extends ConsumerWidget {
  const _GroupTable({
    required this.group,
    required this.members,
    required this.leftOut,
    required this.expanded,
    required this.onToggleLeftOut,
    required this.subscriptions,
    required this.folded,
    required this.padBottom,
    required this.renamingProvider,
    required this.onToggle,
    required this.onPickBalancer,
    required this.onStartRenameProvider,
    required this.onRenameProvider,
    required this.onCancelRename,
  });

  final ServerGroup group;

  /// The group's members and the servers unstarred in this list.
  final List<GroupMember> members;
  final List<SavedServer> leftOut;
  final bool expanded;
  final VoidCallback onToggleLeftOut;
  final Map<int, SubscriptionWithProvider> subscriptions;
  final bool folded;

  /// The gap under the group, when this head is its last line.
  final bool padBottom;
  final bool renamingProvider;
  final VoidCallback onToggle;
  final VoidCallback onPickBalancer;

  /// Null for a group with no row of its own to rename.
  final VoidCallback? onStartRenameProvider;
  final ValueChanged<String>? onRenameProvider;
  final VoidCallback onCancelRename;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final provider = group.provider;
    final name = serverGroupTitle(translations, group);
    final subscription = provider == null ? null : subscriptions[provider.id];
    final empty = members.isEmpty;
    final inert = group.key.isBuiltIn && empty;
    final chipSelected = ref.watch(
      homeControllerProvider.select(
        (home) => home.selectedGroupAuto == group.key,
      ),
    );
    final measuring = ref.watch(
      homeControllerProvider.select((home) => home.pinging.contains(group.key)),
    );
    final refreshingId = provider?.id;
    final refreshing = ref.watch(
      homeControllerProvider.select(
        (home) =>
            refreshingId != null && home.refreshing.contains(refreshingId),
      ),
    );

    final head = GlitchFocusGroup(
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
            chipSelected: chipSelected,
            pingLabel:
                group.kind.labelsPingAll
                    ? translations.serverSelection.pingAll
                    : translations.serverSelection.summary.checkPing,
            measuring: measuring,
            onMeasurePings:
                empty ? null : () => measureGroupPings(context, ref, group.key),
            refreshing: refreshing,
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
            servers: leftOut,
            expanded: expanded,
            onToggle: onToggleLeftOut,
            placement: LeftOutPlacement.table,
          ),
        ],
      ),
    );
    if (!padBottom) return head;
    return Padding(
      padding: EdgeInsets.only(bottom: context.tokens.metrics.spacingXs),
      child: head,
    );
  }
}

/// A server's line with its options: the menu of its favourite, its ping and,
/// for one the user pasted, Rename, Edit config, Share and Delete.
/// [providerName] follows the name where the line stands outside its own
/// group; [onUnmarking] runs before the star of a favourite held by reference
/// is pressed. [group] is the list the line stands in: the choice remembers
/// it, and only that list marks the server chosen.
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
        onEditConfig: ownConfigs ? () => showEditConfig(context, server) : null,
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

/// K12's Auto line, with the gap under it and the left-out line when Auto
/// across providers is the choice.
class _AutoBlock extends StatelessWidget {
  const _AutoBlock({
    required this.servers,
    required this.selected,
    required this.leftOut,
    required this.expanded,
    required this.onToggleLeftOut,
    required this.padBottom,
    required this.onTap,
  });

  final List<SavedServer> servers;
  final bool selected;
  final List<SavedServer> leftOut;
  final bool expanded;
  final VoidCallback onToggleLeftOut;
  final bool padBottom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return Padding(
      padding: EdgeInsets.only(bottom: padBottom ? metrics.spacingXs : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.spacing2xs,
        children: [
          _AutoLine(servers: servers, selected: selected, onTap: onTap),
          if (selected)
            LeftOutLine(
              servers: leftOut,
              expanded: expanded,
              onToggle: onToggleLeftOut,
              placement: LeftOutPlacement.table,
            ),
        ],
      ),
    );
  }
}

/// K12's Auto line shares the ping, protocol and action columns with servers.
/// The ping is [bestPingOf]; the protocol is that server's.
class _AutoLine extends StatelessWidget {
  const _AutoLine({
    required this.servers,
    required this.selected,
    required this.onTap,
  });

  final List<SavedServer> servers;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final ping = bestPingOf(servers);
    final fastest = _serverAtBestPing(servers, ping);

    return _TableLine(
      height: tokens.metrics.control,
      leadCell: Row(
        spacing: tokens.metrics.spacingXs,
        children: [
          GlyphSlot(
            icon: tokens.icons.vpnLock,
            size: AutoChoiceRow.leadGlyphSize,
            box: CountryFlag.rowWidth,
            color: colors.fg,
          ),
          Expanded(
            child: ChoiceTitle(title: translations.serverSelection.auto.title),
          ),
        ],
      ),
      pingMilliseconds: ping,
      protocol:
          fastest == null
              ? null
              : ProtocolLine(
                protocol: fastest.protocol,
                rawLink: fastest.rawLink,
                compact: true,
                transport: fastest.transport,
              ),
      updated: '-',
      selected: selected,
      onTap: onTap,
    );
  }
}

/// The server whose ping [best] is, the earliest in [servers] when several
/// share it. [best] null is none measured, and the earliest server stands in
/// the protocol column.
SavedServer? _serverAtBestPing(List<SavedServer> servers, int? best) {
  if (best == null) return servers.firstOrNull;
  for (final server in servers) {
    if (server.lastPingMs == best) return server;
  }
  return null;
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
    final columns = TableColumnLayoutScope.of(context);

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
                columns.cell(TableColumns.serverId, leadCell),
                if (!spanned) ...[
                  columns.cell(
                    ServersTableColumn.ping.name,
                    Align(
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
                  columns.cell(
                    ServersTableColumn.protocol.name,
                    Align(alignment: Alignment.centerLeft, child: protocol),
                  ),
                  columns.cell(
                    ServersTableColumn.updated.name,
                    Text(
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

class _BodyLine {
  const _BodyLine(this.key, this.extent, this.build, {this.focusable = true});

  final LocalKey key;
  final double extent;

  /// Whether the line holds a control. A left-out server's line only displays.
  final bool focusable;
  final Widget Function(BuildContext context) build;
}

class _KeptMembers {
  const _KeptMembers({
    required this.group,
    required this.groups,
    required this.unmarked,
    required this.members,
  });

  final ServerGroup group;
  final List<ServerGroup> groups;
  final Set<int> unmarked;
  final List<GroupMember> members;
}

class _KeptRanked {
  const _KeptRanked({
    required this.members,
    required this.query,
    required this.held,
    required this.ranked,
  });

  final List<GroupMember> members;
  final String query;
  final Map<Object?, List<int>>? held;
  final List<GroupMember> ranked;
}
