// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lets a pointer that lands within [minimum] of the child's centre reach it,
/// without the layout growing: an icon-btn is 32 on the phone and has a 48 hit
/// area (F1), so icon-btns 16 apart have areas that meet and none that covers
/// a neighbour. The reach stops where a parent's own bounds stop, since a
/// parent drops a pointer outside them before the child sees it.
class GlitchHitArea extends SingleChildRenderObjectWidget {
  const GlitchHitArea({required this.minimum, required Widget child, super.key})
    : super(child: child);

  /// The side of the square that reaches the child.
  final double minimum;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHitArea(minimum);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHitArea).minimum = minimum;
}

class _RenderHitArea extends RenderProxyBox {
  _RenderHitArea(this._minimum);

  double _minimum;

  set minimum(double value) {
    if (_minimum == value) return;
    _minimum = value;
    markNeedsLayout();
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;

    final reach = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: _minimum > size.width ? _minimum : size.width,
      height: _minimum > size.height ? _minimum : size.height,
    );
    if (!reach.contains(position)) return false;

    // The child sees the touch at its centre, wherever in the area it fell.
    final center = size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(center),
      position: center,
      hitTest: (result, position) => super.hitTest(result, position: position),
    );
  }
}
