// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/provider_name.dart';
import '../../../../core/layout/shell_mode.dart';
import '../../../../core/layout/tablet_layout.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/choice_rows.dart';
import '../../../../core/ui/empty_state.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/glitch_content_warning.dart';
import '../../../../core/ui/glitch_options_menu.dart';
import '../../../../core/ui/store_failure_card.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/db/app_database.dart';
import '../../../../data/db/tables.dart';
import '../../../../data/live_session.dart';
import '../../../../data/repositories/active_connection.dart';
import '../../../../data/repositories/server_group.dart';
import '../../../../data/repositories/subscription_repository.dart';
import '../../../../data/server_choice.dart';
import '../../../../data/server_display_name.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/auto_left_out.dart';
import '../../application/home_notifier.dart';
import '../../application/live_node.dart';
import '../../application/subscription_status.dart';
import '../held_server_order.dart';
import '../left_out_line.dart';
import '../pool_pane.dart';
import '../send_to_tv_from_options.dart';
import '../send_to_tv_step.dart' show serverSendChoice, subscriptionSendChoice;
import '../server_actions.dart';
import '../share_server.dart';
import '../shelf_tiles.dart';
import '../subscription_details_body.dart';
import '../tv/tv_hero.dart';
import '../tv/tv_pane_head.dart';
import '../tv/tv_server_list.dart';
import '../tv/tv_shelf.dart' show TvTile;
import 'tablet_country_column.dart';
import 'tablet_open_tile.dart';
import 'tablet_shelf.dart';

/// K36's Home: the television's one page at a finger's density. The hero at the
/// left (Connect, what it connects, the traffic), at the right the shelf of
/// providers and the open tile's head and servers. Nothing scrolls away: the
/// shelf and the head stand, and the list and the countries column scroll each
/// on its own.
///
/// A tap does what the focus does on the television: a tile opens its servers,
/// a row chooses its server, a country scrolls the list; a long press on a row
/// or a tile opens its options.
class TabletHome extends ConsumerStatefulWidget {
  const TabletHome({required this.onAddConfig, this.animate = true, super.key});

  final VoidCallback onAddConfig;

  /// False holds Connect's motion still.
  final bool animate;

  @override
  ConsumerState<TabletHome> createState() => _TabletHomeState();
}

