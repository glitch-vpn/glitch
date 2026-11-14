// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

enum BudgetedColumnSlot { stretching, fixed }

/// A column of two: [fixed] at its natural height under [stretching], which
/// takes what is left of [budget] but never less than [minimumHeight]. The
/// config editor stands here so it grows with its value until the container is
/// at its maximum, while what is under it (Paste, Supported formats) keeps its
/// place; below [minimumHeight] it stops giving way and the container's body
/// scrolls instead (F2, *Config editor*).
///
/// A null [budget] leaves [stretching] unbounded.
class BudgetedColumn
    extends SlottedMultiChildRenderObjectWidget<BudgetedColumnSlot, RenderBox> {
  const BudgetedColumn({
    required this.stretching,
    required this.fixed,
    required this.budget,
    required this.minimumHeight,
    super.key,
  });

  final Widget stretching;
  final Widget fixed;
  final double? budget;
  final double minimumHeight;

  @override
  Iterable<BudgetedColumnSlot> get slots => BudgetedColumnSlot.values;

  @override
  Widget? childForSlot(BudgetedColumnSlot slot) => switch (slot) {
    BudgetedColumnSlot.stretching => stretching,
    BudgetedColumnSlot.fixed => fixed,
  };

  @override
  SlottedContainerRenderObjectMixin<BudgetedColumnSlot, RenderBox>
  createRenderObject(BuildContext context) =>
      RenderBudgetedColumn(budget, minimumHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderBudgetedColumn renderObject,
  ) {
    renderObject
      ..budget = budget
      ..minimumHeight = minimumHeight;
  }
}

class RenderBudgetedColumn extends RenderBox
    with SlottedContainerRenderObjectMixin<BudgetedColumnSlot, RenderBox> {
  RenderBudgetedColumn(this._budget, this._minimumHeight);

  double? _budget;
  double _minimumHeight;

  set budget(double? value) {
    if (value == _budget) return;
    _budget = value;
    markNeedsLayout();
  }

  set minimumHeight(double value) {
    if (value == _minimumHeight) return;
    _minimumHeight = value;
    markNeedsLayout();
  }

  RenderBox get _stretching => childForSlot(BudgetedColumnSlot.stretching)!;
  RenderBox get _fixed => childForSlot(BudgetedColumnSlot.fixed)!;

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! BoxParentData) child.parentData = BoxParentData();
  }

  BoxConstraints _stretchingConstraints(double width, double fixedHeight) {
    final budget = _budget;
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight:
          budget == null
              ? double.infinity
              : math.max(_minimumHeight, budget - fixedHeight),
    );
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    _fixed.layout(
      BoxConstraints(minWidth: width, maxWidth: width),
      parentUsesSize: true,
    );
    _stretching.layout(
      _stretchingConstraints(width, _fixed.size.height),
      parentUsesSize: true,
    );
    (_stretching.parentData! as BoxParentData).offset = Offset.zero;
    (_fixed.parentData! as BoxParentData).offset = Offset(
      0,
      _stretching.size.height,
    );
    size = constraints.constrain(
      Size(width, _stretching.size.height + _fixed.size.height),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final tight = BoxConstraints(minWidth: width, maxWidth: width);
    final fixedHeight = _fixed.getDryLayout(tight).height;
    final stretchingHeight =
        _stretching
            .getDryLayout(_stretchingConstraints(width, fixedHeight))
            .height;
    return constraints.constrain(Size(width, stretchingHeight + fixedHeight));
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _stretching.getMinIntrinsicWidth(height),
    _fixed.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    _stretching.getMaxIntrinsicWidth(height),
    _fixed.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      _stretching.getMinIntrinsicHeight(width) +
      _fixed.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _stretching.getMaxIntrinsicHeight(width) +
      _fixed.getMaxIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [_stretching, _fixed]) {
      context.paintChild(
        child,
        (child.parentData! as BoxParentData).offset + offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_fixed, _stretching]) {
      final offset = (child.parentData! as BoxParentData).offset;
      final hit = result.addWithPaintOffset(
        offset: offset,
        position: position,
        hitTest:
            (result, transformed) =>
                child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}
