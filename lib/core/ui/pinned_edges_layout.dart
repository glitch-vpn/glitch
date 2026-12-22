// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'placed_slots.dart';

enum PinnedEdgesSlot { header, body, footer }

/// A body that scrolls between a pinned [header] and a pinned [footer], as tall
/// as the three are together. The header takes its natural height; the footer
/// takes its own up to [footerMaxHeight] and never more than half of what the
/// header leaves, so the body always keeps the other half.
class PinnedEdgesLayout
    extends SlottedMultiChildRenderObjectWidget<PinnedEdgesSlot, RenderBox> {
  const PinnedEdgesLayout({
    required this.header,
    required this.body,
    this.footer,
    this.footerMaxHeight = double.infinity,
    super.key,
  });

  final Widget header;
  final Widget body;
  final Widget? footer;
  final double footerMaxHeight;

  @override
  Iterable<PinnedEdgesSlot> get slots => PinnedEdgesSlot.values;

  @override
  Widget? childForSlot(PinnedEdgesSlot slot) => switch (slot) {
    PinnedEdgesSlot.header => header,
    PinnedEdgesSlot.body => body,
    PinnedEdgesSlot.footer => footer,
  };

  @override
  RenderPinnedEdgesLayout createRenderObject(BuildContext context) =>
      RenderPinnedEdgesLayout(footerMaxHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderPinnedEdgesLayout renderObject,
  ) {
    renderObject.footerMaxHeight = footerMaxHeight;
  }
}

class RenderPinnedEdgesLayout extends RenderBox
    with
        SlottedContainerRenderObjectMixin<PinnedEdgesSlot, RenderBox>,
        PlacedSlots<PinnedEdgesSlot> {
  RenderPinnedEdgesLayout(this._footerMaxHeight);

  double _footerMaxHeight;

  set footerMaxHeight(double value) {
    if (value == _footerMaxHeight) return;
    _footerMaxHeight = value;
    markNeedsLayout();
  }

  RenderBox get _header => childForSlot(PinnedEdgesSlot.header)!;
  RenderBox get _body => childForSlot(PinnedEdgesSlot.body)!;
  RenderBox? get _footer => childForSlot(PinnedEdgesSlot.footer);

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final room = constraints.maxHeight;

    double layOut(RenderBox child, BoxConstraints childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size.height;
    }

    final headerHeight = layOut(_header, BoxConstraints.tightFor(width: width));
    final underHeader = math.max(0.0, room - headerHeight);
    final footerHeight = switch (_footer) {
      null => 0.0,
      final footer => layOut(
        footer,
        BoxConstraints(
          minWidth: width,
          maxWidth: width,
          maxHeight: math.min(_footerMaxHeight, underHeader / 2),
        ),
      ),
    };
    final bodyHeight = layOut(
      _body,
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: underHeader - footerHeight,
      ),
    );

    place(_header, Offset.zero);
    place(_body, Offset(0, headerHeight));
    if (_footer case final footer?) {
      place(footer, Offset(0, headerHeight + bodyHeight));
    }
    size = constraints.constrain(
      Size(width, headerHeight + bodyHeight + footerHeight),
    );
  }
}
