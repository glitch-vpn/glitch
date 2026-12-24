// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../app/shell/play_bar.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/centred_scroll.dart';
import '../../../core/ui/glitch_sheet.dart';
import '../../../core/ui/glitch_tap_reach.dart';
import '../../../core/ui/measure_line_width.dart';

/// The phone home of SM1, SM2, SM6 and SM7: the select column hangs from the
/// bottom of the body, [bottomGap] above the navigation's container, and the
/// mascot with its status centres in what is above it. The column is the
/// button and, only when [statusBar] is given, the K4 status 8 under it; an
/// absent bar leaves nothing reserved. Where that leaves the mascot less than a
/// finger takes ([pinnedMinimumHeight]), the whole page scrolls.
class PhoneHomeLayout extends StatelessWidget {
  const PhoneHomeLayout({
    required this.hero,
    required this.selectButton,
    this.heroRestsAtEnd = false,
    this.statusBar,
    this.note,
    super.key,
  });

  /// The column's distance above the navigation's container, SM1's
  /// `MOBILE_COLUMN_BOTTOM`.
  static const bottomGap = 10.0;

  /// The column's width, SM1's `MOBILE_COLUMN`: the screen less 10 on each side.
  /// In a wide window the shell's own column (`GlitchSheet.maxWidth`, TB16) is
  /// the column, with no inset, so the select button fills it.
  static const columnInset = 10.0;

  /// The least height above the navigation, at the ordinary text size, where the
  /// column hangs from the bottom: its own 96 and 48 to press Connect in. The
  /// column grows with the text, and this with it.
  static const pinnedMinimumHeight = 144.0;

  /// Whether [width] is the shell's own column of a wide window, which the
  /// content fills.
  static bool fillsColumn(double width, double scale) =>
      width >= GlitchSheet.maxWidth * scale;

  /// What the column keeps on each side in a shell [width] wide.
  static double insetOf(double width, double scale) =>
      fillsColumn(width, scale) ? 0 : columnInset * scale;

  /// Built for the height it has, null where the whole page scrolls.
  final Widget Function(double? room) hero;

  /// Where the hero is taller than its room, what stands under the mascot is in
  /// view and the mascot is what scrolls away (SM102).
  final bool heroRestsAtEnd;
  final Widget selectButton;
  final Widget? statusBar;

  /// Stands `spacing-xs` above the button where there is no [statusBar] to hold
  /// it (SM67).
  /// It takes the empty room under the mascot's status, so nothing moves as it
  /// comes and goes; where there is no such room, the mascot scrolls above it.
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = insetOf(constraints.maxWidth, metrics.scale);

        final bottom =
            BottomBarPlayScope.clearanceOf(context) + bottomGap * metrics.scale;
        final column = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            selectButton,
            if (statusBar case final bar?) ...[
              SizedBox(height: metrics.spacingXs),
              bar,
            ],
          ],
        );
        final fontSize = context.tokens.typography.label.fontSize!;
        final textScale =
            MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
        final pinned =
            constraints.maxHeight - bottom >=
            pinnedMinimumHeight * metrics.scale * textScale;

        final noteBand = switch (note) {
          null => null,
          final note => _NoteBand(note),
        };

        // The status line and the note are lower than a finger's reach, which
        // the room around them gives.
        return GlitchTapReach(
          child: Padding(
            padding: EdgeInsets.fromLTRB(inset, 0, inset, bottom),
            child:
                pinned
                    ? Column(
                      children: [
                        Expanded(
                          child: _HeroOverNote(
                            hero: hero,
                            restsAtEnd: heroRestsAtEnd,
                            note: noteBand,
                          ),
                        ),
                        column,
                      ],
                    )
                    : CentredScroll(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: metrics.spacingMd,
                        children: [
                          hero(null),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [if (noteBand != null) noteBand, column],
                          ),
                        ],
                      ),
                    ),
          ),
        );
      },
    );
  }
}

/// The mascot, centred while it fits and scrolling at a large text size, with
/// the [note] under it. A note leaves the mascot where it stands without one: the
/// room it takes below is left above as well.
class _HeroOverNote extends StatelessWidget {
  const _HeroOverNote({
    required this.hero,
    required this.restsAtEnd,
    required this.note,
  });

  final Widget Function(double? room) hero;
  final bool restsAtEnd;
  final _NoteBand? note;

  @override
  Widget build(BuildContext context) {
    final noteHeight = note == null ? 0.0 : _NoteBand.heightOf(context);

    // Its own reach, which ends at the button's edge.
    return GlitchTapReach(
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder:
                  (context, constraints) => CentredScroll(
                    restsAtEnd: restsAtEnd,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: noteHeight,
                        // Off the button below where it rests at its end.
                        bottom:
                            restsAtEnd ? context.tokens.metrics.spacingXs : 0,
                      ),
                      child: hero(constraints.maxHeight - noteHeight),
                    ),
                  ),
            ),
          ),
          if (note case final note?) note,
        ],
      ),
    );
  }
}

/// The note's line in the band it takes over the button.
class _NoteBand extends StatelessWidget {
  const _NoteBand(this.note);

  final Widget note;

  static double _padding(BuildContext context) =>
      context.tokens.metrics.spacingXs;

  static double heightOf(BuildContext context) =>
      lineHeightOf(context, context.tokens.typography.bodyS) +
      2 * _padding(context);

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: _padding(context)),
    child: note,
  );
}
