// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_content_warning.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/selectable_button_semantics.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'back_to_top.dart';
import 'country_on_its_way.dart';
import 'country_server_list.dart';
import 'group_focus.dart';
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
            metrics.spacingMd,
            metrics.spacingMd,
            metrics.spacingMd,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingLg,
            children: [
              PlayStatusHead.desktop(
                play: const HomePlayButton(),
                offlineSaidOnPage:
                    !_searching && watchOfflineSaidOnPage(ref, model),
              ),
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
                            initialText: query,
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
                              ? EveryServerResults(
                                groups: groups,
                                query: query,
                                model: model,
                                handlers: handlers.copyWith(
                                  pickServer:
                                      (server, listed, {onPicked}) =>
                                          handlers.pickServer(
                                            server,
                                            listed,
                                            onPicked:
                                                () => openProvider(listed),
                                          ),
                                ),
                                rankedByPing: rankedByPing,
                                backToTopBottom: BackToTop.overPanel(metrics),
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
/// open one its countries one level in, where it has more than one.
class _ProviderTree extends StatefulWidget {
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
  State<_ProviderTree> createState() => _ProviderTreeState();
}

class _ProviderTreeState extends State<_ProviderTree>
    with GroupFocus<_ProviderTree> {
  /// The open provider's countries are put away; its servers stay listed.
  bool _folded = false;

  @override
  void didUpdateWidget(_ProviderTree oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model.openId != widget.model.openId || widget.collapsed) {
      _folded = false;
    }
    final open = oldWidget.model.openId;
    final keys = widget.model.groups.keys;
    if (lostGroup(
      keys,
      openRemoved:
          open is GroupKey &&
          !keys.contains(open) &&
          widget.model.openId == autoTileId,
    )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.model.openId != autoTileId) {
          widget.onOpen(autoTileId);
        }
      });
    }
  }

  /// Whether the tile's countries can stand under it: a provider whose servers
  /// are in several.
  bool _holdsCountries(ShelfTile tile) {
    final group = widget.model.groups[tile.id];
    return group != null &&
        !group.kind.poolsAcrossProviders &&
        spanCountries(group.servers);
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final handlers = widget.handlers;
    final collapsed = widget.collapsed;
    Widget row(ShelfTile tile) {
      final open = !collapsed && tile.id == model.openId;
      final holdsCountries = _holdsCountries(tile);
      final child = _TreeRow(
        tile: tile,
        open: open,
        expanded: holdsCountries ? open && !_folded : null,
        onTap:
            open && holdsCountries
                ? () => setState(() => _folded = !_folded)
                : () => widget.onOpen(tile.id),
      );
      return switch (tile.id) {
        final GroupKey key => groupRow(key, child),
        _ => autoRow(child),
      };
    }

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
            row(tile),
            if (!collapsed &&
                !_folded &&
                tile.id == model.openId &&
                _holdsCountries(tile))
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
                            CountryOnItsWay(
                              key: ValueKey(country.code),
                              countries: named,
                              child: CountryColumnItem(
                                country: country,
                                height: metrics.control,
                                inView:
                                    (handlers.countryInView.value ??
                                        named.first.code) ==
                                    country.code,
                                onTap:
                                    () =>
                                        handlers.scrollToCountry(country.code),
                              ),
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

/// A provider in the tree: the expander where it holds countries, down while
/// they show, or the sign of Auto and Favourites; its name, `fg` while it is
/// open; and the check of the choice in force at the end.
class _TreeRow extends StatelessWidget {
  const _TreeRow({
    required this.tile,
    required this.open,
    required this.expanded,
    required this.onTap,
  });

  /// The glyph slot a row leads with.
  static const leadSlot = 16.0;

  final ShelfTile tile;
  final bool open;

  /// Whether its countries show; null where it has none to show.
  final bool? expanded;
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
      expanded: expanded,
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
                else if (expanded case final expanded?)
                  GlyphSlot(
                    icon:
                        expanded
                            ? tokens.icons.chevronDown
                            : tokens.icons.expand,
                    size: expanded ? leadSlot : GlitchMetrics.chevronGlyphSize,
                    box: leadSlot,
                    color: tone,
                  )
                else
                  SizedBox(width: leadSlot * metrics.scale),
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
    final updating = ref.watch(
      homeControllerProvider.select(
        (home) =>
            poolRunsOf(home, id: model.openId, group: model.openGroup).updating,
      ),
    );
    final id = model.openId;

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
                              ? ProviderAutoRow(
                                model: model,
                                handlers: handlers,
                              )
                              : const SizedBox.shrink(),
                    ),
                    ...providerActions(
                      context,
                      ref,
                      model,
                      handlers,
                      actions: PaneActions.aside,
                      updating: updating,
                    ),
                  ],
                ),
                SizedBox(height: metrics.spacingXs),
              ],
            ),
          ),
          Expanded(
            child: ProviderListArea(
              model: model,
              handlers: handlers,
              backToTopBottom: BackToTop.overPanel(metrics),
            ),
          ),
        ],
      ),
    );
  }
}
