// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'measure_line_width.dart';

/// Pixels within which a width counts as fitting and an offset as at an end;
/// `measureLineWidth` rounds up, so less than a pixel is not a cut.
const double _edgeTolerance = 1;

/// The numbers of K32's «Длинное имя» (`TvMarquee` in
/// `design/cross-platform/cards/K32-tv-shell.jsx`): the only copy in the code.
/// Distances are design pixels, to be multiplied by `metrics.scale` where they
/// are drawn.
abstract final class TvRunningTextMotion {
  /// The wait before a run, at the start and again after each return.
  static const Duration wait = Duration(seconds: 1);

  /// The slide to the end, in design pixels a second.
  static const double speed = 30;

  /// The pause with the end showing.
  static const Duration pauseAtEnd = Duration(milliseconds: 1500);

  /// The slide back, on the curve F14 to F17 share (K32: «на общей кривой»).
  static const Duration slideBack = Duration(milliseconds: 300);

  /// The width of the fade over a hidden side, in design pixels.
  static const double fade = 12;

  static Duration slideForward(double overflow) =>
      Duration(microseconds: (overflow / speed * 1e6).round());

  static Duration cycle(double overflow) =>
      wait + slideForward(overflow) + pauseAtEnd + slideBack;

  /// How far the text has moved left, [elapsed] into a cycle.
  static double offsetAt(Duration elapsed, double overflow) {
    final forward = slideForward(overflow);
    final sinceStart = elapsed - wait;
    if (sinceStart <= Duration.zero) {
      return 0;
    }
    if (sinceStart < forward) {
      return overflow * sinceStart.inMicroseconds / forward.inMicroseconds;
    }
    final sinceEnd = sinceStart - forward - pauseAtEnd;
    if (sinceEnd <= Duration.zero) {
      return overflow;
    }
    if (sinceEnd < slideBack) {
      return overflow *
          (1 -
              GlitchMotion.sharedCurve.transform(
                sinceEnd.inMicroseconds / slideBack.inMicroseconds,
              ));
    }
    return 0;
  }
}

/// A single-line text that, while [running], slides to show what its box cuts
/// and back, as K32 draws it. Out of focus, with a name that fits, or with the
/// system's animations off it is a plain ellipsized [Text] and holds no ticker.
/// The run is left-to-right only, as are all six locales.
class TvRunningText extends StatelessWidget {
  const TvRunningText(
    this.text, {
    required this.style,
    required this.running,
    super.key,
  });

  final String text;
  final TextStyle style;
  final bool running;

  @override
  Widget build(BuildContext context) {
    final plain = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    if (!running || MediaQuery.disableAnimationsOf(context)) {
      return plain;
    }
    final textWidth = measureLineWidth(context, text, style);
    final lineHeight = lineHeightOf(context, style);
    final scale = context.tokens.metrics.scale;

    return LayoutBuilder(
      builder: (context, constraints) {
        final overflow = textWidth - constraints.maxWidth;
        if (!constraints.hasBoundedWidth || overflow < _edgeTolerance) {
          return plain;
        }

        return _Run(
          text: text,
          style: style,
          overflow: overflow,
          width: constraints.maxWidth,
          textWidth: textWidth,
          height: lineHeight,
          scale: scale,
        );
      },
    );
  }
}

class _Run extends StatefulWidget {
  const _Run({
    required this.text,
    required this.style,
    required this.overflow,
    required this.width,
    required this.textWidth,
    required this.height,
    required this.scale,
  });

  final String text;
  final TextStyle style;
  final double overflow;
  final double width;
  final double textWidth;
  final double height;
  final double scale;

  @override
  State<_Run> createState() => _RunState();
}

class _RunState extends State<_Run> with SingleTickerProviderStateMixin {
  double get _designOverflow => widget.overflow / widget.scale;

  /// Holds the position within a cycle. It ticks only while the text slides:
  /// the waits are timers, since a controller that sat still would still ask
  /// for a frame, and a frame costs a stick's GPU a redraw of the whole page.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: TvRunningTextMotion.cycle(_designOverflow),
  );

  Timer? _wait;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _wait?.cancel();
    _controller
      ..stop()
      ..value = 0;
    _wait = Timer(TvRunningTextMotion.wait, _slideForward);
  }

  void _slideForward() {
    final forward = TvRunningTextMotion.slideForward(_designOverflow);
    final cycle = TvRunningTextMotion.cycle(_designOverflow);
    _controller.value =
        TvRunningTextMotion.wait.inMicroseconds / cycle.inMicroseconds;
    _controller
        .animateTo(
          (TvRunningTextMotion.wait + forward).inMicroseconds /
              cycle.inMicroseconds,
        )
        .then((_) {
          _wait = Timer(TvRunningTextMotion.pauseAtEnd, _slideBack);
        });
  }

  void _slideBack() {
    final cycle = TvRunningTextMotion.cycle(_designOverflow);
    _controller.value =
        (cycle - TvRunningTextMotion.slideBack).inMicroseconds /
        cycle.inMicroseconds;
    _controller.animateTo(1).then((_) => _restart());
  }

  @override
  void didUpdateWidget(_Run oldWidget) {
    super.didUpdateWidget(oldWidget);
    final cycle = TvRunningTextMotion.cycle(_designOverflow);
    if (cycle != _controller.duration) {
      _controller.duration = cycle;
      _restart();
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final overflow = widget.overflow;
    final fadeStop = TvRunningTextMotion.fade * widget.scale / widget.width;

    return SizedBox(
      height: widget.height,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final elapsed = _controller.duration! * _controller.value;
            final offset =
                TvRunningTextMotion.offsetAt(elapsed, _designOverflow) *
                widget.scale;
            final hiddenAtStart = offset > _edgeTolerance;
            final hiddenAtEnd = offset < overflow - _edgeTolerance;

            return ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback:
                  (bounds) => LinearGradient(
                    colors: [
                      hiddenAtStart ? Colors.transparent : Colors.black,
                      Colors.black,
                      Colors.black,
                      hiddenAtEnd ? Colors.transparent : Colors.black,
                    ],
                    stops: [0, fadeStop, 1 - fadeStop, 1],
                  ).createShader(bounds),
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: 0,
                maxWidth: widget.textWidth,
                child: Transform.translate(
                  offset: Offset(-offset, 0),
                  child: child,
                ),
              ),
            );
          },
          child: Text(
            widget.text,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: widget.style,
          ),
        ),
      ),
    );
  }
}
