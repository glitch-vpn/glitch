// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/shell_mode.dart';
import '../../../../core/layout/tablet_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/choice_rows.dart';
import '../../../../core/ui/empty_state.dart';
import '../../../../core/ui/glitch_content_warning.dart';
import '../../../../core/ui/store_failure_card.dart';
import '../../../../data/data_providers.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/home_notifier.dart';
import '../../application/live_node.dart';
import '../held_server_order.dart';
import '../home_hero.dart';
import '../open_provider_tile.dart';
import '../pool_pane.dart';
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
        SizedBox(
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
                    handlers: handlers,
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

/// The shelf, and under it the open tile's head and servers.
class _Main extends ConsumerWidget {
  const _Main({
    required this.model,
    required this.handlers,
    required this.countryWidth,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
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
          onOpen: ref.read(openProviderTileProvider.notifier).open,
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

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final double countryWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final home = ref.watch(homeControllerProvider);
    final id = model.openId;
    final group = model.openGroup;
    final (:updating, :pinging) = poolRunsOf(home, id: id, group: group);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProviderPaneHead(model: model, handlers: handlers),
        SizedBox(height: tokens.metrics.spacingSm),
        if (handlers.failedUpdateId == id) ...[
          GlitchContentWarning(text: translations.subscription.updateFailed),
          SizedBox(height: tokens.metrics.spacingSm),
        ],
        if (providerOffersAuto(model)) ...[
          ProviderAutoRow(
            model: model,
            handlers: handlers,
            trailingWidth: ServerChoiceRow.touchActionsWidth(tokens.metrics),
          ),
          SizedBox(height: tokens.metrics.listGap),
        ],
        Expanded(
          child: ProviderListArea(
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
