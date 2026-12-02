// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/painting.dart';

import 'theme_variant.dart';

/// `brand*` are identical in every variant — they belong to the logo, the
/// aberration effects and the mascot. `accent*` adapt so they stay legible on
/// the current surface. The two coincide in [ThemeVariant.dark], so a colour
/// picked while working only in dark will look wrong in every light variant.
class GlitchColors {
  const GlitchColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.fg,
    required this.strongMuted,
    required this.mutedFg,
    required this.border,
    required this.divider,
    required this.accentBlue,
    required this.accentGreen,
    required this.accentPink,
    required this.accentYellow,
    required this.warningFg,
    required this.warningMark,
    required this.accentBlueFg,
    required this.accentGreenFg,
    required this.accentPinkFg,
    required this.accentBgBlue,
    required this.accentBgGreen,
    required this.accentBgPink,
    required this.accentBgYellow,
    required this.danger,
    required this.dangerFg,
    required this.onDanger,
    required this.qrPaper,
    required this.qrInk,
    required this.mascotActive,
    required this.mascotInactive,
    required this.mascotThumbnailDog,
    required this.overlay,
    required this.overlayInverse,
    required this.syntaxSection,
    required this.syntaxKey,
    required this.syntaxPunctuation,
    required this.syntaxString,
    required this.syntaxNumber,
    required this.syntaxComment,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color fg;
  final Color strongMuted;
  final Color mutedFg;

  /// The design's `--focus`, declared `var(--strong-muted)` in every theme, so
  /// it is `strongMuted` itself and not a second field that could drift.
  Color get focus => strongMuted;
  final Color border;
  final Color divider;
  final Color accentBlue;
  final Color accentGreen;
  final Color accentPink;
  final Color accentYellow;

  /// Warning words, in the shade `docs/code-style.md` §2.7 describes; 4.5:1 on
  /// every surface they sit on in each theme.
  final Color warningFg;

  /// A warning's ring and lone glyph (§2.7); 3:1 on every surface it sits on.
  final Color warningMark;

  /// Text, lone-glyph and ring shades of the blue, green and pink accents
  /// (`docs/code-style.md` §2.7); 4.5:1 on every surface and accent fill they
  /// sit on in each theme.
  final Color accentBlueFg;
  final Color accentGreenFg;
  final Color accentPinkFg;

  final Color accentBgBlue;
  final Color accentBgGreen;
  final Color accentBgPink;
  final Color accentBgYellow;
  final Color danger;

  /// Danger text and lone glyphs (`docs/code-style.md` §2.7); 4.5:1 on every
  /// surface and accent fill they sit on in each theme.
  final Color dangerFg;
  final Color onDanger;
  final Color qrPaper;
  final Color qrInk;
  final Color mascotActive;
  final Color mascotInactive;

  /// The dog in the Connect button's thumbnail (K43): a pixel-wide stripe of
  /// the dog vanishes at 40, so dark takes the grey `divider` and the light
  /// themes `brandBlue`. Dark repeats `divider`'s value, which a const theme
  /// cannot name.
  final Color mascotThumbnailDog;
  final Color overlay;
  final Color overlayInverse;

  /// The config editor's kinds (F2). Dark takes the accents; the light themes
  /// take darker shades of the same hues, since no light accent reaches 4.5:1
  /// on `bg`.
  final Color syntaxSection;
  final Color syntaxKey;
  final Color syntaxPunctuation;
  final Color syntaxString;
  final Color syntaxNumber;
  final Color syntaxComment;

  static const brandBlue = Color(0xFF27C8F7);
  static const brandPink = Color(0xFFF941A4);
  static const brandGreen = Color(0xFF54FB43);
  static const brandGold = Color(0xFFFFC43D);

