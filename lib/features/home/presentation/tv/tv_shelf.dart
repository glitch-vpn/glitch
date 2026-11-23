// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/badges/ping_badge.dart';
import '../../../../core/ui/glitch_options_menu.dart';
import '../../../../core/ui/glyph_slot.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_running_text.dart';
import 'tv_focus_hub.dart';

/// One tile of K33's shelf: Auto across every provider, or a group.
@immutable
class TvTile {
  const TvTile({
    required this.id,
    required this.name,
    required this.meta,
    required this.metaColor,
    this.icon,
    this.pingMilliseconds,
    this.chosen = false,
    this.menuItems,
  });

  /// `'auto'` or a group's key.
  final Object id;
  final String name;
  final String meta;
  final Color metaColor;

  /// The glyph before the name; Auto and Favourites have one.
  final IconData? icon;
  final int? pingMilliseconds;

  /// The group the choice in force stands in: a check at the end of its name.
  final bool chosen;

  /// What a long OK on the tile offers; null for a tile with no options.
  final List<GlitchMenuItem>? menuItems;
}

/// The shelf's geometry in logical pixels, worked out once for both the shelf
/// and the code that moves the focus along it.
class TvShelfMetrics {
  const TvShelfMetrics({required this.scale, required this.width});

  final double scale;

  /// The main column's width, which the shelf's offset is held against.
  final double width;

  double get tile => TvLayout.tileWidth * scale;
  double get height => TvLayout.tileHeight * scale;
  double get gap => TvLayout.tileGap * scale;
  double get step => tile + gap;

  /// The shelf's whole length with the add tile at its end.
  double length(int tiles) => tiles * step + height;

  /// Where the row stands when the D-pad is on the tile at [index]: past the
  /// keyline the tiles slide under the focus and the focus stays put; at the
  /// ends the row stops and the focus walks to the edge.
  double offsetFor(int tiles, int index) {
    final end = math.max(0.0, length(tiles) - width);
    return math.min(
      end,
      math.max(0.0, index * step - TvLayout.shelfKeyline * scale),
    );
  }
}

/// K33's shelf: the providers as the categories of a channel app, in one row
/// that runs past the safe area to the screen's edge. The tile the D-pad is on
/// opens its servers below at once.
class TvShelf extends StatelessWidget {
  const TvShelf({
    required this.tiles,
    required this.hub,
    required this.width,
    required this.openId,
    required this.holdIndex,
    required this.addLabel,
    required this.longOk,
    required this.liftedId,
    required this.onKeyEvent,
    required this.onSelect,
    required this.onMenuChanged,
    super.key,
  });

  final List<TvTile> tiles;
  final TvFocusHub hub;

  /// The main column's width; the row itself runs on past it.
  final double width;

  /// The tile whose servers are below.
  final Object? openId;

  /// The tile the row stands at while the D-pad is elsewhere, so a shelf the
  /// focus left for the list or the mascot stays where it was.
  final int holdIndex;

  /// What a screen reader says of the add tile.
  final String addLabel;

  /// Tells a short OK from a held one: a tile chooses on the release, and a
  /// tile with options opens them on a held one.
  final TvLongPress longOk;

  /// The tile whose options are open, or that the focus is about to return to:
  /// it stays raised, with the ring elsewhere.
  final Object? liftedId;
  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;
  final ValueChanged<TvSpot> onSelect;

  /// A tile's options opened, with the way to close them, or closed, with none.
  final void Function(TvSpot spot, VoidCallback? close) onMenuChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final metrics = TvShelfMetrics(scale: scale, width: width);
    final room = TvLayout.focusRoom * scale;

    final focused = hub.current;
    final focusIndex = switch (focused?.zone) {
      TvZone.tile => tiles.indexWhere((tile) => tile.id == focused!.key),
      TvZone.addTile => tiles.length,
      _ => -1,
    };
    final offset = metrics.offsetFor(
      tiles.length,
      focusIndex >= 0 ? focusIndex : holdIndex,
    );
    final total = metrics.length(tiles.length);
    final more = (left: offset > 0, right: offset + width < total);
    final bleed = TvLayout.safeHorizontal;

