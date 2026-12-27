// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../layout/shell_mode.dart';
import 'glitch_prefix_extent_list.dart';

/// Where a head stands in its list: from [start], [extent] tall. It holds at
/// the top of the view until the last of its rows, which ends at [rowsEnd],
/// has gone up behind it. A head whose [rowsEnd] is its own end never holds.
@immutable
class HeldHeadPlace {
  const HeldHeadPlace({
    required this.start,
    required this.extent,
    required this.rowsEnd,
  });

  final double start;
  final double extent;
  final double rowsEnd;

  /// Whether the head stands at the top, off its own place, at [scrollOffset].
  bool heldAt(double scrollOffset) =>
      scrollOffset > start &&
      scrollOffset < rowsEnd &&
      rowsEnd > start + extent;

  /// How far below the top of the view the head stands at [scrollOffset]:
  /// its rows' end takes a held head up with it.
  double topAt(double scrollOffset) =>
      heldAt(scrollOffset)
          ? math.min(0, rowsEnd - extent - scrollOffset)
          : start - scrollOffset;

  @override
  bool operator ==(Object other) =>
      other is HeldHeadPlace &&
      other.start == start &&
      other.extent == extent &&
      other.rowsEnd == rowsEnd;

  @override
  int get hashCode => Object.hash(start, extent, rowsEnd);
}

/// The scroll behaviour of a list with heads held over its rows: no indicator
/// at its ends, since Android's stretches the whole view and the heads would
/// move with it. The list takes it as its own, so a list inside it, across it,
/// keeps its indicator. An indicator told no by its notification still
/// stretches as a finger is lifted at speed, so the list has none.
ScrollBehavior stillAtListEnds(BuildContext context) {
  final behavior = ScrollConfiguration.of(context);
  final mode = context.shellMode;
  // The desktop has no indicator, and its content panel draws a list's fades
  // where one would stand.
  final inContentPanel = mode.isDesktopScope && !mode.isTelevision;
  return inContentPanel ? behavior : behavior.copyWith(overscroll: false);
}

/// The [list] with [heads], those of its heads that are needed where it is
/// scrolled to, over the blank room it leaves for them. A head is one widget
/// wherever it stands, so its focus, its hover and a rename in it go on while
/// the list scrolls under it.
class SliverHeldHeads extends MultiChildRenderObjectWidget {
  SliverHeldHeads({
    required Widget list,
    required List<Widget> heads,
    required this.places,
    required this.background,
    super.key,
  }) : assert(heads.length == places.length, 'Every head has its place'),
       super(children: [...heads, list]);

  final List<HeldHeadPlace> places;

  /// What a held head stands on, so the rows pass behind it unseen.
  final Color background;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeldHeads(places: places, background: background);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderHeldHeads)
      ..places = places
      ..background = background;
  }
}

class _HeldHeadParentData extends ParentData
    with ContainerParentDataMixin<RenderObject> {
  double top = 0;
}

