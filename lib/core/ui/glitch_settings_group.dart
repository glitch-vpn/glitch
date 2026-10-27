// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'app_icons.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'keyboard_focus.dart';

/// The trailing glyph of a [GlitchSettingsRow]; no chevron points left.
enum GlitchRowTrail {
  /// › opens a screen of its own.
  link,

  /// ⌄ a row that expands in place.
  collapsed,

  /// ⌃ the same row, expanded.
  expanded,

  /// ↗ opens the browser.
  external,
}

/// How tall a row stands: the phone's, or the extension popup's.
enum GlitchRowDensity {
  phone(plain: 48, described: 56),
  popup(plain: 40, described: 48);

  const GlitchRowDensity({required this.plain, required this.described});

  final double plain;
  final double described;
}

/// F19's block: the rows of one settings section in one `surface` block. Its
/// `border` ring is drawn over the rows, so a hovered row never covers it, and
/// rows are divided by a `border` line inset by the rows' own padding, not by
/// a gap.
class GlitchSettingsGroup extends StatelessWidget {
  const GlitchSettingsGroup({required this.children, this.ring, super.key});

  final List<Widget> children;

  /// The block's ring where it carries a tone, such as a warning's; the
  /// `border` colour when null.
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(tokens.metrics.roundCard);

    return Material(
      type: MaterialType.transparency,
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: ring ?? colors.border, width: scale),
          ),
          child: ColoredBox(
            color: colors.surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, row) in children.indexed)
                  Stack(
                    fit: StackFit.passthrough,
                    children: [
                      row,
                      if (index > 0)
                        Positioned(
                          left: tokens.metrics.spacingSm,
                          right: 0,
                          top: 0,
                          height: scale,
                          child: ColoredBox(color: colors.border),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of [GlitchSettingsGroup]: an icon, the label over its description,
/// then at the right the [value], a [control] or the [trail] glyph.
///
/// [child] is a large control — theme swatches, the scale, Mimic's tiles — and
/// makes the row a tall one of the same block, never a card of its own.
///
/// A row that navigates or acts takes [onTap] and answers hover and press; a
/// toggle row toggles on the whole row, so it takes one too. A row with no
/// [onTap] has no hover.
class GlitchSettingsRow extends StatelessWidget {
  const GlitchSettingsRow({
    required this.label,
    this.icon,
    this.description,
    this.descriptionColor,
    this.value,
    this.control,
    this.trail,
    this.onTap,
    this.danger = false,
    this.enabled = true,
    this.density = GlitchRowDensity.phone,
    this.child,
    super.key,
  });

  static const iconSize = 16.0;
  static const trailSize = 12.0;
  static const tallLabelHeight = 24.0;

  final String label;
  final IconData? icon;
  final String? description;

  /// A note's own colour, such as `danger`; `muted-fg` otherwise.
  final Color? descriptionColor;
  final String? value;
  final Widget? control;
  final GlitchRowTrail? trail;
  final VoidCallback? onTap;

  /// Paints the icon and the label `danger`: the block's last row, which opens
  /// a dialog.
  final bool danger;
  final bool enabled;
  final GlitchRowDensity density;
  final Widget? child;

  IconData _trailGlyph(AppIcons icons) => switch (trail!) {
    GlitchRowTrail.link => icons.expand,
    GlitchRowTrail.collapsed => icons.chevronDown,
    GlitchRowTrail.expanded => icons.chevronUp,
    GlitchRowTrail.external => icons.externalLink,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final inset = tokens.metrics.spacingSm;
    final tone = danger ? colors.danger : colors.fg;
    final tall = child != null;

    final line = Row(
      children: [
        if (icon case final glyph?) ...[
          GlyphSlot(icon: glyph, size: iconSize, color: tone),
          SizedBox(width: inset),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.label.copyWith(color: tone),
              ),
              if (description case final note?) ...[
                SizedBox(height: tokens.metrics.spacing2xs),
                Text(
                  note,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.bodyS.copyWith(
                    color: descriptionColor ?? colors.mutedFg,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (value case final text?) ...[
          SizedBox(width: inset),
          Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: tokens.typography.body.copyWith(color: colors.mutedFg),
          ),
        ],
        if (control case final trailingControl?) ...[
          SizedBox(width: inset),
          trailingControl,
        ],
        if (trail != null) ...[
          SizedBox(width: inset),
          GlyphSlot(
            icon: _trailGlyph(tokens.icons),
            size: trailSize,
            color: colors.mutedFg,
          ),
        ],
      ],
    );

    final content =
        tall
            ? Padding(
              padding: EdgeInsets.all(inset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: tallLabelHeight * scale,
                    ),
                    child: line,
                  ),
                  SizedBox(height: inset),
                  child!,
                ],
              ),
            )
            : ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    (description == null ? density.plain : density.described) *
                    scale,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: inset),
                child: Align(alignment: Alignment.centerLeft, child: line),
              ),
            );

    return Opacity(
      opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
      child: GlitchKeyboardFocus(
        builder:
            (context, focused) => GlitchSurface(
              calm: colors.surface,
              onTap: enabled ? onTap : null,
              decoration: (fill, _) => BoxDecoration(color: fill),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border:
                      focused ? GlitchFocusRing.innerRing(colors, scale) : null,
                ),
                child: content,
              ),
            ),
      ),
    );
  }
}

/// F19's value row: a fact read off a thing, such as an address or a link, with
/// optional icon-button [actions] at the right. A [control] row holds a control
/// across its width in place of a fact, `spacing-xs` under the label.
class GlitchSettingsValueRow extends StatelessWidget {
  const GlitchSettingsValueRow({
    required this.label,
    required this.child,
    this.actions = const [],
    this.control = false,
    super.key,
  });

  final String label;
  final Widget child;
  final List<Widget> actions;
  final bool control;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Padding(
      padding: EdgeInsets.all(metrics.spacingSm),
      child: Row(
        spacing: metrics.spacingSm,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: control ? metrics.spacingXs : metrics.spacing2xs,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.labelS.copyWith(
                    color: tokens.colors.mutedFg,
                  ),
                ),
                child,
              ],
            ),
          ),
          if (actions.isNotEmpty)
            Row(spacing: metrics.spacingXs, children: actions),
        ],
      ),
    );
  }
}
