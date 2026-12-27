// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/shell_mode.dart';
import '../../../../core/layout/tablet_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/choice_rows.dart';
import '../../../../core/ui/empty_state.dart';
import '../../../../core/ui/glitch_content_warning.dart';
import '../../../../core/ui/store_failure_card.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/empty_subscription.dart';
import '../../application/live_node.dart';
import '../back_to_top.dart';
import '../held_server_order.dart';
import '../home_hero.dart';
import '../open_provider_tile.dart';
import '../provider_list_area.dart';
import '../provider_servers.dart';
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
    with HeldServerOrder<TabletHome>, ProviderServersState<TabletHome> {
  @override
  Widget build(BuildContext context) {
    final tablet = TabletLayout.of(context);
    final groups = watchGroups();
    final settled = groups.hasValue;
    final empty = settled && !anyServers(groups.requireValue);
    final nothingAdded =
        empty && emptySubscriptionOfHome(groups.requireValue) == null;
    final model = settled ? buildModel(context, groups.requireValue) : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tablet.gutter,
      children: [
        // Each column is walked whole: the hero's Connect stands beside the
        // main column's rows, which would take turns with it by height.
        FocusTraversalGroup(
          child: SizedBox(
            width: tablet.lead,
            child: Center(
              child: HomeHero(
                dimmed: empty,
                offlineSaidOnPage:
                    model != null && watchOfflineSaidOnPage(ref, model),
                animate: widget.animate,
                slotWidth: tablet.mascotWidth,
                width: tablet.lead,
                onChooseServer: selectEveryProvider,
                onAddConfig: widget.onAddConfig,
              ),
            ),
          ),
        ),
        Expanded(
          child: FocusTraversalGroup(
            child:
                nothingAdded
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
                      handlers: handlers,
                      countryWidth: tablet.countryWidth,
                      query: searchQuery,
                      onSearch: search,
                      rankedByPing: rankedByPing,
                    )
                    : switch (groups.error) {
                      final Object error => Center(
                        child: StoreFailureCard(error: error),
                      ),
                      null => const SizedBox.shrink(),
                    },
          ),
        ),
      ],
    );
  }
}

/// The shelf, and under it the open tile's head, search and servers.
///
/// The shell keeps the page's size under the system keyboard, so while the
/// search is typed in, the shelf and the head give their room to the results
/// and the lists end above the keyboard. They stay until the keyboard is down,
/// also when a press on a result has already taken the caret.
class _Main extends ConsumerStatefulWidget {
  const _Main({
    required this.model,
    required this.handlers,
    required this.countryWidth,
    required this.query,
    required this.onSearch,
    required this.rankedByPing,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final double countryWidth;
  final String query;
  final ValueChanged<String> onSearch;
  final RankedByPing rankedByPing;

  @override
  ConsumerState<_Main> createState() => _MainState();
}

class _MainState extends ConsumerState<_Main> {
  bool _searchFocused = false;
  bool _typing = false;

  @override
  Widget build(BuildContext context) {
    final tablet = TabletLayout.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    _typing = keyboard > 0 && (_typing || _searchFocused);
    final covered =
        _typing
            ? math.max(
              0.0,
              keyboard - MediaQuery.viewPaddingOf(context).bottom - tablet.edge,
            )
            : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Offstage(
          offstage: _typing,
          child: Padding(
            padding: EdgeInsets.only(bottom: tablet.edge),
            child: TabletShelf(
              tiles: widget.model.tiles,
              openId: widget.model.openId,
              onOpen: ref.read(openProviderTileProvider.notifier).open,
            ),
          ),
        ),
        Expanded(
          child: _Pane(
            model: widget.model,
            handlers: widget.handlers,
            countryWidth: widget.countryWidth,
            query: widget.query,
            onSearch: widget.onSearch,
            onSearchFocus:
                (focused) => setState(() => _searchFocused = focused),
            rankedByPing: widget.rankedByPing,
            typing: _typing,
            covered: covered,
          ),
        ),
      ],
    );
  }
}

/// The open tile's head, its warning, its search, its Auto and its servers, or
/// the search's results in their place.
class _Pane extends ConsumerWidget {
  const _Pane({
    required this.model,
    required this.handlers,
    required this.countryWidth,
    required this.query,
    required this.onSearch,
    required this.onSearchFocus,
    required this.rankedByPing,
    required this.typing,
    required this.covered,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final double countryWidth;
  final String query;
  final ValueChanged<String> onSearch;
  final ValueChanged<bool> onSearchFocus;
  final RankedByPing rankedByPing;

  /// The search is typed in over the keyboard: the head gives up its room.
  final bool typing;

  /// How much of the page's foot the keyboard covers.
  final double covered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final id = model.openId;
    final group = model.openGroup;
    final searching = query.trim().isNotEmpty;

    final backToTopBottom = covered + tokens.metrics.spacingLg;

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FocusTraversalOrder(
            order: ServerListFocusOrder.head,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Offstage(
                  offstage: typing,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ProviderPaneHead(
                        model: model,
                        handlers: handlers,
                        actions: PaneActions.labelled,
                      ),
                      SizedBox(height: tokens.metrics.spacingSm),
                      if (handlers.failedUpdateId == id) ...[
                        GlitchContentWarning(
                          text: translations.subscription.updateFailed,
                        ),
                        SizedBox(height: tokens.metrics.spacingSm),
                      ],
                    ],
                  ),
                ),
                if (model.openServers.isNotEmpty) ...[
                  Focus(
                    key: ValueKey(id),
                    canRequestFocus: false,
                    skipTraversal: true,
                    onFocusChange: onSearchFocus,
                    child: OpenTileSearchField(
                      model: model,
                      text: query,
                      onChanged: onSearch,
                    ),
                  ),
                  SizedBox(height: tokens.metrics.spacingSm),
                ],
                if (!searching && providerOffersAuto(model)) ...[
                  ProviderAutoRow(
                    model: model,
                    handlers: handlers,
                    trailingWidth: ServerChoiceRow.touchActionsWidth(
                      tokens.metrics,
                    ),
                  ),
                  SizedBox(height: tokens.metrics.listGap),
                ],
              ],
            ),
          ),
          Expanded(
            child:
                searching && group == null
                    ? EveryServerResults(
                      groups: model.groups.values.toList(),
                      query: query,
                      model: model,
                      handlers: handlers.copyWith(
                        pickServer:
                            (server, listed, {onPicked}) => handlers.pickServer(
                              server,
                              listed,
                              onPicked:
                                  () => ref
                                      .read(openProviderTileProvider.notifier)
                                      .open(listed),
                            ),
                      ),
                      rankedByPing: rankedByPing,
                      bottomRoom: covered,
                      backToTopBottom: backToTopBottom,
                    )
                    : ProviderListArea(
                      model: model,
                      handlers: handlers,
                      countryWidth: countryWidth,
                      bottomRoom: covered,
                      backToTopBottom: backToTopBottom,
                      found:
                          searching && group != null
                              ? serversMatchingIn(group, query, rankedByPing)
                              : null,
                      query: query,
                    ),
          ),
        ],
      ),
    );
  }
}
