// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_content_warning.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/selectable_button_semantics.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'country_server_list.dart';
import 'held_server_order.dart';
import 'home_play_button.dart';
import 'open_provider_tile.dart';
import 'play_status_head.dart';
import 'pool_pane.dart';
import 'provider_list_area.dart';
import 'provider_servers.dart';
import 'shelf_tiles.dart';
import 'tablet/tablet_country_column.dart';

/// K42's Home in the desktop's Standard window (LS1–LS4, LS8–LS11): the status
/// heads the page with Play at its left, and under it two columns. At the left
/// the search across every server over the providers as a tree, the open one's
/// countries nested under it; at the right the provider's head with ⋮, Auto
/// with Update and Ping all beside it, and the servers at the pointer's
/// density. A search puts its results, by country with the provider in each
/// row, in the servers' place.
///
/// Ctrl+F puts the caret in the search and Esc clears it.
class PlayHomeDesktop extends ConsumerWidget {
  const PlayHomeDesktop({
    required this.groups,
    required this.model,
    required this.handlers,
    required this.query,
    required this.searchController,
    required this.onSearch,
    required this.rankedByPing,
    super.key,
  });

  /// The width of the providers' column, in design dp.
  static const treeWidth = 176.0;

  final List<ServerGroup> groups;
  final ProviderServersModel model;
  final ProviderServersHandlers handlers;

  /// The text of the search across every server.
  final String query;
  final GlitchSearchController searchController;
  final ValueChanged<String> onSearch;

  /// The page's held order of a list's servers.
  final RankedByPing rankedByPing;

  bool get _searching => query.trim().isNotEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;

    void openProvider(Object id) {
      searchController.clear(refocus: false);
      ref.read(openProviderTileProvider.notifier).open(id);
    }

