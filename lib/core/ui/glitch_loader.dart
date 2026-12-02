// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_tokens.dart';

enum GlitchLoaderAnchor { bottom, center }

/// [barHeights] is the pose Figma draws rather than a frame of the animation:
/// no single stagger produces it, and it is what a muted [TickerMode] renders,
/// so a golden captures the drawn design instead of an arbitrary frame.
class GlitchLoader extends StatefulWidget {
  const GlitchLoader({
    this.height,
    this.anchor = GlitchLoaderAnchor.bottom,
    this.duration = defaultDuration,
    this.bars = barCount,
    this.still = false,
    super.key,
  }) : assert(bars > 0 && bars <= barCount, 'the design draws four bars');

  static const barCount = 4;

  static const barHeights = <double>[12, 28, 22, 12];
  static const barWidth = 6.0;
  static const barGap = 4.0;
  static const barRadius = 2.0;

  static const designHeight = 28.0;

  /// The animation collapses to the shortest drawn bar rather than to nothing,
  /// so the mark keeps the design's proportions while it moves.
  static const collapsedHeight = 12.0;

  static const barColors = <Color>[
    GlitchColors.brandGold,
    GlitchColors.brandPink,
    GlitchColors.brandBlue,
    GlitchColors.brandGreen,
  ];

  static const defaultDuration = Duration(milliseconds: 1000);

  final double? height;

  final GlitchLoaderAnchor anchor;
  final Duration duration;

  /// Fewer than [barCount] for a control the full mark does not fit inside;
  /// the bars kept are the leading ones, so the colour order never changes.
  final int bars;

  /// Every bar standing at [designHeight], the frame the animation starts
  /// from, with no controller running (K40, F4's still).
  final bool still;

  @override
  State<GlitchLoader> createState() => _GlitchLoaderState();
}

class _GlitchLoaderState extends State<GlitchLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.still) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant GlitchLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    if (widget.still) {
      _controller.stop();
    } else if (oldWidget.duration != widget.duration ||
        oldWidget.still != widget.still) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _barHeight(int index, {required bool animating}) {
    if (widget.still) return GlitchLoader.designHeight;
    if (!animating) return GlitchLoader.barHeights[index];

    final phase = (_controller.value + index / widget.bars) % 1;
    final rise = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
    return lerpDouble(
      GlitchLoader.collapsedHeight,
      GlitchLoader.designHeight,
      Curves.easeInOut.transform(rise),
    )!;
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    final height = (widget.height ?? GlitchLoader.designHeight) * scale;
    final factor = height / GlitchLoader.designHeight;
    final radius = BorderRadius.circular(GlitchLoader.barRadius * factor);
    final animating = TickerMode.valuesOf(context).enabled;

    return SizedBox(
      height: height,
      child: AnimatedBuilder(
        animation: _controller,
        builder:
            (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: switch (widget.anchor) {
                GlitchLoaderAnchor.bottom => CrossAxisAlignment.end,
                GlitchLoaderAnchor.center => CrossAxisAlignment.center,
              },
              spacing: GlitchLoader.barGap * factor,
              children: [
                for (var index = 0; index < widget.bars; index++)
                  SizedBox(
                    width: GlitchLoader.barWidth * factor,
                    height: _barHeight(index, animating: animating) * factor,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: GlitchLoader.barColors[index],
                        borderRadius: radius,
                      ),
                    ),
                  ),
              ],
            ),
      ),
    );
  }
}
