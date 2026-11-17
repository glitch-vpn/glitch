// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'selectable_button_semantics.dart';

/// F18's item standing straight on a `surface` container — a sheet or a drawer
/// — where the choice list has no panel of its own. No fill at rest, `surface3`
/// under the pointer, `border` pressed; the current choice carries a trailing
/// `check` in `accent-green`.
class GlitchChoiceItem extends StatelessWidget {
  const GlitchChoiceItem({
    required this.label,
    required this.checked,
    required this.onTap,
    this.lifted = false,
    super.key,
  });

  final String label;
  final bool checked;
  final VoidCallback onTap;

  /// The item holds the television's D-pad: the fill the pointer gives it.
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return SelectableButtonSemantics(
      label: label,
      selected: checked,
      onTap: onTap,
      child: GlitchSurface(
        calm: lifted ? colors.surface3 : Colors.transparent,
        hovered: colors.surface3,
        pressed: colors.border,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(metrics.roundControl),
            ),
        child: SizedBox(
          height: metrics.menuItem,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.label.copyWith(color: colors.fg),
                  ),
                ),
                if (checked) ...[
                  SizedBox(width: metrics.spacingSm),
                  GlyphSlot(
                    icon: tokens.icons.check,
                    size: 16,
                    color: colors.accentGreenFg,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
