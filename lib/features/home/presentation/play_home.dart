// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/play_home.dart';
import '../../../app/shell/play_bar.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/layout/tablet_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/centred_scroll.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_refresh_indicator.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/held_sliver.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/ui/text_row_extent.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import '../application/every_server_search.dart';
import '../application/empty_subscription.dart';
import '../application/live_node.dart';
import 'add_config_panel.dart';
import 'connect_press.dart';
import 'country_server_list.dart';
import 'country_strip.dart';
import 'held_page_head.dart';
import 'held_server_order.dart';
import 'home_cause.dart';
import 'home_play_button.dart';
import 'home_status_line.dart';
import 'play_status_head.dart';
import 'play_home_desktop.dart';
import 'play_home_portrait.dart';
import 'provider_pick_sheet.dart';
import 'provider_servers.dart';

/// K42's Home on the phone, in one scroll: the status and the chosen server, the
/// open provider's head, its search, its Auto, the countries strip and the
/// servers. Play stands in the bottom bar.
///
/// The list is the tablet's own parts ([ProviderServersState]) at a phone's
/// width: the countries are a strip over the servers instead of a column beside
/// them, and a row shows its star alone — its ping is behind the long press.
class PlayHome extends ConsumerStatefulWidget {
  const PlayHome({required this.layout, super.key});

  /// How the window holds the page: the phone's, the tablet held upright's or
  /// the desktop's.
  final PlayHomeLayout layout;

  @override
  ConsumerState<PlayHome> createState() => _PlayHomeState();
}