    // The scope keeps focus that leaves the field inside the page, so the keys
    // still reach the bindings after a click elsewhere on it.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            searchController.focus,
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true):
            searchController.focus,
        if (_searching)
          const SingleActivator(LogicalKeyboardKey.escape):
              searchController.clear,
      },
      child: FocusScope(
        autofocus: true,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            metrics.spacingLg,
            metrics.spacingMd,
            metrics.spacingLg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingLg,
            children: [
              const PlayStatusHead.desktop(play: HomePlayButton()),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: metrics.spacingMd,
                  children: [
                    SizedBox(
                      width: treeWidth * metrics.scale,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: metrics.spacingSm,
                        children: [
                          GlitchSearchField(
                            placeholder:
                                context.t.serverSelection.search.allServers,
                            controller: searchController,
                            onChanged: onSearch,
                          ),
                          Expanded(
                            child: _ProviderTree(
                              model: model,
                              handlers: handlers,
                              collapsed: _searching,
                              onOpen: openProvider,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child:
                          _searching
                              ? _Results(
                                groups: groups,
                                query: query,
                                model: model,
                                handlers: handlers.copyWith(
                                  pickServer: (server, listed) async {
                                    await handlers.pickServer(server, listed);
                                    openProvider(listed);
                                  },
                                ),
                                rankedByPing: rankedByPing,
                              )
                              : _Pane(model: model, handlers: handlers),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The providers in a column, each a row of the list's height, and under the
/// open one its countries one level in.
class _ProviderTree extends StatelessWidget {
  const _ProviderTree({
    required this.model,
    required this.handlers,
    required this.collapsed,
    required this.onOpen,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;

  /// A search is showing its results: no provider is open in the tree.
  final bool collapsed;
  final ValueChanged<Object> onOpen;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final named = [
      for (final country in model.layout?.countries ?? const <CountryServers>[])
        if (country.code.isNotEmpty) country,
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final tile in model.tiles) ...[
            _TreeRow(
              tile: tile,
              open: !collapsed && tile.id == model.openId,
              onTap: () => onOpen(tile.id),
            ),
            if (!collapsed && tile.id == model.openId && named.length > 1)
              Padding(
                padding: EdgeInsets.only(
                  left: _TreeRow.leadSlot * metrics.scale + metrics.spacingXs,
                  bottom: metrics.spacingXs,
                ),
                child: ListenableBuilder(
                  listenable: handlers.countryInView,
                  builder:
                      (context, _) => Column(
                        spacing: metrics.spacing2xs,
                        children: [
                          for (final country in named)
                            CountryColumnItem(
                              key: ValueKey(country.code),
                              country: country,
                              height: metrics.control,
                              inView:
                                  (handlers.countryInView.value ??
                                      named.first.code) ==
                                  country.code,
                              onTap:
                                  () => handlers.scrollToCountry(country.code),
                            ),
                        ],
                      ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// A provider in the tree: the expander, or the sign of Auto and Favourites,
/// which open no countries; its name, `fg` while it is open; and the check of
/// the choice in force at the end.
class _TreeRow extends StatelessWidget {
  const _TreeRow({required this.tile, required this.open, required this.onTap});

  /// The glyph slot a row leads with.
  static const leadSlot = 16.0;

  final ShelfTile tile;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final tone = open ? colors.fg : colors.strongMuted;

    return SelectableButtonSemantics(
      label: tile.name,
      selected: open,
      onTap: onTap,
      child: GlitchSurface(
        calm: colors.bg,
        hovered: colors.surface2,
        pressed: colors.surface3,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(metrics.roundCard),
            ),
        child: SizedBox(
          height: metrics.listRow,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
            child: Row(
              spacing: metrics.spacingXs,
              children: [
                if (tile.icon case final icon?)
                  GlyphSlot(icon: icon, size: leadSlot, color: tone)
                else
                  GlyphSlot(
                    icon: open ? tokens.icons.chevronDown : tokens.icons.expand,
                    size: open ? leadSlot : GlitchMetrics.chevronGlyphSize,
                    box: leadSlot,
                    color: tone,
                  ),
                Expanded(
                  child: Text(
                    tile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.rowTitle.copyWith(color: tone),
                  ),
                ),
                if (tile.chosen)
                  GlyphSlot(
                    icon: tokens.icons.check,
                    size: leadSlot,
                    color: colors.accentGreenFg,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The open tile's head, its Auto with Update and Ping all beside it, and its
/// servers.
class _Pane extends ConsumerWidget {
  const _Pane({required this.model, required this.handlers});

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final home = ref.watch(homeControllerProvider);
    final id = model.openId;
    final group = model.openGroup;
    final (:pinging, :updating) = poolRunsOf(home, id: id, group: group);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProviderPaneHead(
          model: model,
          handlers: handlers,
          actions: PaneActions.aside,
        ),
        if (handlers.failedUpdateId == id)
          Padding(
            padding: EdgeInsets.only(top: metrics.spacingSm),
            child: GlitchContentWarning(
              text: context.t.subscription.updateFailed,
            ),
          ),
        SizedBox(height: metrics.spacingMd),
        Row(
          spacing: metrics.spacingXs,
          children: [
            Expanded(
              child:
                  providerOffersAuto(model)
                      ? ProviderAutoRow(model: model, handlers: handlers)
                      : const SizedBox.shrink(),
            ),
            ...providerActions(
              context,
              model,
              handlers,
              actions: PaneActions.aside,
              updating: updating,
              pinging: pinging,
            ),
          ],
        ),
        SizedBox(height: metrics.spacingXs),
        Expanded(
          child: ProviderListArea(
            model: model,
            handlers: handlers,
            pinging: pinging,
          ),
        ),
      ],
    );
  }
}

/// The servers of every provider that match the query, by ping, each country
/// under its head and each row naming its provider where the protocol stands.
class _Results extends ConsumerWidget {
  const _Results({
    required this.groups,
    required this.query,
    required this.model,
    required this.handlers,
    required this.rankedByPing,
  });

  final List<ServerGroup> groups;
  final String query;
  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final RankedByPing rankedByPing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final (:ranked, :groupOf) = serversMatchingEverywhere(
      groups,
      query,
      rankedByPing,
    );
    if (ranked.isEmpty) {
      return Center(
        child: EmptyState(
          title: context.t.serverSelection.noResults,
          mode: context.shellMode,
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
          pinging: false,
          namesProvider: true,
        ),
    };

    return CountryServerList(
      layout: CountryListLayout(
        countries: countriesOf(ranked, Localizations.localeOf(context)),
        scale: metrics.scale,
        rowHeight: metrics.listRowTall,
      ),
      controller: handlers.listScroll,
      rowBuilder:
          (context, server) =>
              rowsOf[groupOf[server.id]!.key]!.row(context, ref, server),
      room: 0,
      physics: const AlwaysScrollableScrollPhysics(),
    );
  }
}
