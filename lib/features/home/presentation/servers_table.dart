// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/ping_runs.dart';
import '../../../data/server_display_name.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/result.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_picked.dart';
import '../../../core/ui/glitch_table_head.dart';
import '../../../core/ui/glitch_table_head_label.dart';
import '../../../core/ui/resizable_table.dart';
import '../../../core/ui/sliver_held_heads.dart';
import '../../../core/ui/table_column_layout.dart';
import '../../../core/ui/badges/ping_badge.dart';
import '../../../core/ui/badges/server_ping_badge.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_focus_group.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/geo_files_note.dart';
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
import '../../../data/connect_cause.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/table_column_widths.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import '../application/empty_subscription.dart';
import '../application/home_notifier.dart';
import 'back_to_top.dart';
import 'connect_press.dart';
import '../application/live_node.dart';
import '../application/no_servers_step.dart';
import '../application/subscription_status.dart';
import '../application/provider_geo_files.dart';
import '../../../data/server_choice.dart';
import '../../../data/net/no_servers.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import 'add_config_panel.dart';
import '../../../core/ui/choice_rows.dart';
import 'every_provider_actions.dart';
import 'group_focus.dart';
import 'held_page_head.dart';
import 'held_server_order.dart';
import 'edit_config_panel.dart';
import 'ping_all_button.dart';
import 'server_actions.dart';
import 'send_to_tv_from_options.dart';
import 'no_servers_notice.dart';
import 'paste_subscription_link.dart';
import 'send_to_tv_step.dart' show serverSendChoice, subscriptionSendChoice;
import 'servers_table_layout.dart';
import 'share_server.dart';
import 'shelf_tiles.dart';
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
    with HeldServerOrder<ServersTable>, GroupFocus<ServersTable> {
  String _query = '';
  int? _renamingProviderId;
  int? _renamingServerId;

  /// Favourites' fold as last set here, drawn ahead of the store's answer;
  /// null while the stored one stands.
  bool? _favouritesFoldSet;
  int _favouritesFoldWrites = 0;

  /// The groups folded among the results of [_query]. A search opens every
  /// group, and a fold there is the search's own: nothing is stored.
  Set<GroupKey> _foldedResults = const {};

  final _scroll = ScrollController();

  final _unmarkedIds = <int>{};
  List<GroupMember>? _favouriteRows;

  /// [rankedMembers] kept until the members, the query or [serverRanking] change.
  final _keptRanked = <GroupKey, _KeptRanked>{};

  /// Every server and the groups that show for the query, kept until the
  /// groups or the query change: a build asks for both, and a search scans
  /// each group's servers to tell.
  List<ServerGroup>? _keptGroups;
  String? _keptQuery;
  List<SavedServer> _servers = const [];
  List<ServerGroup> _shownGroups = const [];

  /// The lines of the body, kept until the rows they draw change.
  List<_BodyLine>? _keptLines;

  /// Where [_keptLines] stand.
  ServersTableLayout? _layout;
  List<Object?>? _lineStamp;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Another query is another list, read from its first result.
  void _search(String query) => setState(() {
    _query = query;
    _foldedResults = const {};
    rankAnew();
  });

  void _toggleResult(GroupKey key) => setState(() {
    final opens = _foldedResults.contains(key);
    if (key == GroupKey.favourites && !opens) _releaseUnmarked();
    _foldedResults =
        opens ? _foldedResults.difference({key}) : {..._foldedResults, key};
  });

  /// A star cleared in Favourites keeps its row until the group is folded.
  void _releaseUnmarked() {
    _unmarkedIds.clear();
    _favouriteRows = null;
  }

  /// A write that fails gives the stored fold back, unless a later one has
  /// been asked for since.
  Future<void> _storeFavouritesFold(bool folded) async {
    final write = ++_favouritesFoldWrites;
    _favouritesFoldSet = folded;
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(settingsRepositoryProvider)
        .setFavouritesFolded(folded);
    if (result is Err && mounted && write == _favouritesFoldWrites) {
      setState(() => _favouritesFoldSet = null);
    }
    report(result);
  }

  void _toggleBuiltIn({required bool folded}) => setState(() {
    _releaseUnmarked();
    // A second press can come before the frame that draws the first.
    unawaited(_storeFavouritesFold(!(_favouritesFoldSet ?? folded)));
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

  Future<void> _pick(ServerSelection selection) =>
      pickThroughDisclosure(context, ref, selection);

  /// Whether [groups] bring Favourites in by a star given to a server the last
  /// ones held. A server that comes back with its star, as Undo brings it,
  /// leaves the fold as it was.
  bool _givesFirstStar(List<ServerGroup> groups) {
    final favourites = groupIn(groups, GroupKey.favourites);
    final kept = _keptGroups;
    if (favourites == null || kept == null) return false;
    if (groupIn(kept, GroupKey.favourites) != null) return false;
    return favourites.members.any(
      (member) => _servers.any((server) => server.id == member.server.id),
    );
  }

  void _keepShown(List<ServerGroup> groups, List<String> words) {
    if (identical(_keptGroups, groups) && _keptQuery == _query) return;
    _keptGroups = groups;
    _keptQuery = _query;
    _servers = allServers(groups);
    _shownGroups = [
      for (final group in groups)
        if (words.isEmpty || _matches(group, words)) group,
    ];
  }

  bool _matches(ServerGroup group, List<String> words) {
    final rows = _favouriteRows;
    if (group.key == GroupKey.favourites && rows != null) {
      return rows.any((row) => serverMatchesQuery(row.server, words));
    }
    return anyServerMatches(group.servers, words);
  }

  /// Keep the list open only while a row can still be starred again.
  AsyncValue<List<ServerGroup>> _watchGroups() {
    if (_unmarkedIds.isNotEmpty) {
      final open = ref.watch(serverGroupsProvider(open: GroupKey.favourites));
      final groups = open.value;
      if (groups == null || identical(groups, _keptGroups)) return open;
      final favourites = groupIn(groups, GroupKey.favourites)!;
      final rows = membersKeepingUnmarked(favourites, groups, _unmarkedIds);
      _unmarkedIds.retainAll(rows.map((row) => row.server.id));
      if (_unmarkedIds.isNotEmpty) {
        _favouriteRows = rows;
        return open;
      }
      _favouriteRows = null;
    }
    return ref.watch(serverGroupsProvider());
  }

  /// A folded group's rows are not drawn, so they are not ranked.
  List<GroupMember> _rankedOf(GroupKey key, List<GroupMember> members) {
    final cached = _keptRanked[key];
    if (cached != null &&
        identical(cached.members, members) &&
        cached.query == _query &&
        cached.ranking == serverRanking) {
      return cached.ranked;
    }
    final ranked = rankedMembers(key, members, _query);
    _keptRanked[key] = _KeptRanked(
      members: members,
      query: _query,
      ranking: serverRanking,
      ranked: ranked,
    );
    return ranked;
  }

  void _dropStaleGroups(Iterable<GroupKey> keys) {
    final live = keys.toSet();
    _keptRanked.removeWhere((key, _) => !live.contains(key));
  }

  List<_BodyLine> _bodyLines({
    required GlitchMetrics metrics,
    required bool searching,
    required List<SavedServer> servers,
    required bool selectedAll,
    required Map<int, SubscriptionWithProvider> subscriptions,
    required List<ServerGroup> groups,

    /// The subscription whose reason stands whole under the lines.
    required ServerGroup? noticed,
    required bool killSwitchHolds,
    required bool favouritesFolded,
  }) {
    final showAuto = !searching && servers.length > 1;
    final stamp = <Object?>[
      showAuto,
      selectedAll,
      subscriptions,
      _query,
      _renamingServerId,
      _renamingProviderId,
      favouritesFolded,
      _foldedResults,
      metrics.scale,
      metrics.density,
      _favouriteRows,
      noticed?.key,
      killSwitchHolds,
      ...groups,
      serverRanking,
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
    final heads = <LazyRowHead>[];
    final rowExtent = metrics.control;
    if (showAuto) {
      lines.add(
        _BodyLine(const ValueKey('auto'), rowExtent + metrics.spacingXs, (
          context,
        ) {
          return autoRow(
            _AutoBlock(
              selected: selectedAll,
              onTap: () => _pick(const SelectedAllProviders()),
            ),
          );
        }),
      );
    }
    for (final group in groups) {
      final members =
          group.key == GroupKey.favourites
              ? _favouriteRows ?? group.members
              : group.members;
      final folded =
          searching
              ? _foldedResults.contains(group.key)
              : group.provider?.folded ??
                  (favouritesFolded && members.isNotEmpty);
      final ranked =
          folded ? const <GroupMember>[] : _rankedOf(group.key, members);
      final provider = group.provider;
      final empty = isEmptySubscription(group);
      final subscription = provider == null ? null : subscriptions[provider.id];
      final refusal = empty || folded ? null : subscription?.refusalText;
      final saysWhy =
          empty &&
          !folded &&
          group.key != noticed?.key &&
          (killSwitchHolds || !_headSaysWhy(subscription));
      final headerLast =
          ranked.isEmpty && !saysWhy && (folded || group.key != noticed?.key);
      final headerExtent =
          metrics.listRow + (headerLast ? metrics.spacingXs : 0);
      final headIndex = lines.length;
      lines.add(
        _BodyLine(ValueKey(('head', group.key)), headerExtent, (context) {
          return groupRow(
            group.key,
            _GroupTable(
              group: group,
              members: members,
              subscriptions: subscriptions,
              folded: folded,
              padBottom: headerLast,
              renamingProvider:
                  provider != null && _renamingProviderId == provider.id,
              onToggle:
                  () => switch (provider) {
                    _ when searching => _toggleResult(group.key),
                    final provider? => _toggle(provider),
                    null => _toggleBuiltIn(folded: folded),
                  },
              onPickBalancer: () => _pick(SelectedBalancer(group.key)),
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
            ),
          );
        }),
      );
      if (refusal != null && subscription != null) {
        lines.add(
          _BodyLine(
            ValueKey(('refusal', group.key)),
            rowExtent,
            (context) => Consumer(
              builder: (context, ref, _) {
                final status = watchStatus(
                  ref,
                  subscription,
                  context.t.subscription,
                  null,
                );
                return _SubscriptionLine(
                  title: status.stateLine!,
                  detail: refusalPreview(refusal),
                );
              },
            ),
          ),
        );
      } else if (saysWhy) {
        lines.add(
          _BodyLine(
            ValueKey(('why', group.key)),
            rowExtent + metrics.spacingXs,
            (context) => _WhyEmptyLine(providerId: provider!.id),
          ),
        );
      }
      for (var index = 0; index < ranked.length; index++) {
        final member = ranked[index];
        final last = index == ranked.length - 1;
        lines.add(
          _BodyLine(
            ValueKey((group.key, member.server.id)),
            rowExtent + (last ? metrics.spacingXs : 0),
            server: member.server,
            group: group.key,
            (context) {
              final row = groupRow(
                group.key,
                _ServerRow(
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
                        SelectedServer(id, pickedFrom: pickedFromOf(group.key)),
                      ),
                  onStartRenameServer:
                      (id) => setState(() => _renamingServerId = id),
                  onRenameServer: _renameServer,
                  onCancelRename: _stopRenaming,
                  onUnmarking:
                      member.isReference
                          ? () =>
                              setState(() => _unmarkedIds.add(member.server.id))
                          : null,
                  heldUnstarred: member.heldUnstarred,
                ),
              );
              return Padding(
                padding: EdgeInsets.only(bottom: last ? metrics.spacingXs : 0),
                child: row,
              );
            },
          ),
        );
      }
      heads.add((index: headIndex, end: lines.length));
    }
    _layout = ServersTableLayout(
      keys: [for (final line in lines) line.key],
      extents: [for (final line in lines) line.extent],
      heads: heads,
      headHeight: metrics.listRow,
      rowHeight: rowExtent,
      groupGap: metrics.spacingXs,
    );
    _keptLines = lines;
    _lineStamp = stamp;
    return lines;
  }

  /// Whether the head of [subscription]'s group, which counts its servers until
  /// it has been tried, already says all there is about having none.
  static bool _headSaysWhy(SubscriptionWithProvider? subscription) =>
      subscription != null &&
      subscription.lastTryAt == null &&
      switch (subscription.noServers) {
        null => true,
        final noServers =>
          noServers.reason == NoServersReason.empty &&
              noServers.providerText == null,
      };

  bool _sameStamp(List<Object?> previous, List<Object?> stamp) {
    for (var index = 0; index < stamp.length; index++) {
      final kept = previous[index];
      final next = stamp[index];
      if (!identical(kept, next) && kept != next) return false;
    }
    return true;
  }

  bool? _isChosen(_BodyLine line) => switch (line) {
    _BodyLine(:final server?, :final group?) => ref
        .read(homeControllerProvider)
        .choosesServerIn(group, server.id),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    final stored = _watchGroups();

    if (stored case AsyncValue(:final error?)) {
      return Center(child: StoreFailureCard(error: error));
    }
    final groups = stored.value;
    final storedFold = ref.watch(favouritesFoldedProvider);
    if (groups == null || storedFold.isLoading && !storedFold.hasValue) {
      return const Center(child: GlitchLoader());
    }
    final keys = groups.map((group) => group.key);
    lostGroup(keys);
    _dropStaleGroups(keys);
    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final selectedAll = ref.watch(
      homeControllerProvider.select((home) => home.selectedAllProviders),
    );
    final words = queryWords(_query);
    final searching = words.isNotEmpty;
    // The first star adds a folded head, so the lines under it move by one
    // place only.
    if (_givesFirstStar(groups)) {
      unawaited(_storeFavouritesFold(true));
    }
    final favouritesFolded = _favouritesFoldSet ?? storedFold.value ?? false;
    _keepShown(groups, words);
    final servers = _servers;
    final serverCount = servers.length;
    final noticed = emptySubscriptionOfHome(groups);
    final lines =
        serverCount == 0 && noticed == null
            ? const <_BodyLine>[]
            : _bodyLines(
              metrics: metrics,
              searching: searching && noticed == null,
              servers: servers,
              selectedAll: selectedAll,
              subscriptions: subscriptions,
              // There is nothing for a search to leave out.
              groups:
                  noticed == null
                      ? _shownGroups
                      : [
                        for (final group in groups)
                          if (isEmptySubscription(group)) group,
                      ],
              noticed: noticed,
              killSwitchHolds: ref.watch(windowsDownloadsHeldProvider),
              favouritesFolded: favouritesFolded,
            );

    final backToTopBottom = BackToTop.overPanel(metrics);
    final foot = BackToTopRoom(bottom: backToTopBottom);
    // The search and the body take explicit places: by position alone, rows
    // scrolled above the search field would come before it.
    final table = FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FocusTraversalOrder(
            order: ServerListFocusOrder.head,
            child: Padding(
              padding: EdgeInsets.all(metrics.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: metrics.spacingMd,
                children: [
                  Row(
                    spacing: metrics.spacingXs,
                    children: [
                      Expanded(
                        child: GlitchSearchField(
                          controller: groupSearch,
                          placeholder: translations.serverSelection.search.all,
                          onChanged: _search,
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
            child:
                lines.isEmpty && serverCount == 0
                    ? FocusTraversalOrder(
                      order: ServerListFocusOrder.rows,
                      child: Center(
                        child: EmptyState(
                          title: translations.home.empty.title,
                          description: translations.home.empty.description,
                          actionLabel: translations.home.empty.action,
                          mode: context.shellMode,
                          onAction: () => showAddConfig(context, ref),
                        ),
                      ),
                    )
                    : BackToTop(
                      bottom: backToTopBottom,
                      child: GlitchRevealKeyboardFocus(
                        child: CustomScrollView(
                          controller: _scroll,
                          slivers: [
                            HeldPageHead.outside(
                              provider: autoTileId,
                              query: _query.trim(),
                              rows: _layout,
                              foot:
                                  (listed, viewport) =>
                                      noticed == null
                                          ? foot.extentAfter(
                                            listed,
                                            viewport: viewport,
                                            metrics: metrics,
                                          )
                                          // The notice is as tall as its words.
                                          : double.infinity,
                            ),
                            SliverHeldHeadRoom(extent: metrics.listRow),
                            SliverPadding(
                              padding: EdgeInsets.symmetric(
                                horizontal: metrics.spacingMd,
                              ),
                              sliver: GlitchLazySliver(
                                itemCount: lines.length,
                                gap: 0,
                                itemExtentAt: (index) => lines[index].extent,
                                wrapsBeforeRows: false,
                                heads: _layout?.heads ?? const [],
                                headRowsGap: metrics.spacingXs,
                                ground: tokens.colors.bg,
                                itemKey: (index) => lines[index].key,
                                isChosen: (index) => _isChosen(lines[index]),
                                itemBuilder:
                                    (context, index) =>
                                        lines[index].build(context),
                              ),
                            ),
                            if (noticed?.provider case final provider?
                                when !provider.folded)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Padding(
                                  padding: EdgeInsets.all(metrics.spacingMd),
                                  child: Center(
                                    child: NoServersNotice(
                                      providerId: provider.id,
                                    ),
                                  ),
                                ),
                              ),
                            if (noticed == null) foot,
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
    final refreshingId = provider?.id;
    final emptySubscription =
        provider != null && isEmptySubscription(group)
            ? watchEmptySubscription(ref, provider.id)
            : null;
    final bool refreshing =
        emptySubscription?.fetching ??
        ref.watch(
          homeControllerProvider.select<bool>(
            (home) =>
                refreshingId != null && home.refreshing.contains(refreshingId),
          ),
        );

    final head = GlitchFocusGroup(
      child: _GroupHeader(
        name: name,
        count:
            emptySubscription?.triedText(translations) ??
            translations.serverSelection.serverCount(n: members.length),
        geoFiles: switch (provider == null || emptySubscription != null
            ? null
            : ref.watch(providerGeoFilesProvider(provider.id))) {
          null => null,
          final wait => GeoFilesNote(
            wait: wait,
            // A group with no Update has the note's own.
            onRefresh:
                group.kind.hasSubscription
                    ? null
                    : () => refreshOwnGeoFiles(context, ref),
          ),
        },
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
        groupKey: group.key,
        pingLabel:
            group.kind.labelsPingAll
                ? translations.serverSelection.pingAll
                : translations.serverSelection.summary.checkPing,
        onMeasurePings:
            offersGroupPing(ref, group)
                ? () => measureGroupPings(context, ref, group.key)
                : null,
        refreshing: refreshing,
        onRefresh:
            provider != null &&
                    group.kind.hasSubscription &&
                    emptySubscription?.held == null
                ? () => refreshProvider(
                  context,
                  provider.id,
                  toastsFetchFailure: emptySubscription == null,
                )
                : null,
        menuItems:
            provider == null
                ? null
                : providerMenu(
                  context,
                  provider: provider,
                  subscription: subscription,
                  onRename: onStartRenameProvider,
                  onDelete: () => deleteProvider(context, ref, provider, name),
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
        onPickBalancer: group.offersAuto ? onPickBalancer : null,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(
        bottom: padBottom ? context.tokens.metrics.spacingXs : 0,
      ),
      child: head,
    );
  }
}

/// Why a subscription has no servers, on one line of the table under its group
/// while other groups have some. Refresh and the provider's pages are among the
/// group's own actions; a refused link is replaced from here.
class _WhyEmptyLine extends ConsumerWidget {
  const _WhyEmptyLine({required this.providerId});

  final int providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = watchEmptySubscription(ref, providerId);
    // The details beside the table say that there is no internet.
    if (status == null ||
        status.saysOffline && ref.watch(connectCauseProvider) is NoNetwork) {
      return const SizedBox.shrink();
    }
    final words = status.words(context.t);
    final providerText = status.noServers?.providerText;
    final said =
        providerText == null
            ? switch (words.detail) {
              null => null,
              final detail => (line: detail, tooltip: detail),
            }
            : refusalPreview(providerText);
    final refused = switch (status.noServers) {
      final noServers? when !status.fetching =>
        noServersStepFor(noServers.reason, status.subscription)
            is PasteAnotherLink,
      _ => false,
    };

    return _SubscriptionLine(
      title: status.inCountPlace(context.t),
      detail: status.fetching ? null : said,
      actions: [
        if (status.held case final held?)
          GlitchButton.secondary(
            label: held.button,
            size: GlitchButtonSize.compact,
            loading: status.fetching,
            onPressed: () => pressHeldUpdate(context, ref, providerId, held),
          ),
        if (refused)
          GlitchButton.secondary(
            label: context.t.subscription.pasteLink,
            size: GlitchButtonSize.compact,
            onPressed:
                () =>
                    unawaited(pasteSubscriptionLink(context, ref, providerId)),
          ),
      ],
    );
  }
}

class _SubscriptionLine extends StatelessWidget {
  const _SubscriptionLine({
    required this.title,
    required this.detail,
    this.actions = const [],
  });

  final String title;
  final ({String line, String tooltip})? detail;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    return Padding(
      padding: EdgeInsets.only(
        left: _GroupHeader.chevronBox * metrics.scale + metrics.spacingSm,
        bottom: metrics.spacingXs,
      ),
      child: Row(
        spacing: metrics.spacingSm,
        children: [
          Text(
            title,
            maxLines: 1,
            style: tokens.typography.bodyS.copyWith(color: tokens.colors.fg),
          ),
          if (detail case final said?)
            Flexible(
              child: Tooltip(
                message: said.tooltip,
                excludeFromSemantics: true,
                child: Text(
                  said.line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.bodyS.copyWith(
                    color: tokens.colors.mutedFg,
                  ),
                ),
              ),
            ),
          ...actions,
        ],
      ),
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
    debugPingRowBuild?.call(server.id);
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
      pinging:
          ref.watch(
            homeControllerProvider.select(
              (home) => home.pingingServers.contains(server.id),
            ),
          ) ||
          ref.watch(pingRunsProvider.select((view) => view.awaits(server.id))),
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

/// K12's group header: the fold chevron, the name and its count, or K4's note
/// while rules wait for their [geoFiles], a rule across what is
/// left, then what the group has of the pulse, the refresh, the
/// «Automatic» chip and the menu. A group without a provider's row, Favourites,
/// leaves out what belongs to a provider and names its pulse «Ping all»; with
/// nothing to show it is [inert]: no chevron and no press.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.name,
    required this.count,
    required this.folded,
    required this.groupKey,
    required this.pingLabel,
    required this.onToggle,
    required this.onMeasurePings,
    this.geoFiles,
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
  final GeoFilesNote? geoFiles;
  final bool folded;
  final bool inert;

  /// The inline name field replaces the label and the rule while this is set.
  final ({ValueChanged<String> onSubmitted, VoidCallback onCancelled})? rename;

  /// Where the «Automatic» chip is lit; the chip itself shows with
  /// [onPickBalancer].
  final bool chipSelected;
  final GroupKey groupKey;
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
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.label.copyWith(color: colors.strongMuted),
          ),
        ),
        if (geoFiles case final note?)
          note
        else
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
            ] else
              Expanded(
                child: LayoutBuilder(
                  builder:
                      (context, constraints) => Row(
                        spacing: metrics.spacingSm,
                        children: [
                          // The rule takes what the label leaves, and a long
                          // name gives way before the label outgrows the line.
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: math.max(
                                0,
                                constraints.maxWidth - metrics.spacingSm,
                              ),
                            ),
                            child:
                                inert
                                    ? label
                                    : Semantics(
                                      container: true,
                                      button: true,
                                      expanded: !folded,
                                      child: GlitchTapTarget(
                                        focus: GlitchSurfaceFocus.outside,
                                        radius: metrics.roundControl,
                                        onTap: onToggle,
                                        child: label,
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
                      ),
                ),
              ),
            if (onRefresh case final onRefresh?)
              Tooltip(
                message: context.t.accessibility.update,
                excludeFromSemantics: true,
                child: GlitchButton.icon(
                  icon: tokens.icons.refresh,
                  semanticLabel: context.t.accessibility.update,
                  loading: refreshing,
                  onPressed: onRefresh,
                ),
              ),
            if (onMeasurePings case final onMeasurePings?)
              PingAllButton(
                group: groupKey,
                restingName: pingLabel,
                onPressed: onMeasurePings,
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

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: GlitchSurface(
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
      ),
    );
  }
}

/// K12's Auto line, with the gap under it.
class _AutoBlock extends StatelessWidget {
  const _AutoBlock({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return Padding(
      padding: EdgeInsets.only(bottom: metrics.spacingXs),
      child: _AutoLine(selected: selected, onTap: onTap),
    );
  }
}

/// K12's Auto line shares the ping, protocol and action columns with servers.
/// The ping is [bestPingOf]; the protocol is that server's.
class _AutoLine extends ConsumerWidget {
  const _AutoLine({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final servers =
        ref.watch(autoChoicePoolProvider(null)).value?.savedServers ?? const [];
    final ping = bestPingOf(servers);
    final fastest = _serverAtBestPing(servers, ping);

    return _TableLine(
      height: tokens.metrics.control,
      semanticLabel: translations.serverSelection.auto.title,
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
            child: ChoiceTitle(
              title: translations.serverSelection.auto.title,
              spoken: false,
            ),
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
SavedServer? _serverAtBestPing(Iterable<SavedServer> servers, int? best) {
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

  /// The loader stands in the ping column: this server's own ping, or a
  /// group run that has not returned this server's result yet.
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
    final providerName = widget.providerName;
    final rowName =
        providerName == null || providerName == name
            ? name
            : '$name\n$providerName';

    final nameText =
        providerName == null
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
                    text: providerName,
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
      semanticLabel: widget.renaming ? null : rowName,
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
                    : ExcludeSemantics(child: nameText),
          ),
        ],
      ),
      spanned: widget.renaming,
      serverId: server.id,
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
    required this.semanticLabel,
    required this.pingMilliseconds,
    required this.protocol,
    required this.updated,
    required this.selected,
    required this.onTap,
    this.onSecondaryTap,
    this.actions,
    this.serverId,
    this.pinging = false,
    this.spanned = false,
  });

  /// The line's height, already scaled.
  final double height;

  /// What fills the server column.
  final Widget leadCell;
  final String? semanticLabel;

  /// The server whose stored ping [pingMilliseconds] is. Null on a line that
  /// draws a group's best ping, which stays the store's number during a run.
  final int? serverId;
  final int? pingMilliseconds;

  /// The loader stands in the ping column while this server's own ping runs
  /// or a group run has not returned its result yet.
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
        semanticLabel: semanticLabel,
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
                              : switch (serverId) {
                                final int id? => ServerPingBadge(
                                  serverId: id,
                                  storedMilliseconds: pingMilliseconds,
                                  showUnit: false,
                                ),
                                null => PingBadge(
                                  milliseconds: pingMilliseconds,
                                  showUnit: false,
                                ),
                              },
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
  const _BodyLine(this.key, this.extent, this.build, {this.server, this.group});

  final LocalKey key;
  final double extent;
  final Widget Function(BuildContext context) build;

  /// The server of a row, and the group it is listed in.
  final SavedServer? server;
  final GroupKey? group;
}

class _KeptRanked {
  const _KeptRanked({
    required this.members,
    required this.query,
    required this.ranking,
    required this.ranked,
  });

  final List<GroupMember> members;
  final String query;
  final int ranking;
  final List<GroupMember> ranked;
}