  /// Each theme's own swatch, the same in every theme: a control that offers a
  /// theme shows that theme, not a token of the one in use.
  static const themeSwatchDark = Color(0xFF2D2D2D);
  static const themeSwatchLight = Color(0xFFDEDEDE);
  static const themeSwatchRose = Color(0xFFE3D3D2);
  static const themeSwatchCyan = Color(0xFFCDDADE);

  static const _dark = GlitchColors(
    bg: Color(0xFF000000),
    surface: Color(0xFF1C1C1C),
    surface2: Color(0xFF212121),
    surface3: Color(0xFF2D2D2D),
    fg: Color(0xFFFEFEF1),
    strongMuted: Color(0xFFD5D5C9),
    mutedFg: Color(0xFFB4B2AB),
    border: Color(0xFF3A3A3A),
    divider: Color(0xFF818181),
    accentBlue: Color(0xFF27C8F7),
    accentGreen: Color(0xFF54FB43),
    accentPink: Color(0xFFF941A4),
    accentYellow: Color(0xFFFFC43D),
    warningFg: Color(0xFFFFC43D),
    warningMark: Color(0xFFFFC43D),
    accentBlueFg: Color(0xFF27C8F7),
    accentGreenFg: Color(0xFF54FB43),
    accentPinkFg: Color(0xFFFA5BB0),
    accentBgBlue: Color(0xFF2C3035),
    accentBgGreen: Color(0xFF2E352C),
    accentBgPink: Color(0xFF352C34),
    accentBgYellow: Color(0xFF32322D),
    danger: Color(0xFFD12E6F),
    dangerFg: Color(0xFFFF5699),
    onDanger: Color(0xFFFEFEF1),
    qrPaper: Color(0xFFFEFEF1),
    qrInk: Color(0xFF000000),
    mascotActive: Color(0xFFFEFEF1),
    mascotInactive: Color(0xFF2D2D2D),
    mascotThumbnailDog: Color(0xFF818181),
    overlay: Color(0x80080808),
    overlayInverse: Color(0x403C3C3C),
    syntaxSection: Color(0xFF27C8F7),
    syntaxKey: Color(0xFFFEFEF1),
    syntaxPunctuation: Color(0xFFB4B2AB),
    syntaxString: Color(0xFF54FB43),
    syntaxNumber: Color(0xFFFFC43D),
    syntaxComment: Color(0xFFB4B2AB),
  );

  static const _lightNeutral = GlitchColors(
    bg: Color(0xFFFFFFFF),
    surface: Color(0xFFF7F7F7),
    surface2: Color(0xFFECECEC),
    surface3: Color(0xFFDEDEDE),
    fg: Color(0xFF1C1C1C),
    strongMuted: Color(0xFF3D3D3D),
    mutedFg: Color(0xFF616161),
    border: Color(0xFFCFCFCF),
    divider: Color(0xFF9A9A9A),
    accentBlue: Color(0xFF1F9CEA),
    accentGreen: Color(0xFF36B366),
    accentPink: Color(0xFFC81E6F),
    accentYellow: Color(0xFFEDB935),
    warningFg: Color(0xFF77580B),
    warningMark: Color(0xFF97700D),
    accentBlueFg: Color(0xFF0E6093),
    accentGreenFg: Color(0xFF20693C),
    accentPinkFg: Color(0xFFB60354),
    accentBgBlue: Color(0xFFD1F3FF),
    accentBgGreen: Color(0xFFDBF5DB),
    accentBgPink: Color(0xFFFFE1E9),
    accentBgYellow: Color(0xFFF8F3E8),
    danger: Color(0xFFB81E5A),
    dangerFg: Color(0xFFB81E5A),
    onDanger: Color(0xFFFFFFFF),
    qrPaper: Color(0xFFFFFFFF),
    qrInk: Color(0xFF1C1C1C),
    mascotActive: Color(0xFFF7F7F7),
    mascotInactive: Color(0xFFCFCFCF),
    mascotThumbnailDog: brandBlue,
    overlay: Color(0x59080808),
    overlayInverse: Color(0x59080808),
    syntaxSection: Color(0xFF0069A5),
    syntaxKey: Color(0xFF1C1C1C),
    syntaxPunctuation: Color(0xFF616161),
    syntaxString: Color(0xFF167930),
    syntaxNumber: Color(0xFF965A00),
    syntaxComment: Color(0xFF616161),
  );

