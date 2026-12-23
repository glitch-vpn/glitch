// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/painting.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_effects.dart';
import 'glitch_picked.dart';

enum GlitchButtonType {
  primary,
  secondary,
  secondaryIcon,
  danger,
  iconButton,
  link,
}

enum GlitchButtonSize { regular, compact }

/// The columns of the F1 card. A button works out its own from the pointer, the
/// keyboard and its arguments; the card and the goldens draw one by naming it.
enum GlitchButtonState {
  calm,
  hover,
  pressed,
  focus,
  loading,
  disabled,
  copied,
}

/// What a state paints on one type: the fill, the shadows, the ring inside the
/// box, and the colour of the label and glyph.
class GlitchButtonLook {
  const GlitchButtonLook({
    required this.fill,
    required this.content,
    this.shadows = const [],
    this.outline = const [],
    this.ring,
    this.insetRing,
  });

  final Color fill;
  final Color content;

  /// Zero-blur shadows outside the box: the primary's aberration, the
  /// secondary's hover outline, the danger button's outer ring.
  final List<BoxShadow> shadows;

  /// Zero-blur shadows that show only beyond the box's edge: the secondary's
  /// hover outline. Unlike [shadows] they never show through a fill that is
  /// still fading in, which would tint the whole button.
  final List<BoxShadow> outline;

  /// A 1px ring inside the box. Null where the type draws none.
  final Color? ring;

  /// A 2px ring painted over the edge of the box without moving the content:
  /// the danger button's pressed state.
  final Color? insetRing;

  /// The state's look for [type], read off the F1 card. The link has no box, so
  /// it only answers for its text colour through [linkContent].
  static GlitchButtonLook of(
    GlitchButtonType type,
    GlitchButtonState state, {
    required GlitchColors colors,
    required GlitchEffects effects,
    bool tonal = false,
    bool inWindowHeader = false,
    bool picked = false,
  }) => switch (type) {
    GlitchButtonType.primary => _primary(state, colors, effects),
    GlitchButtonType.secondary || GlitchButtonType.secondaryIcon =>
      picked && state != GlitchButtonState.disabled
          ? _picked(colors)
          : _secondary(state, colors, effects),
    GlitchButtonType.danger => _danger(state, colors, effects),
    GlitchButtonType.iconButton =>
      inWindowHeader
          ? _windowHeaderIconButton(state, colors)
          : tonal
          ? _tonalIconButton(state, colors)
          : _iconButton(state, colors),
    GlitchButtonType.link =>
      throw ArgumentError.value(type, 'type', 'a link has no box to paint'),
  };

  static Color linkContent(GlitchButtonState state, GlitchColors colors) =>
      switch (state) {
        GlitchButtonState.hover => colors.fg,
        GlitchButtonState.pressed => colors.mutedFg,
        _ => colors.accentBlueFg,
      };

  static GlitchButtonLook _primary(
    GlitchButtonState state,
    GlitchColors colors,
    GlitchEffects effects,
  ) {
    final contentColor =
        state == GlitchButtonState.disabled ? colors.mutedFg : colors.fg;

    return switch (state) {
      GlitchButtonState.hover => GlitchButtonLook(
        fill: colors.surface2,
        shadows: effects.buttonPrimaryHovered,
        content: contentColor,
      ),
      GlitchButtonState.pressed ||
      GlitchButtonState.loading ||
      GlitchButtonState.disabled => GlitchButtonLook(
        fill: colors.bg,
        shadows: effects.buttonPrimaryPressed,
        content: contentColor,
      ),
      GlitchButtonState.calm ||
      GlitchButtonState.focus ||
      GlitchButtonState.copied => GlitchButtonLook(
        fill: colors.bg,
        shadows: effects.buttonPrimary,
        content: contentColor,
      ),
    };
  }