class _TabletHomeState extends ConsumerState<TabletHome>
    with HeldServerOrder<TabletHome> {
  final _listScroll = ScrollController();
  final _countryScroll = ScrollController();

  /// The country the list shows, which the countries column marks.
  final _countryInView = ValueNotifier<String?>(null);

  /// The country a tap chose. The list holds it while the tap's scroll runs
  /// and where that scroll stops short (the last countries cannot reach the
  /// top), until a finger moves the list.
  String? _tappedCountry;

  /// The server whose name is being typed in its row.
  int? _renamingServerId;

  void _rename(int? serverId) => setState(() => _renamingServerId = serverId);

  /// The tile whose last Update failed; the warning stays under its head.
  Object? _failedUpdateId;

  @override
  void initState() {
    super.initState();
    _listScroll.addListener(_followList);
  }

  @override
  void dispose() {
    _listScroll.dispose();
    _countryScroll.dispose();
    _countryInView.dispose();
    super.dispose();
  }

  HomeController get _controller => ref.read(homeControllerProvider.notifier);

  /// The scroll that lands a head a pixel short still names its country.
  static const _subpixel = 1.0;

  /// The country whose head is at the top of the list names the country in view.
  void _followList() {
    final layout = _model?.layout;
    if (_tappedCountry != null || layout == null || !_listScroll.hasClients) {
      return;
    }
    String? inView;
    for (final country in layout.countries) {
      if (country.code.isEmpty) continue;
      if (layout.offsetOfCountry(country.code) <=
          _listScroll.offset + _subpixel) {
        inView = country.code;
      }
    }
    _countryInView.value = inView;
  }

  void _scrollToCountry(String code) {
    final layout = _model?.layout;
    if (layout == null || !_listScroll.hasClients) return;
    final position = _listScroll.position;
    _tappedCountry = code;
    final reduced = MediaQuery.disableAnimationsOf(context);
    unawaited(
      _listScroll.animateTo(
        layout.offsetOfCountry(code).clamp(0.0, position.maxScrollExtent),
        duration: reduced ? Duration.zero : TvLayout.focusScroll,
        curve: TvLayout.focusScrollCurve,
      ),
    );
    _countryInView.value = code;
  }

  /// A finger moving the list hands the mark back to what the list shows.
  bool _onUserScroll(UserScrollNotification notification) {
    if (notification.direction == ScrollDirection.idle) return false;
    _tappedCountry = null;
    _followList();
    return false;
  }

  Future<void> _pickServer(SavedServer server, Object listed) async {
    final report = connectFailureReporter(context);
    report(
      await _controller.selectServer(
        server.id,
        pickedFrom: listed is GroupKey ? pickedFromOf(listed) : null,
      ),
    );
  }

  Future<void> _pickAuto(Object listed) async {
    final report = connectFailureReporter(context);
    report(switch (listed) {
      final GroupKey key => await _controller.selectGroupAuto(key),
      _ => await _controller.selectAllProviders(),
    });
  }

  Future<void> _selectEveryProvider() async {
    final report = connectFailureReporter(context);
    report(await _controller.selectAllProviders());
  }

  Future<void> _update(Object listed) async {
    final model = _model!;
    final provider = model.groups[listed]?.provider;
    if (listed == autoTileId) {
      await refreshEverySubscription(context, _controller);
      return;
    }
    if (provider == null) return;
    final failed = await refreshProvider(context, ref, provider.id);
    if (mounted) setState(() => _failedUpdateId = failed ? listed : null);
  }

  Future<void> _pingAll(Object listed) => switch (listed) {
    final GroupKey key => measureGroupPings(context, ref, key),
    _ => measureEveryProviderPings(context, _controller),
  };

  _Model? _model;

  _Model _build(BuildContext context, List<ServerGroup> ordered) {
    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final home = ref.watch(homeControllerProvider);
    final tiles = shelfTiles(
      context,
      groups: ordered,
      subscriptions: subscriptions,
      home: home,
      now: ref.watch(statusBarMomentProvider),
      menuOf: (group, name) => _providerMenu(group, name, subscriptions),
    );
    final stored = ref.watch(tabletOpenTileProvider);
    final chosen = chosenTileId(ordered, home, tiles);
    final openId = tiles.any((tile) => tile.id == stored) ? stored! : chosen;
    final openGroup =
        openId is GroupKey
            ? ordered.firstWhere((group) => group.key == openId)
            : null;

    return _Model(
      tiles: tiles,
      openId: openId,
      groups: {for (final group in ordered) group.key: group},
      subscriptions: subscriptions,
      allServers: allServers(ordered),
      layout: _layoutOf(openGroup),
    );
  }

  /// Where the open group's heads and rows stand, which the countries column
  /// scrolls the list by; null where the group lists no servers.
  TvListLayout? _layoutOf(ServerGroup? group) {
    if (group == null || group.servers.isEmpty) return null;
    final servers = rankedByPing(group.key, group.servers);
    final metrics = context.tokens.metrics;

    return TvListLayout(
      countries:
          group.kind.poolsAcrossProviders
              ? [TvCountry(code: '', name: '', servers: servers)]
              : countriesOf(servers, Localizations.localeOf(context)),
      scale: metrics.scale,
      rowHeight: metrics.listRowTall,
    );
  }

  List<GlitchMenuItem> _providerMenu(
    ServerGroup group,
    String name,
    Map<int, SubscriptionWithProvider> subscriptions,
  ) {
    final provider = group.provider!;
    return providerMenu(
      context,
      provider: provider,
      subscription: subscriptions[provider.id],
      onDetails: () => unawaited(showSubscriptionDetails(context, provider.id)),
      onSendToTv:
          () => unawaited(
            showSendToTv(
              context,
              subscriptionSendChoice(
                ref.read(subscriptionRepositoryProvider),
                provider.id,
                name,
              ),
            ),
          ),
      onDelete: () => unawaited(deleteProvider(context, ref, provider, name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tablet = TabletLayout.of(context);
    final groups = ref.watch(serverGroupsProvider(byLastUse: true));
    final empty = groups.hasValue && !anyServers(groups.requireValue);
    final settled = groups.hasValue;
    if (settled) _model = _build(context, groups.requireValue);
    final model = _model;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tablet.gutter,
      children: [
        SizedBox(
          width: tablet.lead,
          child: Center(
            child: TvHero(
              dimmed: empty,
              animate: widget.animate,
              slotWidth: tablet.mascotWidth,
              width: tablet.lead,
              onChooseServer: _selectEveryProvider,
              onAddConfig: widget.onAddConfig,
            ),
          ),
        ),
        Expanded(
          child:
              empty
                  ? Center(
                    child: EmptyState(
                      title: context.t.home.empty.title,
                      description: context.t.home.empty.description,
                      actionLabel: context.t.home.empty.action,
                      mode: ShellMode.tablet,
                      onAction: widget.onAddConfig,
                    ),
                  )
                  : settled && model != null
                  ? _Main(
                    model: model,
                    handlers: _Handlers(
                      update: _update,
                      pingAll: _pingAll,
                      pickAuto: _pickAuto,
                      pickServer: _pickServer,
                      refreshEverySubscription:
                          () => refreshEverySubscription(context, _controller),
                      rename: _rename,
                      renamingServerId: _renamingServerId,
                      failedUpdateId: _failedUpdateId,
                      scrollToCountry: _scrollToCountry,
                      onUserScroll: _onUserScroll,
                      listScroll: _listScroll,
                      countryScroll: _countryScroll,
                      countryInView: _countryInView,
                    ),
                    countryWidth: tablet.countryWidth,
                  )
                  : switch (groups.error) {
                    final Object error => Center(
                      child: StoreFailureCard(error: error),
                    ),
                    null => const SizedBox.shrink(),
                  },
        ),
      ],
    );
  }
}

/// What the page's parts do, and the state they draw over, handed down so that
/// a part reads nothing of the page's own state.
class _Handlers {
  const _Handlers({
    required this.update,
    required this.pingAll,
    required this.pickAuto,
    required this.pickServer,
    required this.refreshEverySubscription,
    required this.rename,
    required this.renamingServerId,
    required this.failedUpdateId,
    required this.scrollToCountry,
    required this.onUserScroll,
    required this.listScroll,
    required this.countryScroll,
    required this.countryInView,
  });

  final Future<void> Function(Object listed) update;
  final Future<void> Function(Object listed) pingAll;
  final Future<void> Function(Object listed) pickAuto;
  final Future<void> Function(SavedServer server, Object listed) pickServer;
  final Future<void> Function() refreshEverySubscription;

  /// Opens the rename of a server's row, or closes it with null.
  final void Function(int? serverId) rename;
  final int? renamingServerId;

  /// The tile whose last Update failed.
  final Object? failedUpdateId;
  final ValueChanged<String> scrollToCountry;
  final bool Function(UserScrollNotification notification) onUserScroll;
  final ScrollController listScroll;
  final ScrollController countryScroll;
  final ValueListenable<String?> countryInView;
}

/// What the page draws, worked out once per build.
class _Model {
  const _Model({
    required this.tiles,
    required this.openId,
    required this.groups,
    required this.subscriptions,
    required this.allServers,
    required this.layout,
  });

  final List<TvTile> tiles;
  final Object openId;
  final Map<GroupKey, ServerGroup> groups;
  final Map<int, SubscriptionWithProvider> subscriptions;
  final List<SavedServer> allServers;

  /// The open tile's list, or null where it has no server to list.
  final TvListLayout? layout;

  TvTile? get open => tiles.where((tile) => tile.id == openId).firstOrNull;
}

/// The shelf, and under it the open tile's head and servers.
class _Main extends ConsumerWidget {
  const _Main({
    required this.model,
    required this.handlers,
    required this.countryWidth,
  });

  final _Model model;
  final _Handlers handlers;
  final double countryWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TabletLayout.of(context).edge,
      children: [
        TabletShelf(
          tiles: model.tiles,
          openId: model.openId,
          onOpen: ref.read(tabletOpenTileProvider.notifier).open,
        ),
        Expanded(
          child: _Pane(
            model: model,
            handlers: handlers,
            countryWidth: countryWidth,
          ),
        ),
      ],
    );
  }
}

