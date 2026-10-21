// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import 'glitch_colors.dart';
import 'glitch_tokens.dart';
import 'glitch_typography.dart';
import 'theme_variant.dart';

ThemeData glitchTheme(ThemeVariant variant, {double scale = 1}) {
  final tokens = GlitchTokens.of(variant, scale: scale);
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
      textStyle: type.tooltip.copyWith(color: colors.fg),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: GlitchColors.brandBlue,
      brightness: variant.isDark ? Brightness.dark : Brightness.light,
      surface: colors.surface,
      onSurface: colors.fg,
      error: colors.danger,
    ),
    textTheme: TextTheme(
      displayLarge: type.header1,
      headlineMedium: type.header2,
      headlineSmall: type.header3,
      titleLarge: type.header4,
      titleMedium: type.header5,
      titleSmall: type.header6,
      bodyLarge: type.plainLarge,
      bodyMedium: type.plain,
      bodySmall: type.plainSmall,
      labelSmall: type.plainXs,
    ).apply(bodyColor: colors.fg, displayColor: colors.fg),
    extensions: [tokens],
  );
}
