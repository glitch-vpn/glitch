// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'row_order_hold.dart';
import 'row_order_move.dart';

/// A [SliverVariedExtentList] that holds where each child starts.
///
/// Flutter's list adds up the extents of every child before an index each time
/// it needs that child's offset, so laying out the rows at the end of a list
/// of thousands reads most extents once per row. This one is given the offsets
/// once and finds a child at an offset by search.
class SliverPrefixExtentList extends SliverVariedExtentList {
  /// [offsets] holds one more entry than the list has children: the start of
  /// each child, then the end of the last.
  SliverPrefixExtentList({
    required this.offsets,
    required super.delegate,
    this.orderMove,
    this.ground,
    super.key,
  }) : super(
         itemExtentBuilder:
             (index, _) =>
                 index < offsets.length - 1
                     ? offsets[index + 1] - offsets[index]
                     : null,
       );

  final Float64List offsets;

  /// The way of the rows to a new order; null for a list that has none.
  final RowOrderMove? orderMove;

  /// What a row on its way stands on, over the rows it passes.
  final Color? ground;

  @override
  RenderSliverVariedExtentList createRenderObject(BuildContext context) =>
      RenderPrefixExtentList(
        childManager: context as SliverMultiBoxAdaptorElement,
        itemExtentBuilder: itemExtentBuilder,
        offsets: offsets,
        orderMove: orderMove,
        ground: ground,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliverVariedExtentList renderObject,
  ) {
    (renderObject as RenderPrefixExtentList)
      ..itemExtentBuilder = itemExtentBuilder
      ..offsets = offsets
      ..orderMove = orderMove
      ..ground = ground;
  }
}

/// Lays every row out at its own place, and while a [RowOrderMove] runs paints
/// the rows on their way there. The rows that leave the view were built before
/// the change and stay until it ends; nothing else is built for it, and the rows
/// about the view only after it: the frame of the change has enough to build.
class RenderPrefixExtentList extends RenderSliverVariedExtentList {
  RenderPrefixExtentList({
    required super.childManager,
    required super.itemExtentBuilder,
    required Float64List offsets,
    RowOrderMove? orderMove,
    Color? ground,
  }) : _offsets = offsets,
       _orderMove = orderMove,
       _ground = ground;

  Float64List _offsets;
  set offsets(Float64List value) {
    if (identical(_offsets, value)) return;
    _offsets = value;
    markNeedsLayout();
  }

  RowOrderMove? _orderMove;
  set orderMove(RowOrderMove? value) {
    if (_orderMove == value) return;
    if (attached) _orderMove?.clock.removeListener(_onMove);
    _orderMove = value;
    if (attached) _orderMove?.clock.addListener(_onMove);
    markNeedsLayout();
  }

  Color? _ground;
  set ground(Color? value) {
    if (_ground == value) return;
    _ground = value;
    markNeedsPaint();
  }

  /// The rows that were in sight before the change and would not have stayed
  /// built without it.
  final _kept = <RenderBox>{};

  /// Whether the last layout left out the rows about the view.
  bool _laidInSightAlone = false;
  SliverConstraints? _inSightAlone;

  @override
  SliverConstraints get constraints => _inSightAlone ?? super.constraints;

  void _onMove() {
    final paints = _orderMove?.paints ?? false;
    if (paints) {
      markNeedsPaint();
    } else if (_kept.isNotEmpty || _laidInSightAlone) {
      _letGo();
      markNeedsLayout();
    }
  }

  void _letGo() {
    for (final child in _kept) {
      if (child.parent == this) _dataOf(child).keepAlive = false;
    }
    _kept.clear();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _orderMove?.clock.addListener(_onMove);
  }

  @override
  void detach() {
    _orderMove?.clock.removeListener(_onMove);
    super.detach();
  }

  static SliverMultiBoxAdaptorParentData _dataOf(RenderBox child) =>
      child.parentData! as SliverMultiBoxAdaptorParentData;

  double _extentAt(int index) => _offsets[index + 1] - _offsets[index];

  /// Where in the view a list with [constraints] starts.
  static double startInView(SliverConstraints constraints) =>
      constraints.viewportMainAxisExtent -
      constraints.remainingPaintExtent -
      constraints.scrollOffset;

