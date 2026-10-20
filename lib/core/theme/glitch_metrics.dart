// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui';

/// Figma values are logical pixels as drawn; [scale] is the user's explicit
/// interface-scale setting. Nothing here derives from window size: each shell
/// is drawn at its own frame, and the type ramp never zooms with the window.
class GlitchMetrics {
  const GlitchMetrics({this.scale = 1});

  final double scale;

  double get spacing2xs => 4 * scale;
  double get spacingXs => 8 * scale;
  double get spacingSm => 12 * scale;
  double get spacingMd => 16 * scale;
  double get spacingLg => 24 * scale;
  double get spacingXl => 32 * scale;

  double get roundXs => 8 * scale;
  double get roundSm => 12 * scale;
  double get roundMd => 16 * scale;
  double get roundLg => 24 * scale;
  double get roundXl => 32 * scale;

  /// The icon font normalises every glyph to its longest side, and the
  /// generator fits that side into part of the em box rather than all of it.
  /// Measured, not derived, by `test/core/ui/icon_ink_test.dart`.
  static const iconEmScale = 240 / 169;

  /// Design sizes are the drawn artwork; a font is sized by its em box. Every
  /// icon size goes through here so the two never drift apart.
  double icon(double design) => design * scale * iconEmScale;

  double get iconXxs => icon(8);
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
