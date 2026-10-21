// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_surface.dart';
import '../../core/ui/glyph_slot.dart';
import '../../i18n/translations.g.dart';
import 'connect_action_button.dart';
import 'shell_destination.dart';

class GlitchBottomBar extends StatelessWidget {
  const GlitchBottomBar({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    this.connectAction,
    this.onConnectPressed,
    super.key,
  });

  static const pillHeight = 56.0;
  static const pillPadding = 8.0;

  /// The bar floats over the body, so a scrolling body has to end this far
  /// above the bottom: the pill plus its `spacing-xl` margin above and below.
  static const clearance = 120.0;

  static const itemHeight = 40.0;
  static const itemGap = 12.0;
  static const itemHorizontalPadding = 12.0;
  static const itemIconGap = 6.0;
  static const iconSize = 24.0;

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final ConnectAction? connectAction;
  final VoidCallback? onConnectPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.metrics.spacingMd,
        vertical: tokens.metrics.spacingXl,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: pillHeight * scale,
            padding: EdgeInsets.all(pillPadding * scale),
            decoration: BoxDecoration(
              color: colors.bg,
              borderRadius: BorderRadius.circular(tokens.metrics.roundPill),
              border: Border.all(color: colors.border, width: scale),
              boxShadow: [tokens.effects.navigationPill],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final destination in destinations) ...[
                  if (destination != destinations.first)
                    SizedBox(width: itemGap * scale),
                  _BottomBarItem(
                    destination: destination,
                    selected: destination == selected,
                    onTap: () => onSelected(destination),
                  ),
                ],
              ],
            ),
          ),
          if (connectAction != null) ...[
            SizedBox(width: itemGap * scale),
            ConnectActionButton(
              action: connectAction!,
              onPressed: onConnectPressed,
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    // The accent pill is where you are, so it holds through hover and press:
    // the design draws no interactive state for this bar at all, and walking
    // the selected destination down the surface ladder reads as deselection.
    final calm = selected ? colors.accentBlue : colors.bg;
    final content = selected ? colors.bg : colors.fg;

    return GlitchSurface(
      calm: calm,
      hovered: selected ? calm : null,
      pressed: selected ? calm : null,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundSheet),
          ),
      child: SizedBox(
        height: GlitchBottomBar.itemHeight * scale,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: GlitchBottomBar.itemHorizontalPadding * scale,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlyphSlot(
                icon: destination.icon(tokens.icons),
                size: GlitchBottomBar.iconSize,
                color: content,
              ),
              if (selected) ...[
                SizedBox(width: GlitchBottomBar.itemIconGap * scale),
                Text(
                  destination.label(context.t),
                  style: tokens.typography.plainXs.copyWith(
                    color: content,
                    height: 1,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
