// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../theme/glitch_tokens.dart';
import '../glitch_surface.dart';

/// The ground of a thumbnail: `bg` in a `border` ring, clipped to [radius],
/// with no meaning for a screen reader.
class ThumbnailPlate extends StatelessWidget {
  const ThumbnailPlate({
    required this.size,
    required this.radius,
    required this.child,
    super.key,
  });

  final Size size;
  final BorderRadius radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.colors.bg,
            borderRadius: radius,
          ),
          child: DecoratedBox(
            decoration: surfaceRing(
              tokens.colors.border,
              radius,
              tokens.metrics.scale,
            ),
            position: DecorationPosition.foreground,
            child: ClipRRect(borderRadius: radius, child: child),
          ),
        ),
      ),
    );
  }
}