  static const _lightRose = GlitchColors(
    bg: Color(0xFFFFFAFA),
    surface: Color(0xFFFAF1F1),
    surface2: Color(0xFFF0E4E3),
    surface3: Color(0xFFE3D3D2),
    fg: Color(0xFF1C1212),
    strongMuted: Color(0xFF433535),
    mutedFg: Color(0xFF685857),
    border: Color(0xFFD2BFBE),
    divider: Color(0xFF9C8686),
    accentBlue: Color(0xFF1F9CEA),
    accentGreen: Color(0xFF36B366),
    accentPink: Color(0xFFCF0360),
    accentYellow: Color(0xFFEDB935),
    warningFg: Color(0xFF77580B),
    warningMark: Color(0xFF97700D),
    accentBlueFg: Color(0xFF0E6093),
    accentGreenFg: Color(0xFF20693C),
    accentPinkFg: Color(0xFFB60354),
    accentBgBlue: Color(0xFFD1F3FF),
    accentBgGreen: Color(0xFFDBF5DB),
    accentBgPink: Color(0xFFFFE1E9),
    accentBgYellow: Color(0xFFF8F3E8),
    danger: Color(0xFFBD0052),
    dangerFg: Color(0xFFB80050),
    onDanger: Color(0xFFFFFAFA),
    qrPaper: Color(0xFFFFFAFA),
    qrInk: Color(0xFF1C1212),
    mascotActive: Color(0xFFFAF1F1),
    mascotInactive: Color(0xFFD2BFBE),
    mascotThumbnailDog: brandBlue,
    overlay: Color(0x59080808),
    overlayInverse: Color(0x59080808),
    syntaxSection: Color(0xFF0069A5),
    syntaxKey: Color(0xFF1C1212),
    syntaxPunctuation: Color(0xFF685857),
    syntaxString: Color(0xFF167930),
    syntaxNumber: Color(0xFF965A00),
    syntaxComment: Color(0xFF685857),
  );

  static const _lightCyan = GlitchColors(
    bg: Color(0xFFF9FCFE),
    surface: Color(0xFFEEF4F6),
    surface2: Color(0xFFDFE8EB),
    surface3: Color(0xFFCDDADE),
    fg: Color(0xFF0B171B),
    strongMuted: Color(0xFF2E3C40),
    mutedFg: Color(0xFF4F5F65),
    border: Color(0xFFB7C7CC),
    divider: Color(0xFF7C8E94),
    accentBlue: Color(0xFF1F9CEA),
    accentGreen: Color(0xFF36B366),
    accentPink: Color(0xFFCF0360),
    accentYellow: Color(0xFFC98300),
    warningFg: Color(0xFF825400),
    warningMark: Color(0xFF97700D),
    accentBlueFg: Color(0xFF0E6093),
    accentGreenFg: Color(0xFF20693C),
    accentPinkFg: Color(0xFFB60354),
    accentBgBlue: Color(0xFFD1F3FF),
    accentBgGreen: Color(0xFFDBF5DB),
    accentBgPink: Color(0xFFFFE1E9),
    accentBgYellow: Color(0xFFF8F3E8),
    danger: Color(0xFFBD0052),
    dangerFg: Color(0xFFB80050),
    onDanger: Color(0xFFF9FCFE),
    qrPaper: Color(0xFFF9FCFE),
    qrInk: Color(0xFF0B171B),
    mascotActive: Color(0xFFEEF4F6),
    mascotInactive: Color(0xFFB7C7CC),
    mascotThumbnailDog: brandBlue,
    overlay: Color(0x59080808),
    overlayInverse: Color(0x59080808),
    syntaxSection: Color(0xFF0069A5),
    syntaxKey: Color(0xFF0B171B),
    syntaxPunctuation: Color(0xFF4F5F65),
    syntaxString: Color(0xFF167930),
    syntaxNumber: Color(0xFF965A00),
    syntaxComment: Color(0xFF4F5F65),
  );

