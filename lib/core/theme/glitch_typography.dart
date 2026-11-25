// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/painting.dart';

const _tekturFamily = 'Tektur';
const _firaFamily = 'Fira Sans';
const _monoFamily = 'JetBrains Mono';

/// The design's one role scale. Tektur sets headings and
/// labels, Fira Sans prose, JetBrains Mono anything the user reads as data —
/// logs, raw configs, addresses.
///
/// A role is a family, a weight, a size and a line height in pixels, so every
/// style here carries its line box and centres its glyphs in it, as the pages
/// do. The only tracking is `code`'s +3 % (what keeps dense hex and base64
/// legible) and `overline`'s +8 %; the text of an overline is upper-cased by
/// whoever writes it.
class GlitchTypography {
  const GlitchTypography({this.scale = 1});

  final double scale;

  /// Screen title.
  TextStyle get display => _tektur(24, 32, FontWeight.w600);

  /// Empty-state title, large section title.
  TextStyle get headline => _tektur(20, 28, FontWeight.w400);

  /// Container title, card and top-bar title.
  TextStyle get title => _tektur(16, 24, FontWeight.w400);

  /// Buttons, tabs.
  TextStyle get label => _tektur(14, 20, FontWeight.w500);

  /// The title of a row.
  TextStyle get rowTitle => _fira(14, 20, FontWeight.w500);

  /// Statuses, small segments, compact chips.
  TextStyle get labelS => _tektur(12, 16, FontWeight.w500);

  /// Section captions, table headers.
  TextStyle get overline => _tektur(12, 16, FontWeight.w500, tracking: 0.08);

  /// Default text, text in fields.
  TextStyle get body => _fira(14, 20, FontWeight.w400);

  /// Captions, meta, hints, the line under a field.
  TextStyle get bodyS => _fira(12, 16, FontWeight.w400);

  /// Configs, links, codes, code and config fields.
  TextStyle get code => _mono(14, 20, FontWeight.w400, tracking: 0.03);

  /// Ping, chips, inline values, timers.
  TextStyle get codeS => _mono(12, 16, FontWeight.w400);

  /// The digits of a one-cell-per-digit code field.
  TextStyle get codeL => _mono(20, 28, FontWeight.w500);

  /// Badge text.
  TextStyle get micro => _fira(10, 12, FontWeight.w500);

  /// The mascot's own face, outside the scale.
  TextStyle get connectLabel => _mono(24, 24, FontWeight.w500, tracking: -0.02);

  /// The design tracks neither Tektur nor Fira Sans, but an omitted
  /// `letterSpacing` is not zero: `ThemeData` merges this text theme onto
  /// Material 3's, and `TextStyle.merge` fills every null slot from it — 0.25
  /// on `bodyMedium`, 0.15 on `titleMedium`, 0.5 on `labelSmall`.
  TextStyle _style(
    String family,
    double size,
    double line,
    FontWeight weight,
    double tracking,
  ) => TextStyle(
    fontFamily: family,
    fontSize: size * scale,
    fontWeight: weight,
    height: line / size,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: size * scale * tracking,
  );

  TextStyle _tektur(
    double size,
    double line,
    FontWeight weight, {
    double tracking = 0,
  }) => _style(_tekturFamily, size, line, weight, tracking);

  TextStyle _fira(double size, double line, FontWeight weight) =>
      _style(_firaFamily, size, line, weight, 0);

  /// JetBrains Mono's contextual alternates shift a `>` that a `:` or `]`
  /// follows, which opens a gap in a mark such as `<ip>` before a port, so
  /// every code role draws without them.
  TextStyle _mono(
    double size,
    double line,
    FontWeight weight, {
    double tracking = 0,
  }) => _style(
    _monoFamily,
    size,
    line,
    weight,
    tracking,
  ).copyWith(fontFeatures: const [FontFeature.disable('calt')]);

  GlitchTypography lerpTo(GlitchTypography other, double t) =>
      GlitchTypography(scale: scale + (other.scale - scale) * t);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlitchTypography && other.scale == scale;

  @override
  int get hashCode => scale.hashCode;
}
