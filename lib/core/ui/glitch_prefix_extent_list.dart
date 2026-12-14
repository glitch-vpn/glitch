// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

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
    super.key,
  }) : super(
         itemExtentBuilder:
             (index, _) =>
                 index < offsets.length - 1
                     ? offsets[index + 1] - offsets[index]
                     : null,
       );

  final Float64List offsets;

  @override
  RenderSliverVariedExtentList createRenderObject(BuildContext context) =>
      _RenderPrefixExtentList(
        childManager: context as SliverMultiBoxAdaptorElement,
        itemExtentBuilder: itemExtentBuilder,
        offsets: offsets,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliverVariedExtentList renderObject,
  ) {
    (renderObject as _RenderPrefixExtentList)
      ..itemExtentBuilder = itemExtentBuilder
      ..offsets = offsets;
  }
}

class _RenderPrefixExtentList extends RenderSliverVariedExtentList {
  _RenderPrefixExtentList({
    required super.childManager,
    required super.itemExtentBuilder,
    required Float64List offsets,
  }) : _offsets = offsets;

  Float64List _offsets;
  set offsets(Float64List value) {
    if (identical(_offsets, value)) return;
    _offsets = value;
    markNeedsLayout();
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
