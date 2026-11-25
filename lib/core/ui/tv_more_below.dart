// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';

/// K33's `MoreBelow`: a fade into [ground], the page's colour unless the list
/// stands on another, along the bottom of a stack where the list under it goes
/// on. It says there is more below, so it stands only while the [scroll] is
/// short of its end: it fades out over [TvLayout.moreBelowFadeDuration] once the
/// last row is in view and back in when the list leaves its end, and a list
/// that fits has none. Without a [scroll] it is always there. Place it as a
/// child of a `Stack`.
class TvMoreBelow extends StatefulWidget {
  const TvMoreBelow({this.scroll, this.ground, super.key});

  final ScrollController? scroll;
  final Color? ground;

  @override
  State<TvMoreBelow> createState() => _TvMoreBelowState();
}

class _TvMoreBelowState extends State<TvMoreBelow> {
  bool get _atEnd {
    final scroll = widget.scroll;
    return scroll != null &&
        scroll.hasClients &&
        scroll.position.hasContentDimensions &&
        // Half a pixel absorbs the rounding of a scroll that stops at its end.
        scroll.position.extentAfter <= 0.5;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = widget.ground ?? tokens.colors.bg;
    final reduced = MediaQuery.disableAnimationsOf(context);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: TvLayout.moreBelowFade * tokens.metrics.scale,
      child: IgnorePointer(
        child: ListenableBuilder(
          listenable: widget.scroll ?? const AlwaysStoppedAnimation<double>(0),
          builder: (context, _) {
            final atEnd = _atEnd;
            // The list's size is known only after layout and does not notify
            // its controller, so a list that fits is found out a frame later.
            if (widget.scroll != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _atEnd != atEnd) setState(() {});
              });
            }
            return AnimatedOpacity(
              duration:
                  reduced ? Duration.zero : TvLayout.moreBelowFadeDuration,
              opacity: atEnd ? 0 : 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color.withValues(alpha: 0), color],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
