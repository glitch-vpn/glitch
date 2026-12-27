// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/layout/tablet_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_refresh_indicator.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'back_to_top.dart';
import 'country_server_list.dart';
import 'held_page_head.dart';
import 'held_server_order.dart';
import 'provider_servers.dart';
import 'shelf_tiles.dart';
import 'tablet/tablet_country_column.dart';

/// The open tile's servers under its head: the countries as a column beside
/// the servers where [countryWidth] is given, each of the two scrolling on its
/// own, or the servers alone where it is null (the desktop's tree holds the
/// countries). The tablet's Home, Home with Play on a tablet held upright and
/// on the desktop draw it.
///
/// [found] is a search's result inside the open provider: a flat list in place
/// of the countries, or the empty state where nothing matched. [bottomRoom] is
/// what a bar floating over the page's foot takes.
class ProviderListArea extends ConsumerWidget {
  const ProviderListArea({
    required this.model,
    required this.handlers,
    required this.backToTopBottom,
    this.countryWidth,
    this.bottomRoom = 0,
    this.found,
    this.query = '',
    super.key,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final double? countryWidth;
  final double bottomRoom;

  /// See [BackToTop.bottom].
  final double backToTopBottom;

  final List<SavedServer>? found;

  /// The search that [found] answers.
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = model.openId;
    final group = model.openGroup;
    final room = SizedBox(height: bottomRoom);

    if (id == autoTileId) {
      return _PullToRefresh(
        onRefresh: handlers.refreshEverySubscription,
        child: CustomScrollView(
          controller: handlers.listScroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [SliverToBoxAdapter(child: room)],
        ),
      );
    }
    if (group == null) return const SizedBox.shrink();
    final layout = model.layout;
    if (layout == null) {
      return _PullToRefresh(
        onRefresh:
            model.openEmptySubscription == null
                ? handlers.refreshEverySubscription
                : () => handlers.update(id),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomRoom),
          child: EmptyListBody(model: model),
        ),
      );
    }

    final named = [
      for (final country in layout.countries)
        if (country.code.isNotEmpty) country,
    ];
    final rows = ProviderServerRows.watch(
      ref,
      model: model,
      handlers: handlers,
      group: group,
    );
    final matches = found;
    if (matches != null) {
      if (matches.isEmpty) {
        return Padding(
          padding: EdgeInsets.only(bottom: bottomRoom),
          child: Center(
            child: EmptyState(
              title: context.t.serverSelection.noResults,
              mode: context.shellMode,
            ),
          ),
        );
      }
      return BackToTop(
        bottom: backToTopBottom,
        child: _PlacedServerList(
          layout: layout.searched(matches),
          provider: id,
          query: query.trim(),
          handlers: handlers,
          rowBuilder: (context, server) => rows.row(context, ref, server),
          isChosen:
              (server) => ref
                  .read(homeControllerProvider)
                  .choosesServerIn(group.key, server.id),
          bottomRoom: bottomRoom,
          backToTopBottom: backToTopBottom,
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TabletLayout.of(context).columnGap,
      children: [
        if (countryWidth case final width? when named.length > 1)
          FocusTraversalOrder(
            order: ServerListFocusOrder.countries,
            child: TabletCountryColumn(
              countries: named,
              inView: handlers.countryInView,
              firstCode: named.first.code,
              onTap: handlers.scrollToCountry,
              width: width,
              controller: handlers.countryScroll,
              bottomRoom: bottomRoom,
            ),
          ),
        Expanded(
          child: BackToTop(
            bottom: backToTopBottom,
            onPressed: handlers.letGoOfTappedCountry,
            child: NotificationListener<UserScrollNotification>(
              onNotification: handlers.onUserScroll,
              child: _PullToRefresh(
                onRefresh: handlers.refreshEverySubscription,
                child: _PlacedServerList(
                  layout: layout,
                  provider: id,
                  handlers: handlers,
                  rowBuilder:
                      (context, server) => rows.row(context, ref, server),
                  isChosen:
                      (server) => ref
                          .read(homeControllerProvider)
                          .choosesServerIn(group.key, server.id),
                  bottomRoom: bottomRoom,
                  backToTopBottom: backToTopBottom,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The servers in a scroll of their own, which keeps the first in sight where it
/// is as they change. Another [provider] or [query] starts from its first.
class _PlacedServerList extends StatelessWidget {
  const _PlacedServerList({
    required this.layout,
    required this.provider,
    required this.handlers,
    required this.rowBuilder,
    required this.isChosen,
    required this.bottomRoom,
    required this.backToTopBottom,
    this.query = '',
  });

  final CountryListLayout layout;
  final Object provider;
  final String query;
  final ProviderServersHandlers handlers;
  final Widget Function(BuildContext context, SavedServer server) rowBuilder;
  final bool Function(SavedServer server) isChosen;
  final double bottomRoom;
  final double backToTopBottom;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final foot = BackToTopRoom(bottom: backToTopBottom, least: bottomRoom);

    return CountryServerList(
      layout: layout,
      controller: handlers.listScroll,
      rowBuilder: rowBuilder,
      isChosen: isChosen,
      room: 0,
      physics: const AlwaysScrollableScrollPhysics(),
      keysReachEveryRow: true,
      place: HeldPageHead.outside(
        provider: provider,
        query: query,
        rows: layout,
        foot:
            (listed, viewport) =>
                foot.extentAfter(listed, viewport: viewport, metrics: metrics),
        onChanged: handlers.onListChanged,
        place: handlers.listPlace,
      ),
      trailing: [foot],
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
    return GlitchRefreshIndicator(
      onRefresh: onRefresh,
      child:
          child is _PlacedServerList || child is ScrollView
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

/// The servers of every provider that match the query, by ping, each country
/// under its head and each row naming its provider where the protocol stands.
class EveryServerResults extends ConsumerWidget {
  const EveryServerResults({
    required this.groups,
    required this.query,
    required this.model,
    required this.handlers,
    required this.rankedByPing,
    required this.backToTopBottom,
    this.bottomRoom = 0,
    super.key,
  });

  final List<ServerGroup> groups;
  final String query;
  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final RankedByPing rankedByPing;

  /// What covers the page's foot: a bar floating over it, or the keyboard.
  final double bottomRoom;

  /// See [BackToTop.bottom].
  final double backToTopBottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final (:ranked, :groupOf) = serversMatchingEverywhere(
      groups,
      query,
      rankedByPing,
    );
    if (ranked.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(bottom: bottomRoom),
        child: Center(
          child: EmptyState(
            title: context.t.serverSelection.noResults,
            mode: context.shellMode,
          ),
        ),
      );
    }

    final rowsOf = {
      for (final group in groupOf.values.toSet())
        group.key: ProviderServerRows.watch(
          ref,
          model: model,
          handlers: handlers,
          group: group,
          namesProvider: true,
        ),
    };

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: BackToTop(
        bottom: backToTopBottom,
        child: _PlacedServerList(
          layout: CountryListLayout(
            countries: countriesOf(ranked, Localizations.localeOf(context)),
            scale: metrics.scale,
            rowHeight: serverRowExtent(context),
            headHeight: CountryHead.listHeightIn(context),
          ),
          provider: autoTileId,
          query: query.trim(),
          handlers: handlers,
          rowBuilder:
              (context, server) =>
                  rowsOf[groupOf[server.id]!.key]!.row(context, ref, server),
          isChosen:
              (server) => ref
                  .read(homeControllerProvider)
                  .choosesServerIn(groupOf[server.id]!.key, server.id),
          bottomRoom: bottomRoom,
          backToTopBottom: backToTopBottom,
        ),
      ),
    );
  }
}
