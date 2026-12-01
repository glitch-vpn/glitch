// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/layout/tablet_layout.dart';
import '../../../../core/theme/glitch_motion.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_options_menu.dart';
import '../../../../core/ui/glitch_surface.dart';
import '../shelf_tiles.dart';

/// K36's shelf: the providers as the tiles of one row that a finger swipes. The
/// tile that is open shows its servers below; a tap opens another and a long
/// press on a tile with options opens them. The row runs on to the screen's edge
/// past the page's side padding into a fade, and the thumb under it shows only
/// while the row moves, floating in the gap below the tiles so that its coming
/// and going moves nothing under it.
class TabletShelf extends StatefulWidget {
  const TabletShelf({
    required this.tiles,
    required this.openId,
    required this.onOpen,
    super.key,
  });

  final List<ShelfTile> tiles;

  /// The tile whose servers are below.
  final Object? openId;
  final ValueChanged<Object> onOpen;

  @override
  State<TabletShelf> createState() => _TabletShelfState();
}

class _TabletShelfState extends State<TabletShelf> {
  final _scroll = ScrollController();
  Timer? _rest;
  bool _moving = false;

  @override
  void dispose() {
    _rest?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  ScrollPosition? get _position =>
      _scroll.hasClients && _scroll.position.hasContentDimensions
          ? _scroll.position
          : null;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    // Where the row ends is known once it is laid out, which no scroll has
    // announced yet: the fades and the thumb read it from here on.
    if (notification is ScrollMetricsNotification) {
      setState(() {});
    } else if (notification is ScrollEndNotification) {
      _rest?.cancel();
      _rest = Timer(TabletLayout.thumbHold, () {
        if (mounted) setState(() => _moving = false);
      });
    } else if (notification is ScrollUpdateNotification && !_moving) {
      _rest?.cancel();
      setState(() => _moving = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final tablet = TabletLayout.of(context);
    return SizedBox(
      height: tablet.tileHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The row bleeds to the screen's edge, over the page's padding.
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            right: -tablet.side,
            child: Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: ListView.separated(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.tiles.length,
                    separatorBuilder: (_, _) => SizedBox(width: tablet.tileGap),
                    itemBuilder:
                        (context, index) => TabletTile(
                          tile: widget.tiles[index],
                          open: widget.tiles[index].id == widget.openId,
                          onOpen: () => widget.onOpen(widget.tiles[index].id),
                        ),
                  ),
                ),
                ListenableBuilder(
                  listenable: _scroll,
                  builder: (context, _) {
                    final position = _position;
                    final moreLeft = position != null && position.pixels > 0;
                    final moreRight =
                        position != null &&
                        position.pixels < position.maxScrollExtent;

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ShelfFade(
                          color: colors.bg,
                          left: true,
                          shown: moreLeft,
                        ),
                        ShelfFade(
                          color: colors.bg,
                          left: false,
                          shown: moreRight,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: tablet.tileHeight + tablet.thumbOffset,
            child: AnimatedOpacity(
              duration: GlitchMotion.stateDuration,
              curve: GlitchMotion.stateCurve,
              opacity: _moving ? 1 : 0,
              child: ListenableBuilder(
                listenable: _scroll,
                builder: (context, _) {
                  final position = _position;
                  if (position == null) return const SizedBox.shrink();
                  final total =
                      position.maxScrollExtent + position.viewportDimension;

                  return ShelfThumb(
                    start: position.pixels / total,
                    extent: position.viewportDimension / total,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One tile: its name and what it holds, over its fact and best ping. A tap
/// opens it; the open tile is `surface3` and stays so under a finger.
class TabletTile extends StatefulWidget {
  const TabletTile({
    required this.tile,
    required this.open,
    required this.onOpen,
    super.key,
  });

  final ShelfTile tile;
  final bool open;
  final VoidCallback onOpen;

  @override
  State<TabletTile> createState() => _TabletTileState();
}

class _TabletTileState extends State<TabletTile> {
  final _menu = GlitchMenuController();
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    final tile = widget.tile;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final tablet = TabletLayout.of(context);
    final items = tile.menuItems;

    final card = GlitchSurface(
      calm: colors.surface,
      selected: widget.open,
      held: _menuOpen,
      onTap: widget.onOpen,
      onLongPress: items == null || items.isEmpty ? null : _menu.open,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
          ),
      child: SizedBox(
        width: tablet.tileWidth,
        height: tablet.tileHeight,
        child: ShelfTileContent(tile: tile, touch: true),
      ),
    );

    return Semantics(
      button: true,
      selected: widget.open,
      child:
          items == null || items.isEmpty
              ? card
              : GlitchRowMenu(
                items: items,
                controller: _menu,
                onOpenChanged: (open) => setState(() => _menuOpen = open),
                child: card,
              ),
    );
  }
}
