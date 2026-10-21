// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'keyboard_focus.dart';

/// One choice of a [GlitchSegmented] row.
class GlitchSegment<T> {
  const GlitchSegment({
    required this.value,
    required this.label,
    this.disabled = false,
  });

  final T value;
  final String label;

  /// A choice the build cannot offer, dimmed and inert.
  final bool disabled;
}

/// K14's segmented control: one row of segments in a `surface3` ring. The
/// selected segment is the picked green for every choice that is not an
/// outbound; an outbound choice is a [GlitchOutboundSegmented].
class GlitchSegmented<T> extends StatelessWidget {
  const GlitchSegmented({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.itemWidth = defaultItemWidth,
    this.height = compactHeight,
    this.fill = false,
    this.enabled = true,
    this.code = false,
    super.key,
  });

  static const defaultItemWidth = 88.0;
  static const compactHeight = 32.0;

  /// The height beside the 40 buttons of a desktop toolbar.
  static const toolbarHeight = 40.0;

  final List<GlitchSegment<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// The least width of a segment; the row grows past it with the label.
  final double itemWidth;

  /// A toolbar row sets its labels in `label`, a compact one in `label-s`.
  final double height;

  /// Stretches the row to its column and shares it between the segments.
  final bool fill;
  final bool enabled;

  /// Sets the labels in `code-s`, for config identifiers such as Domain
  /// Strategy's values.
  final bool code;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(tokens.metrics.roundControl);
    final labelStyle =
        code
            ? tokens.typography.codeS
            : height >= toolbarHeight
            ? tokens.typography.label
            : tokens.typography.labelS;

    Widget segment(GlitchSegment<T> option) => _Segment(
      label: option.label,
      style: labelStyle,
      selected: option.value == selected,
      dimmed: option.disabled,
      enabled: enabled && !option.disabled,
      height: height * scale,
      minWidth: itemWidth * scale,
      onTap: () => onSelected(option.value),
    );

    return Opacity(
      opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: tokens.colors.surface3, width: scale),
          ),
          child: Row(
            mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
            children: [
              for (final option in options)
                // A row that does not fit its column gives its labels an
                // ellipsis rather than overflowing.
                if (fill)
                  Expanded(child: segment(option))
                else
                  Flexible(child: segment(option)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.style,
    required this.selected,
    required this.dimmed,
    required this.enabled,
    required this.height,
    required this.minWidth,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final bool selected;
  final bool dimmed;
  final bool enabled;
  final double height;
  final double minWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    // A fade from nothing keeps the hover colour's channels, where fading from
    // `Colors.transparent` would pass through grey on the light palettes.
    final calm = colors.surface2.withAlpha(0);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: enabled,
      child: Opacity(
        opacity: dimmed ? GlitchMetrics.disabledOpacity : 1,
        child: GlitchKeyboardFocus(
          builder:
              (context, focused) => GlitchSurface(
                calm: selected ? colors.accentBgGreen : calm,
                hovered: selected ? colors.accentBgGreen : colors.surface2,
                pressed: selected ? colors.accentBgGreen : colors.surface3,
                enabled: enabled,
                onTap: enabled ? onTap : null,
                decoration: (fill, _) => BoxDecoration(color: fill),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border:
                        focused
                            ? GlitchFocusRing.innerRing(
                              colors,
                              tokens.metrics.scale,
                            )
                            : null,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: minWidth),
                    child: SizedBox(
                      height: height,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens.metrics.spacingSm,
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: style.copyWith(
                              color:
                                  selected
                                      ? colors.accentGreen
                                      : colors.strongMuted,
                            ),
                          ),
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

/// The outbound a [GlitchOutboundOption] stands for, which names its colours
/// (K16 `OUTBOUND`).
enum GlitchOutboundTone {
  proxy,
  direct,
  reject;

  Color accent(GlitchColors colors) => switch (this) {
    proxy => colors.accentGreen,
    direct => colors.accentBlue,
    reject => colors.accentPink,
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