class _PlayHomeState extends ConsumerState<PlayHome>
    with
        HeldServerOrder<PlayHome>,
        ProviderServersState<PlayHome>,
        HeldPageHead<PlayHome> {
  /// The providers' sheet is up, which the head's arrow shows.
  bool _pickOpen = false;

  /// The field of the desktop's search across every server.
  final _allSearch = GlitchSearchController();

  void _searchAll(String query) {
    ref.read(everyServerSearchProvider.notifier).search(query);
    setState(releaseHeldOrder);
  }

  Future<void> _pick() async {
    setState(() => _pickOpen = true);
    await showProviderPick(context);
    if (mounted) setState(() => _pickOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final groups = watchGroups();
    final everyServerQuery = ref.watch(everyServerSearchProvider);

    // The desktop has no bar for Play to stand in.
    final headed =
        widget.layout == PlayHomeLayout.desktop && watchSessionLive(ref);

    if (groups case AsyncValue(:final error?)) {
      final failure = Center(child: StoreFailureCard(error: error));
      if (headed) return _UnderSessionHead(child: failure);
      return widget.layout == PlayHomeLayout.desktop &&
              watchHomeKillSwitchHolds(ref)
          ? _HeadedEmptyState(child: failure)
          : failure;
    }
    final loaded = groups.value;
    // The saved servers set the page; until they are read nothing is drawn,
    // rather than a status that moves when they arrive.
    if (loaded == null) return const SizedBox.shrink();
    final layout = widget.layout;
    final clearance =
        layout.playsInBottomBar ? BottomBarPlayScope.clearanceOf(context) : 0.0;
    final emptySubscriptions = loaded.where(isEmptySubscription).length;
    if (!anyServers(loaded) &&
        emptySubscriptions > 0 &&
        // The desktop's providers are chosen in its tree.
        (layout != PlayHomeLayout.desktop || emptySubscriptions == 1)) {
      final model = buildModel(context, loaded);
      final page = _EmptySubscriptionPage(
        model: model,
        handlers: handlers,
        layout: layout,
        pickOpen: _pickOpen,
        onPick:
            layout == PlayHomeLayout.desktop ? null : () => unawaited(_pick()),
      );
      return headed
          ? _UnderSessionHead(
            offlineSaidOnPage: watchOfflineSaidOnPage(ref, model),
            child: page,
          )
          : page;
    }
    if (!anyServers(loaded) && emptySubscriptions == 0) {
      final empty = EmptyState(
        title: context.t.home.empty.title,
        description: context.t.home.empty.description,
        actionLabel: context.t.home.empty.action,
        mode: context.shellMode,
        onAction: () => showAddConfig(context, ref),
      );
      // Scrolls where a short screen or a large text size leaves no room for
      // the button.
      final centred = CentredScroll(child: empty);
      if (headed) return _UnderSessionHead(child: centred);
      if (layout == PlayHomeLayout.desktop && watchHomeKillSwitchHolds(ref)) {
        return _HeadedEmptyState(child: centred);
      }
      return Padding(
        padding: EdgeInsets.only(bottom: clearance),
        child: centred,
      );
    }

    final model = buildModel(context, loaded);
    return switch (layout) {
      PlayHomeLayout.phone => _PlayPage(
        model: model,
        handlers: handlers,
        head: this,
        query: searchQuery,
        rankedByPing: rankedByPing,
        pickOpen: _pickOpen,
        onPick: () => unawaited(_pick()),
      ),
      PlayHomeLayout.portrait => PlayHomePortrait(
        model: model,
        handlers: handlers,
        query: searchQuery,
        onSearch: search,
        rankedByPing: rankedByPing,
        pickOpen: _pickOpen,
        onPick: () => unawaited(_pick()),
      ),
      PlayHomeLayout.desktop => PlayHomeDesktop(
        groups: loaded,
        model: model,
        handlers: handlers,
        // There is nothing for a search to leave out.
        query: anyServers(loaded) ? everyServerQuery : '',
        searchController: _allSearch,
        onSearch: _searchAll,
        rankedByPing: rankedByPing,
      ),
    };
  }
}

/// Home with Play while a subscription is in and no provider has a server
/// (LM44, LS22): the head names the subscription, and why it is empty stands in
/// the servers' place. There is nothing to play, so no status heads the page
/// unless [_UnderSessionHead] gives it one.
class _EmptySubscriptionPage extends StatelessWidget {
  const _EmptySubscriptionPage({
    required this.model,
    required this.handlers,
    required this.layout,
    required this.pickOpen,
    required this.onPick,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final PlayHomeLayout layout;
  final bool pickOpen;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final side =
        layout == PlayHomeLayout.portrait
            ? TabletLayout.of(context).side
            : metrics.spacingMd;

    return Padding(
      padding: EdgeInsets.only(
        bottom:
            layout.playsInBottomBar
                ? BottomBarPlayScope.clearanceOf(context)
                : 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(side, metrics.spacingMd, side, 0),
            child: ProviderPaneHead(
              model: model,
              handlers: handlers,
              onPick: onPick,
              pickOpen: pickOpen,
            ),
          ),
          Expanded(
            child: CentredScroll(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: side),
                child: EmptyListBody(model: model),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The desktop's Home with no servers to list while a session runs: the status
/// heads [child] with Play, which stops it.
class _UnderSessionHead extends StatelessWidget {
  const _UnderSessionHead({
    required this.child,
    this.offlineSaidOnPage = false,
  });

  final Widget child;

  /// See [watchHomeCause].
  final bool offlineSaidOnPage;

  @override
  Widget build(BuildContext context) {
    final inset = context.tokens.metrics.spacingMd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(inset, inset, inset, 0),
          child: PlayStatusHead.desktop(
            play: const HomePlayButton(),
            offlineSaidOnPage: offlineSaidOnPage,
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// Home with no servers, or with servers it cannot read, while the kill switch
/// holds traffic (LS19): the status
/// and its line head the page, and [child] keeps the page's centre, clear of
/// them.
class _HeadedEmptyState extends StatelessWidget {
  const _HeadedEmptyState({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final inset = tokens.metrics.spacingMd;
    final headHeight =
        inset +
        textRowExtent(
          context: context,
          designHeight: ConnectionStatus.statusHeight * tokens.metrics.scale,
          style: tokens.typography.bodyS,
          lines: 1,
        );

    return Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: headHeight),
            child: child,
          ),
        ),
        Positioned(
          top: inset,
          left: inset,
          right: inset,
          child: const PlayStatusHead.withoutServers(),
        ),
      ],
    );
  }
}

/// The phone's page in one scroll: the status, the open provider's head with its
/// search, its Auto, the countries strip and the servers, or what stands in
/// their place. [HeldPageHead] says which of the first stay at the top.
class _PlayPage extends ConsumerWidget {
  const _PlayPage({
    required this.model,
    required this.handlers,
    required this.head,
    required this.query,
    required this.rankedByPing,
    required this.pickOpen,
    required this.onPick,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final HeldPageHead head;

  /// The text of the search inside the open provider.
  final String query;

  /// The page's held order of a list's servers.
  final RankedByPing rankedByPing;
  final bool pickOpen;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final background = tokens.colors.bg;
    final group = model.openGroup;
    final layout = model.layout;
    final searching = query.trim().isNotEmpty;
    final offersAuto = !searching && providerOffersAuto(model);
    final countries =
        searching ? const <CountryServers>[] : stripCountries(layout);
    final hasStrip = countries.isNotEmpty;
    final held = head.heldHead;
    final edge = BorderSide(color: tokens.colors.border, width: metrics.scale);

    final page = GlitchRefreshIndicator(
      edge: head.refreshEdge,
      onRefresh:
          model.openEmptySubscription == null
              ? handlers.refreshEverySubscription
              : () => handlers.update(model.openId),
      child: NotificationListener<UserScrollNotification>(
        onNotification: handlers.onUserScroll,
        child: CustomScrollView(
          controller: handlers.listScroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            HeldSliver(
              held: held.holdsState,
              onExtentChanged: head.settleHead,
              child: RepaintBoundary(
                key: head.stateKey,
                child: PlayStatusHead(
                  offlineSaidOnPage: watchOfflineSaidOnPage(ref, model),
                ),
              ),
            ),
            HeldSliver(
              held: held.holdsProvider,
              edge: hasStrip ? null : edge,
              onExtentChanged: head.settleHead,
              child: RepaintBoundary(
                key: head.providerKey,
                child: ColoredBox(
                  color: background,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      metrics.spacingMd,
                      metrics.spacing2xs,
                      metrics.spacingMd,
                      metrics.spacingXs,
                    ),
                    child: ProviderTopBlock(
                      model: model,
                      handlers: handlers,
                      onSearch: head.searchProvider,
                      onPick: onPick,
                      pickOpen: pickOpen,
                    ),
                  ),
                ),
              ),
            ),
            // K42 draws 12 between the search, Auto, the strip and the servers.
            // The block over this and the strip under it hold the rest of it.
            SliverToBoxAdapter(
              child: Padding(
                key: head.autoKey,
                padding: EdgeInsets.fromLTRB(
                  metrics.spacingMd,
                  offersAuto || !hasStrip ? metrics.spacing2xs : 0,
                  metrics.spacingMd,
                  offersAuto
                      ? hasStrip
                          ? metrics.spacingXs
                          : metrics.spacingSm
                      : 0,
                ),
                child:
                    offersAuto
                        ? ProviderAutoRow(model: model, handlers: handlers)
                        : null,
              ),
            ),
            if (hasStrip)
              HeldSliver(
                held: held.holdsProvider,
                edge: edge,
                child: ColoredBox(
                  key: head.stripKey,
                  color: background,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: metrics.spacing2xs),
                    child: CountryStrip(
                      key: ValueKey(model.openId),
                      countries: countries,
                      inView: handlers.countryInView,
                      firstCode: countries.first.code,
                      onTap: handlers.scrollToCountry,
                    ),
                  ),
                ),
              ),
            if (group != null && layout != null)
              ..._servers(context, ref, group, layout, searching: searching)
            else if (group != null)
              _InListPlace(child: EmptyListBody(model: model)),
            if (group == null || layout != null)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: BottomBarPlayScope.clearanceOf(context),
                ),
              ),
          ],
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        head.pageLaidOut(constraints.biggest);
        return page;
      },
    );
  }

  List<Widget> _servers(
    BuildContext context,
    WidgetRef ref,
    ServerGroup group,
    CountryListLayout layout, {
    required bool searching,
  }) {
    final metrics = context.tokens.metrics;
    final rows = ProviderServerRows.watch(
      ref,
      model: model,
      handlers: handlers,
      group: group,
      pingButton: false,
    );
    Widget row(BuildContext context, SavedServer server) =>
        rows.row(context, ref, server);
    final sides = EdgeInsets.symmetric(horizontal: metrics.spacingMd);

    if (!searching) {
      return [
        CountryServerSlivers(
          key: const ValueKey('countries'),
          layout: layout,
          rowBuilder: row,
          padding: sides,
          pinnedHeads: false,
        ),
      ];
    }

    final found = serversMatchingIn(group, query, rankedByPing);
    return [
      if (found.isEmpty)
        _InListPlace(
          child: Center(
            child: EmptyState(
              title: context.t.serverSelection.noResults,
              mode: context.shellMode,
            ),
          ),
        )
      else
        SliverPadding(
          padding: sides,
          sliver: SliverFixedExtentList(
            itemExtent: layout.rowExtent,
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: EdgeInsets.only(bottom: metrics.spacingXs),
                child: row(context, found[index]),
              ),
              childCount: found.length,
            ),
          ),
        ),
    ];
  }
}

/// What stands in the place of the list, clear of the bar.
class _InListPlace extends StatelessWidget {
  const _InListPlace({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: EdgeInsets.only(bottom: BottomBarPlayScope.clearanceOf(context)),
      child: child,
    ),
  );
}
