// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import 'glitch_colors.dart';
import 'glitch_metrics.dart';
import 'glitch_tokens.dart';
import 'glitch_typography.dart';
import 'theme_variant.dart';

ThemeData glitchTheme(
  ThemeVariant variant, {
  double scale = 1,
  GlitchDensity density = GlitchDensity.touch,
}) {
  final tokens = GlitchTokens.of(variant, scale: scale, density: density);
  final colors = tokens.colors;
  final type = GlitchTypography(scale: scale);

  return ThemeData(
    useMaterial3: true,
    brightness: variant.isDark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: colors.bg,
    canvasColor: colors.surface,
    dividerColor: colors.divider,
    iconTheme: IconThemeData(color: colors.fg),
    tooltipTheme: TooltipThemeData(
      constraints: const BoxConstraints(),
      padding: EdgeInsets.all(tokens.metrics.spacing2xs),
      decoration: BoxDecoration(
        color: colors.surface2,
        border: Border.all(color: colors.border, width: tokens.metrics.scale),
        borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
      ),
      textStyle: type.bodyS.copyWith(color: colors.fg),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: GlitchColors.brandBlue,
      brightness: variant.isDark ? Brightness.dark : Brightness.light,
      surface: colors.surface,
      onSurface: colors.fg,
      error: colors.danger,
    ),
    textTheme: TextTheme(
      displayLarge: type.display,
      headlineMedium: type.headline,
      headlineSmall: type.headline,
      titleLarge: type.title,
      titleMedium: type.title,
      titleSmall: type.label,
      bodyLarge: type.body,
      bodyMedium: type.body,
      bodySmall: type.bodyS,
      labelSmall: type.bodyS,
    ).apply(bodyColor: colors.fg, displayColor: colors.fg),
    extensions: [tokens],
  );
}
