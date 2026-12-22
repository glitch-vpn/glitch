// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Paints and hit-tests the [shownChildren] of a slotted box where its layout
/// placed them with [place].
mixin PlacedSlots<Slot>
    on RenderBox, SlottedContainerRenderObjectMixin<Slot, RenderBox> {
  void place(RenderBox child, Offset offset) =>
      (child.parentData! as BoxParentData).offset = offset;

  Offset _offsetOf(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  /// The children on screen; one that is laid out only to be measured is not
  /// among them, for the eye, the finger or a screen reader.
  Iterable<RenderBox> get shownChildren => children;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      shownChildren.forEach(visitor);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in shownChildren) {
      context.paintChild(child, offset + _offsetOf(child));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      shownChildren.any(
        (child) => result.addWithPaintOffset(
          offset: _offsetOf(child),
          position: position,
          hitTest:
              (result, transformed) =>
                  child.hitTest(result, position: transformed),
        ),
      );
}
