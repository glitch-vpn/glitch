// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/glitch_colors.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_surface.dart';
import '../../core/ui/glyph_slot.dart';
import '../../core/ui/surface_stroke.dart';
import '../../i18n/translations.g.dart';
import 'shell_destination.dart';

class GlitchSideRail extends StatelessWidget {
  const GlitchSideRail({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onToggleTheme,
    super.key,
  });

  static const collapsedWidth = 76.0;
  static const expandedWidth = 140.0;
  static const itemHeight = 66.0;
  static const chevronSize = 25.0;
  static const themeToggleSize = 40.0;
  static const themeToggleGlyph = 24.0;
  static const iconSize = 18.0;
  static const expandDuration = Duration(milliseconds: 180);

  static const _fitSteps = 4;

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final width = (expanded ? expandedWidth : collapsedWidth) * scale;
    final chevron = chevronSize * scale;
    final labelStyle =
        expanded
            ? _labelStyle(context, tokens, width)
            : tokens.typography.label;

    return SizedBox(
      width: width + chevron / 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: expandDuration,
            curve: Curves.easeOut,
            width: width,
            height: double.infinity,
            color: tokens.colors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final destination in destinations)
                  _RailItem(
                    destination: destination,
                    selected: destination == selected,
                    expanded: expanded,
                    labelStyle: labelStyle,
                    onTap: () => onSelected(destination),
                  ),
                const Spacer(),
                Padding(
                  padding: EdgeInsets.all(tokens.metrics.spacingMd),
                  child: Align(
                    alignment: Alignment.center,
                    child: _ThemeToggle(onToggle: onToggleTheme),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: width - chevron / 2,
            top: 0,
            bottom: 0,
            child: Center(
              child: _CollapseHandle(
                expanded: expanded,
                onPressed: onToggleExpanded,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The rail is 140 wide in every locale, but German "Einstellungen" is a fifth
  /// wider than the label slot that leaves and there is nowhere to break it, so
  /// the type shrinks to fit. The longest of the three destinations sets the
  /// size for all of them, which keeps one size down the column instead of
  /// three, and each step is re-measured because glyph advances do not scale
  /// linearly with the font size — dividing once lands short.
  ///
  /// Measured through the inherited style, not the token alone: the item's
  /// `Material` hands its child Material's own `bodyMedium`, whose tracking the
  /// Tektur tokens do not override, and those fractions of a pixel per character
  /// are most of what pushes Russian over the edge.
  TextStyle _labelStyle(
    BuildContext context,
    GlitchTokens tokens,
    double width,
  ) {
    // A device pixel of slack: a size derived from one measurement can land a
    // rounding error the wrong side of an exact fit, and the paragraph would
    // then ellipsise a label that arithmetic says fits.
    final available =
        width -
        tokens.metrics.spacingMd * 2 -
        iconSize * tokens.metrics.scale -
        tokens.metrics.spacingSm -
        1 / MediaQuery.devicePixelRatioOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    final inherited = DefaultTextStyle.of(context).style;
    final labels = [
      for (final destination in destinations) destination.label(context.t),
    ];

    var style = tokens.typography.label;
    for (var step = 0; step < _fitSteps; step++) {
      var longest = 0.0;
      for (final label in labels) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: inherited.merge(style)),
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout();
        longest = math.max(longest, painter.width);
        painter.dispose();
      }
      if (longest <= available) break;
      style = style.copyWith(fontSize: style.fontSize! * available / longest);
    }
    return style;
  }
}

class _CollapseHandle extends StatelessWidget {
  const _CollapseHandle({required this.expanded, required this.onPressed});

  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final size = GlitchSideRail.chevronSize * tokens.metrics.scale;

    return Material(
      color: tokens.colors.surface2,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            expanded ? tokens.icons.collapse : tokens.icons.expand,
            size: tokens.metrics.iconXs,
            color: tokens.colors.fg,
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.destination,
    required this.selected,
    required this.expanded,
    required this.labelStyle,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool selected;
  final bool expanded;
  final TextStyle labelStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final color = selected ? tokens.colors.accentGreen : tokens.colors.fg;

    final icon = GlyphSlot(
      icon: destination.icon(tokens.icons),
      size: GlitchSideRail.iconSize,
      color: color,
    );

    return Material(
      color: selected ? tokens.colors.surface2 : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: GlitchSideRail.itemHeight * scale,
          child:
              expanded
                  ? Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.metrics.spacingMd,
                    ),
                    child: Row(
                      children: [
                        icon,
                        SizedBox(width: tokens.metrics.spacingSm),
                        Expanded(
                          child: Text(
                            destination.label(context.t),
                            overflow: TextOverflow.ellipsis,
                            style: labelStyle.copyWith(color: color),
                          ),
                        ),
                      ],
                    ),
                  )
                  : Center(child: icon),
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
    final side = GlitchSideRail.themeToggleSize * tokens.metrics.scale;

    // A swatch shows a colour the surface ladder does not hold, so it keeps its
    // fill in every state and the stroke carries the press.
    return SizedBox(
      width: side,
      height: side,
      child: GlitchSurface(
        calm: fill,
        hovered: fill,
        pressed: fill,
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
