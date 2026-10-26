// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

/// K4's traffic bar: a 4 high track in `border` at 70 % and a solid fill of one
/// colour, from the left, as wide as [fraction] of the track.
class TrafficBar extends StatelessWidget {
  const TrafficBar({required this.fraction, required this.color, super.key});

  static const height = 4.0;
  static const radius = 4.0;
  static const trackOpacity = 0.7;

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius * scale),
      child: SizedBox(
        height: height * scale,
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: tokens.colors.border.withValues(alpha: trackOpacity),
              ),
            ),
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: fraction.clamp(0.0, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(radius * scale),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
