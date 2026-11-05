// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';

import '../../core/theme/glitch_metrics.dart';
import '../../core/theme/glitch_motion.dart';

// F17's motion, from `tool/design/cards/keyframes.py` (`NavLoop`): the numbers
// there are the source of the ones here.

/// The bar's measures for one set of [metrics]: everything a tap's motion is
/// computed from, read off F5's spacing scale and the touch control height so
/// that no number of the bar is its own. All lengths are in logical pixels,
/// the scale already applied, except [labelWidths], which the caller measures
/// at that scale.
final class BottomBarGeometry {
  const BottomBarGeometry({
    required this.labelWidths,
    this.metrics = const GlitchMetrics(),
  });

  /// The size of a tab's icon, before the scale.
  static const iconSize = 24.0;

  final List<double> labelWidths;
  final GlitchMetrics metrics;

  double get scale => metrics.scale;

  int get count => labelWidths.length;

  double get padding => metrics.spacingXs;
  double get gap => metrics.spacingSm;

  /// The icon's side padding inside a tab.
  double get itemPadding => metrics.spacingSm;

  /// A tab showing only its icon: the icon between two side paddings.
  double get iconItemWidth => iconSize * scale + 2 * itemPadding;
  double get itemHeight => metrics.control;
  double get iconLabelGap => metrics.spacingXs;
  double get barHeight => itemHeight + 2 * padding;

  /// The indicator closed on an icon, `circle` wide inside an icon item.
  double get circle => itemHeight;
  double get circleInset => (iconItemWidth - circle) / 2;

  /// The drop thins by [neckDepth] over a stretch of [neckStretch].
  double get neckDepth => metrics.spacingXs;
  double get neckStretch => itemHeight;

  double activeWidth(int tab) =>
      iconItemWidth + iconLabelGap + labelWidths[tab];

  double barWidth(List<double> widths) =>
      2 * padding +
      gap * (count - 1) +
      widths.fold(0, (sum, width) => sum + width);

  List<double> lefts(List<double> widths) {
    final out = <double>[];
    var x = padding;
    for (final width in widths) {
      out.add(x);
      x += width + gap;
    }
    return out;
  }
}

/// The indicator's shape in bar coordinates, drawn at [opacity].
final class BottomBarPill {
  const BottomBarPill({
    required this.left,
    required this.right,
    required this.height,
    this.opacity = 1,
  });

  final double left;
  final double right;
  final double height;
  final double opacity;

  double get width => right - left;
}

/// Everything the bar draws at one instant.
final class BottomBarFrame {
  const BottomBarFrame({
    required this.widths,
    required this.labelOpacities,
    required this.pills,
  });

  final List<double> widths;

  final List<double> labelOpacities;

  /// One pill while the indicator travels; under reduced motion, one per tab
  /// in tab order, fading in and out in place.
  final List<BottomBarPill> pills;

  /// The tab at rest: its pill open on it, every other tab an icon.
  factory BottomBarFrame.rest(BottomBarGeometry geometry, int selected) {
    final widths = [
      for (var tab = 0; tab < geometry.count; tab++)
        tab == selected ? geometry.activeWidth(tab) : geometry.iconItemWidth,
    ];
    final left = geometry.lefts(widths)[selected];
    return BottomBarFrame(
      widths: widths,
      labelOpacities: [
        for (var tab = 0; tab < geometry.count; tab++) tab == selected ? 1 : 0,
      ],
      pills: [
        BottomBarPill(
          left: left,
          right: left + widths[selected],
          height: geometry.circle,
        ),
      ],
    );
  }

  /// The pill a new pass starts from: the one most visible.
  BottomBarPill get dominantPill =>
      pills.reduce((a, b) => b.opacity > a.opacity ? b : a);
}

/// One tap's motion from the frame the bar was in to a [target] tab: a
/// function of the seconds since the tap, so a new tap retargets by starting a
/// pass from the frame the old one had reached.
final class BottomBarPass {
  BottomBarPass({
    required this.geometry,
    required this.from,
    required this.source,
    required this.target,
    this.reducedMotion = false,
  }) : _fromLefts = geometry.lefts(from.widths);

  static const closeEnd = 0.150;
  static const leadStart = 0.060, leadEnd = 0.300;
  static const trailStart = 0.120, trailEnd = 0.360;
  static const layoutStart = 0.300, layoutEnd = 0.600;
  static const openStart = 0.300, openEnd = 0.800;
  static const labelOutEnd = 0.100;
  static const labelInStart = 0.320, labelInEnd = 0.470;
  static final reducedFade = GlitchMotion.reducedDuration.inMilliseconds / 1000;

  static const ease = GlitchMotion.sharedCurve;
  static const easeOut = Curves.easeOut;

