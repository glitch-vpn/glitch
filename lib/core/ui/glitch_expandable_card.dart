// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'surface_stroke.dart';

/// A settings card that reveals its body in place. Collapsed it is a header —
/// a leading icon, a title and a trailing chevron — at [collapsedHeight]; opened
/// the [child] drops below it and the chevron turns to point down.
///
/// The card owns the surface: [child] is a plain body, not another bordered
/// panel, because this widget already paints the fill, border and radius the
/// design's `routing-settings` card draws in both states.
class GlitchExpandableCard extends StatefulWidget {
  const GlitchExpandableCard({
    required this.icon,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    super.key,
  });

  /// The route/dns glyph the design draws at 16 inside a 32 box, so its title
  /// lines up with the toggle and language cards beside it.
  static const leadingGlyphSize = 16.0;
  static const leadingBox = 32.0;

  /// The chevron is a 12 glyph centred in the 40 box the design gives the
  /// trailing control, the same box a toggle occupies.
  static const chevronGlyphSize = 12.0;
  static const trailingBox = 40.0;

  /// Header (40) plus the card's `spacing-sm` padding top and bottom — the ~64
  /// the design collapses the card to.
  static const collapsedHeight = trailingBox + 12 * 2;

  /// The reveal and the chevron are layout changes, so they run on the 180 ms
  /// `docs/code-style.md` §1.5 names for a rail widening or a chevron rotating,
  /// not `GlitchMotion.stateDuration`, which a fill fades over.
  static const expandDuration = Duration(milliseconds: 180);

  final IconData icon;
  final String title;
  final Widget child;
  final bool initiallyExpanded;

  @override
  State<GlitchExpandableCard> createState() => _GlitchExpandableCardState();
}

class _GlitchExpandableCardState extends State<GlitchExpandableCard> {
  late bool _expanded = widget.initiallyExpanded;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      calm: colors.surface,
      decoration:
          (fill, state) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
            border: Border.all(
              color: surfaceStroke(colors, state),
              width: scale,
            ),
          ),
      child: Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingSm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlitchSurfaceTarget(
              onTap: _toggle,
              child: _Header(
                icon: widget.icon,
                title: widget.title,
                expanded: _expanded,
              ),
            ),
            AnimatedSize(
              duration: GlitchExpandableCard.expandDuration,
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child:
                  _expanded
                      ? Padding(
                        padding: EdgeInsets.only(top: tokens.metrics.spacingLg),
                        child: widget.child,
                      )
                      : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.icon,
    required this.title,
    required this.expanded,
  });

  final IconData icon;
  final String title;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Row(
      children: [
        GlyphSlot(
          icon: icon,
          size: GlitchExpandableCard.leadingGlyphSize,
          box: GlitchExpandableCard.leadingBox,
          color: colors.fg,
        ),
        SizedBox(width: tokens.metrics.spacingSm),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.title.copyWith(color: colors.fg),
          ),
        ),
        SizedBox(width: tokens.metrics.spacingSm),
        // A single chevron carries both states: the design draws a left arrow
        // collapsed and a down arrow opened, which is a quarter turn apart.
        AnimatedRotation(
          turns: expanded ? 0 : 0.25,
          duration: GlitchExpandableCard.expandDuration,
          curve: Curves.easeOut,
          child: GlyphSlot(
            icon: tokens.icons.chevronDown,
            size: GlitchExpandableCard.chevronGlyphSize,
            box: GlitchExpandableCard.trailingBox,
            color: colors.fg,
          ),
        ),
      ],
    );
  }
}
