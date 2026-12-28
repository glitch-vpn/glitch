// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/play_home.dart';
import '../../../app/shell/play_bar.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/layout/tablet_layout.dart';
import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/centred_scroll.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_refresh_indicator.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_sheet.dart';
import '../../../core/ui/sliver_held_heads.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/ui/text_row_extent.dart';
import '../../../i18n/translations.g.dart';
import '../application/every_server_search.dart';
import '../application/empty_subscription.dart';
import '../application/home_notifier.dart';
import '../application/live_node.dart';
import 'add_config_panel.dart';
import 'back_to_top.dart';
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
    with HeldServerOrder<PlayHome>, ProviderServersState<PlayHome> {
  /// The providers' sheet is up, which the head's arrow shows.
  bool _pickOpen = false;

  /// The field of the desktop's search across every server.
  final _allSearch = GlitchSearchController();

  /// Names the phone's head, which knows what of it stays over the servers.
  final _headKey = GlobalKey();

  /// Where a pull to refresh brings its indicator out: under what stays.
  final _refreshEdge = ValueNotifier(0.0);

  /// The parts of the phone's head the keyboard takes before the way back to
  /// the top.
  final _partsInSight = ValueNotifier(HeadPart.values);

  RenderHeldPageHead? get _head =>
      _headKey.currentContext?.findRenderObject() as RenderHeldPageHead?;

  @override
  double get listLeadingExtent => _head?.leading ?? 0;

  @override
  void dispose() {
    _refreshEdge.dispose();
    _partsInSight.dispose();
    super.dispose();
  }

  void _followHead() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    _refreshEdge.value = _head?.restingFoot ?? 0;
    _partsInSight.value = _head?.inSight ?? HeadPart.values;
    followChangedList();
  });

  /// Brings [part] back where the keyboard's focus lands in it out of sight.
  void _revealPart(HeadPart part) {
    if (_head?.isInSight(part) ?? true) return;
    listScroll.jumpTo(0);
  }

  void _searchAll(String query) {
    ref.read(everyServerSearchProvider.notifier).search(query);
    listPlace.startOver();
    setState(rankAnew);
  }

  Future<void> _pick() async {
    setState(() => _pickOpen = true);
    await showProviderPick(context, onPicked: guardReplacement);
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
      if (widget.layout == PlayHomeLayout.phone) {
        return _PhoneColumn(child: failure);
      }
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
          : layout == PlayHomeLayout.phone
          ? _PhoneColumn(child: page)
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
      final page = Padding(
        padding: EdgeInsets.only(bottom: clearance),
        child: centred,
      );
      return layout == PlayHomeLayout.phone ? _PhoneColumn(child: page) : page;
    }

    final model = buildModel(context, loaded);
    // Auto's tile has no search here, and keeps the tablet's for its way back.
    final query = model.openGroup == null ? '' : searchQuery;
    return switch (layout) {
      PlayHomeLayout.phone => FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: BackToTop(
          bottom: _PlayPage.backToTopBottom(context),
          heldExtent: () => _head?.heldExtent ?? 0,
          onPressed: letGoOfTappedCountry,
          child: _PlayPage(
            model: model,
            handlers: handlers,
            headKey: _headKey,
            refreshEdge: _refreshEdge,
            partsInSight: _partsInSight,
            onHeadChanged: _followHead,
            onFocusedPart: _revealPart,
            onSearch: search,
            query: query,
            rankedByPing: rankedByPing,
            pickOpen: _pickOpen,
            onPick: () => unawaited(_pick()),
          ),
        ),
      ),
      PlayHomeLayout.portrait => PlayHomePortrait(
        model: model,
        handlers: handlers,
        query: query,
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
/// their place. [HeldPageHead] keeps the first of them at the top.
///
/// In a window wider than the phone's column the head's grounds and lines run to
/// both sides, and what they hold keeps to the column.
class _PlayPage extends ConsumerWidget {
  const _PlayPage({
    required this.model,
    required this.handlers,
    required this.headKey,
    required this.refreshEdge,
    required this.partsInSight,
    required this.onHeadChanged,
    required this.onFocusedPart,
    required this.onSearch,
    required this.query,
    required this.rankedByPing,
    required this.pickOpen,
    required this.onPick,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final GlobalKey headKey;
  final ValueListenable<double> refreshEdge;
  final ValueListenable<List<HeadPart>> partsInSight;
  final VoidCallback onHeadChanged;

  /// Told when the focus lands in a part of the head that scrolls away.
  final ValueChanged<HeadPart> onFocusedPart;
  final ValueChanged<String> onSearch;

  /// The text of the search inside the open provider.
  final String query;

  /// The page's held order of a list's servers.
  final RankedByPing rankedByPing;
  final bool pickOpen;
  final VoidCallback onPick;

  static double backToTopBottom(BuildContext context) =>
      BackToTop.overBottomBar(context, gap: context.tokens.metrics.spacingMd);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final background = tokens.colors.bg;
    final group = model.openGroup;
    final layout = model.layout;
    final searching = query.trim().isNotEmpty;
    final offersAuto = !searching && providerOffersAuto(model);
    final countries = _stripCountries(layout);
    final hasStrip = !searching && countries.isNotEmpty;
    final offline = watchOfflineSaidOnPage(ref, model);
    final foot = BackToTopRoom(
      bottom: backToTopBottom(context),
      least: BottomBarPlayScope.clearanceOf(context),
    );
    final rows =
        group == null || layout == null
            ? null
            : searching
            ? switch (serversMatchingIn(group, query, rankedByPing)) {
              [] => null,
              final found => layout.searched(found),
            }
            : layout;
    final serverRows =
        group == null
            ? null
            : ProviderServerRows.watch(
              ref,
              model: model,
              handlers: handlers,
              group: group,
              pingButton: false,
            );

    final list = NotificationListener<UserScrollNotification>(
      onNotification: handlers.onUserScroll,
      child: CustomScrollView(
        controller: handlers.listScroll,
        scrollBehavior: stillAtListEnds(context),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          HeldPageHead(
            key: headKey,
            room: _roomIn(context, countries: countries),
            provider: model.openId,
            query: query.trim(),
            rows: rows,
            foot:
                (listed, viewport) => foot.extentAfter(
                  listed,
                  viewport: viewport,
                  metrics: metrics,
                ),
            edge: BorderSide(color: tokens.colors.border, width: metrics.scale),
            onChanged: onHeadChanged,
            place: handlers.listPlace,
            state: _ordered(
              HeadPart.state,
              RepaintBoundary(
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  includeSemantics: false,
                  onFocusChange:
                      (focused) =>
                          focused ? onFocusedPart(HeadPart.state) : null,
                  child: Builder(
                    builder:
                        (context) => PlayStatusHead(
                          offlineSaidOnPage: offline,
                          padding: EdgeInsets.symmetric(
                            horizontal: _PageSides.of(
                              context,
                              inner: metrics.spacingMd,
                            ),
                            vertical: metrics.spacingSm,
                          ),
                        ),
                  ),
                ),
              ),
            ),
            block: _ordered(
              HeadPart.block,
              RepaintBoundary(
                child: ColoredBox(
                  color: background,
                  child: _InSides(
                    inner: metrics.spacingMd,
                    top: metrics.spacing2xs,
                    bottom: metrics.spacingXs,
                    child: ProviderTopBlock(
                      model: model,
                      handlers: handlers,
                      query: query,
                      onSearch: onSearch,
                      onPick: onPick,
                      pickOpen: pickOpen,
                    ),
                  ),
                ),
              ),
            ),
            // K42 draws 12 between the search, Auto, the strip and the servers.
            // The block over this and the strip under it hold the rest of it.
            auto: _ordered(
              HeadPart.auto,
              _InSides(
                inner: metrics.spacingMd,
                top: offersAuto || !hasStrip ? metrics.spacing2xs : 0,
                bottom:
                    !offersAuto
                        ? 0
                        : hasStrip
                        ? metrics.spacingXs
                        : metrics.spacingSm,
                child:
                    offersAuto
                        ? Focus(
                          canRequestFocus: false,
                          skipTraversal: true,
                          includeSemantics: false,
                          onFocusChange:
                              (focused) =>
                                  focused ? onFocusedPart(HeadPart.auto) : null,
                          child: ProviderAutoRow(
                            model: model,
                            handlers: handlers,
                          ),
                        )
                        : null,
              ),
            ),
            strip:
                hasStrip
                    ? _ordered(
                      HeadPart.strip,
                      ColoredBox(
                        color: background,
                        // The tabs run to the column's sides.
                        child: _InSides(
                          inner: 0,
                          top: metrics.spacing2xs,
                          bottom: metrics.spacing2xs,
                          child: CountryStrip(
                            key: ValueKey(model.openId),
                            countries: countries,
                            inView: handlers.countryInView,
                            firstCode: countries.first.code,
                            onTap: handlers.scrollToCountry,
                          ),
                        ),
                      ),
                    )
                    : null,
          ),
          if (rows != null && serverRows != null)
            Builder(
              builder:
                  (context) => CountryServerSlivers(
                    layout: rows,
                    rowBuilder:
                        (context, server) =>
                            serverRows.row(context, ref, server),
                    isChosen:
                        (server) => ref
                            .read(homeControllerProvider)
                            .choosesServerIn(group!.key, server.id),
                    padding: EdgeInsets.symmetric(
                      horizontal: _PageSides.of(
                        context,
                        inner: metrics.spacingMd,
                      ),
                    ),
                    pinnedHeads: false,
                  ),
            )
          else if (layout != null)
            _InListPlace(
              child: Center(
                child: EmptyState(
                  title: context.t.serverSelection.noResults,
                  mode: context.shellMode,
                ),
              ),
            )
          else if (group != null)
            _InListPlace(child: EmptyListBody(model: model)),
          if (group == null || layout != null) foot,
        ],
      ),
    );

    final page =
        !model.canRefresh
            ? list
            : ValueListenableBuilder(
              valueListenable: refreshEdge,
              builder:
                  (context, edge, list) => GlitchRefreshIndicator(
                    edge: edge,
                    onRefresh: () => handlers.update(model.openId),
                    child: list!,
                  ),
              child: list,
            );
    return LayoutBuilder(
      builder:
          (context, constraints) => _PageSides(
            column: math.max(
              0,
              (constraints.maxWidth - _PhoneColumn.widthIn(context)) / 2,
            ),
            child: page,
          ),
    );
  }

  /// [child] in the keyboard's order: [part] of the head before the way back to
  /// the top while it is in sight, and after it once it has gone.
  Widget _ordered(HeadPart part, Widget child) => ValueListenableBuilder(
    valueListenable: partsInSight,
    builder:
        (context, inSight, child) => FocusTraversalOrder(
          order: switch ((part, inSight.contains(part))) {
            (HeadPart.auto, true) => ServerListFocusOrder.auto,
            (HeadPart.auto, false) => ServerListFocusOrder.autoOutOfSight,
            (HeadPart.strip, true) => ServerListFocusOrder.countries,
            (_, true) => ServerListFocusOrder.head,
            (_, false) => ServerListFocusOrder.headOutOfSight,
          },
          child: child!,
        ),
    child: child,
  );

  /// The countries the strip names: none where one would stand alone.
  static List<CountryServers> _stripCountries(CountryListLayout? layout) {
    final named = [
      for (final country in layout?.countries ?? const <CountryServers>[])
        if (country.code.isNotEmpty) country,
    ];
    return named.length > 1 ? named : const [];
  }

  HeadRoom _roomIn(
    BuildContext context, {
    required List<CountryServers> countries,
  }) {
    final metrics = context.tokens.metrics;
    final layout = model.layout;
    final gap = TvLayout.rowGap * metrics.scale;
    final row = serverRowExtent(context) + gap;
    final heading =
        layout != null && !layout.hasHead(layout.countries.first)
            ? 0.0
            : CountryHead.listHeightIn(context) + gap;
    // A search takes the strip away, and brings it back as it ends.
    final strip = countries.isEmpty ? 0.0 : CountryStrip.barHeightIn(context);
    // The page runs under the bar, to the top of whose pill the servers count.
    final bar = metrics.pillHeight + metrics.spacingXl;
    double under(int servers) => strip + heading + servers * row - gap + bar;
    final view = View.of(context);

    return HeadRoom(
      underBoth: under(4),
      underProvider: under(3),
      sizes: (
        MediaQuery.textScalerOf(context),
        metrics.scale,
        Localizations.localeOf(context),
      ),
      // The scaffold hides the keyboard's inset from the page, so it is read
      // off the view.
      keyboard:
          () =>
              math.max(0, view.viewInsets.bottom - view.viewPadding.bottom) /
              view.devicePixelRatio,
    );
  }
}

