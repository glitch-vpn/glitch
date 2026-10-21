// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_metrics.dart';
import 'package:glitch_vpn/core/theme/glitch_theme.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/glitch_typography.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';

double _channel(double value) =>
    value <= 0.03928
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color color) =>
    0.2126 * _channel(color.r) +
    0.7152 * _channel(color.g) +
    0.0722 * _channel(color.b);

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('every variant', () {
    for (final variant in ThemeVariant.values) {
      test('${variant.name} keeps body text readable', () {
        final c = GlitchColors.of(variant);
        expect(
          _contrast(c.fg, c.bg),
          greaterThanOrEqualTo(4.5),
          reason: 'fg on bg fails WCAG AA in ${variant.name}',
        );
        expect(
          _contrast(c.fg, c.surface),
          greaterThanOrEqualTo(4.5),
          reason: 'fg on surface fails WCAG AA in ${variant.name}',
        );
      });

      test('${variant.name} keeps secondary text readable', () {
        final c = GlitchColors.of(variant);
        expect(
          _contrast(c.mutedFg, c.surface),
          greaterThanOrEqualTo(3),
          reason: 'muted text on surface is too faint in ${variant.name}',
        );
      });

      test('${variant.name} separates its surface layers', () {
        final c = GlitchColors.of(variant);
        expect({c.bg, c.surface, c.surface2, c.surface3}, hasLength(4));
      });
    }
  });

  test('brand colours are identical in every variant', () {
    for (final variant in ThemeVariant.values) {
      final tokens = GlitchTokens.of(variant);
      expect(tokens.colors, isNotNull);
    }
    expect(GlitchColors.brandBlue, const Color(0xFF27C8F7));
    expect(GlitchColors.brandPink, const Color(0xFFF941A4));
    expect(GlitchColors.brandGreen, const Color(0xFF54FB43));
    expect(GlitchColors.brandGold, const Color(0xFFFFC43D));
  });

  test('each theme swatch is that theme\'s own colour', () {
    expect(GlitchColors.themeSwatchDark, const Color(0xFF2D2D2D));
    expect(GlitchColors.themeSwatchLight, const Color(0xFFDEDEDE));
    expect(GlitchColors.themeSwatchRose, const Color(0xFFE3D3D2));
    expect(GlitchColors.themeSwatchCyan, const Color(0xFFCDDADE));
  });

  test('light variants move their accents off the brand colours', () {
    // The two coincide in dark, which is exactly why a colour chosen while
    // working only in dark silently uses the wrong token.
    for (final variant in ThemeVariant.values.where((v) => !v.isDark)) {
      final c = GlitchColors.of(variant);
      expect(c.accentBlue, isNot(GlitchColors.brandBlue), reason: variant.name);
      expect(
        c.accentGreen,
        isNot(GlitchColors.brandGreen),
        reason: variant.name,
      );
      expect(c.accentPink, isNot(GlitchColors.brandPink), reason: variant.name);
    }

    final dark = GlitchColors.of(ThemeVariant.dark);
    expect(dark.accentBlue, GlitchColors.brandBlue);
  });

  test('interface scale multiplies metrics and type together', () {
    final base = GlitchTokens.of(ThemeVariant.dark);
    final scaled = GlitchTokens.of(ThemeVariant.dark, scale: 1.5);

    expect(base.metrics.spacingMd, 16);
    expect(base.metrics.spacing2xl, 48);
    expect(scaled.metrics.spacingMd, 24);
    expect(base.typography.header5.fontSize, 16);
    expect(scaled.typography.header5.fontSize, 24);
  });

  test('the connect label is JetBrains Mono 500 at 24, tracked -2 %', () {
    final label = const GlitchTypography(scale: 2).connectLabel;

    expect(label.fontFamily, 'JetBrains Mono');
    expect(label.fontWeight, FontWeight.w500);
    expect(label.fontSize, 48);
    expect(label.height, 1);
    expect(label.letterSpacing, closeTo(48 * -0.02, 1e-9));
  });

  test('code styles keep their per-size tracking', () {
    final t = GlitchTokens.of(ThemeVariant.dark).typography;

    expect(t.codeBig.letterSpacing, closeTo(20 * 0.07, 0.001));
    expect(t.codeMedium.letterSpacing, closeTo(16 * 0.03, 0.001));
    expect(t.codeSmall.letterSpacing, closeTo(14 * 0.03, 0.001));
    expect(t.plainSmall.letterSpacing, closeTo(14 * 0.03, 0.001));
    expect(t.plainXs.letterSpacing, closeTo(12 * 0.02, 0.001));
    expect(t.linkMedium.letterSpacing, 0);
  });

  test('the small ramp entries resolve in every variant', () {
    for (final variant in ThemeVariant.values) {
      final tokens = GlitchTokens.of(variant);
      final t = tokens.typography;

      expect(t.headerXs.fontSize, 12, reason: variant.name);
      expect(t.headerXs.height, closeTo(1.15, 0.001), reason: variant.name);
      expect(t.tooltipXs.fontSize, 10, reason: variant.name);
      expect(t.tooltipXs.height, 1, reason: variant.name);
    }
  });

  test('the mascot and thin aberrations stay on the brand colours', () {
    final effects = GlitchTokens.of(ThemeVariant.dark).effects;

    for (final shadows in [effects.thin, effects.mascot]) {
      expect(shadows, hasLength(3));
      expect(shadows.every((s) => s.blurRadius == 0), isTrue);
      expect(shadows.map((s) => s.color).toSet(), {
        GlitchColors.brandPink,
        GlitchColors.brandBlue,
        GlitchColors.brandGreen,
      });
    }
  });

  test(
    'the button aberration follows the accent palette, not the brand one',
    () {
      for (final variant in ThemeVariant.values) {
        final tokens = GlitchTokens.of(variant);
        final colors = tokens.colors;

        for (final shadows in [
          tokens.effects.buttonPrimary,
          tokens.effects.buttonPrimaryHovered,
          tokens.effects.buttonPrimaryPressed,
        ]) {
          expect(shadows, hasLength(3));
          expect(shadows.every((s) => s.blurRadius == 0), isTrue);
          expect(
            shadows.map((s) => s.color).toSet(),
            {colors.accentPink, colors.accentBlue, colors.accentGreen},
            reason:
                '${variant.name} must keep the button legible on its own bg',
          );
        }
      }
    },
  );

  test('a scrim darkens in every variant, as the pages draw it', () {
    for (final variant in ThemeVariant.values) {
      final overlay = GlitchColors.of(variant).overlay;

      expect(overlay.r, closeTo(8 / 255, 0.001), reason: variant.name);
      expect(overlay.g, closeTo(8 / 255, 0.001), reason: variant.name);
      expect(overlay.b, closeTo(8 / 255, 0.001), reason: variant.name);
      expect(
        overlay.a,
        closeTo(variant.isDark ? 0.5 : 0.35, 0.005),
        reason: variant.name,
      );
    }
  });

  test('the navigation pill and the toast shadow from the inverse overlay', () {
    for (final variant in ThemeVariant.values) {
      final tokens = GlitchTokens.of(variant);
      final effects = tokens.effects;

      expect(effects.navigationPill.color, tokens.colors.overlayInverse);
      expect(effects.navigationPill.offset, const Offset(0, 10));
      expect(effects.navigationPill.blurRadius, 14);
      expect(effects.toast.color, tokens.colors.overlayInverse);
      expect(effects.toast.offset, const Offset(0, 8));
      expect(effects.toast.blurRadius, 20);
    }
  });

  test('radius follows the element classes of the design', () {
    const metrics = GlitchMetrics();

    expect(metrics.roundXs, 4);
    expect(metrics.roundControl, 8);
    expect(metrics.roundCard, 12);
    expect(metrics.roundDialog, 16);
    expect(metrics.roundSheet, 24);
    expect(metrics.roundPill, greaterThanOrEqualTo(56));
    expect(const GlitchMetrics(scale: 2).roundCard, 24);
  });

  test('a tooltip hugs its label in every variant', () {
    for (final variant in ThemeVariant.values) {
      final tooltip = glitchTheme(variant).tooltipTheme;
      final colors = GlitchColors.of(variant);
      final decoration = tooltip.decoration! as BoxDecoration;

      expect(tooltip.constraints, const BoxConstraints());
      expect(decoration.color, colors.surface2);
      expect(tooltip.textStyle!.color, colors.fg);
    }
  });
}
