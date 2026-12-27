// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'tv_layout.dart';

/// The grid of K36: the television's two columns (K32, K33) at a finger's
/// density. Every size is the design's dp times the interface scale, as a
/// token's is. A number the two grids share (the band, a tile's height and gap,
/// the gutter and the column gap) is `TvLayout`'s, read
/// here; a gap that is a spacing token is read from the tokens; the rest are the
/// tablet's own.
@immutable
class TabletLayout {
  const TabletLayout._(
    this.metrics, {
    required this.compact,
    required this.textSize,
  });

  /// The window's width under which the lead narrows and the mascot shrinks to
  /// the extension's D (TB17), in dp.
  static const compactBelow = 1024.0;

  static const _tileWidth = 152.0;
  static const _countryRow = 48.0;

  /// How far under the tiles the thumb floats, in the gap the shelf leaves.
  static const _thumbOffset = 6.0;

  static const _leadRegular = 320.0;
  static const _leadCompact = 240.0;

  /// The countries column at its regular width, which Home with Play on a
  /// tablet held upright also takes (LB1), in design dp.
  static const countriesRegular = 200.0;
  static const _countriesCompact = 160.0;
  static const _mascotRegular = 217.0;
  static const _mascotCompact = 168.0;

  /// How long the thumb stays once the row stops.
  static const thumbHold = Duration(milliseconds: 600);

  /// The layout of the window [context] draws in.
  static TabletLayout of(BuildContext context) => TabletLayout._(
    context.tokens.metrics,
    compact: MediaQuery.sizeOf(context).width < compactBelow,
    textSize: TvLayout.tileTextSizeOf(context),
  );

  final GlitchMetrics metrics;
  final bool compact;

  /// [TvLayout.tileTextSizeOf] the window, which a shelf tile grows with.
  final double textSize;

  double get scale => metrics.scale;

  /// The page's insets inside the system's bars, at the sides and above and
  /// below.
  double get side => metrics.spacingLg;
  double get edge => metrics.spacingMd;

  /// Between the lead and the main column.
  double get gutter => TvLayout.gutter * scale;

  /// The band over both columns.
  double get band => TvLayout.band * scale;

  Size get _tile => TvLayout.tileSize(textSize, width: _tileWidth);
  double get tileWidth => _tile.width * scale;
  double get tileHeight => _tile.height * scale;
  double get tileGap => TvLayout.tileGap * scale;
  double get countryRow => _countryRow * scale;
  double get countryGap => metrics.spacingXs;
  double get thumbOffset => _thumbOffset * scale;
  double get columnGap => TvLayout.columnGap * scale;

  /// The lead column holds the hero, Settings' sections or the connection card.
  double get lead => (compact ? _leadCompact : _leadRegular) * scale;
  double get countryWidth =>
      (compact ? _countriesCompact : countriesRegular) * scale;

  /// F4's D in design dp, which the mascot's slot scales itself.
  double get mascotWidth => compact ? _mascotCompact : _mascotRegular;
}
