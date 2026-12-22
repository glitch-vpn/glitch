// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lets a pointer near a [GlitchTapReachTarget] inside [child] reach it where
/// the target's own line is lower than its hit area. `GlitchHitArea` reaches
/// only as far as every parent's bounds do; here the reach is this widget's
/// bounds, so it wraps the line and the room around it that nothing else takes.
/// A line near an edge of that room keeps the whole reach: it moves inwards.
class GlitchTapReach extends SingleChildRenderObjectWidget {
  const GlitchTapReach({required Widget child, super.key})
    : super(child: child);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTapReach();
}

/// The control a [GlitchTapReach] around it brings pointers to, from [minimum]
/// across its centre.
class GlitchTapReachTarget extends SingleChildRenderObjectWidget {
  const GlitchTapReachTarget({
    required this.minimum,
    required Widget child,
    super.key,
  }) : super(child: child);

  final double minimum;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTapReachTarget(minimum);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTapReachTarget).minimum = minimum;
}

class _RenderTapReach extends RenderProxyBox {
  _RenderTapReachTarget? target;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (target case final target? when size.contains(position)) {
      final drawn = MatrixUtils.transformRect(
        target.getTransformTo(this),
        Offset.zero & target.size,
      );
      final reachSize = Size(
        max(drawn.width, target.minimum),
        max(drawn.height, target.minimum),
      );
      final reach =
          Offset(
            _within(drawn.center.dx, reachSize.width, size.width),
            _within(drawn.center.dy, reachSize.height, size.height),
          ) &
          reachSize;
      if (reach.contains(position)) {
        // The target sees the touch at its centre, wherever it fell.
        final center = target.size.center(Offset.zero);
        return result.addWithRawTransform(
          transform: MatrixUtils.forceToPoint(center),
          position: center,
          hitTest:
              (result, position) => target.hitTest(result, position: position),
        );
      }
    }
    return super.hitTest(result, position: position);
  }
}

/// A span longer than [room] starts at its edge.
double _within(double center, double extent, double room) =>
    (center - extent / 2).clamp(0.0, max(0.0, room - extent));

class _RenderTapReachTarget extends RenderProxyBox {
  _RenderTapReachTarget(this.minimum);

  double minimum;
  _RenderTapReach? _region;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    RenderObject? ancestor = parent;
    while (ancestor != null && ancestor is! _RenderTapReach) {
      ancestor = ancestor.parent;
    }
    _region = (ancestor as _RenderTapReach?)?..target = this;
  }

  @override
  void detach() {
    if (identical(_region?.target, this)) _region?.target = null;
    _region = null;
    super.detach();
  }
}