/// The phone's content in a wide window: one column the sheet's width, centred,
/// and never wider than the window.
class _PhoneColumn extends StatelessWidget {
  const _PhoneColumn({required this.child});

  static double widthIn(BuildContext context) =>
      GlitchSheet.maxWidth * context.tokens.metrics.scale;

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints.tightFor(
        width: widthIn(context),
        height: double.infinity,
      ),
      child: child,
    ),
  );
}

/// What the window leaves on each side of the page's column.
class _PageSides extends InheritedWidget {
  const _PageSides({required this.column, required super.child});

  final double column;

  /// The page's side for what stands [inner] inside the column.
  static double of(BuildContext context, {required double inner}) =>
      context.dependOnInheritedWidgetOfExactType<_PageSides>()!.column + inner;

  @override
  bool updateShouldNotify(_PageSides oldWidget) => oldWidget.column != column;
}

/// [child] in the page's column, [inner] from its sides.
class _InSides extends StatelessWidget {
  const _InSides({
    required this.inner,
    required this.top,
    required this.bottom,
    this.child,
  });

  final double inner;
  final double top;
  final double bottom;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final side = _PageSides.of(context, inner: inner);
    return Padding(
      padding: EdgeInsets.fromLTRB(side, top, side, bottom),
      child: child,
    );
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
