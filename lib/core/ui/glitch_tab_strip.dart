// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_segmented.dart';

/// One tab of a [GlitchTabStrip].
class GlitchTab<T> {
  const GlitchTab({required this.id, required this.icon, required this.label});

  final T id;
  final IconData icon;
  final String label;
}

/// K13's desktop tab strip: K14's segmented control as tabs, one bordered row
/// of 32 tabs hugging their icons and labels at the left, between the page's
/// side padding, the chosen one in the picked green. The strip is 40 tall with
/// the row centred in it and no rule under it.
///
/// A label is never cut: when the labels do not fit whole between the side
/// padding, the tabs show their icons alone, each label its tooltip and
/// semantic label, and the labels return as soon as there is room.
///
/// [standsClear] puts the page's own 12 between the window header and the tabs,
/// for the settings pages; a strip that sits under another strip has none.
class GlitchTabStrip<T> extends StatelessWidget {
  const GlitchTabStrip({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.standsClear = false,
    super.key,
  });

  final List<GlitchTab<T>> tabs;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool standsClear;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final clearance = standsClear ? metrics.spacingSm : 0.0;

    return Container(
      height: metrics.tabStrip + clearance,
      padding: EdgeInsets.fromLTRB(
        metrics.spacingLg,
        metrics.spacing2xs + clearance,
        metrics.spacingLg,
        metrics.spacing2xs,
      ),
      child: LayoutBuilder(
        builder:
            (context, constraints) => Align(
              alignment: Alignment.centerLeft,
              child: GlitchSegmented<T>.tabs(
                selected: selected,
                onSelected: onSelected,
                iconsOnly: _labelsWidth(context) > constraints.maxWidth,
                options: [
                  for (final tab in tabs)
                    GlitchSegment(
                      value: tab.id,
                      label: tab.label,
                      icon: tab.icon,
                    ),
                ],
              ),
            ),
      ),
    );
  }

  /// The row's width with every tab holding its padding, icon, gap and label
  /// (the ring is drawn over the row and adds nothing).
  double _labelsWidth(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    // What the segment's own Text resolves: the label over the inherited style.
    final labelStyle = DefaultTextStyle.of(
      context,
    ).style.merge(tokens.typography.label);

    var width = 0.0;
    for (final tab in tabs) {
      final label = TextPainter(
        text: TextSpan(text: tab.label, style: labelStyle),
        textDirection: direction,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      width +=
          2 * metrics.spacingSm + 16 + metrics.spacingXs + label.width.ceil();
      label.dispose();
    }
    return width;
  }
}
