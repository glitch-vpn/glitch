// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui';

/// Figma values are logical pixels as drawn; [scale] is the user's explicit
/// interface-scale setting. Nothing here derives from window size: each shell
/// is drawn at its own frame, and the type never zooms with the window.
class GlitchMetrics {
  const GlitchMetrics({this.scale = 1});

  final double scale;

  /// How far a disabled control drops, where it is dimmed as a whole.
  static const disabledOpacity = 0.4;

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
  double get roundCard => 12 * scale;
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

  GlitchMetrics lerpTo(GlitchMetrics other, double t) =>
      GlitchMetrics(scale: lerpDouble(scale, other.scale, t)!);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is GlitchMetrics && other.scale == scale;

  @override
  int get hashCode => scale.hashCode;
}
