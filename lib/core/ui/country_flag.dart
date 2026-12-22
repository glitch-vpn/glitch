// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glyph_slot.dart';

/// User-pasted configs usually carry no country, so the slot then holds the
/// `public` glyph in the flag's width: a normal state rather than an error.
class CountryFlag extends StatelessWidget {
  const CountryFlag({required this.countryCode, this.dimmed = false, super.key})
    : width = 21,
      height = 14,
      glyphSize = rowGlyphSize;

  /// K11's list rows draw the flag 16 by 12, smaller than the connection
  /// card's.
  const CountryFlag.row({
    required this.countryCode,
    this.dimmed = false,
    super.key,
  }) : width = rowWidth,
       height = rowHeight,
       glyphSize = rowGlyphSize;

  /// F5's select-server button draws it 24 by 16.
  const CountryFlag.card({
    required this.countryCode,
    this.dimmed = false,
    super.key,
  }) : width = cardWidth,
       height = cardHeight,
       glyphSize = cardGlyphSize;

  static const cardWidth = 24.0;
  static const cardHeight = 16.0;

  static const rowWidth = 16.0;
  static const rowHeight = 12.0;

  /// The glyph of a server without a country, centred in the flag's slot.
  static const rowGlyphSize = 12.0;
  static const cardGlyphSize = 16.0;

  final double width;
  final double height;
  final double glyphSize;

  /// Drawn by `tool/make_flags.py`, one `<code>.png` to a country.
  static const assetDirectory = 'assets/images/sq-flags';

  final String? countryCode;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final corner = BorderRadius.circular(tokens.metrics.roundXs);

    final code = countryCode?.toLowerCase();
    final placeholder = ColoredBox(color: tokens.colors.surface3);

    final slotHeight = height * scale;
    final slotWidth = width * scale;

    return Opacity(
      opacity: dimmed ? GlitchMetrics.disabledOpacity : 1,
      child: SizedBox(
        height: slotHeight,
        width: slotWidth,
        child:
            code == null
                ? GlyphSlot(
                  icon: tokens.icons.globe,
                  size: glyphSize,
                  color: tokens.colors.mutedFg,
                )
                : ClipRRect(
                  borderRadius: corner,
                  child: Image.asset(
                    '$assetDirectory/$code.png',
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, _, _) => placeholder,
                  ),
                ),
      ),
    );
  }
}