  @override
  void performLayout() {
    final move = _orderMove;
    _laidInSightAlone = move != null && move.paints;
    if (move != null && move.paints) {
      _inSightAlone = constraints.copyWith(
        cacheOrigin: 0,
        remainingCacheExtent: constraints.remainingPaintExtent,
      );
      visitChildren((child) {
        final data = _dataOf(child as RenderBox);
        final index = data.index!;
        if (data.keepAlive ||
            index >= _offsets.length - 1 ||
            !move.wasInSight(index, _extentAt(index))) {
          return;
        }
        data.keepAlive = true;
        _kept.add(child);
      });
    }
    super.performLayout();
    _inSightAlone = null;
  }

  /// The child that starts at [offset].
  int indexStartingAt(double offset) => lowerBound(_offsets, offset);

  bool get isOnTheWay => _orderMove?.paints ?? false;

  /// The list's heads that another draws, by their index. Whoever does gives
  /// them here before it paints the list: on their way they go among its rows.
  Map<int, RenderBox> headsOnTheWay = const {};

  @override
  void paint(PaintingContext context, Offset offset) =>
      isOnTheWay
          ? _paintOnTheWay(context, offset)
          : super.paint(context, offset);

  void _paintOnTheWay(PaintingContext context, Offset offset) {
    final move = _orderMove!;
    final start = startInView(constraints);
    final rows = <({int index, RenderBox box, double top, double over})>[];
    void add(int index, RenderBox box) {
      if (index >= _offsets.length - 1) return;
      final extent = _extentAt(index);
      final place = move.of(index, start + _offsets[index], extent);
      if (place == null) return;
      rows.add((
        index: index,
        box: box,
        top: place.top - start - constraints.scrollOffset,
        over: place.over,
      ));
    }

    visitChildren((child) => add(_dataOf(child as RenderBox).index!, child));
    headsOnTheWay.forEach(add);
    int rank(int index) => move.foremost.indexOf(index);
    rows.sort((one, other) {
      final byRank = rank(one.index).compareTo(rank(other.index));
      return byRank != 0 ? byRank : one.over.compareTo(other.over);
    });

    final plate = Paint()..color = _ground!;
    for (final (:index, :box, :top, :over) in rows) {
      final place = offset + Offset(0, top);
      if (over > 0) {
        context.canvas.drawRect(
          place &
              Size(constraints.crossAxisExtent, _extentAt(index) + move.gap),
          plate,
        );
      }
      context.paintChild(box, place);
    }
  }

  /// While the order has just changed the list takes the press itself, and no
  /// row lights up under the pointer.
  @override
  bool hitTest(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    if (!(_orderMove?.runs ?? false)) {
      return super.hitTest(
        result,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      );
    }
    if (mainAxisPosition < 0 ||
        mainAxisPosition >= geometry!.hitTestExtent ||
        crossAxisPosition < 0 ||
        crossAxisPosition >= constraints.crossAxisExtent) {
      return false;
    }
    result.add(
      SliverHitTestEntry(
        this,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      ),
    );
    return true;
  }

  @override
  void handleEvent(PointerEvent event, SliverHitTestEntry entry) {
    final move = _orderMove;
    if (move == null) return;
    if (event is PointerDownEvent) {
      if (move.runs) {
        move.clock.settle();
      } else {
        RowOrderHold.instance.hold((this, event.pointer));
      }
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      RowOrderHold.instance.release((this, event.pointer));
    }
  }

  @override
  double indexToLayoutOffset(double itemExtent, int index) =>
      _offsets[index.clamp(0, _offsets.length - 1)];

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset, double itemExtent) =>
      _indexAt(scrollOffset);

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset, double itemExtent) =>
      _indexAt(scrollOffset);

  @override
  double computeMaxScrollOffset(
    SliverConstraints constraints,
    double itemExtent,
  ) => _offsets.last;

  /// The total is known, so a layout never extrapolates it from the children
  /// it holds.
  @override
  double estimateMaxScrollOffset(
    SliverConstraints constraints, {
    int? firstIndex,
    int? lastIndex,
    double? leadingScrollOffset,
    double? trailingScrollOffset,
  }) => _offsets.last;

  /// The child whose end is the first at or past [scrollOffset].
  int _indexAt(double scrollOffset) {
    if (scrollOffset == 0.0) return 0;
    var low = 0;
    var high = _offsets.length - 1;
    while (low < high) {
      final middle = (low + high) >> 1;
      if (_offsets[middle] >= scrollOffset) {
        high = middle;
      } else {
        low = middle + 1;
      }
    }
    return low - 1 < 0 ? 0 : low - 1;
  }
}
