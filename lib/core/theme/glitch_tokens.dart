// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import 'glitch_colors.dart';
import '../ui/app_icons.dart';
import 'glitch_effects.dart';
import 'glitch_metrics.dart';
import 'glitch_typography.dart';
import 'theme_variant.dart';

class GlitchTokens extends ThemeExtension<GlitchTokens> {
  const GlitchTokens({
    required this.variant,
    required this.colors,
    required this.metrics,
    required this.typography,
    required this.effects,
    required this.icons,
  });

  factory GlitchTokens.of(
    ThemeVariant variant, {
    double scale = 1,
    GlitchDensity density = GlitchDensity.touch,
  }) {
    final colors = GlitchColors.of(variant);
    return GlitchTokens(
      variant: variant,
      colors: colors,
      metrics: GlitchMetrics(scale: scale, density: density),
      typography: GlitchTypography(scale: scale),
      effects: GlitchEffects(colors: colors, scale: scale),
      icons: const AppIcons(),
    );
  }

  final ThemeVariant variant;
  final GlitchColors colors;
  final GlitchMetrics metrics;
  final GlitchTypography typography;
  final GlitchEffects effects;
  final AppIcons icons;

  @override
  GlitchTokens copyWith({
    ThemeVariant? variant,
    GlitchColors? colors,
    GlitchMetrics? metrics,
    GlitchTypography? typography,
    GlitchEffects? effects,
    AppIcons? icons,
  }) => GlitchTokens(
    variant: variant ?? this.variant,
    colors: colors ?? this.colors,
    metrics: metrics ?? this.metrics,
    typography: typography ?? this.typography,
    effects: effects ?? this.effects,
    icons: icons ?? this.icons,
  );

  @override
  GlitchTokens lerp(GlitchTokens? other, double t) {
    if (other == null) return this;
    return GlitchTokens(
      variant: t < 0.5 ? variant : other.variant,
      colors: colors.lerpTo(other.colors, t),
      metrics: metrics.lerpTo(other.metrics, t),
      typography: typography.lerpTo(other.typography, t),
      effects: effects.lerpTo(other.effects, t),
      icons: t < 0.5 ? icons : other.icons,
    );
  }
}

extension GlitchTokensContext on BuildContext {
  GlitchTokens get tokens => Theme.of(this).extension<GlitchTokens>()!;
}
