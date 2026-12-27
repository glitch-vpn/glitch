// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The grid of K32 and K33, in the pages' own pixels: a size is multiplied by
/// the stage's scale (`ShellMode.televisionScale`) where it is drawn, as the
/// tokens are; the safe inset is in screen dp and is not. The gaps equal spacing
/// tokens but belong to the grid, which K32 fixes apart from them. Nothing here
/// is a design token. The tablet's grid (`TabletLayout`) reads the numbers the
/// two share from here.
abstract final class TvLayout {
  /// The title-safe inset in screen dp: 48 at the sides, 27 above and below.
  static const safeHorizontal = 48.0;
  static const safeVertical = 27.0;
  static const safeArea = EdgeInsets.symmetric(
    horizontal: safeHorizontal,
    vertical: safeVertical,
  );

  /// The lead column holds the logo, the navigation and the mascot; main is
  /// what the grid leaves.
  static const leadWidth = 244.0;
  static const gutter = 24.0;

  /// Where the main column starts, from the grid's left edge.
  static const mainStart = leadWidth + gutter;

  /// Every scrolling block is inset by this, so the ring of a tile grown to
  /// [tileFocusScale] is never cut (TV104, TV105).
  static const focusRoom = 6.0;

  /// A section's overline and its gap to the block, which a lead's row clears
  /// to stand level with a main block under its own overline (`TV_OVERLINE_LINE`).
  /// `GlitchSection` works the same out as the overline's line and `spacing-sm`:
  /// a change to one is a change to the other.
  static const overlineLine = 28.0;

  /// The logo's line, then the gap to the navigation, then the gap from that
  /// head to what the page puts under it in the lead column (K32's
  /// `TV_LEAD_LOGO_GAP` and `TV_LEAD_HEAD_GAP`).
  static const logoLine = 40.0;
  static const leadLogoGap = 8.0;
  static const leadHeadGap = 16.0;

  /// The gap between the blocks of the main column (K33's `TV_BAND_GAP`).
  static const bandGap = 16.0;

  /// The band across the top of a page: on a screen opened from a page the way
  /// back, the title and the screen's actions (K32's `TV_BAND`), and on the
  /// tablet the logo, the navigation and its actions (K36).
  static const band = 56.0;

  /// F4's D on the television's Home.
  static const connectSlotWidth = 140.0;

  /// F5 `compact`: the pill's height and padding, its gap, an item and its
  /// icon.
  static const pillHeight = 40.0;
  static const pillPadding = 4.0;
  static const pillGap = 8.0;
  static const pillItem = 32.0;
  static const pillIcon = 20.0;

  /// The corner radius of a tile and of a row, in the pages' pixels.
  static const rowRadius = 12.0;

  /// A provider's tile on the shelf, and the add tile beside the last one.
  static const tileWidth = 172.0;
  static const tileHeight = 72.0;
  static const tileGap = 12.0;

  /// What a tile keeps clear at its sides and above and below, and between its
  /// name and its fact.
  static const tileInsetX = 12.0;
  static const tileInsetY = 8.0;
  static const tileNameGap = 4.0;

  /// A shelf tile of [width] at the ordinary text size, at [textSize] times it:
  /// the insets stay and what they hold grows both ways, so the words break
  /// where they do at the ordinary size.
  static Size tileSize(double textSize, {double width = tileWidth}) {
    const besideText = 2 * tileInsetX;
    const overText = 2 * tileInsetY + tileNameGap;
    return Size(
      besideText + (width - besideText) * textSize,
      overText + (tileHeight - overText) * textSize,
    );
  }

  /// How many times the ordinary size the system draws a tile's fact; a smaller
  /// one leaves the tile as it is.
  static double tileTextSizeOf(BuildContext context) => math.max(
    1,
    MediaQuery.textScalerOf(context).scale(_factSize) / _factSize,
  );

  static const _factSize = 12.0;

  /// The row of tile names the shelf folds into.
  static const stripHeight = 32.0;
  static const stripGap = 8.0;
  static const stripTabMaxWidth = 140.0;

  /// The fade where the shelf runs on, and the thumb under it.
  static const shelfFade = 36.0;
  static const thumbHeight = 4.0;

  /// K33's `MoreBelow`: the fade along the bottom where a list goes on.
  static const moreBelowFade = 36.0;

  /// The fade going out when the last row is in view, and coming back when
  /// the list leaves its end (a scrim's, F14).
  static const moreBelowFadeDuration = Duration(milliseconds: 150);

  /// What a row of a lazy list keeps clear of the viewport under it: the fade
  /// and the ring's room, since the scroll view reaches the ring's room below
  /// the fade's box. Scaled where it is used.
  static const lazyClearBelow = moreBelowFade + focusRoom;

  /// Where the focus stands still on a long shelf: this many tiles from the
  /// left edge.
  static const shelfKeylineTiles = 1.5;

  /// The countries column, unfolded and folded to its flags, and its rows.
  static const countryWidth = 148.0;
  static const countryFolded = 40.0;
  static const countryRow = 32.0;
  static const countryGap = 4.0;

  /// The gap between the countries column and the servers, and between rows.
  static const columnGap = 16.0;
  static const rowGap = 8.0;

  /// A country's quiet head inside the list.
  static const countryHead = 24.0;

  /// The bar that shows a subscription's usage.
  static const usageBarWidth = 64.0;

  /// The least width a row keeps for its ping, with the loader that stands in
  /// for it.
  static const pingWidth = 40.0;

  /// The glyph sizes of the shelf and its rows (the design's icon sizes): the
  /// status glyph beside a line, a row's or tile's glyph, the add tile's.
  static const statusGlyph = 12.0;
  static const rowGlyph = 16.0;
  static const addGlyph = 24.0;

  /// Where the servers wait after the shelf's focus moves, so a tile passed
  /// over loads nothing.
  static const shelfSettle = Duration(milliseconds: 300);

  /// The shelf's slide to the focused tile, and the lists' scroll to the
  /// focused row; both ease out.
  static const shelfSlide = Duration(milliseconds: 200);
  static const focusScroll = Duration(milliseconds: 150);
  static const focusScrollCurve = Curves.easeOut;

  /// A focused shelf tile, the Add tile included, grows to this and back
  /// (K32's `--tv-tile-focus-scale`); no other element grows, and Reduce
  /// motion keeps it still.
  static const tileFocusScale = 1.04;

  /// K34's typing panel: its width, and the gap between its bottom and the top
  /// of the system keyboard.
  static const typingWidth = 560.0;
  static const typingKeyboardGap = 16.0;

  /// The share of the screen's height the system keyboard covers.
  static const keyboardShare = 0.5;

  /// The countries column's fold: its width, and its names' opacity.
  static const foldDuration = Duration(milliseconds: 200);
  static const foldCurve = Curves.easeOutCubic;
  static const foldFade = Duration(milliseconds: 100);
}