  /// [GlitchMotion.spring] as its closed form, in seconds.
  static double spring(double seconds) {
    if (seconds <= 0) return 0;
    const description = GlitchMotion.spring;
    final omega = math.sqrt(description.stiffness / description.mass);
    final zeta =
        description.damping /
        (2 * math.sqrt(description.mass * description.stiffness));
    final dampedOmega = omega * math.sqrt(1 - zeta * zeta);
    final decay = math.exp(-zeta * omega * seconds);
    final ratio = zeta / math.sqrt(1 - zeta * zeta);
    return 1 -
        decay *
            (math.cos(dampedOmega * seconds) +
                ratio * math.sin(dampedOmega * seconds));
  }

  final BottomBarGeometry geometry;

  /// Where the bar was when the tap came.
  final BottomBarFrame from;

  /// The tab the indicator was on, or heading for, when the tap came.
  final int source;
  final int target;
  final bool reducedMotion;

  final List<double> _fromLefts;

  double get duration => reducedMotion ? reducedFade : openEnd;

  static double _progress(Curve curve, double t, double start, double end) =>
      t <= start
          ? 0
          : t >= end
          ? 1
          : curve.transform((t - start) / (end - start));

  BottomBarFrame at(double t) {
    if (t >= duration) return BottomBarFrame.rest(geometry, target);
    return reducedMotion ? _reducedAt(t) : _flowAt(t);
  }

  List<double> _labelsAt(double t) {
    final inward = _progress(easeOut, t, labelInStart, labelInEnd);
    final outward = _progress(easeOut, t, 0, labelOutEnd);
    return [
      for (var tab = 0; tab < geometry.count; tab++)
        tab == target
            ? lerpDouble(from.labelOpacities[tab], 1, inward)!
            : from.labelOpacities[tab] * (1 - outward),
    ];
  }

  List<double> _widthsAt(double t) {
    final layout = _progress(ease, t, layoutStart, layoutEnd);
    return [
      for (var tab = 0; tab < geometry.count; tab++)
        lerpDouble(
          from.widths[tab],
          tab == target ? geometry.activeWidth(tab) : geometry.iconItemWidth,
          layout,
        )!,
    ];
  }

  BottomBarFrame _flowAt(double t) {
    final widths = _widthsAt(t);
    final lefts = geometry.lefts(widths);

    final closed = _progress(ease, t, 0, closeEnd);
    final lead = _progress(ease, t, leadStart, leadEnd);
    final trail = _progress(ease, t, trailStart, trailEnd);
    final opened = spring(t - openStart);

    final x = lefts[source], y = lefts[target];
    final rightward = target > source;
    final rightShare = rightward ? lead : trail;
    final leftShare = rightward ? trail : lead;

    final circle = geometry.circle, inset = geometry.circleInset;
    final start = from.dominantPill;
    final leftOffset = start.left - _fromLefts[source];
    final rightOffset = start.right - (_fromLefts[source] + circle + inset);

    final left =
        x +
        leftOffset * (1 - closed) +
        inset * closed +
        (y - x) * leftShare -
        inset * opened;
    final right =
        x +
        circle +
        inset +
        rightOffset * (1 - closed) +
        (y - x) * rightShare +
        (widths[target] - circle - inset) * opened;

    final stretch = (y - x).abs() * (lead - trail);
    final neck =
        circle -
        geometry.neckDepth *
            math.min(1, math.max(0, stretch) / geometry.neckStretch);
    final settling = lerpDouble(start.height, circle, closed)!;

    return BottomBarFrame(
      widths: widths,
      labelOpacities: _labelsAt(t),
      pills: [
        BottomBarPill(
          left: left,
          right: right,
          height: math.min(neck, settling),
        ),
      ],
    );
  }

  /// No flow or neck: widths jump at the tap, the old pill fades and the new
  /// one appears in place, and the labels crossfade.
  BottomBarFrame _reducedAt(double t) {
    final widths = [
      for (var tab = 0; tab < geometry.count; tab++)
        t <= 0
            ? from.widths[tab]
            : tab == target
            ? geometry.activeWidth(tab)
            : geometry.iconItemWidth,
    ];
    final lefts = geometry.lefts(widths);
    final fade = _progress(easeOut, t, 0, reducedFade);
    final previous =
        from.pills.length == geometry.count
            ? [for (final pill in from.pills) pill.opacity]
            : [
              for (var tab = 0; tab < geometry.count; tab++)
                tab == source ? 1.0 : 0.0,
            ];
    return BottomBarFrame(
      widths: widths,
      labelOpacities: [
        for (var tab = 0; tab < geometry.count; tab++)
          lerpDouble(from.labelOpacities[tab], tab == target ? 1 : 0, fade)!,
      ],
      pills: [
        for (var tab = 0; tab < geometry.count; tab++)
          BottomBarPill(
            left: lefts[tab],
            right: lefts[tab] + widths[tab],
            height: geometry.circle,
            opacity: lerpDouble(previous[tab], tab == target ? 1 : 0, fade)!,
          ),
      ],
    );
  }
}
