// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_loader.dart';

/// The F1 loader: bars in the accent colours that stand in for a button's
/// content while it works. It differs from [GlitchLoader] in every parameter —
/// size, colours, period and which bars a narrow box keeps — so the two do not
/// share a body.
///
/// A square button uses three bars, because four run into its edges; the three
/// drop the yellow one and keep their heights and delays. Under a muted
/// [TickerMode] it holds the drawn pose, so a golden captures the design rather
/// than an arbitrary frame of the animation.
class GlitchButtonLoader extends StatefulWidget {
  const GlitchButtonLoader({this.bars = fullBarCount, super.key})
    : assert(bars > 0 && bars <= fullBarCount, 'the design draws four bars');

  static const fullBarCount = 4;
  static const squareBarCount = 3;

  static const boxHeight = 14.0;
  static const barWidth = 4.0;
  static const barGap = 4.0;
  static const period = Duration(milliseconds: 900);

  static const lowestScale = 0.25;

  static const _barHeights = <double>[5, 14, 10, 7];
  static const _barDelays = <Duration>[
    Duration.zero,
    Duration(milliseconds: 150),
    Duration(milliseconds: 300),
    Duration(milliseconds: 450),
  ];

  final int bars;

  @override
  State<GlitchButtonLoader> createState() => _GlitchButtonLoaderState();
}

class _GlitchButtonLoaderState extends State<GlitchButtonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: GlitchButtonLoader.period,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// `scaleY 1 → 0.25 → 1` over one period, shifted by the bar's delay.
  double _heightScale(int bar, {required bool animating}) {
    if (!animating) return 1;

    final delay =
        GlitchButtonLoader._barDelays[bar].inMilliseconds /
        GlitchButtonLoader.period.inMilliseconds;
    final phase = (_controller.value - delay) % 1;
    final dip = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
    return 1 -
        (1 - GlitchButtonLoader.lowestScale) * Curves.easeInOut.transform(dip);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final animating = TickerMode.valuesOf(context).enabled;
    final barColors = [
      colors.accentYellow,
      colors.accentPink,
      colors.accentBlue,
      colors.accentGreen,
    ];
    final first = GlitchButtonLoader.fullBarCount - widget.bars;

    return SizedBox(
      height: GlitchButtonLoader.boxHeight * scale,
      child: AnimatedBuilder(
        animation: _controller,
        builder:
            (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: GlitchButtonLoader.barGap * scale,
              children: [
                for (
                  var bar = first;
                  bar < GlitchButtonLoader.fullBarCount;
                  bar++
                )
                  SizedBox(
                    width: GlitchButtonLoader.barWidth * scale,
                    height:
                        GlitchButtonLoader._barHeights[bar] *
                        scale *
                        _heightScale(bar, animating: animating),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: barColors[bar],
                        borderRadius: BorderRadius.circular(
                          tokens.metrics.roundPill,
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
