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

  /// How far the calm primary's aberration reaches; a row that sits beside
  /// one insets itself by as much.
  static const buttonPrimaryReach = 3.0;

  /// How far it reaches under the pointer, the most a button is drawn past its
  /// edge; a scroll that clips to its box leaves a button as much.
  static const buttonPrimaryHoveredReach = 5.0;

  List<BoxShadow> get buttonPrimary => _accentAberration(
    pink: const Offset(-buttonPrimaryReach, 0),
    blue: const Offset(0, -buttonPrimaryReach),
    green: const Offset(buttonPrimaryReach, buttonPrimaryReach),
  );

  List<BoxShadow> get buttonPrimaryHovered => _accentAberration(
    pink: const Offset(-buttonPrimaryHoveredReach, 0),
    blue: const Offset(0, -buttonPrimaryHoveredReach),
    green: const Offset(buttonPrimaryHoveredReach, buttonPrimaryHoveredReach),
  );

  List<BoxShadow> get buttonPrimaryPressed => _accentAberration(
    pink: const Offset(-1, 0),
    blue: const Offset(0, -1),
    green: const Offset(1, 1),
  );

  /// Drawn instead of the secondary button's ring.
  List<BoxShadow> get buttonSecondaryHovered => [
    BoxShadow(color: colors.accentYellow, offset: Offset(0, -scale)),
    BoxShadow(color: colors.accentBlue, offset: Offset(0, scale)),
    BoxShadow(color: colors.accentGreen, offset: Offset(-scale, 0)),
    BoxShadow(color: colors.accentPink, offset: Offset(scale, 0)),
  ];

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

  /// The navigation pill's shadow: with the toast's, the only one the design
  /// draws. Every other container is held by its ring.
  BoxShadow get navigationPill => BoxShadow(
    color: colors.overlayInverse,
    offset: Offset(0, 10 * scale),
    blurRadius: 14 * scale,
  );

  BoxShadow get toast => BoxShadow(
    color: colors.overlayInverse,
    offset: Offset(0, 8 * scale),
    blurRadius: 20 * scale,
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
