// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/painting.dart';

const _tektur = 'Tektur';
const _firaSans = 'Fira Sans';
const _jetBrainsMono = 'JetBrains Mono';

/// Tektur for headers, Fira Sans for prose, JetBrains Mono for anything the
/// user reads as data — logs, raw configs, addresses.
///
/// The positive tracking on the `code*` styles is not decoration: it differs
/// per size in the design and is what makes dense hex and base64 legible.
/// `codeXs` is the one exception — it tracks at zero, where a paste box packs
/// as much of a config as it can.
class GlitchTypography {
  const GlitchTypography({this.scale = 1});

  final double scale;

  TextStyle get header1 => _header(24, FontWeight.w600);
  TextStyle get header2 => _header(22, FontWeight.w400);
  TextStyle get header3 => _header(20, FontWeight.w400);
  TextStyle get header4 => _header(18, FontWeight.w400);
  TextStyle get header5 => _header(16, FontWeight.w400);
  TextStyle get header6 => _header(14, FontWeight.w600);
  TextStyle get headerXs => _header(12, FontWeight.w400);

  TextStyle get plainLarge => _prose(18, height: 1);
  TextStyle get plain => _prose(16, height: 1.15);
  TextStyle get plainSmall => _prose(14, height: 1.15, tracking: 0.03);
  TextStyle get plainXs => _prose(12, height: 1.2, tracking: 0.02);
  TextStyle get plainXxs => _prose(10);
  TextStyle get tooltip => _prose(12, height: 1);
  TextStyle get tooltipXs => _prose(10, height: 1);

  TextStyle get codeBig => _mono(20, 1, 0.07);
  TextStyle get codeMedium => _mono(16, 1, 0.03);
  TextStyle get codeSmall => _mono(14, 1.4, 0.03);
  TextStyle get codeXs => _mono(12, 1.2, 0);

  /// The design also sets Tektur at 14 without the header weight, which
  /// `header6` cannot stand in for.
  TextStyle get labelSm => _tekturStyle(14, FontWeight.w400);

  /// The mascot's own face, outside the scale.
  TextStyle get connectLabel =>
      _mono(24, 1, -0.02).copyWith(fontWeight: FontWeight.w500);

  TextStyle get pingValue => headerXs.copyWith(
    height: 1,
    leadingDistribution: TextLeadingDistribution.even,
  );
  TextStyle get pingUnit => TextStyle(
    fontFamily: _tektur,
    fontSize: 8 * scale,
    fontWeight: FontWeight.w400,
    height: 1,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// `leadingDistribution` and a line box equal to the font size are what keep
  /// these inside the 15px badge the design draws; the default box adds a couple
  /// of pixels of leading that push a grid cell over its height.
  TextStyle get badgeCode => TextStyle(
    fontFamily: _jetBrainsMono,
    fontSize: 10 * scale,
    fontWeight: FontWeight.w300,
    height: 1,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 10 * scale * -0.05,
  );

  TextStyle get linkBig => _mono(20, 1, 0);
  TextStyle get linkMedium => _mono(16, 1, 0);
  TextStyle get linkSmall => _mono(14, 1, 0);

  /// The design tracks neither family, but an omitted `letterSpacing` is not
  /// zero: `ThemeData` merges this text theme onto Material 3's, and
  /// `TextStyle.merge` fills every null slot from it — 0.25 on `bodyMedium`,
  /// 0.15 on `titleMedium`, 0.5 on `labelSmall`.
  TextStyle _tekturStyle(double size, FontWeight weight) => TextStyle(
    fontFamily: _tektur,
    fontSize: size * scale,
    fontWeight: weight,
    letterSpacing: 0,
  );

  TextStyle _header(double size, FontWeight weight) =>
      _tekturStyle(size, weight).copyWith(height: 1.15);

  TextStyle _prose(double size, {double? height, double tracking = 0}) =>
      TextStyle(
        fontFamily: _firaSans,
        fontSize: size * scale,
        height: height,
        letterSpacing: size * scale * tracking,
      );

  TextStyle _mono(double size, double height, double tracking) => TextStyle(
    fontFamily: _jetBrainsMono,
    fontSize: size * scale,
    height: height,
    letterSpacing: size * scale * tracking,
  );

  GlitchTypography lerpTo(GlitchTypography other, double t) =>
      GlitchTypography(scale: scale + (other.scale - scale) * t);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlitchTypography && other.scale == scale;

  @override
  int get hashCode => scale.hashCode;
}
