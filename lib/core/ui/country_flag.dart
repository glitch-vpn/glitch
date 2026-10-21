// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';

/// User-pasted configs usually carry no country, so the placeholder is a normal
/// state rather than an error.
class CountryFlag extends StatelessWidget {
  const CountryFlag({
    required this.countryCode,
    this.dimmed = false,
    super.key,
  });

  static const height = 14.0;
  static const aspectRatio = 21 / height;
  static const assetDirectory = 'assets/images/sq-flags';

  final String? countryCode;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final box = height * scale;
    final corner = BorderRadius.circular(tokens.metrics.roundXs);

    final code = countryCode?.toLowerCase();
    final placeholder = ColoredBox(color: tokens.colors.surface3);

    return Opacity(
      opacity: dimmed ? GlitchMetrics.disabledOpacity : 1,
      child: SizedBox(
        height: box,
        width: box * aspectRatio,
        child: ClipRRect(
          borderRadius: corner,
          child:
              code == null
                  ? placeholder
                  : Image.asset(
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
