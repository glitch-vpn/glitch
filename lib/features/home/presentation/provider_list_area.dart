// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/layout/tablet_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_refresh_indicator.dart';
import '../../../data/db/app_database.dart';
import '../../../i18n/translations.g.dart';
import '../application/auto_left_out.dart';
import 'country_server_list.dart';
import 'left_out_line.dart';
import 'pool_pane.dart';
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
    required this.pinging,
    this.countryWidth,
    this.bottomRoom = 0,
    this.found,
    super.key,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final bool pinging;
  final double? countryWidth;
  final double bottomRoom;

  final List<SavedServer>? found;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final id = model.openId;
    final group = model.openGroup;
    final room = SizedBox(height: bottomRoom);

    if (id == autoTileId) {
      return _PullToRefresh(
        onRefresh: handlers.refreshEverySubscription,
        child: CustomScrollView(
          controller: handlers.listScroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            LeftOutSliver(servers: ref.watch(autoLeftOutProvider).servers),
            SliverToBoxAdapter(child: room),
          ],
        ),
      );
    }
    if (group == null) return const SizedBox.shrink();
    final layout = model.layout;
    if (layout == null) {
      return _PullToRefresh(
        onRefresh: handlers.refreshEverySubscription,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomRoom),
          child: EmptyPoolBody(group: group),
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
      pinging: pinging,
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
      final metrics = tokens.metrics;
      return CustomScrollView(
        controller: handlers.listScroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFixedExtentList(
            itemExtent: metrics.listRowTall + metrics.listGap,
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: EdgeInsets.only(bottom: metrics.listGap),
                child: rows.row(context, ref, matches[index]),
              ),
              childCount: matches.length,
            ),
          ),
          SliverToBoxAdapter(child: room),
        ],
      );
    }
    final leftOut = ref.watch(groupAutoLeftOutProvider(group.key)).servers;

    return LayoutBuilder(
      builder:
          (context, pane) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.metrics.listGap,
            children: [
              if (leftOut.isNotEmpty)
                LeftOutBlock(servers: leftOut, paneHeight: pane.maxHeight),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: TabletLayout.of(context).columnGap,
                  children: [
                    if (countryWidth case final width? when named.length > 1)
                      TabletCountryColumn(
                        countries: named,
                        inView: handlers.countryInView,
                        firstCode: named.first.code,
                        onTap: handlers.scrollToCountry,
                        width: width,
                        controller: handlers.countryScroll,
                        bottomRoom: bottomRoom,
                      ),
                    Expanded(
                      child: NotificationListener<UserScrollNotification>(
                        onNotification: handlers.onUserScroll,
                        child: _PullToRefresh(
                          onRefresh: handlers.refreshEverySubscription,
                          child: CountryServerList(
                            layout: layout,
                            controller: handlers.listScroll,
                            rowBuilder:
                                (context, server) =>
                                    rows.row(context, ref, server),
                            room: 0,
                            physics: const AlwaysScrollableScrollPhysics(),
                            trailing: [SliverToBoxAdapter(child: room)],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
          child is CountryServerList || child is ScrollView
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
