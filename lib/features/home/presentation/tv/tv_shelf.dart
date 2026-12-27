// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/reduce_motion.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_motion.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glyph_slot.dart';
import '../../../../core/ui/tv_focus.dart';
import '../shelf_tiles.dart';
import 'tv_focus_hub.dart';
import 'tv_long_ok_menu.dart';

/// The shelf's geometry in logical pixels, worked out once for both the shelf
/// and the code that moves the focus along it.
class TvShelfMetrics {
  const TvShelfMetrics({
    required this.scale,
    required this.width,
    required this.textSize,
  });

  final double scale;

  /// [TvLayout.tileTextSizeOf] the window, which a tile grows with.
  final double textSize;

  /// The main column's width, which the shelf's offset is held against.
  final double width;

  double get tile => TvLayout.tileSize(textSize).width * scale;
  double get height => TvLayout.tileSize(textSize).height * scale;
  double get gap => TvLayout.tileGap * scale;
  double get step => tile + gap;

  /// The shelf's whole length with the add tile at its end.
  double length(int tiles) => tiles * step + height;

  /// Where the row stands when the D-pad is on the tile at [index]: past the
  /// keyline the tiles slide under the focus and the focus stays put; at the
  /// ends the row stops and the focus walks to the edge.
  double offsetFor(int tiles, int index) {
    final end = math.max(0.0, length(tiles) - width);
    final keyline = (width - tile - TvLayout.focusRoom * scale).clamp(
      0.0,
      TvLayout.shelfKeylineTiles * step,
    );
    return math.min(end, math.max(0.0, index * step - keyline));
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

  final List<ShelfTile> tiles;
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
    final metrics = TvShelfMetrics(
      scale: scale,
      width: width,
      textSize: TvLayout.tileTextSizeOf(context),
    );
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
                if (more.left) ShelfFade(color: colors.bg, left: true),
                if (more.right) ShelfFade(color: colors.bg, left: false),
              ],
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

  final ShelfTile tile;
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
  @override
  Widget build(BuildContext context) {
    final tile = widget.tile;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final focused = widget.hub.isCurrent(widget.spot);
    final size =
        TvLayout.tileSize(TvLayout.tileTextSizeOf(context)) * metrics.scale;

    Widget buildCard(
      BuildContext context,
      KeyEventResult Function(KeyEvent event) onKeyEvent,
    ) => Semantics(
      button: true,
      selected: widget.open,
      onTap: () => widget.onSelect(widget.spot),
      child: _FocusGrow(
        focused: focused,
        child: TvFocusFrame(
          node: widget.hub.node(widget.spot),
          ringed: focused,
          radius: TvLayout.rowRadius * metrics.scale,
          onKeyEvent: onKeyEvent,
          child: Container(
            width: size.width,
            height: size.height,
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
            child: ShelfTileContent(tile: tile, nameRuns: focused),
          ),
        ),
      ),
    );

    return TvLongOkMenu(
      spot: widget.spot,
      hub: widget.hub,
      longOk: widget.longOk,
      onShort: () => widget.onSelect(widget.spot),
      onKeyEvent: widget.onKeyEvent,
      onMenuChanged: widget.onMenuChanged,
      items: tile.menuItems,
      endAligned: false,
      builder: buildCard,
    );
  }
}

/// Grows its shelf tile to `TvLayout.tileFocusScale` while [focused], and keeps
/// it still under Reduce motion.
class _FocusGrow extends ConsumerWidget {
  const _FocusGrow({required this.focused, required this.child});

  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AnimatedScale(
    scale:
        focused && !ref.watch(reduceMotionProvider)
            ? TvLayout.tileFocusScale
            : 1,
    duration: GlitchMotion.stateDuration,
    curve: GlitchMotion.sharedCurve,
    child: child,
  );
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
    final side =
        TvLayout.tileSize(TvLayout.tileTextSizeOf(context)).height *
        metrics.scale;

    return Semantics(
      button: true,
      label: label,
      onTap: () => onSelect(_spot),
      child: _FocusGrow(
        focused: focused,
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
            width: side,
            height: side,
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
    final total = metrics.length(tileCount);

    return SizedBox(
      width: metrics.width,
      child: ShelfThumb(start: offset / total, extent: metrics.width / total),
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

  final List<ShelfTile> tiles;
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

  final ShelfTile tile;
  final bool here;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final foreground = here ? colors.fg : colors.strongMuted;

    return Container(
      height: TvLayout.stripHeight * metrics.scale,
      constraints: BoxConstraints(
        maxWidth: TvLayout.stripTabMaxWidth * metrics.scale,
      ),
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
