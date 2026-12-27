// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/theme/glitch_metrics.dart';
import '../../core/theme/glitch_tokens.dart';
import 'bottom_bar.dart';
import 'bottom_bar_motion.dart';
import 'shell_destination.dart';

/// K42's bottom bar of Home with Play: the F5 pill and [play] `spacing-sm`
/// apart, the two centred together in the bar's container, on every tab. Where
/// the pill, the gap and the button do not fit between the screen's
/// `spacing-md` sides the pill keeps the centre alone and the button floats
/// over the page at the right end, `spacing-md` over the pill's top.
///
/// Whether they fit is measured: the language sets the pill's width, and the
/// widest the pill gets (its longest tab open) decides, so the row does not
/// rearrange from one tab to the next. The row is laid out against that width
/// too, the pill ending beside the button, so the button stays where it is
/// while the open tab changes the pill's width.
class PlayBar extends StatelessWidget {
  const PlayBar({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.play,
    required this.floats,
    super.key,
  });

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final Widget play;

  /// [fits] said no, for the width the bar stands in.
  final bool floats;

  /// The width of the pill with its longest tab open.
  static double widestPill(
    BuildContext context,
    List<ShellDestination> destinations,
  ) {
    final geometry = GlitchBottomBar.geometryOf(context, destinations);
    var widest = 0.0;
    for (var tab = 0; tab < destinations.length; tab++) {
      final pill = geometry.barWidth(BottomBarFrame.rest(geometry, tab).widths);
      if (pill > widest) widest = pill;
    }
    return widest;
  }

  /// Whether the pill and the button stand in one row across [width], the
  /// screen's width.
  static bool fits(
    BuildContext context, {
    required double width,
    required List<ShellDestination> destinations,
  }) {
    final metrics = context.tokens.metrics;
    final row =
        widestPill(context, destinations) +
        metrics.spacingSm +
        metrics.pillHeight;
    return row <= width - 2 * metrics.spacingMd;
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final bar = GlitchBottomBar(
      destinations: destinations,
      selected: selected,
      onSelected: onSelected,
      inline: true,
    );
    final side = EdgeInsets.symmetric(
      horizontal: metrics.spacingMd,
      vertical: metrics.spacingXl,
    );

    if (!floats) {
      return Padding(
        padding: side,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: metrics.spacingSm,
          children: [
            SizedBox(
              width: widestPill(context, destinations),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [bar],
              ),
            ),
            play,
          ],
        ),
      );
    }

    // The button's own box is part of the widget, since a child outside its
    // parent's box takes no touch: what it stands over the pill's top, less
    // the spacing-xl the bar's container already holds above the pill.
    final room = BottomBarPlayScope.floatingRoom(metrics) - metrics.spacingXl;
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Padding(
          padding: EdgeInsets.only(top: room),
          child: Padding(padding: side, child: bar),
        ),
        Positioned(right: metrics.spacingMd, top: 0, child: play),
      ],
    );
  }
}

/// Whether Home with Play's button floats over the page instead of standing
/// beside the pill, which the pages above the bar leave room for.
///
/// A window with no phone shell above it (the desktop's, a screen pumped on its
/// own) has no bar, so a missing scope answers that nothing floats.
class BottomBarPlayScope extends InheritedWidget {
  const BottomBarPlayScope({
    required this.floats,
    required this.barShown,
    required super.child,
    super.key,
  });

  /// What the button over the bar takes of the page's foot: its own height, and
  /// the `spacing-md` it stands over the pill's top.
  static double floatingRoom(GlitchMetrics metrics) =>
      metrics.pillHeight + metrics.spacingMd;

  final bool floats;

  /// False while the keyboard has the bar away.
  final bool barShown;

  /// How far the pill's top stands over the page's foot, for a control that
  /// floats over it: none while the bar is away.
  static double pillTopOf(BuildContext context) {
    final metrics = context.tokens.metrics;
    final scope =
        context.dependOnInheritedWidgetOfExactType<BottomBarPlayScope>();
    return scope?.barShown ?? true
        ? GlitchBottomBar.clearance * metrics.scale - metrics.spacingXl
        : 0;
  }

  /// What a scrolling body keeps clear of the bottom: the bar's
  /// [GlitchBottomBar.clearance], and over it the room the floating button
  /// takes.
  static double clearanceOf(BuildContext context) {
    final metrics = context.tokens.metrics;
    return GlitchBottomBar.clearance * metrics.scale +
        (floatsOf(context) ? floatingRoom(metrics) : 0);
  }

  static bool floatsOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<BottomBarPlayScope>()
          ?.floats ??
      false;

  @override
  bool updateShouldNotify(BottomBarPlayScope oldWidget) =>
      floats != oldWidget.floats || barShown != oldWidget.barShown;
}
