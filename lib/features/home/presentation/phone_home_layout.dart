// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../app/shell/play_bar.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_sheet.dart';

/// The phone home of SM1, SM2, SM6 and SM7: the select column hangs from the
/// bottom of the body, [bottomGap] above the navigation's container, and the
/// mascot with its status centres in what is above it. The column is the
/// button and, only when [statusBar] is given, the K4 status 8 under it; an
/// absent bar leaves nothing reserved.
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

        return Padding(
          padding: EdgeInsets.fromLTRB(
            inset,
            0,
            inset,
            BottomBarPlayScope.clearanceOf(context) + bottomGap * metrics.scale,
          ),
          child: Column(
            children: [
              // Centred while it fits; a short screen or a large scale scrolls it.
              Expanded(
                child: LayoutBuilder(
                  builder:
                      (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Center(child: hero),
                        ),
                      ),
                ),
              ),
              selectButton,
              if (statusBar case final bar?) ...[
                SizedBox(height: metrics.spacingXs),
                bar,
              ],
            ],
          ),
        );
      },
    );
  }
}