/// The open tile's head, its warning, its Auto and its servers.
class _Pane extends ConsumerWidget {
  const _Pane({
    required this.model,
    required this.handlers,
    required this.countryWidth,
  });

  final _Model model;
  final _Handlers handlers;
  final double countryWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final home = ref.watch(homeControllerProvider);
    final now = ref.watch(statusBarMomentProvider);
    final id = model.openId;
    final group = id is GroupKey ? model.groups[id] : null;
    final provider = group?.provider;
    final subscription =
        provider == null ? null : model.subscriptions[provider.id];

    final (:updating, :pinging) = poolRunsOf(home, id: id, group: group);
    final servers = group == null ? model.allServers : group.servers;

    final hasUpdate =
        id == autoTileId
            ? model.subscriptions.isNotEmpty
            : provider != null && subscription != null;
    final hasServers = servers.isNotEmpty;
    final hasAuto = id == autoTileId ? hasServers : servers.length > 1;

    final facts = poolFacts(
      context,
      id: id,
      group: group,
      subscription: subscription,
      everyServerCount: model.allServers.length,
      now: now,
      updating: updating,
    );
    final menu = model.open?.menuItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: tokens.metrics.spacingMd,
          children: [
            Expanded(
              child: TvPaneHead(name: model.open?.name ?? '', facts: facts),
            ),
            if (hasUpdate)
              GlitchButton.icon(
                icon: tokens.icons.refresh,
                semanticLabel:
                    id == autoTileId
                        ? translations.serverSelection.updateAll
                        : translations.serverSelection.update,
                loading: updating,
                onPressed: () => unawaited(handlers.update(id)),
              ),
            if (hasServers)
              GlitchButton.icon(
                icon: tokens.icons.measurePing,
                semanticLabel: translations.serverSelection.pingAll,
                loading: pinging,
                onPressed: () => unawaited(handlers.pingAll(id)),
              ),
            if (menu != null && menu.isNotEmpty)
              GlitchOptionsMenu(items: menu, endAligned: true),
          ],
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        if (handlers.failedUpdateId == id) ...[
          GlitchContentWarning(text: translations.subscription.updateFailed),
          SizedBox(height: tokens.metrics.spacingSm),
        ],
        if (hasAuto) ...[
          AutoChoiceRow(
            title: translations.serverSelection.auto.title,
            pingMilliseconds: bestPingOf(servers),
            selected:
                id == autoTileId
                    ? home.selectedAllProviders
                    : id is GroupKey && home.selectedGroupAuto == id,
            onPage: true,
            trailingWidth: ServerChoiceRow.touchActionsWidth(tokens.metrics),
            onTap: () => unawaited(handlers.pickAuto(id)),
          ),
          SizedBox(height: tokens.metrics.listGap),
        ],
        Expanded(
          child: _ListArea(
            model: model,
            handlers: handlers,
            pinging: pinging,
            countryWidth: countryWidth,
          ),
        ),
      ],
    );
  }
}