  static GlitchColors of(ThemeVariant variant) => switch (variant) {
    ThemeVariant.dark => _dark,
    ThemeVariant.lightNeutral => _lightNeutral,
    ThemeVariant.lightRose => _lightRose,
    ThemeVariant.lightCyan => _lightCyan,
  };

  GlitchColors lerpTo(GlitchColors other, double t) => GlitchColors(
    bg: Color.lerp(bg, other.bg, t)!,
    surface: Color.lerp(surface, other.surface, t)!,
    surface2: Color.lerp(surface2, other.surface2, t)!,
    surface3: Color.lerp(surface3, other.surface3, t)!,
    fg: Color.lerp(fg, other.fg, t)!,
    strongMuted: Color.lerp(strongMuted, other.strongMuted, t)!,
    mutedFg: Color.lerp(mutedFg, other.mutedFg, t)!,
    border: Color.lerp(border, other.border, t)!,
    divider: Color.lerp(divider, other.divider, t)!,
    accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
    accentGreen: Color.lerp(accentGreen, other.accentGreen, t)!,
    accentPink: Color.lerp(accentPink, other.accentPink, t)!,
    accentYellow: Color.lerp(accentYellow, other.accentYellow, t)!,
    warningFg: Color.lerp(warningFg, other.warningFg, t)!,
    warningMark: Color.lerp(warningMark, other.warningMark, t)!,
    accentBlueFg: Color.lerp(accentBlueFg, other.accentBlueFg, t)!,
    accentGreenFg: Color.lerp(accentGreenFg, other.accentGreenFg, t)!,
    accentPinkFg: Color.lerp(accentPinkFg, other.accentPinkFg, t)!,
    accentBgBlue: Color.lerp(accentBgBlue, other.accentBgBlue, t)!,
    accentBgGreen: Color.lerp(accentBgGreen, other.accentBgGreen, t)!,
    accentBgPink: Color.lerp(accentBgPink, other.accentBgPink, t)!,
    accentBgYellow: Color.lerp(accentBgYellow, other.accentBgYellow, t)!,
    danger: Color.lerp(danger, other.danger, t)!,
    dangerFg: Color.lerp(dangerFg, other.dangerFg, t)!,
    onDanger: Color.lerp(onDanger, other.onDanger, t)!,
    qrPaper: Color.lerp(qrPaper, other.qrPaper, t)!,
    qrInk: Color.lerp(qrInk, other.qrInk, t)!,
    mascotActive: Color.lerp(mascotActive, other.mascotActive, t)!,
    mascotInactive: Color.lerp(mascotInactive, other.mascotInactive, t)!,
    mascotThumbnailDog:
        Color.lerp(mascotThumbnailDog, other.mascotThumbnailDog, t)!,
    overlay: Color.lerp(overlay, other.overlay, t)!,
    overlayInverse: Color.lerp(overlayInverse, other.overlayInverse, t)!,
    syntaxSection: Color.lerp(syntaxSection, other.syntaxSection, t)!,
    syntaxKey: Color.lerp(syntaxKey, other.syntaxKey, t)!,
    syntaxPunctuation:
        Color.lerp(syntaxPunctuation, other.syntaxPunctuation, t)!,
    syntaxString: Color.lerp(syntaxString, other.syntaxString, t)!,
    syntaxNumber: Color.lerp(syntaxNumber, other.syntaxNumber, t)!,
    syntaxComment: Color.lerp(syntaxComment, other.syntaxComment, t)!,
  );
}
