// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_picked.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'measure_line_width.dart';

/// One choice of a [GlitchSegmented] row.
class GlitchSegment<T> {
  const GlitchSegment({
    required this.value,
    required this.label,
    this.icon,
    this.disabled = false,
  });

  final T value;
  final String label;

  /// A glyph before the label, for a tab.
  final IconData? icon;

  /// A choice the build cannot offer, dimmed and inert.
  final bool disabled;
}

/// K14's segmented control: one row of segments in a `surface3` ring, or on a
/// `surface2` plate with no ring when it sits on a filled group. The
/// selected segment is the picked green for every choice that is not an
/// outbound; an outbound choice is a [GlitchOutboundSegmented].
class GlitchSegmented<T> extends StatelessWidget {
  const GlitchSegmented({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.itemWidth = defaultItemWidth,
    this.height,
    this.fill = false,
    this.plate = false,
    this.enabled = true,
    this.code = false,
    super.key,
  }) : tabs = false,
       iconsOnly = false;

  /// The desktop's tab strip (K13): one row of tab-sized segments, each with
  /// its [GlitchSegment.icon] before a label in `label`, hugging its content.
  const GlitchSegmented.tabs({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.iconsOnly = false,
    super.key,
  }) : itemWidth = 0,
       height = null,
       fill = false,
       plate = false,
       enabled = true,
       code = false,
       tabs = true;

  static const defaultItemWidth = 88.0;

  final List<GlitchSegment<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// The least width of a segment; the row grows past it with the label.
  final double itemWidth;

  /// Null takes the page's `segment` height. A number, in unscaled pixels,
  /// matches a row to the controls beside it; at the phone's control height or
  /// more the labels are set in `label`.
  final double? height;

  /// Stretches the row to its column and shares it between the segments.
  final bool fill;

  /// Draws the row as a `surface2` plate without the ring, for a row on a
  /// filled group, where the group is already a fill.
  final bool plate;
  final bool enabled;

  /// Sets the labels in `code-s`, for config identifiers such as Domain
  /// Strategy's values.
  final bool code;

  /// Set by [GlitchSegmented.tabs]: tab-sized segments with their icons.
  final bool tabs;

  /// With [tabs], the segments show their icons alone, each label its tooltip
  /// and semantic label. The strip decides it at layout time from the room it
  /// has, so it is a parameter and not a named constructor (code-style §3.11).
  final bool iconsOnly;

  /// The width of a tab row holding every label whole, for a strip to compare
  /// with its room.
  static double tabsWidth(
    BuildContext context,
    List<GlitchSegment<Object?>> options,
  ) {
    final style = context.tokens.typography.label;
    return options.fold(
      0.0,
      (total, option) =>
          total +
          _Segment.naturalWidth(
            context,
            label: option.label,
            hasIcon: option.icon != null,
            style: style,
            minWidth: 0,
          ),
    );
  }

