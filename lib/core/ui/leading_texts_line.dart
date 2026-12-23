// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A row's line: a lead, the texts, a control and a trail, in that order; an
/// absent one is an empty box. The control is measured here, since its width is
/// its own, and takes a line under the texts where it would leave them less
/// than [minimumTextsWidth]. Where the lead and the trail alone leave less and
/// the whole width does not, the texts take the whole width under them.
class LeadingTextsLine extends MultiChildRenderObjectWidget {
  const LeadingTextsLine({
    required this.minimumTextsWidth,
    required this.gap,
    required this.textDirection,
    required super.children,
    super.key,
  });

  final double minimumTextsWidth;
  final double gap;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLeadingTextsLine(minimumTextsWidth, gap, textDirection);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderLeadingTextsLine).configure(
        minimumTextsWidth,
        gap,
        textDirection,
      );
}

class _LineParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderLeadingTextsLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _LineParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _LineParentData> {
  _RenderLeadingTextsLine(
    this._minimumTextsWidth,
    this._gap,
    this._textDirection,
  );

  double _minimumTextsWidth;
  double _gap;
  TextDirection _textDirection;

  void configure(
    double minimumTextsWidth,
    double gap,
    TextDirection direction,
  ) {
    if (_minimumTextsWidth == minimumTextsWidth &&
        _gap == gap &&
        _textDirection == direction) {
      return;
    }
    _minimumTextsWidth = minimumTextsWidth;
    _gap = gap;
    _textDirection = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _LineParentData) {
      child.parentData = _LineParentData();
    }
  }

  Size _layout(
    BoxConstraints constraints,
    ChildLayouter layout, {
    required bool place,
  }) {
    final leading = firstChild!;
    final texts = childAfter(leading)!;
    final control = childAfter(texts)!;
    final trailing = lastChild!;
    final width = constraints.maxWidth;
    final loose = constraints.loosen();
    final leadingSize = layout(leading, loose);
    final controlSize = layout(control, loose);
    final trailingSize = layout(trailing, loose);
    final headingWidth = width - leadingSize.width - trailingSize.width;
    final controlReach = controlSize.width == 0 ? 0 : _gap + controlSize.width;
    final inlineWidth = headingWidth - controlReach;
    final below = controlReach > 0 && inlineWidth < _minimumTextsWidth;
    final under =
        headingWidth < _minimumTextsWidth && _minimumTextsWidth <= width;
    final textsSize = layout(
      texts,
      loose.tighten(
        width: math.max(
          0,
          under
              ? width
              : below
              ? headingWidth
              : inlineWidth,
        ),
      ),
    );
    final glyphsHeight = math.max(leadingSize.height, trailingSize.height);
    final headingHeight =
        under
            ? glyphsHeight + _gap + textsSize.height
            : math.max(textsSize.height, glyphsHeight);
    final height = constraints.constrainHeight(
      below || under
          ? headingHeight + (below ? _gap + controlSize.height : 0)
          : math.max(headingHeight, controlSize.height),
    );
    if (place) {
      void position(RenderBox child, double start, double top) {
        final left =
            _textDirection == TextDirection.ltr
                ? start
                : width - start - child.size.width;
        (child.parentData! as _LineParentData).offset = Offset(left, top);
      }

      final lineHeight = below || under ? headingHeight : height;
      final glyphsLine = under ? glyphsHeight : lineHeight;
      position(leading, 0, (glyphsLine - leadingSize.height) / 2);
      position(
        texts,
        under ? 0 : leadingSize.width,
        under ? glyphsHeight + _gap : (lineHeight - textsSize.height) / 2,
      );
      position(
        trailing,
        width - trailingSize.width,
        (glyphsLine - trailingSize.height) / 2,
      );
      position(
        control,
        width - controlSize.width - (below || under ? 0 : trailingSize.width),
        below ? headingHeight + _gap : (height - controlSize.height) / 2,
      );
    }
    return Size(width, height);
  }

  @override
  void performLayout() =>
      size = _layout(constraints, ChildLayoutHelper.layoutChild, place: true);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild, place: false);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
