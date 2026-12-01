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
/// [inline] drops the strip's own height and side padding, for a row of the
/// page's that sets them: the strip then takes the width its parent gives it,
/// which is what it drops its labels against, so the parent bounds it.
///
/// [standsClear] puts the page's own 12 between the window header and the tabs,
/// for the settings pages; a strip that sits under another strip has none.
class GlitchTabStrip<T> extends StatelessWidget {
  const GlitchTabStrip({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.standsClear = false,
    this.inline = false,
    super.key,
  });

  final List<GlitchTab<T>> tabs;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool standsClear;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final clearance = standsClear ? metrics.spacingSm : 0.0;
    final options = [
      for (final tab in tabs)
        GlitchSegment(value: tab.id, label: tab.label, icon: tab.icon),
    ];

    return Container(
      height: inline ? null : metrics.tabStrip + clearance,
      padding:
          inline
              ? EdgeInsets.zero
              : EdgeInsets.fromLTRB(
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
                iconsOnly:
                    GlitchSegmented.tabsWidth(context, options) >
                    constraints.maxWidth,
                options: options,
              ),
            ),
      ),
    );
  }
}
