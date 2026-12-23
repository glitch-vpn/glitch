// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui';

/// Which of the pages' two metric blocks is drawn: the touch block the root
/// declares, or the `[data-platform="desktop"]` overrides. The shell chooses
/// it, never the window's width.
///
/// The television is the desktop's block with its focus ring flush on the
/// element (K32).
enum GlitchDensity { touch, desktop, television }

/// Figma values are logical pixels as drawn; [scale] is the user's explicit
/// interface-scale setting. Nothing here derives from window size: each shell
/// is drawn at its own frame, and the type never zooms with the window.
class GlitchMetrics {
  const GlitchMetrics({this.scale = 1, this.density = GlitchDensity.touch});

  final double scale;
  final GlitchDensity density;

  bool get isDesktopScope => density != GlitchDensity.touch;

  /// `--focus-width`: F1's ring is 2 thick (K32).
  double get focusWidth => 2 * scale;

  /// `--focus-offset`: how far F1's ring stands off a control, 2 on every
  /// shell but the television, where it lies flush on the element (K32).
  double get focusOffset => density == GlitchDensity.television ? 0 : 2 * scale;

  /// `--focus-offset-round`: the ring's offset round a round element, the power
  /// button and the visor, 2 on every shell (K32).
  double get focusOffsetRound => 2 * scale;

  /// The per-platform block of the pages: control heights and paddings, the
  /// icon buttons, the segmented control, the search field and the chrome
  /// strips. A control reads its height here, never as a literal.
  double get control => (isDesktopScope ? 32 : 40) * scale;
  double get controlCompact => (isDesktopScope ? 24 : 32) * scale;
  double get controlPad => (isDesktopScope ? 12 : 16) * scale;
  double get controlPadCompact => (isDesktopScope ? 8 : 12) * scale;
  double get iconButton => (isDesktopScope ? 28 : 32) * scale;
  double get iconButtonDense => 24 * scale;
  double get iconButtonTonal => 32 * scale;
  double get iconButtonHit => (isDesktopScope ? 28 : 48) * scale;
  double get segment => (isDesktopScope ? 28 : 32) * scale;
  double get search => (isDesktopScope ? 32 : 40) * scale;
  double get searchCompact => 32 * scale;

  /// A list row of one line, and of two: `--control` + 8 and + 16.
  double get listRow => control + 8 * scale;
  double get listRowTall => control + 16 * scale;

  /// The gap between the rows of a list, `--control` - 32: 8 on the phone,
  /// none in the desktop drawer.
  double get listGap => control - 32 * scale;

  /// An F18 menu item, `2 × --control` − 32: 48 on the phone, 32 on the desktop.
  double get menuItem => (isDesktopScope ? 32 : 48) * scale;

  /// F5's navigation pill: a control and the `spacing-xs` padding either side
  /// of it. The bar and the Play button standing beside it both read it.
  double get pillHeight => control + 2 * spacingXs;

  /// The F8 toast, one line: `--control` + 8.
  double get toast => control + 8 * scale;

  double get windowHeader => 40 * scale;
  double get rail => 56 * scale;
  double get railItem => 40 * scale;
  double get tabStrip => 40 * scale;
  double get tab => 32 * scale;

  /// How far a disabled control drops, where it is dimmed as a whole.
  static const disabledOpacity = 0.4;

  /// What the window's header keeps of its content while another window is in
  /// front (K1).
  static const inactiveWindowOpacity = 0.5;

  /// The chevron of an expandable row, a select or a pushed list: the design's
  /// 12 meta glyph.
  static const chevronGlyphSize = 12.0;

  double get spacing2xs => 4 * scale;
  double get spacingXs => 8 * scale;
  double get spacingSm => 12 * scale;
  double get spacingMd => 16 * scale;
  double get spacingLg => 24 * scale;
  double get spacingXl => 32 * scale;
  double get spacing2xl => 48 * scale;

  /// Radius by element class: badges and chips, buttons and fields, cards and
  /// rows, the dialog, the sheet's top corners, and the full pill.
  double get roundXs => 4 * scale;
  double get roundControl => 8 * scale;
  double get roundCard => (isDesktopScope ? 8 : 12) * scale;
  double get roundDialog => 16 * scale;
  double get roundSheet => 24 * scale;

  /// Larger than any control's half-height, so a rounded rectangle becomes a
  /// stadium without the radius depending on the size.
  double get roundPill => 999 * scale;

  /// The icon font normalises every glyph to its longest side, and the
  /// generator fits that side into part of the em box rather than all of it.
  /// Measured, not derived, by `test/core/ui/icon_ink_test.dart`.
  static const iconEmScale = 240 / 169;

  /// Design sizes are the drawn artwork; a font is sized by its em box. Every
  /// icon size goes through here so the two never drift apart.
  double icon(double design) => design * scale * iconEmScale;

  double get iconXs => icon(12);
  double get iconSm => icon(16);
  double get iconMd => icon(24);
  double get iconXl => icon(32);

  GlitchMetrics lerpTo(GlitchMetrics other, double t) => GlitchMetrics(
    scale: lerpDouble(scale, other.scale, t)!,
    density: t < 0.5 ? density : other.density,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlitchMetrics &&
          other.scale == scale &&
          other.density == density;

  @override
  int get hashCode => Object.hash(scale, density);
}
