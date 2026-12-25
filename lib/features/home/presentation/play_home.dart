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
import '../../../core/theme/glitch_motion.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/centred_scroll.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_refresh_indicator.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/pinned_edges_layout.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/ui/text_row_extent.dart';
import '../../../data/db/app_database.dart';
import '../../../i18n/translations.g.dart';
import '../application/every_server_search.dart';
import '../application/empty_subscription.dart';
import '../application/live_node.dart';
import 'add_config_panel.dart';
import 'connect_press.dart';
import 'country_server_list.dart';
import 'country_strip.dart';
import 'held_server_order.dart';
import 'home_cause.dart';
import 'home_play_button.dart';
import 'home_status_line.dart';
import 'play_status_head.dart';
import 'play_home_desktop.dart';
import 'play_home_portrait.dart';
import 'provider_pick_sheet.dart';
import 'provider_servers.dart';
import 'shelf_tiles.dart';

/// K42's Home on the phone: the status and the chosen server at the top, and
/// under it, in one scroll, the open provider's head, its search, its Auto, the
/// countries strip and the servers. Play stands in the bottom bar.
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
    with HeldServerOrder<PlayHome>, ProviderServersState<PlayHome> {
  /// The providers' sheet is up, which the head's arrow shows.
  bool _pickOpen = false;

  /// The field of the desktop's search across every server.
  final _allSearch = GlitchSearchController();

  /// Names the page's top block, which stands in the scroll before the first
  /// country head.
  final _topKey = GlobalKey();

  @override
  double get listLeadingExtent => _heightOf(_topKey);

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
    final tokens = context.tokens;
    return switch (layout) {
      PlayHomeLayout.phone => PinnedEdgesLayout(
        header: PlayStatusHead(
          offlineSaidOnPage: watchOfflineSaidOnPage(ref, model),
        ),
        // At the ordinary text size the status keeps its place on any screen,
        // a phone on its side too.
        bodyMinHeight:
            isTextEnlarged(context, tokens.typography.bodyS)
                ? PinnedEdgesLayout.minimumBody * tokens.metrics.scale +
                    clearance
                : 0,
        body:
            (context, {required headerScrolls}) => _PlayPage(
              model: model,
              handlers: handlers,
              statusScrolls: headerScrolls,
              topKey: _topKey,
              leadingExtent: () => listLeadingExtent,
              query: searchQuery,
              onSearch: search,
              rankedByPing: rankedByPing,
              pickOpen: _pickOpen,
              onPick: () => unawaited(_pick()),
            ),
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

/// The page under the status: the open provider's head, its search, its Auto,
/// the countries strip and the servers, or what stands in their place.
class _PlayPage extends ConsumerWidget {
  const _PlayPage({
    required this.model,
    required this.handlers,
    required this.statusScrolls,
    required this.topKey,
    required this.leadingExtent,
    required this.query,
    required this.onSearch,
    required this.rankedByPing,
    required this.pickOpen,
    required this.onPick,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;

  /// The screen is too short to pin the status, so it opens the top block.
  final bool statusScrolls;

  /// Names the top block, whose height the list's offsets are counted from.
  final GlobalKey topKey;

  /// The top block's height, as the page measures it.
  final ValueGetter<double> leadingExtent;

  /// The text of the search inside the open provider.
  final String query;
  final ValueChanged<String> onSearch;

  /// The page's held order of a list's servers.
  final RankedByPing rankedByPing;
  final bool pickOpen;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    final id = model.openId;
    final group = model.openGroup;
    final searching = query.trim().isNotEmpty;
    final layout = model.layout;
    final named = [
      for (final country in layout?.countries ?? const <CountryServers>[])
        if (country.code.isNotEmpty) country,
    ];
    final hasStrip = !searching && named.length > 1;
    final stripExtent = CountryStrip.heightIn(context) + 2 * metrics.spacing2xs;

    final top = SliverToBoxAdapter(
      child: Column(
        key: topKey,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A place of its own while the status is pinned, so the search under
          // it keeps its caret as the keyboard rises.
          statusScrolls
              ? PlayStatusHead(
                offlineSaidOnPage: watchOfflineSaidOnPage(ref, model),
              )
              : const SizedBox.shrink(),
          Padding(
            // K42 draws 12 between Auto and the strip, 4 of which the pinned
            // strip's own room above its tabs already holds.
            padding: EdgeInsets.fromLTRB(
              metrics.spacingMd,
              metrics.spacing2xs,
              metrics.spacingMd,
              hasStrip
                  ? metrics.spacingSm - metrics.spacing2xs
                  : metrics.spacingSm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spacingSm,
              children: [
                ProviderTopBlock(
                  model: model,
                  handlers: handlers,
                  searching: searching,
                  onSearch: onSearch,
                  onPick: onPick,
                  pickOpen: pickOpen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final bottom = SliverToBoxAdapter(
      child: SizedBox(height: BottomBarPlayScope.clearanceOf(context)),
    );

    final Widget scroll;
    if (id == autoTileId) {
      scroll = CustomScrollView(
        controller: handlers.listScroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [top, bottom],
      );
    } else if (group == null) {
      scroll = const SizedBox.shrink();
    } else if (layout == null) {
      scroll = CustomScrollView(
        controller: handlers.listScroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          top,
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: BottomBarPlayScope.clearanceOf(context),
              ),
              child: EmptyListBody(model: model),
            ),
          ),
        ],
      );
    } else {
      final rows = ProviderServerRows.watch(
        ref,
        model: model,
        handlers: handlers,
        group: group,
        pingButton: false,
      );
      Widget row(BuildContext context, SavedServer server) =>
          rows.row(context, ref, server);

      if (searching) {
        final found = serversMatchingIn(group, query, rankedByPing);
        scroll = CustomScrollView(
          controller: handlers.listScroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            top,
            if (found.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: BottomBarPlayScope.clearanceOf(context),
                  ),
                  child: Center(
                    child: EmptyState(
                      title: translations.serverSelection.noResults,
                      mode: context.shellMode,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
                sliver: SliverFixedExtentList(
                  itemExtent: serverRowExtent(context) + metrics.spacingXs,
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: EdgeInsets.only(bottom: metrics.spacingXs),
                      child: row(context, found[index]),
                    ),
                    childCount: found.length,
                  ),
                ),
              ),
            bottom,
          ],
        );
      } else {
        scroll = NotificationListener<UserScrollNotification>(
          onNotification: handlers.onUserScroll,
          child: CountryServerList(
            layout: layout,
            controller: handlers.listScroll,
            rowBuilder: row,
            room: 0,
            sideInset: metrics.spacingMd,
            pinnedHeads: false,
            physics: const AlwaysScrollableScrollPhysics(),
            leading: [
              top,
              if (hasStrip)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StripDelegate(
                    gap: metrics.spacing2xs,
                    extent: stripExtent,
                    strip: CountryStrip(
                      countries: named,
                      inView: handlers.countryInView,
                      firstCode: named.first.code,
                      onTap: handlers.scrollToCountry,
                    ),
                    background: tokens.colors.bg,
                  ),
                ),
            ],
            trailing: [bottom],
          ),
        );
      }
    }

    final refreshing = GlitchRefreshIndicator(
      onRefresh:
          model.openEmptySubscription == null
              ? handlers.refreshEverySubscription
              : () => handlers.update(id),
      child: scroll,
    );
    if (!hasStrip) return refreshing;

    return Stack(
      children: [
        Positioned.fill(child: refreshing),
        _PinnedStripFade(
          listScroll: handlers.listScroll,
          leadingExtent: leadingExtent,
          top: stripExtent,
        ),
      ],
    );
  }
}

/// The countries strip pinned under the status while the servers scroll
/// beneath it, 4 above and below its tabs.
class _StripDelegate extends SliverPersistentHeaderDelegate {
  const _StripDelegate({
    required this.extent,
    required this.gap,
    required this.strip,
    required this.background,
  });

  final double extent;

  /// The room over and under the tabs.
  final double gap;
  final Widget strip;
  final Color background;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: background,
    child: Padding(padding: EdgeInsets.symmetric(vertical: gap), child: strip),
  );

  @override
  bool shouldRebuild(_StripDelegate oldDelegate) =>
      oldDelegate.extent != extent ||
      oldDelegate.gap != gap ||
      oldDelegate.strip != strip ||
      oldDelegate.background != background;
}

/// The fade under the countries strip while it holds pinned over the servers:
/// once the list has scrolled past the top block, which stands in its place
/// before.
class _PinnedStripFade extends StatelessWidget {
  const _PinnedStripFade({
    required this.listScroll,
    required this.leadingExtent,
    required this.top,
  });

  static const height = 16.0;

  final ScrollController listScroll;

  /// The top block's height: the fade stands once the list has scrolled past it.
  final ValueGetter<double> leadingExtent;

  /// Where the strip ends.
  final double top;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final background = tokens.colors.bg;

    return ListenableBuilder(
      listenable: listScroll,
      builder: (context, _) {
        final leading = leadingExtent();
        // Two scroll views hold the controller for the frames a provider
        // changes in; the fade waits for one.
        final pinned =
            listScroll.positions.length == 1 && listScroll.offset >= leading;

        return Positioned(
          top: top,
          left: 0,
          right: 0,
          height: _PinnedStripFade.height * tokens.metrics.scale,
          child: IgnorePointer(
            child: AnimatedOpacity(
              duration: GlitchMotion.stateDuration,
              curve: GlitchMotion.stateCurve,
              opacity: pinned ? 1 : 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [background, background.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The height the widget keyed [key] has been laid out at, or 0 before it is.
double _heightOf(GlobalKey key) {
  final box = key.currentContext?.findRenderObject();
  return box is RenderBox && box.hasSize ? box.size.height : 0;
}
