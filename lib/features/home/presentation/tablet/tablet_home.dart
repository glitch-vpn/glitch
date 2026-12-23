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
import '../../../../core/ui/keyboard_focus.dart';
import '../../../../core/ui/store_failure_card.dart';
import '../../../../data/data_providers.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/live_node.dart';
import '../country_server_list.dart';
import '../held_server_order.dart';
import '../home_hero.dart';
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
    final groups = ref.watch(serverGroupsProvider(byLastUse: true));
    final empty = groups.hasValue && !anyServers(groups.requireValue);
    final settled = groups.hasValue;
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
                      handlers: handlers,
                      searching: searchQuery.trim().isNotEmpty,
                      list: _list(model, tablet),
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

  /// The open tile's servers, or the search's results in their place. Built with
  /// the page and handed down whole, so the keyboard, which moves the page's
  /// foot on every frame of its climb, filters and ranks nothing again.
  Widget _list(ProviderServersModel model, TabletLayout tablet) {
    final query = searchQuery;
    final searching = query.trim().isNotEmpty;
    final group = model.openGroup;

    if (searching && group == null) {
      return EveryServerResults(
        groups: model.groups.values.toList(),
        query: query,
        model: model,
        handlers: handlers,
        rankedByPing: rankedByPing,
      );
    }
    return ProviderListArea(
      model: model,
      handlers: handlers,
      countryWidth: tablet.countryWidth,
      found:
          searching && group != null
              ? serversMatchingIn(group, query, rankedByPing)
              : null,
    );
  }
}

/// The shelf, and under it the open tile's head, search and servers.
///
/// The shell keeps the page's size under the system keyboard, so while the
/// search is typed in, the shelf and the head give their room to the results
/// and the lists end above the keyboard. They stay until the keyboard is down,
/// also when a press on a result has already taken the caret.
class _Main extends StatefulWidget {
  const _Main({
    required this.model,
    required this.handlers,
    required this.searching,
    required this.list,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;

  /// The search holds text.
  final bool searching;
  final Widget list;

  @override
  State<_Main> createState() => _MainState();
}

class _MainState extends State<_Main> {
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
        // Hidden, the shelf keeps where it was swiped to and takes no focus.
        Visibility(
          visible: !_typing,
          maintainState: true,
          child: Padding(
            padding: EdgeInsets.only(bottom: tablet.edge),
            child: TabletShelf(
              tiles: widget.model.tiles,
              openId: widget.model.openId,
              onOpen: widget.handlers.openTile,
            ),
          ),
        ),
        Expanded(
          child: _Pane(
            model: widget.model,
            handlers: widget.handlers,
            searching: widget.searching,
            list: widget.list,
            onSearchFocus:
                (focused) => setState(() => _searchFocused = focused),
            typing: _typing,
            covered: covered,
          ),
        ),
      ],
    );
  }
}

/// The open tile's head, its warning, its search and its Auto over [list].
///
/// In a window too short for all of it the list keeps two rows, and what stands
/// over it scrolls in the room that is left.
class _Pane extends StatelessWidget {
  const _Pane({
    required this.model,
    required this.handlers,
    required this.searching,
    required this.list,
    required this.onSearchFocus,
    required this.typing,
    required this.covered,
  });

  static const _rowsKept = 2;

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final bool searching;
  final Widget list;
  final ValueChanged<bool> onSearchFocus;

  /// The search is typed in over the keyboard: the head gives up its room.
  final bool typing;

  /// How much of the page's foot the keyboard covers.
  final double covered;

  /// The height of the first country's head and the rows the list keeps; none
  /// where the tile lists no server.
  double _listMinimum(BuildContext context) {
    if (model.layout == null && !searching) return 0;
    final gap = context.tokens.metrics.listGap;
    return CountryHead.listHeightIn(context) +
        (serverRowExtent(context) + gap) * _rowsKept;
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final id = model.openId;

    final over = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Visibility(
          visible: !typing,
          maintainState: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProviderPaneHead(
                model: model,
                handlers: handlers,
                actions: PaneActions.labelled,
              ),
              SizedBox(height: metrics.spacingSm),
              if (handlers.failedUpdateId == id) ...[
                GlitchContentWarning(text: context.t.subscription.updateFailed),
                SizedBox(height: metrics.spacingSm),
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
            child: OpenTileSearchField(model: model, handlers: handlers),
          ),
          SizedBox(height: metrics.spacingSm),
        ],
        if (!searching && providerOffersAuto(model)) ...[
          ProviderAutoRow(
            model: model,
            handlers: handlers,
            trailingWidth: ServerChoiceRow.touchActionsWidth(metrics),
          ),
          SizedBox(height: metrics.listGap),
        ],
      ],
    );

    return LayoutBuilder(
      builder:
          (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  // The field being typed in is never cut.
                  maxHeight:
                      typing
                          ? constraints.maxHeight
                          : math.max(
                            0,
                            constraints.maxHeight - _listMinimum(context),
                          ),
                ),
                child: GlitchRevealKeyboardFocus(
                  child: SingleChildScrollView(primary: false, child: over),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: covered),
                  child: list,
                ),
              ),
            ],
          ),
    );
  }
}
