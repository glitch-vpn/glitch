// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/painting.dart';

import 'glitch_colors.dart';

/// Chromatic aberration is three **zero-blur** shadows at fixed offsets.
/// Substituting a blur turns the product's signature into a generic glow, so
/// the offsets are transcribed from Figma exactly.
///
/// The mascot and the thin outline carry the theme-invariant brand colours;
/// `btn-primary` is bound to `accent-*` in Figma, so it re-tints per theme.
class GlitchEffects {
  const GlitchEffects({required this.colors, this.scale = 1});

  final GlitchColors colors;
  final double scale;

  List<BoxShadow> get buttonPrimary => _accentAberration(
    pink: const Offset(-3, 0),
    blue: const Offset(0, -3),
    green: const Offset(3, 3),
  );

  List<BoxShadow> get buttonPrimaryHovered => _accentAberration(
    pink: const Offset(-5, 0),
    blue: const Offset(0, -5),
    green: const Offset(5, 5),
  );

  List<BoxShadow> get buttonPrimaryPressed => _accentAberration(
    pink: const Offset(-1, 0),
    blue: const Offset(0, -1),
    green: const Offset(1, 1),
  );

  List<BoxShadow> get thin => _brandAberration(
    pink: const Offset(-1, 0),
    blue: const Offset(0, -1),
    green: const Offset(1, 1),
  );

  List<BoxShadow> get mascot => _brandAberration(
    green: const Offset(-2, 4),
    blue: const Offset(3, 0),
    pink: const Offset(-2, 0),
  );

  BoxShadow get buttonSecondary =>
      BoxShadow(color: GlitchColors.buttonSecondaryStroke, spreadRadius: scale);

  List<BoxShadow> get buttonSecondaryHovered => [
    BoxShadow(
      color: GlitchColors.brandGold,
      offset: const Offset(0, -1) * scale,
    ),
    BoxShadow(
      color: GlitchColors.brandBlue,
      offset: const Offset(0, 1) * scale,
    ),
    BoxShadow(
      color: GlitchColors.brandGreen,
      offset: const Offset(-1, 0) * scale,
    ),
    BoxShadow(
      color: GlitchColors.brandPink,
      offset: const Offset(1, 0) * scale,
    ),
  ];

  BoxShadow get buttonDanger =>
      BoxShadow(color: GlitchColors.brandPink, spreadRadius: scale);

  BoxShadow get buttonDangerHovered => BoxShadow(
    color: GlitchColors.buttonDangerActiveStroke,
    spreadRadius: scale,
  );

  /// The design draws hover and pressed identically for the danger button.
  BoxShadow get buttonDangerPressed => buttonDangerHovered;

  BoxShadow get card => BoxShadow(
    color: const Color(0x403C3C3C),
    offset: Offset(0, 10 * scale),
    blurRadius: 14 * scale,
  );

  BoxShadow get bottomBar => BoxShadow(
    color: const Color(0x403C3C3C),
    offset: Offset(0, 10 * scale),
    blurRadius: 14 * scale,
  );

  BoxShadow get toast => BoxShadow(
    color: colors.overlayInverse,
    offset: Offset(0, 4 * scale),
    blurRadius: 4 * scale,
  );

  BoxShadow get floatingOptions => BoxShadow(
    color: const Color(0x80080808),
    offset: Offset(5 * scale, 9 * scale),
    blurRadius: 20 * scale,
    spreadRadius: 5 * scale,
  );

  List<BoxShadow> _brandAberration({
    required Offset pink,
    required Offset blue,
    required Offset green,
  }) => [
    BoxShadow(color: GlitchColors.brandPink, offset: pink * scale),
    BoxShadow(color: GlitchColors.brandBlue, offset: blue * scale),
    BoxShadow(color: GlitchColors.brandGreen, offset: green * scale),
  ];

  List<BoxShadow> _accentAberration({
    required Offset pink,
    required Offset blue,
    required Offset green,
  }) => [
    BoxShadow(color: colors.accentPink, offset: pink * scale),
    BoxShadow(color: colors.accentBlue, offset: blue * scale),
    BoxShadow(color: colors.accentGreen, offset: green * scale),
  ];

  GlitchEffects lerpTo(GlitchEffects other, double t) => GlitchEffects(
    colors: colors.lerpTo(other.colors, t),
    scale: scale + (other.scale - scale) * t,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlitchEffects && other.scale == scale && other.colors == colors;

  @override
  int get hashCode => Object.hash(scale, colors);
}
