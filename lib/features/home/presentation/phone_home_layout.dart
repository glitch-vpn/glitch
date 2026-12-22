// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../app/shell/play_bar.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/centred_scroll.dart';
import '../../../core/ui/glitch_sheet.dart';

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
    this.statusBar,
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

  final Widget hero;
  final Widget selectButton;
  final Widget? statusBar;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return LayoutBuilder(
      builder: (context, constraints) {
        final inset =
            fillsColumn(constraints.maxWidth, metrics.scale)
                ? 0.0
                : columnInset * metrics.scale;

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

        return Padding(
          padding: EdgeInsets.fromLTRB(inset, 0, inset, bottom),
          child:
              pinned
                  ? Column(
                    children: [
                      // Centred while it fits; a large text size scrolls it.
                      Expanded(child: CentredScroll(child: hero)),
                      column,
                    ],
                  )
                  : CentredScroll(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: metrics.spacingMd,
                      children: [hero, column],
                    ),
                  ),
        );
      },
    );
  }
}
