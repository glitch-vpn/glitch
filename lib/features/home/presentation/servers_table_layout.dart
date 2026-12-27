// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/row_order_move.dart';
import 'held_page_head.dart';

/// Where each line of the servers table stands: Auto, the providers' rows and
/// the lines under them.
class ServersTableLayout implements ListedRows {
  ServersTableLayout({
    required this.keys,
    required List<double> extents,
    required this.heads,
    required this.headHeight,
    required this.rowHeight,
    required this.groupGap,
  }) : assert(keys.length == extents.length, 'Every line has its extent'),
       _offsets = Float64List(extents.length + 1),
       _headAt = {for (final head in heads) head.index: head} {
    for (final (index, extent) in extents.indexed) {
      _offsets[index + 1] = _offsets[index] + extent;
    }
  }

  /// Names each line through a change of the others.
  final List<LocalKey> keys;

  /// The providers' rows. The one over the lines in view holds at the top.
  final List<LazyRowHead> heads;
  final double headHeight;
  final double rowHeight;

  /// The room at the end of a group's last line, and of Auto.
  final double groupGap;

  /// The start of each line, then the end of the last.
  final Float64List _offsets;
  final Map<int, LazyRowHead> _headAt;

  @override
  double get drawnExtent => _offsets.last;

  bool _isRow(int index) =>
      heads.isNotEmpty &&
      index > heads.first.index &&
      !_headAt.containsKey(index);

  static bool _isOpen(LazyRowHead head) => head.end > head.index + 1;

  /// How much of the view's top the held row of a provider takes from the line
  /// at [index].
  double _covered(int index) => _isRow(index) ? headHeight : 0;

  /// Where the line at [index] ends, without the gap after its group.
  double _drawnEnd(int index) {
    final endsGroup =
        index + 1 == keys.length || _headAt.containsKey(index + 1);
    return _offsets[index + 1] - (endsGroup ? groupGap : 0);
  }

  @override
  ListedPlace? placeOf(Key key, {required bool headsHold}) {
    final index = keys.indexWhere((line) => line == key);
    return index < 0
        ? null
        : (
          top: _offsets[index],
          height: _drawnEnd(index) - _offsets[index],
          covered: _covered(index),
        );
  }

  /// The first line in sight, and the first server's. Without one, [row] is
  /// null; [last] is the line the look ended on.
  ({int first, int? row, int last}) _inSight(double offset, double viewport) {
    int? first;
    var index = 0;
    for (; index < keys.length; index++) {
      if (_offsets[index] >= offset + viewport) break;
      if (_drawnEnd(index) <= offset + _covered(index)) continue;
      first ??= index;
      if (_isRow(index)) return (first: first, row: index, last: index);
    }
    return (first: first ?? index, row: null, last: index - 1);
  }

  /// A provider in sight that was folded or opened keeps its row in place, at
  /// the top where the row held. Otherwise the first server in sight does, or
  /// its place where its provider has a new order, and where no provider in
  /// sight is open, the first line.
  @override
  double offsetFrom(
    ServersTableLayout before,
    double offset, {
    required double viewport,
    required bool headsHold,
  }) {
    final indexOf = {for (final (index, key) in keys.indexed) key: index};
    final sight = before._inSight(offset, viewport);

    for (final head in before.heads) {
      if (head.index > sight.last) break;
      if (before._drawnEnd(head.end - 1) <= offset) continue;
      final index = indexOf[before.keys[head.index]];
      if (index == null || _isOpen(_headAt[index]!) == _isOpen(head)) continue;
      final under = math.max(0.0, before._offsets[head.index] - offset);
      return _offsets[index] - under * headHeight / before.headHeight;
    }

    final from = sight.row ?? sight.first;
    final nearest =
        [
          for (var line = from; line < before.keys.length; line++) line,
          for (var line = from - 1; line >= 0; line--) line,
        ].where((line) => indexOf.containsKey(before.keys[line])).firstOrNull;
    if (nearest == null) return offset;
    final index = _inPlaceOf(nearest, before, indexOf[before.keys[nearest]]!);
    return placeUnderHead(
      _offsets[index] - _covered(index),
      runBefore: offset - (before._offsets[nearest] - before._covered(nearest)),
      rowScale: rowHeight / before.rowHeight,
      headScale: headHeight / before.headHeight,
    );
  }

  @override
  bool keepsOrderOf(ServersTableLayout before) => keepsOrder(before.keys, keys);

  /// The line to show where the line at [lineBefore] stood: itself, at [line]
  /// now, or the one at its place in its provider where that has a new order.
  int _inPlaceOf(int lineBefore, ServersTableLayout before, int line) {
    if (!before._isRow(lineBefore) || !_isRow(line)) return line;
    final groupBefore = before._groupOf(lineBefore);
    final group = _groupOf(line);
    final first = group.index + 1;
    final firstBefore = groupBefore.index + 1;
    return keepsOrder(
          before.keys.sublist(firstBefore, groupBefore.end),
          keys.sublist(first, group.end),
        )
        ? line
        : math.min(first + lineBefore - firstBefore, group.end - 1);
  }

  /// The provider of the row at [index].
  LazyRowHead _groupOf(int index) =>
      heads.lastWhere((head) => head.index < index);
}