    return SizedBox(
      height: metrics.height,
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: width + bleed + room,
        maxWidth: width + bleed + room,
        minHeight: metrics.height + 2 * room,
        maxHeight: metrics.height + 2 * room,
        child: Transform.translate(
          offset: Offset(-room, -room),
          child: ClipRect(
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.all(room),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      minWidth: 0,
                      maxWidth: total,
                      child: AnimatedSlide(
                        offset: Offset(-offset / total, 0),
                        duration: TvLayout.shelfSlide,
                        curve: Curves.easeOutCubic,
                        child: SizedBox(
                          width: total,
                          child: Row(
                            spacing: metrics.gap,
                            children: [
                              for (final tile in tiles)
                                _Tile(
                                  key: ValueKey(tile.id),
                                  tile: tile,
                                  spot: TvSpot(TvZone.tile, tile.id),
                                  hub: hub,
                                  open: tile.id == openId,
                                  lifted: tile.id == liftedId,
                                  longOk: longOk,
                                  onKeyEvent: onKeyEvent,
                                  onSelect: onSelect,
                                  onMenuChanged: onMenuChanged,
                                ),
                              _AddTile(
                                label: addLabel,
                                hub: hub,
                                onKeyEvent: onKeyEvent,
                                onSelect: onSelect,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (more.left) _Fade(color: colors.bg, left: true),
                if (more.right) _Fade(color: colors.bg, left: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Fade extends StatelessWidget {
  const _Fade({required this.color, required this.left});

  final Color color;
  final bool left;

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;

    return Positioned(
      top: 0,
      bottom: 0,
      left: left ? 0 : null,
      right: left ? null : 0,
      width: TvLayout.shelfFade * scale,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: left ? Alignment.centerRight : Alignment.centerLeft,
              end: left ? Alignment.centerLeft : Alignment.centerRight,
              colors: [color.withValues(alpha: 0), color],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatefulWidget {
  const _Tile({
    required this.tile,
    required this.spot,
    required this.hub,
    required this.open,
    required this.lifted,
    required this.longOk,
    required this.onKeyEvent,
    required this.onSelect,
    required this.onMenuChanged,
    super.key,
  });

  final TvTile tile;
  final TvSpot spot;
  final TvFocusHub hub;
  final bool open;
  final bool lifted;
  final TvLongPress longOk;
  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;
  final ValueChanged<TvSpot> onSelect;
  final void Function(TvSpot spot, VoidCallback? close) onMenuChanged;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  final _menu = GlitchMenuController();
  bool _menuOpen = false;

  @override
  void dispose() {
    // A tile that leaves under its open menu takes the menu with it, which
    // then reports no close of its own.
    if (_menuOpen) {
      final spot = widget.spot;
      final onMenuChanged = widget.onMenuChanged;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => onMenuChanged(spot, null),
      );
    }
    super.dispose();
  }

  void _openOptions() {
    // A long OK that outlasted a move of the D-pad opens nothing.
    if (widget.hub.isCurrent(widget.spot)) {
      _menu.open(focusFirst: true, endAligned: false);
    }
  }

  KeyEventResult _onKeyEvent(KeyEvent event) {
    final result = widget.longOk.handle(
      event,
      onShort: () => widget.onSelect(widget.spot),
      onLong: widget.tile.menuItems == null ? null : _openOptions,
    );
    if (result == KeyEventResult.handled) return result;
    return widget.onKeyEvent(widget.spot, event);
  }

  @override
  Widget build(BuildContext context) {
    final tile = widget.tile;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final focused = widget.hub.isCurrent(widget.spot);

    final card = TvFocusFrame(
      node: widget.hub.node(widget.spot),
      ringed: focused,
      radius: TvLayout.rowRadius * metrics.scale,
      onKeyEvent: _onKeyEvent,
      child: Container(
        width: TvLayout.tileWidth * metrics.scale,
        height: TvLayout.tileHeight * metrics.scale,
        padding: EdgeInsets.all(metrics.spacingSm),
        decoration: BoxDecoration(
          color:
              focused || widget.lifted
                  ? colors.surface2
                  : widget.open
                  ? colors.surface3
                  : colors.surface,
          borderRadius: BorderRadius.circular(
            TvLayout.rowRadius * metrics.scale,
          ),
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
                    size: TvLayout.rowGlyph,
                    color: colors.fg,
                  ),
                Expanded(
                  child: TvRunningText(
                    tile.name,
                    running: focused,
                    style: tokens.typography.rowTitle.copyWith(
                      color: colors.fg,
                    ),
                  ),
                ),
                if (tile.chosen)
                  GlyphSlot(
                    icon: tokens.icons.check,
                    size: TvLayout.rowGlyph,
                    color: colors.accentGreenFg,
                  ),
              ],
            ),
            Row(
              spacing: metrics.spacingXs,
              children: [
                Expanded(
                  child: Text(
                    tile.meta,
                    maxLines: 1,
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

    final items = tile.menuItems;

    return Semantics(
      button: true,
      selected: widget.open,
      child:
          items == null
              ? card
              : GlitchRowMenu(
                controller: _menu,
                safeInset: TvLayout.safeArea,
                onOpenChanged: (open) {
                  _menuOpen = open;
                  widget.onMenuChanged(widget.spot, open ? _menu.close : null);
                },
                items: items,
                child: card,
              ),
    );
  }
}

/// The last tile, square: the one way to add a config, drawn as a plus.
class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.label,
    required this.hub,
    required this.onKeyEvent,
    required this.onSelect,
  });

  final String label;
  final TvFocusHub hub;
  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;
  final ValueChanged<TvSpot> onSelect;

  static const _spot = TvSpot(TvZone.addTile);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final focused = hub.isCurrent(_spot);

    return Semantics(
      button: true,
      label: label,
      child: TvFocusFrame(
        node: hub.node(_spot),
        ringed: focused,
        radius: TvLayout.rowRadius * metrics.scale,
        onKeyEvent: (event) {
          if (isTvSelect(event)) {
            onSelect(_spot);
            return KeyEventResult.handled;
          }
          return onKeyEvent(_spot, event);
        },
        child: Container(
          width: TvLayout.tileHeight * metrics.scale,
          height: TvLayout.tileHeight * metrics.scale,
          decoration: BoxDecoration(
            color: focused ? colors.surface2 : colors.surface,
            borderRadius: BorderRadius.circular(
              TvLayout.rowRadius * metrics.scale,
            ),
          ),
          child: Center(
            child: GlyphSlot(
              icon: tokens.icons.add,
              size: TvLayout.addGlyph,
              color: colors.fg,
            ),
          ),
        ),
      ),
    );
  }
}

/// The thin side thumb under a shelf longer than its column: the shelf's
/// length and the view's place in it at once, with no word to read.
class TvShelfThumb extends StatelessWidget {
  const TvShelfThumb({
    required this.metrics,
    required this.tileCount,
    required this.offset,
    super.key,
  });

  final TvShelfMetrics metrics;
  final int tileCount;
  final double offset;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final total = metrics.length(tileCount);
    final width = metrics.width;

    return SizedBox(
      width: width,
      height: TvLayout.thumbHeight * metrics.scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.colors.surface2,
          borderRadius: BorderRadius.circular(tokens.metrics.roundPill),
        ),
        child: Stack(
          children: [
            Positioned(
              left: offset / total * width,
              width: width / total * width,
              top: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.colors.divider,
                  borderRadius: BorderRadius.circular(tokens.metrics.roundPill),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The shelf folded: while the D-pad is down in the list a strip of the tiles'
/// names stands in its place, so the open tile is still seen among the others
/// and the way up leads to it. It takes no focus of its own.
class TvShelfStrip extends StatelessWidget {
  const TvShelfStrip({
    required this.tiles,
    required this.openId,
    required this.width,
    super.key,
  });

  final List<TvTile> tiles;
  final Object? openId;
  final double width;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;

    return SizedBox(
      height: TvLayout.stripHeight * scale,
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: width + TvLayout.safeHorizontal,
        maxWidth: width + TvLayout.safeHorizontal,
        child: ClipRect(
          child: Stack(
            children: [
              // The tabs run on past the screen's edge into the fade.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: Row(
                  spacing: TvLayout.stripGap * scale,
                  children: [
                    for (final tile in tiles)
                      _StripTab(tile: tile, here: tile.id == openId),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: TvLayout.shelfFade * scale,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colors.bg.withValues(alpha: 0), colors.bg],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StripTab extends StatelessWidget {
  const _StripTab({required this.tile, required this.here});

  final TvTile tile;
  final bool here;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final foreground = here ? colors.fg : colors.strongMuted;

    return Container(
      height: TvLayout.stripHeight * metrics.scale,
      constraints: BoxConstraints(maxWidth: TvLayout.tileWidth * metrics.scale),
      padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
      decoration: BoxDecoration(
        color: here ? colors.surface3 : colors.surface,
        borderRadius: BorderRadius.circular(metrics.roundControl),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingXs,
        children: [
          if (tile.icon != null)
            GlyphSlot(
              icon: tile.icon!,
              size: TvLayout.rowGlyph,
              color: foreground,
            ),
          Flexible(
            child: Text(
              tile.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.rowTitle.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