  double _naturalWidth(
    BuildContext context,
    GlitchSegment<T> option,
    TextStyle style,
  ) => _Segment.naturalWidth(
    context,
    label: option.label,
    hasIcon: option.icon != null,
    style: style,
    minWidth: itemWidth * context.tokens.metrics.scale,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(tokens.metrics.roundControl);
    final rowHeight =
        tabs
            ? tokens.metrics.tab
            : height == null
            ? tokens.metrics.segment
            : height! * scale;
    final labelStyle =
        code
            ? tokens.typography.codeS
            : tabs || rowHeight >= GlitchMetrics(scale: scale).control
            ? tokens.typography.label
            : tokens.typography.labelS;

    Widget segment(GlitchSegment<T> option) => _Segment(
      label: option.label,
      icon: option.icon,
      iconsOnly: iconsOnly,
      style: labelStyle,
      selected: option.value == selected,
      dimmed: option.disabled,
      plate: plate,
      enabled: enabled && !option.disabled,
      height: rowHeight,
      minWidth: itemWidth * scale,
      onTap: () => onSelected(option.value),
    );

    return Opacity(
      opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          position:
              plate
                  ? DecorationPosition.background
                  : DecorationPosition.foreground,
          decoration:
              plate
                  ? BoxDecoration(
                    borderRadius: radius,
                    color: tokens.colors.surface2,
                  )
                  : surfaceRing(tokens.colors.surface3, radius, scale),
          // A row that does not fit its column gives its labels an ellipsis
          // rather than overflowing; one that fits keeps every label whole.
          // Tabs are never squeezed, since the strip drops to icons before
          // they would be.
          child: LayoutBuilder(
            builder: (context, constraints) {
              final fits =
                  tabs ||
                  options.fold(
                        0.0,
                        (total, option) =>
                            total + _naturalWidth(context, option, labelStyle),
                      ) <=
                      constraints.maxWidth;
              return Row(
                mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  for (final option in options)
                    if (fill)
                      Expanded(child: segment(option))
                    else if (fits)
                      segment(option)
                    else
                      Flexible(child: segment(option)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.icon,
    required this.iconsOnly,
    required this.style,
    required this.selected,
    required this.dimmed,
    required this.plate,
    required this.enabled,
    required this.height,
    required this.minWidth,
    required this.onTap,
  });

  final String label;
  final IconData? icon;

  final bool iconsOnly;
  final TextStyle style;
  final bool selected;
  final bool dimmed;
  final bool plate;
  final bool enabled;
  final double height;
  final double minWidth;
  final VoidCallback onTap;

  static const iconSize = 16.0;

  /// A segment's width at rest: its padding, glyph, gap and label, or
  /// [minWidth] when that is more.
  static double naturalWidth(
    BuildContext context, {
    required String label,
    required bool hasIcon,
    required TextStyle style,
    required double minWidth,
  }) {
    final metrics = context.tokens.metrics;
    final glyph = hasIcon ? iconSize * metrics.scale + metrics.spacingXs : 0;
    return math.max(
      minWidth,
      2 * metrics.spacingSm + glyph + measureLineWidth(context, label, style),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final hover = plate ? colors.surface3 : colors.surface2;
    final press = plate ? colors.border : colors.surface3;
    // A fade from nothing keeps the hover colour's channels, where fading from
    // `Colors.transparent` would pass through grey on the light palettes.
    final calm = hover.withAlpha(0);
    final picked = GlitchPicked(colors);
    final textColor = selected ? picked.text : colors.strongMuted;

    final face = Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      selected: selected,
      enabled: enabled,
      label: iconsOnly ? label : null,
      child: Opacity(
        opacity: dimmed ? GlitchMetrics.disabledOpacity : 1,
        child: GlitchSurface(
          calm: selected ? picked.fill : calm,
          hovered: selected ? picked.fill : hover,
          pressed: selected ? picked.fill : press,
          enabled: enabled,
          onTap: enabled ? onTap : null,
          decoration: (fill, _) => BoxDecoration(color: fill),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth),
            child: SizedBox(
              height: height,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal:
                      iconsOnly
                          ? (height - iconSize * tokens.metrics.scale) / 2
                          : tokens.metrics.spacingSm,
                ),
                child: Center(
                  widthFactor: 1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: tokens.metrics.spacingXs,
                    children: [
                      if (icon case final glyph?)
                        GlyphSlot(
                          icon: glyph,
                          size: iconSize,
                          color: textColor,
                        ),
                      if (!iconsOnly)
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: style.copyWith(color: textColor),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return iconsOnly ? Tooltip(message: label, child: face) : face;
  }
}

/// The outbound a [GlitchOutboundOption] stands for, which names its colours
/// (K16 `OUTBOUND`).
enum GlitchOutboundTone {
  proxy,
  direct,
  reject;

  Color accent(GlitchColors colors) => switch (this) {
    proxy => colors.accentGreenFg,
    direct => colors.accentBlueFg,
    reject => colors.accentPinkFg,
  };

  Color tint(GlitchColors colors) => switch (this) {
    proxy => colors.accentBgGreen,
    direct => colors.accentBgBlue,
    reject => colors.accentBgPink,
  };
}

class GlitchOutboundOption<T> {
  const GlitchOutboundOption({
    required this.value,
    required this.label,
    required this.tone,
  });

  final T value;
  final String label;
  final GlitchOutboundTone tone;
}

/// K16's outbound selector: the outbounds side by side. An unselected segment
/// is its outbound's `accent-bg` with `fg` text; the selected one is filled
/// with its accent and set in `bg`. [selected] is null for a rule shown
/// without a choice. An outbound a rule cannot take is left out of [options].
class GlitchOutboundSegmented<T> extends StatelessWidget {
  const GlitchOutboundSegmented({
    required this.options,
    required this.onSelected,
    this.selected,
    this.height = defaultHeight,
    super.key,
  });

  static const defaultHeight = 24.0;

  final List<GlitchOutboundOption<T>> options;
  final T? selected;
  final ValueChanged<T> onSelected;

  /// 32 beside a 32 field, so the row keeps one height.
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            _OutboundSegment(
              tone: option.tone,
              label: option.label,
              selected: option.value == selected,
              height: height * tokens.metrics.scale,
              onTap: () => onSelected(option.value),
            ),
        ],
      ),
    );
  }
}

/// K16's outbound chip: one unselected segment on its own, rounded like the
/// selector's row, for a rule shown with its outbound.
class GlitchOutboundChip extends StatelessWidget {
  const GlitchOutboundChip({
    required this.tone,
    required this.label,
    this.height = GlitchOutboundSegmented.defaultHeight,
    super.key,
  });

  final GlitchOutboundTone tone;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Material(
      type: MaterialType.transparency,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
        child: _OutboundFace(
          tone: tone,
          label: label,
          selected: false,
          height: height * tokens.metrics.scale,
        ),
      ),
    );
  }
}

class _OutboundSegment extends StatelessWidget {
  const _OutboundSegment({
    required this.tone,
    required this.label,
    required this.selected,
    required this.height,
    required this.onTap,
  });

  final GlitchOutboundTone tone;
  final String label;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final fill = selected ? tone.accent(colors) : tone.tint(colors);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      selected: selected,
      // The mark is the fill, so every rung holds it.
      child: GlitchSurface(
        calm: fill,
        hovered: fill,
        pressed: fill,
        onTap: onTap,
        decoration: (resolved, _) => BoxDecoration(color: resolved),
        child: _OutboundFace(
          tone: tone,
          label: label,
          selected: selected,
          height: height,
        ),
      ),
    );
  }
}

class _OutboundFace extends StatelessWidget {
  const _OutboundFace({
    required this.tone,
    required this.label,
    required this.selected,
    required this.height,
  });

  final GlitchOutboundTone tone;
  final String label;
  final bool selected;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return ColoredBox(
      color: selected ? tone.accent(colors) : tone.tint(colors),
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingXs),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: tokens.typography.label.copyWith(
                color: selected ? colors.bg : colors.fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