  static GlitchButtonLook _secondary(
    GlitchButtonState state,
    GlitchColors colors,
    GlitchEffects effects,
  ) => switch (state) {
    GlitchButtonState.hover => GlitchButtonLook(
      fill: colors.surface,
      outline: effects.buttonSecondaryHovered,
      content: colors.fg,
    ),
    GlitchButtonState.pressed => GlitchButtonLook(
      fill: colors.surface2,
      ring: colors.border,
      content: colors.mutedFg,
    ),
    GlitchButtonState.disabled => GlitchButtonLook(
      fill: colors.bg.withAlpha(0),
      ring: colors.border,
      content: colors.mutedFg,
    ),
    GlitchButtonState.calm ||
    GlitchButtonState.focus ||
    GlitchButtonState.loading ||
    GlitchButtonState.copied => GlitchButtonLook(
      fill: colors.bg.withAlpha(0),
      ring: colors.border,
      content: colors.fg,
    ),
  };

  /// A secondary that is the chosen one of a set: the picked green inside the
  /// same box, so nothing stands outside it and the pointer changes nothing.
  static GlitchButtonLook _picked(GlitchColors colors) {
    final picked = GlitchPicked(colors);

    return GlitchButtonLook(
      fill: picked.fill,
      ring: picked.ring,
      content: picked.text,
    );
  }

  static GlitchButtonLook _danger(
    GlitchButtonState state,
    GlitchColors colors,
    GlitchEffects effects,
  ) {
    BoxShadow outerRing(Color color) =>
        BoxShadow(color: color, spreadRadius: effects.scale);

    return switch (state) {
      GlitchButtonState.hover => GlitchButtonLook(
        fill: colors.danger,
        shadows: [outerRing(colors.danger)],
        content: colors.onDanger,
      ),
      GlitchButtonState.pressed => GlitchButtonLook(
        fill: colors.danger,
        insetRing: colors.bg,
        content: colors.onDanger,
      ),
      GlitchButtonState.disabled => GlitchButtonLook(
        fill: colors.surface,
        shadows: [outerRing(colors.accentPink)],
        content: colors.mutedFg,
      ),
      GlitchButtonState.calm ||
      GlitchButtonState.focus ||
      GlitchButtonState.loading ||
      GlitchButtonState.copied => GlitchButtonLook(
        fill: colors.surface,
        shadows: [outerRing(colors.accentPink)],
        content: colors.accentPinkFg,
      ),
    };
  }

  static GlitchButtonLook _iconButton(
    GlitchButtonState state,
    GlitchColors colors,
  ) => switch (state) {
    GlitchButtonState.hover => GlitchButtonLook(
      fill: colors.surface2,
      content: colors.fg,
    ),
    GlitchButtonState.pressed => GlitchButtonLook(
      fill: colors.surface3,
      content: colors.fg,
    ),
    GlitchButtonState.calm ||
    GlitchButtonState.focus ||
    GlitchButtonState.loading ||
    GlitchButtonState.disabled ||
    GlitchButtonState.copied => GlitchButtonLook(
      fill: colors.surface2.withAlpha(0),
      content: colors.fg,
    ),
  };

  static GlitchButtonLook _windowHeaderIconButton(
    GlitchButtonState state,
    GlitchColors colors,
  ) => switch (state) {
    GlitchButtonState.hover => GlitchButtonLook(
      fill: colors.surface3,
      content: colors.fg,
    ),
    GlitchButtonState.pressed => GlitchButtonLook(
      fill: colors.border,
      content: colors.fg,
    ),
    GlitchButtonState.calm ||
    GlitchButtonState.focus ||
    GlitchButtonState.loading ||
    GlitchButtonState.disabled ||
    GlitchButtonState.copied => GlitchButtonLook(
      fill: colors.surface3.withAlpha(0),
      content: colors.strongMuted,
    ),
  };

  static GlitchButtonLook _tonalIconButton(
    GlitchButtonState state,
    GlitchColors colors,
  ) => switch (state) {
    GlitchButtonState.hover => GlitchButtonLook(
      fill: colors.surface3,
      content: colors.fg,
    ),
    GlitchButtonState.pressed => GlitchButtonLook(
      fill: colors.border,
      content: colors.fg,
    ),
    GlitchButtonState.calm ||
    GlitchButtonState.focus ||
    GlitchButtonState.loading ||
    GlitchButtonState.disabled ||
    GlitchButtonState
        .copied => GlitchButtonLook(fill: colors.surface2, content: colors.fg),
  };
}
