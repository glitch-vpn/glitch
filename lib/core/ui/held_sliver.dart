// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A box in a scroll that stays at the top while [held], under what is held
/// before it, and scrolls with the rest while not.
///
/// Its place in the scroll is the same either way, so a change of [held] moves
/// nothing after it, and [child] keeps its state, a caret included.
class HeldSliver extends SingleChildRenderObjectWidget {
  const HeldSliver({
    required this.held,
    required Widget super.child,
    this.edge,
    this.onExtentChanged,
    super.key,
  });

  final bool held;

  /// The line along the held box's foot, drawn once something has run under it.
  final BorderSide? edge;

  /// Told during layout.
  final VoidCallback? onExtentChanged;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHeldSliver(
    held: held,
    edge: edge,
    onExtentChanged: onExtentChanged,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) =>
      (renderObject as _RenderHeldSliver)
        ..held = held
        ..edge = edge
        ..onExtentChanged = onExtentChanged;
}

class _RenderHeldSliver extends RenderSliverSingleBoxAdapter {
  _RenderHeldSliver({
    required bool held,
    required BorderSide? edge,
    required this.onExtentChanged,
  }) : _held = held,
       _edge = edge;

  VoidCallback? onExtentChanged;

  /// The extent of the last layout.
  double? _extent;

  /// Something has run under the held box.
  bool _covers = false;

  bool _held;
  set held(bool value) {
    if (value == _held) return;
    _held = value;
    markNeedsLayout();
  }

  BorderSide? _edge;
  set edge(BorderSide? value) {
    if (value == _edge) return;
    _edge = value;
    markNeedsPaint();
  }

  @override
  double childMainAxisPosition(RenderBox child) =>
      _held ? 0 : super.childMainAxisPosition(child);

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.asBoxConstraints(), parentUsesSize: true);
    final extent = child.size.height;
    final previous = _extent;
    _extent = extent;
    if (extent != previous) onExtentChanged?.call();
    _covers =
        _held &&
        constraints.scrollOffset + constraints.overlap >
            precisionErrorTolerance;

    if (!_held) {
      // What has gone up grows or shrinks out of sight: the rows on screen stay.
      if (previous != null &&
          extent != previous &&
          constraints.scrollOffset >= previous) {
        geometry = SliverGeometry(scrollOffsetCorrection: extent - previous);
        return;
      }
      final painted = calculatePaintOffset(constraints, from: 0, to: extent);
      geometry = SliverGeometry(
        scrollExtent: extent,
        paintExtent: painted,
        cacheExtent: calculateCacheOffset(constraints, from: 0, to: extent),
        maxPaintExtent: extent,
        hitTestExtent: painted,
        hasVisualOverflow:
            extent > constraints.remainingPaintExtent ||
            constraints.scrollOffset > 0,
      );
      setChildParentData(child, constraints, geometry!);
      return;
    }

    geometry = SliverGeometry(
      scrollExtent: extent,
      paintOrigin: constraints.overlap,
      paintExtent: math.max(
        0,
        math.min(
          extent,
          constraints.remainingPaintExtent - constraints.overlap,
        ),
      ),
      layoutExtent:
          (extent - constraints.scrollOffset)
              .clamp(0, constraints.remainingPaintExtent)
              .toDouble(),
      maxPaintExtent: extent,
      maxScrollObstructionExtent: extent,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: extent),
      hasVisualOverflow: true,
    );
    (child.parentData! as SliverPhysicalParentData).paintOffset = Offset.zero;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final edge = _edge;
    if (edge == null || !geometry!.visible || !_covers) return;
    context.canvas.drawRect(
      Rect.fromLTWH(
        offset.dx,
        offset.dy + child!.size.height - edge.width,
        child!.size.width,
        edge.width,
      ),
      edge.toPaint()..style = PaintingStyle.fill,
    );
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_covers) config.addTagForChildren(RenderViewport.excludeFromScrolling);
  }
}
