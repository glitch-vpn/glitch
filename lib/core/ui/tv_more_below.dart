// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';

/// K33's `MoreBelow`: a fade into [ground], the page's colour unless the list
/// stands on another, along the bottom of a stack where the list under it goes
/// on. It is gone once [scroll] has reached the end; without a [scroll] it is
/// always there. Place it as a child of a `Stack`.
class TvMoreBelow extends StatelessWidget {
  const TvMoreBelow({this.scroll, this.ground, super.key});

  final ScrollController? scroll;
  final Color? ground;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = ground ?? tokens.colors.bg;

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: TvLayout.moreBelowFade * tokens.metrics.scale,
      child: IgnorePointer(
        child: ListenableBuilder(
          listenable: scroll ?? const AlwaysStoppedAnimation<double>(0),
          builder:
              (context, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient:
                      _atEnd
                          ? null
                          : LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [color.withValues(alpha: 0), color],
                          ),
                ),
              ),
        ),
      ),
    );
  }

  bool get _atEnd =>
      scroll != null &&
      scroll!.hasClients &&
      scroll!.position.hasContentDimensions &&
      scroll!.position.extentAfter == 0;
}
