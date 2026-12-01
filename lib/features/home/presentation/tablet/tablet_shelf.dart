// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/layout/tablet_layout.dart';
import '../../../../core/theme/glitch_motion.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/badges/ping_badge.dart';
import '../../../../core/ui/glitch_options_menu.dart';
import '../../../../core/ui/glitch_surface.dart';
import '../../../../core/ui/glyph_slot.dart';
import '../tv/tv_shelf.dart' show TvTile;

/// K36's shelf: the providers as the tiles of one row that a finger swipes. The
/// tile that is open shows its servers below; a tap opens another and a long
/// press on a tile with options opens them. The row runs on to the screen's edge
/// into a fade, and the thumb under it shows only while the row moves.
class TabletShelf extends StatefulWidget {
  const TabletShelf({
    required this.tiles,
    required this.openId,
    required this.onOpen,
    super.key,
  });

  final List<TvTile> tiles;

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

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacingXs,
      children: [
        SizedBox(
          height: tablet.tileHeight,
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
              _Fade(controller: _scroll, color: colors.bg, left: true),
              _Fade(controller: _scroll, color: colors.bg, left: false),
            ],
          ),
        ),
        _Thumb(
          controller: _scroll,
          tileCount: widget.tiles.length,
          visible: _moving,
        ),
      ],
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

  final TvTile tile;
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
    final metrics = tokens.metrics;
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
            borderRadius: BorderRadius.circular(metrics.roundCard),
          ),
      child: Container(
        width: tablet.tileWidth,
        height: tablet.tileHeight,
        padding: EdgeInsets.symmetric(
          horizontal: metrics.spacingSm,
          vertical: metrics.spacingXs,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              spacing: metrics.spacingXs,
              children: [
                if (tile.icon != null)
                  GlyphSlot(
                    icon: tile.icon!,
                    size: TabletLayout.glyphSize,
                    color: colors.fg,
                  ),
                Expanded(
                  child: Text(
                    tile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.rowTitle.copyWith(
                      color: colors.fg,
                    ),
                  ),
                ),
                if (tile.chosen)
                  GlyphSlot(
                    icon: tokens.icons.check,
                    size: TabletLayout.glyphSize,
                    color: colors.accentGreenFg,
                  ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: metrics.spacingXs,
              children: [
                Expanded(
                  child: Text(
                    tile.meta,
                    maxLines: tile.wrapMeta ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.bodyS.copyWith(
                      color: tile.metaColor,
                    ),
                  ),
                ),
                if (tile.pingMilliseconds != null)
                  PingBadge(milliseconds: tile.pingMilliseconds),
              ],
            ),
          ],
        ),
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

/// The fade where the row runs on at one side, shown only while there is more
/// of the row that way.
class _Fade extends StatelessWidget {
  const _Fade({
    required this.controller,
    required this.color,
    required this.left,
  });

  final ScrollController controller;
  final Color color;
  final bool left;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      bottom: 0,
      left: left ? 0 : null,
      right: left ? null : 0,
      width: TabletLayout.of(context).shelfFade,
      child: IgnorePointer(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final position =
                controller.hasClients &&
                        controller.position.hasContentDimensions
                    ? controller.position
                    : null;
            final more =
                position == null
                    ? false
                    : left
                    ? position.pixels > 0
                    : position.pixels < position.maxScrollExtent;
            return AnimatedOpacity(
              duration: GlitchMotion.stateDuration,
              curve: GlitchMotion.stateCurve,
              opacity: more ? 1 : 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: left ? Alignment.centerRight : Alignment.centerLeft,
                    end: left ? Alignment.centerLeft : Alignment.centerRight,
                    colors: [color.withValues(alpha: 0), color],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The thin thumb under the shelf: the row's length and the view's place in it,
/// there only while the row moves, as a system scrollbar is.
class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.controller,
    required this.tileCount,
    required this.visible,
  });

  final ScrollController controller;
  final int tileCount;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return AnimatedOpacity(
      duration: GlitchMotion.stateDuration,
      curve: GlitchMotion.stateCurve,
      opacity: visible ? 1 : 0,
      child: SizedBox(
        height: TabletLayout.of(context).thumbHeight,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            if (!controller.hasClients ||
                !controller.position.hasContentDimensions) {
              return const SizedBox.shrink();
            }
            final position = controller.position;
            final total = position.maxScrollExtent + position.viewportDimension;
            return LayoutBuilder(
              builder:
                  (context, constraints) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.colors.surface2,
                      borderRadius: BorderRadius.circular(
                        tokens.metrics.roundPill,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: position.pixels / total * constraints.maxWidth,
                          width:
                              position.viewportDimension /
                              total *
                              constraints.maxWidth,
                          top: 0,
                          bottom: 0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: tokens.colors.divider,
                              borderRadius: BorderRadius.circular(
                                tokens.metrics.roundPill,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            );
          },
        ),
      ),
    );
  }
}