/// The countries and the servers, which scroll each on its own under the head.
class _ListArea extends ConsumerWidget {
  const _ListArea({
    required this.model,
    required this.handlers,
    required this.pinging,
    required this.countryWidth,
  });

  final _Model model;
  final _Handlers handlers;
  final bool pinging;
  final double countryWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final home = ref.watch(homeControllerProvider);
    final live = ref.watch(liveConnectionProvider);
    final phase = ref.watch(connectionPhaseProvider);
    final id = model.openId;
    final group = id is GroupKey ? model.groups[id] : null;

    if (id == autoTileId) {
      return _PullToRefresh(
        onRefresh: handlers.refreshEverySubscription,
        child: LeftOutLine(servers: ref.watch(autoLeftOutProvider).servers),
      );
    }
    if (group == null) return const SizedBox.shrink();
    final layout = model.layout;
    if (layout == null) {
      return _PullToRefresh(
        onRefresh: handlers.refreshEverySubscription,
        child: EmptyPoolBody(group: group),
      );
    }

    final named = [
      for (final country in layout.countries)
        if (country.code.isNotEmpty) country,
    ];
    final liveServerId =
        phase == ConnectionPhase.connected && live is LiveSavedServer
            ? live.server.id
            : null;
    final ownerOf = {
      for (final member in group.members) member.server.id: member.owner,
    };
    final leftOut = ref.watch(groupAutoLeftOutProvider(group.key)).servers;

