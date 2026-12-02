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

      test('${variant.name} keeps secondary text readable where it sits', () {
        final c = GlitchColors.of(variant);
        for (final surface in [
          c.bg,
          c.surface,
          c.surface2,
          c.surface3,
          c.accentBgBlue,
          c.accentBgGreen,
          c.accentBgYellow,
          c.accentBgPink,
        ]) {
          expect(
            _contrast(c.mutedFg, surface),
            greaterThanOrEqualTo(4.5),
            reason: 'mutedFg on $surface fails WCAG AA in ${variant.name}',
          );
        }
      });

      test('${variant.name} keeps warning words readable where they sit', () {
        final c = GlitchColors.of(variant);
        final surfaces = {
          'bg': c.bg,
          'surface': c.surface,
          'surface2': c.surface2,
          'surface3': c.surface3,
          'accentBgYellow': c.accentBgYellow,
        };
        for (final MapEntry(key: name, value: surface) in surfaces.entries) {
          expect(
            _contrast(c.warningFg, surface),
            greaterThanOrEqualTo(4.5),
            reason: 'warningFg on $name fails WCAG AA in ${variant.name}',
          );
        }
      });

      test('${variant.name} keeps accent text readable where it sits', () {
        final c = GlitchColors.of(variant);
        final surfaces = [c.bg, c.surface, c.surface2, c.surface3];
        final shades = {
          'accentBlueFg': (c.accentBlueFg, c.accentBgBlue),
          'accentGreenFg': (c.accentGreenFg, c.accentBgGreen),
          'accentPinkFg': (c.accentPinkFg, c.accentBgPink),
          'warningFg': (c.warningFg, c.accentBgYellow),
          'dangerFg': (c.dangerFg, c.accentBgPink),
        };
        for (final MapEntry(key: name, value: (shade, ownFill))
            in shades.entries) {
          for (final surface in [...surfaces, ownFill]) {
            expect(
              _contrast(shade, surface),
              greaterThanOrEqualTo(4.5),
              reason: '$name on $surface fails WCAG AA in ${variant.name}',
            );
          }
        }
      });

      test('${variant.name} keeps the warning mark visible where it sits', () {
        final c = GlitchColors.of(variant);
        for (final surface in [
          c.bg,
          c.surface,
          c.surface2,
          c.surface3,
          c.accentBgYellow,
        ]) {
          expect(
            _contrast(c.warningMark, surface),
            greaterThanOrEqualTo(3),
            reason: 'warningMark on $surface fails 3:1 in ${variant.name}',
          );
        }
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

  test(
    'the Connect thumbnail dog is divider in dark and brand blue in light',
    () {
      for (final variant in ThemeVariant.values) {
        final c = GlitchColors.of(variant);
        expect(
          c.mascotThumbnailDog,
          variant.isDark ? c.divider : GlitchColors.brandBlue,
          reason: variant.name,
        );
      }
    },
  );

  test('text on danger and the QR sheet derive from fg and bg per theme', () {
    for (final variant in ThemeVariant.values) {
      final c = GlitchColors.of(variant);
      final dark = variant.isDark;
      expect(c.onDanger, dark ? c.fg : c.bg, reason: variant.name);
      expect(c.qrPaper, dark ? c.fg : c.bg, reason: variant.name);
      expect(c.qrInk, dark ? c.bg : c.fg, reason: variant.name);
      expect(
        _contrast(c.qrInk, c.qrPaper),
        greaterThanOrEqualTo(4.5),
        reason: variant.name,
      );
    }
  });

  test('interface scale multiplies metrics and type together', () {
    final base = GlitchTokens.of(ThemeVariant.dark);
    final scaled = GlitchTokens.of(ThemeVariant.dark, scale: 1.5);

    expect(base.metrics.spacingMd, 16);
    expect(base.metrics.spacing2xl, 48);
    expect(scaled.metrics.spacingMd, 24);
    expect(base.typography.title.fontSize, 16);
    expect(scaled.typography.title.fontSize, 24);
  });

  test('every code role draws without contextual alternates, which '
      'gap a `>` that a `:` or `]` follows', () {
    const typography = GlitchTypography();
    final roles = [
      typography.code,
      typography.codeS,
      typography.codeL,
      typography.connectLabel,
    ];

    for (final role in roles) {
      expect(role.fontFamily, 'JetBrains Mono');
      expect(role.fontFeatures, contains(const FontFeature.disable('calt')));
    }
  });

  test('the connect label is JetBrains Mono 500 at 24, tracked -2 %', () {
    final label = const GlitchTypography(scale: 2).connectLabel;

    expect(label.fontFamily, 'JetBrains Mono');
    expect(label.fontWeight, FontWeight.w500);
    expect(label.fontSize, 48);
    expect(label.height, 1);
    expect(label.letterSpacing, closeTo(48 * -0.02, 1e-9));
  });

  group('the role scale', () {
    const tektur = 'Tektur';
    const fira = 'Fira Sans';
    const mono = 'JetBrains Mono';

    // role, family, weight, size, line height in px, tracking as a fraction
    // of the size.
    final roles = <
      (
        String,
        TextStyle Function(GlitchTypography),
        String,
        int,
        double,
        double,
        double,
      )
    >[
      ('display', (t) => t.display, tektur, 500, 20, 28, 0),
      ('headline', (t) => t.headline, tektur, 400, 20, 28, 0),
      ('title', (t) => t.title, tektur, 400, 16, 24, 0),
      ('label', (t) => t.label, tektur, 500, 14, 20, 0),
      ('rowTitle', (t) => t.rowTitle, fira, 500, 14, 20, 0),
      ('labelS', (t) => t.labelS, tektur, 500, 12, 16, 0),
      ('overline', (t) => t.overline, tektur, 500, 12, 16, 0.08),
      ('body', (t) => t.body, fira, 400, 14, 20, 0),
      ('bodyS', (t) => t.bodyS, fira, 400, 12, 16, 0),
      ('code', (t) => t.code, mono, 400, 14, 20, 0.03),
      ('codeS', (t) => t.codeS, mono, 400, 12, 16, 0),
      ('codeL', (t) => t.codeL, mono, 500, 20, 28, 0),
      ('micro', (t) => t.micro, fira, 500, 10, 12, 0),
    ];

    for (final (name, role, family, weight, size, line, tracking) in roles) {
      test('$name is $family $weight at $size/$line', () {
        for (final scale in [1.0, 1.5]) {
          final style = role(GlitchTypography(scale: scale));

          expect(style.fontFamily, family);
          expect(style.fontWeight, FontWeight.values[weight ~/ 100 - 1]);
          expect(style.fontSize, size * scale);
          expect(style.height! * style.fontSize!, closeTo(line * scale, 1e-9));
          expect(style.leadingDistribution, TextLeadingDistribution.even);
          expect(
            style.letterSpacing,
            closeTo(size * scale * tracking, 1e-9),
            reason: 'an omitted letterSpacing is filled from Material 3',
          );
        }
      });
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

  test('the syntax colours resolve in every variant, readable on bg', () {
    for (final variant in ThemeVariant.values) {
      final c = GlitchColors.of(variant);
      for (final kind in [
        c.syntaxSection,
        c.syntaxKey,
        c.syntaxPunctuation,
        c.syntaxString,
        c.syntaxNumber,
        c.syntaxComment,
      ]) {
        expect(
          _contrast(kind, c.bg),
          greaterThanOrEqualTo(4.5),
          reason: 'a syntax colour fails AA on bg in ${variant.name}',
        );
      }
    }
  });

  test('the per-platform metrics follow the pages in both densities', () {
    const touch = GlitchMetrics();
    const desktop = GlitchMetrics(density: GlitchDensity.desktop);

    expect(
      [
        touch.control,
        touch.controlCompact,
        touch.controlPad,
        touch.controlPadCompact,
        touch.iconButton,
        touch.iconButtonDense,
        touch.iconButtonTonal,
        touch.iconButtonHit,
        touch.segment,
        touch.search,
        touch.searchCompact,
        touch.windowHeader,
        touch.rail,
        touch.railItem,
        touch.tabStrip,
        touch.tab,
        touch.roundCard,
      ],
      [40, 32, 16, 12, 32, 24, 32, 48, 32, 40, 32, 40, 56, 40, 40, 32, 12],
    );
    expect(
      [
        desktop.control,
        desktop.controlCompact,
        desktop.controlPad,
        desktop.controlPadCompact,
        desktop.iconButton,
        desktop.iconButtonDense,
        desktop.iconButtonTonal,
        desktop.iconButtonHit,
        desktop.segment,
        desktop.search,
        desktop.searchCompact,
        desktop.windowHeader,
        desktop.rail,
        desktop.railItem,
        desktop.tabStrip,
        desktop.tab,
        desktop.roundCard,
      ],
      [32, 24, 12, 8, 28, 24, 32, 28, 28, 32, 32, 40, 56, 40, 40, 32, 8],
    );
    expect(const GlitchMetrics(scale: 2).control, 80);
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
