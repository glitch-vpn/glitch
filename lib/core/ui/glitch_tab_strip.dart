// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'selectable_button_semantics.dart';

/// One tab of a [GlitchTabStrip].
class GlitchTab<T> {
  const GlitchTab({required this.id, required this.icon, required this.label});

  final T id;
  final IconData icon;
  final String label;
}

/// K13's desktop tab strip: 40 tall, the 32 tabs hugging their labels at the
/// left, 4 apart, between the page's side padding, closed by a 1 px `border`
/// line. A tab is a fill and never a ring: the active one `surface2` with its
/// icon in `accent-green`, hover `surface`, pressed `surface3`.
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
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;

    final clearance = standsClear ? metrics.spacingSm : 0.0;

    return Container(
      height: metrics.tabStrip + clearance,
      padding: EdgeInsets.fromLTRB(
        metrics.spacingLg,
        metrics.spacing2xs + clearance,
        metrics.spacingLg,
        metrics.spacing2xs,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: tokens.colors.border, width: scale),
        ),
      ),
      // Tabs a narrowed page cannot hold scroll rather than overflow.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: metrics.spacing2xs,
          children: [
            for (final tab in tabs)
              _Tab(
                tab: tab,
                active: tab.id == selected,
                onTap: () => onSelected(tab.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab<T> extends StatelessWidget {
  const _Tab({required this.tab, required this.active, required this.onTap});

  final GlitchTab<T> tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return SelectableButtonSemantics(
      label: tab.label,
      selected: active,
      onTap: onTap,
      child: GlitchSurface(
        calm: active ? colors.surface2 : Colors.transparent,
        hovered: active ? colors.surface2 : colors.surface,
        pressed: colors.surface3,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(metrics.roundControl),
            ),
        child: SizedBox(
          height: metrics.tab,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: metrics.spacingXs,
              children: [
                GlyphSlot(
                  icon: tab.icon,
                  size: 16,
                  color: active ? colors.accentGreen : colors.fg,
                ),
                Text(
                  tab.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.label.copyWith(color: colors.fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