class _RenderHeldHeads extends RenderSliver
    with
        ContainerRenderObjectMixin<RenderObject, _HeldHeadParentData>,
        RenderSliverHelpers {
  _RenderHeldHeads({
    required List<HeldHeadPlace> places,
    required Color background,
  }) : _places = places,
       _background = background;

  List<HeldHeadPlace> _places;
  set places(List<HeldHeadPlace> value) {
    if (listEquals(_places, value)) return;
    _places = value;
    markNeedsLayout();
  }

  Color _background;
  set background(Color value) {
    if (_background == value) return;
    _background = value;
    markNeedsPaint();
  }

  /// The head that is off its own place, and where it is.
  RenderBox? _held;
  HeldHeadPlace? _heldPlace;

  RenderSliver get _list => lastChild! as RenderSliver;

  Iterable<RenderBox> get _heads sync* {
    for (
      var child = firstChild!;
      child != lastChild;
      child = childAfter(child)!
    ) {
      yield child as RenderBox;
    }
  }

  static double _topOf(RenderObject head) =>
      (head.parentData! as _HeldHeadParentData).top;

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! _HeldHeadParentData) {
      child.parentData = _HeldHeadParentData();
    }
  }

  @override
  void performLayout() {
    assert(
      constraints.axisDirection == AxisDirection.down &&
          constraints.growthDirection == GrowthDirection.forward,
      'Heads hold at the top of a list that goes down',
    );
    _list.layout(constraints, parentUsesSize: true);
    geometry = _list.geometry;
    _held = null;
    _heldPlace = null;
    var index = 0;
    for (final head in _heads) {
      final place = _places[index++];
      head.layout(
        BoxConstraints.tightFor(
          width: constraints.crossAxisExtent,
          height: place.extent,
        ),
      );
      (head.parentData! as _HeldHeadParentData).top = place.topAt(
        constraints.scrollOffset,
      );
      if (place.heldAt(constraints.scrollOffset)) {
        _held = head;
        _heldPlace = place;
      }
    }
  }

  bool _isAt(RenderBox head, double position) =>
      _topOf(head) <= position && position < _topOf(head) + head.size.height;

  bool _between(RenderBox head, double from, double to) {
    final top = _topOf(head);
    return top < to && top + head.size.height > from;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!geometry!.visible) return;
    final list = _list;
    if (list is RenderPrefixExtentList && list.isOnTheWay) {
      // Each head goes among its rows.
      list.headsOnTheWay = {
        for (final (index, head) in _heads.indexed)
          if (head != _held) list.indexStartingAt(_places[index].start): head,
      };
      context.paintChild(list, offset);
    } else {
      // A head in its own place goes under the rows, whose focus ring may stand
      // out over it. The held one covers them.
      for (final head in _heads) {
        if (head == _held || !_between(head, 0, geometry!.paintExtent)) {
          continue;
        }
        context.paintChild(head, offset + Offset(0, _topOf(head)));
      }
      context.paintChild(list, offset);
    }
    if (_held case final held?) {
      final place = offset + Offset(0, _topOf(held));
      context.canvas.drawRect(place & held.size, Paint()..color = _background);
      context.paintChild(held, place);
    }
  }

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    bool hits(RenderBox head) => hitTestBoxChild(
      BoxHitTestResult.wrap(result),
      head,
      mainAxisPosition: mainAxisPosition,
      crossAxisPosition: crossAxisPosition,
    );
    if (_held case final held? when _isAt(held, mainAxisPosition)) {
      hits(held);
      // The row behind a held head is out of sight and takes no press.
      return true;
    }
    for (final head in _heads) {
      if (_isAt(head, mainAxisPosition) && hits(head)) return true;
    }
    return _list.hitTest(
      result,
      mainAxisPosition: mainAxisPosition,
      crossAxisPosition: crossAxisPosition,
    );
  }

  @override
  double childMainAxisPosition(RenderObject child) =>
      child == lastChild ? 0 : _topOf(child);

  /// A held head is in view where it is, whatever its own place: asked to show
  /// it, the list stays, past the room [SliverHeldHeadRoom] keeps. One the next
  /// head is pushing out comes back whole.
  @override
  double? childScrollOffset(RenderObject child) {
    if (child == lastChild) return 0;
    return constraints.scrollOffset +
        _topOf(child) +
        (child == _held ? _heldPlace!.extent : 0);
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    transform.translateByDouble(0, childMainAxisPosition(child), 0, 1);
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    visitor(_list);
    final from = constraints.cacheOrigin;
    for (final head in _heads) {
      if (_between(head, from, from + constraints.remainingCacheExtent)) {
        visitor(head);
      }
    }
  }

  /// A row behind the held head is as hidden as one scrolled out.
  @override
  Rect? describeApproximatePaintClip(RenderObject child) {
    final held = _held;
    if (child != lastChild || held == null) return null;
    return Rect.fromLTRB(
      0,
      _topOf(held) + held.size.height,
      constraints.crossAxisExtent,
      math.max(_topOf(held) + held.size.height, geometry!.paintExtent),
    );
  }

  /// A hidden row is still among those a screen reader can move to.
  @override
  Rect? describeSemanticsClip(RenderObject? child) {
    if (child != lastChild || _held == null) return null;
    return Rect.fromLTWH(
      0,
      constraints.cacheOrigin,
      constraints.crossAxisExtent,
      constraints.remainingCacheExtent,
    );
  }
}

/// Room for a held head at the top of the view, put before the list in its
/// scroll view: a row asked into view stops below the head. It takes no place
/// in the scroll.
class SliverHeldHeadRoom extends LeafRenderObjectWidget {
  const SliverHeldHeadRoom({required this.extent, super.key});

  final double extent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeldHeadRoom(extent);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHeldHeadRoom).extent = extent;
}

class _RenderHeldHeadRoom extends RenderSliver {
  _RenderHeldHeadRoom(this._extent);

  double _extent;
  set extent(double value) {
    if (_extent == value) return;
    _extent = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    geometry = SliverGeometry(maxScrollObstructionExtent: _extent);
  }
}
