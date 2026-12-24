// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';

/// Home with the button while a subscription has brought no servers: the
/// [connect] over the [words], and the subscription's [row] at the foot
/// (SM79), or under the words where [rowUnderWords] (SS57).
///
/// The words and the row stand whole first. The picture above them gives way: to
/// [smallConnect] of its size (SM82), then altogether (SM84), since it cannot be
/// pressed here, and what still does not fit scrolls. While it stops a session,
/// [connectStays], and the page scrolls under it.
class EmptySubscriptionLayout extends StatelessWidget {
  const EmptySubscriptionLayout({
    required this.connect,
    required this.words,
    required this.row,
    this.connectStays = false,
    this.rowUnderWords = false,
    super.key,
  });

  /// F4's smaller slot over its larger one, 151.9 of 217.
  static const smallConnect = 0.7;

  final Widget connect;
  final Widget words;
  final Widget row;
  final bool connectStays;
  final bool rowUnderWords;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder:
        (context, constraints) => SingleChildScrollView(
          child: _WordsFirst(
            height: constraints.maxHeight,
            gap: context.tokens.metrics.spacingLg,
            connectStays: connectStays,
            rowUnderWords: rowUnderWords,
            children: [
              FittedBox(
                child: ConstrainedBox(
                  // The connection's state under Connect takes the page's width.
                  constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                  child: connect,
                ),
              ),
              words,
              row,
            ],
          ),
        ),
  );
}

class _WordsFirst extends MultiChildRenderObjectWidget {
  const _WordsFirst({
    required this.height,
    required this.gap,
    required this.connectStays,
    required this.rowUnderWords,
    required super.children,
  });

  final double height;
  final double gap;
  final bool connectStays;
  final bool rowUnderWords;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWordsFirst(
    height,
    gap,
    connectStays: connectStays,
    rowUnderWords: rowUnderWords,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderWordsFirst renderObject,
  ) =>
      renderObject
        ..height = height
        ..gap = gap
        ..connectStays = connectStays
        ..rowUnderWords = rowUnderWords;
}

class _WordsFirstParentData extends ContainerBoxParentData<RenderBox> {}

/// Its children are the picture, the words and the row, in that order.
class _RenderWordsFirst extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _WordsFirstParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _WordsFirstParentData> {
  _RenderWordsFirst(
    this._height,
    this._gap, {
    required bool connectStays,
    required bool rowUnderWords,
  }) : _connectStays = connectStays,
       _rowUnderWords = rowUnderWords;

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  bool _connectStays;
  set connectStays(bool value) {
    if (value == _connectStays) return;
    _connectStays = value;
    markNeedsLayout();
  }

  bool _rowUnderWords;
  set rowUnderWords(bool value) {
    if (value == _rowUnderWords) return;
    _rowUnderWords = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _WordsFirstParentData) {
      child.parentData = _WordsFirstParentData();
    }
  }

  @override
  void performLayout() {
    final connect = firstChild!;
    final words = childAfter(connect)!;
    final row = lastChild!;
    final width = constraints.maxWidth;
    final loose = BoxConstraints(maxWidth: width);

    words.layout(loose, parentUsesSize: true);
    row.layout(loose, parentUsesSize: true);
    connect.layout(loose, parentUsesSize: true);

    final standing = words.size.height + _gap + row.size.height;
    final room = _height - standing - _gap;
    final whole = connect.size;
    final small = whole * EmptySubscriptionLayout.smallConnect;
    final drawn =
        whole.height <= room
            ? whole
            : _connectStays || small.height <= room
            ? small
            : Size.zero;
    if (drawn != whole) {
      connect.layout(BoxConstraints.tight(drawn), parentUsesSize: true);
    }

    final picture = drawn.isEmpty ? 0.0 : drawn.height + _gap;
    final height = math.max(_height, picture + standing);
    final centred =
        picture +
        words.size.height +
        (_rowUnderWords ? _gap + row.size.height : 0);
    final within = _rowUnderWords ? height : height - _gap - row.size.height;
    final top = (within - centred) / 2;

    void place(RenderBox child, double y) =>
        (child.parentData! as _WordsFirstParentData).offset = Offset(
          (width - child.size.width) / 2,
          y,
        );

    place(connect, top);
    place(words, top + picture);
    place(
      row,
      _rowUnderWords
          ? top + picture + words.size.height + _gap
          : height - row.size.height,
    );
    size = constraints.constrain(Size(width, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
