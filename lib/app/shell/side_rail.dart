// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/theme/glitch_colors.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_interaction.dart';
import '../../core/ui/glitch_surface.dart';
import '../../core/ui/glyph_slot.dart';
import '../../core/ui/keyboard_focus.dart';
import '../../core/ui/selectable_button_semantics.dart';
import '../../core/ui/surface_stroke.dart';
import '../../i18n/translations.g.dart';
import 'shell_destination.dart';

/// K2: the desktop rail, icons only, each destination named by a tooltip beside
/// its item.
class GlitchSideRail extends StatelessWidget {
  const GlitchSideRail({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.onToggleTheme,
    super.key,
  });

  static const iconSize = 24.0;
  static const themeToggleGlyph = 24.0;

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;

    return SizedBox(
      width: metrics.rail,
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: tokens.colors.surface,
              child: Padding(
                padding: EdgeInsets.all(metrics.spacingXs),
                child: Column(
                  spacing: metrics.spacingXs,
                  children: [
                    for (final destination in destinations)
                      _RailItem(
                        destination: destination,
                        selected: destination == selected,
                        onTap: () => onSelected(destination),
                      ),
                    const Spacer(),
                    _ThemeToggle(onToggle: onToggleTheme),
                  ],
                ),
              ),
            ),
          ),
          // Painted over the fill rather than as a `Border`, which would take
          // a pixel from the rail's width and push the icons off its centre line.
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: scale,
            child: ColoredBox(color: tokens.colors.border),
          ),
        ],
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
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
    final metrics = tokens.metrics;
    final radius = BorderRadius.circular(metrics.roundControl);
    final color = selected ? tokens.colors.accentGreenFg : tokens.colors.fg;

    final label = destination.label(context.t);
    // Outside the semantics the item drops, where its bubble would hang loose
    // in the tree a screen reader is given.
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      // Material's tooltip opens above or below its target, which for a rail
      // item lands on the rail or the top bar; the delegate puts it beside.
      positionDelegate:
          (position) => Offset(
            position.target.dx +
                position.targetSize.width / 2 +
                tokens.metrics.spacing2xs,
            position.target.dy - position.tooltipSize.height / 2,
          ),
      child: SelectableButtonSemantics(
        label: label,
        selected: selected,
        onTap: onTap,
        child: Material(
          color: selected ? tokens.colors.surface2 : Colors.transparent,
          borderRadius: radius,
          child: GlitchKeyboardFocus(
            builder:
                (context, focused) => InkWell(
                  onTap: onTap,
                  mouseCursor: glitchClickCursor,
                  borderRadius: radius,
                  child: GlitchFocusRing.inside(
                    visible: focused,
                    borderRadius: radius,
                    child: SizedBox.square(
                      dimension: metrics.railItem,
                      child: Center(
                        child: GlyphSlot(
                          icon: destination.icon(tokens.icons),
                          size: GlitchSideRail.iconSize,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// `quick-theme-toggler`, painted in the swatches rather than in tokens of the
/// theme in use: on dark the dark swatch with the light glyph, on light the
/// reverse.
class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle({required this.onToggle});

  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final toLight = tokens.variant.isDark;

    final fill =
        toLight ? GlitchColors.themeSwatchDark : GlitchColors.themeSwatchLight;
    final glyphColor =
        toLight ? GlitchColors.themeSwatchLight : GlitchColors.themeSwatchDark;
    final side = tokens.metrics.railItem;

    // A swatch shows a colour the surface ladder does not hold, so it keeps its
    // fill in every state and the stroke carries the press.
    return SizedBox(
      width: side,
      height: side,
      child: GlitchSurface(
        calm: fill,
        hovered: fill,
        pressed: fill,
        focus: GlitchSurfaceFocus.outside,
        semanticLabel: context.t.settings.theme.title,
        onTap: onToggle,
        decoration:
            (fillColor, state) => BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
              border: Border.all(
                color: surfaceStroke(tokens.colors, state),
                width: tokens.metrics.scale,
              ),
            ),
        child: Center(
          child: GlyphSlot(
            icon: toLight ? tokens.icons.themeLight : tokens.icons.themeDark,
            size: GlitchSideRail.themeToggleGlyph,
            color: glyphColor,
          ),
        ),
      ),
    );
  }
}
