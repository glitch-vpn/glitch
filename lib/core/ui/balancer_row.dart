// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_options_menu.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';

/// Selecting this row means "connect through the whole group and let the engine
/// balance across it", which is why it sits above the servers and excludes them.
///
/// The design draws calm and selected only, and a selected row keeps its accent
/// border through every state.
class BalancerRow extends StatelessWidget {
  const BalancerRow({
    required this.label,
    this.selected = false,
    this.onTap,
    this.menuItems = const [],
    super.key,
  });

  static const height = 48.0;
  static const iconSize = 18.0;

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final List<GlitchMenuItem> menuItems;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return SizedBox(
      height: BalancerRow.height * scale,
      child: GlitchSurface(
        calm: selected ? colors.accentBgGreen : colors.surface2,
        hovered: selected ? colors.border : null,
        pressed: selected ? colors.border : null,
        onTap: onTap,
        decoration:
            (fill, state) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
              border: Border.all(
                color: selected ? colors.accentGreen : colors.border,
                width: scale,
              ),
            ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
          child: Row(
            children: [
              GlyphSlot(
                icon: tokens.icons.vpnLock,
                size: BalancerRow.iconSize,
                color: colors.fg,
              ),
              SizedBox(width: tokens.metrics.spacingXs),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.label.copyWith(color: colors.fg),
                ),
              ),
              if (menuItems.isNotEmpty)
                GlitchOptionsMenu(
                  items: menuItems,
                  size: GlitchOptionsMenu.triggerSize,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