    Widget row(BuildContext context, SavedServer server) {
      final own = ownerOf[server.id]?.kind == ProviderKind.manual;
      void toggleFavourite() => toggleServerFavourite(context, ref, server);

      return ServerChoiceRow(
        key: ValueKey(server.id),
        name: serverDisplayName(server),
        protocol: server.protocol,
        rawLink: server.rawLink,
        transport: server.transport,
        countryCode: server.countryCode,
        provider:
            group.kind.namesOwnerOnRows
                ? providerDisplayName(translations, ownerOf[server.id]!)
                : null,
        pingMilliseconds: server.lastPingMs,
        pinging: home.pingingServers.contains(server.id),
        pendingPing:
            pinging && (server.lastPingMs == null || server.lastPingMs! < 0),
        connected: liveServerId == server.id,
        selected: home.choosesServerIn(group.key, server.id),
        onPage: true,
        favourite: (on: server.favourite, onToggle: toggleFavourite),
        onPing: () => measureServerPing(context, ref, server),
        menuItems: serverMenu(
          context,
          favourite: server.favourite,
          onToggleFavourite: toggleFavourite,
          onCheckPing: () => measureServerPing(context, ref, server),
          onRename: own ? () => handlers.rename(server.id) : null,
          onShare: own ? () => showShareServer(context, server) : null,
          onSendToTv:
              own
                  ? () => showSendToTv(context, serverSendChoice(server))
                  : null,
          onDelete: own ? () => deleteServer(context, ref, server) : null,
        ),
        renaming: handlers.renamingServerId == server.id,
        onRenamed: (name) {
          handlers.rename(null);
          renameServer(context, ref, server.id, name);
        },
        onRenameCancelled: () => handlers.rename(null),
        onTap: () => unawaited(handlers.pickServer(server, id)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.listGap,
      children: [
        if (leftOut.isNotEmpty) LeftOutLine(servers: leftOut),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: TabletLayout.of(context).columnGap,
            children: [
              if (named.length > 1)
                TabletCountryColumn(
                  countries: named,
                  inView: handlers.countryInView,
                  firstCode: named.first.code,
                  onTap: handlers.scrollToCountry,
                  width: countryWidth,
                  controller: handlers.countryScroll,
                ),
              Expanded(
                child: NotificationListener<UserScrollNotification>(
                  onNotification: handlers.onUserScroll,
                  child: _PullToRefresh(
                    onRefresh: handlers.refreshEverySubscription,
                    child: TvServerList(
                      layout: layout,
                      controller: handlers.listScroll,
                      rowBuilder: row,
                      room: 0,
                      physics: const AlwaysScrollableScrollPhysics(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Pulling the list down updates every subscription, whatever the list holds.
/// A [child] that is a list scrolls itself and must stay pullable when it fits;
/// any other is laid in a scroll view that is.
class _PullToRefresh extends StatelessWidget {
  const _PullToRefresh({required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;

    return RefreshIndicator(
      color: colors.fg,
      backgroundColor: colors.surface2,
      onRefresh: onRefresh,
      child:
          child is TvServerList
              ? child
              : LayoutBuilder(
                builder:
                    (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                          minHeight: constraints.maxHeight,
                        ),
                        child: child,
                      ),
                    ),
              ),
    );
  }
}
