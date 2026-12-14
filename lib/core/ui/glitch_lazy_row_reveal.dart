// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// Where a row that is already built sits in the scroll, and how tall it is
/// with the gap under it. The move toward a row that is not built steps by
/// this extent.
typedef LazyRowMeasure = ({int index, double offset, double extent});

/// Scrolls a lazy list until the row at an index exists, then runs [start]'s
/// `onBuilt`.
///
/// A list that knows where each row starts says so through `offsetOf`, and the
/// scroll goes straight there.
///
/// Each step reads where the built row nearest the index sits and which side
/// of it the index is on, so a jump that lands past the row comes back
/// instead of going on. A newer [start] or [cancel] drops the move. So does
/// the list no longer having that index, or focus leaving for a text field or
/// for a later key.
class GlitchLazyRowReveal {
  /// How many scroll steps one move takes before it gives up.
  static const _stepLimit = 24;

  int _generation = 0;

  void cancel() => _generation++;

  /// [acceptFocus] says whether a move may go on when focus is not on
  /// [origin]: it is asked when the key's own traversal has landed on another
  /// control, and when [origin] has scrolled out of the list and unmounted.
  /// Without it, focus leaving [origin] ends the move.
  void start({
    required int index,
    required FocusNode origin,
    required bool Function() mounted,
    required int Function() itemCount,
    required ScrollPosition? Function() position,
    required bool Function(int index) isBuilt,
    required LazyRowMeasure? Function(int index) nearest,
    required void Function() onBuilt,
    double? Function(int index)? offsetOf,
    bool Function(FocusNode origin)? acceptFocus,
  }) {
    final generation = ++_generation;
    void step(FocusNode origin, int attempts, double? stalledAt) {
      _step(
        generation: generation,
        index: index,
        origin: origin,
        mounted: mounted,
        itemCount: itemCount,
        position: position,
        isBuilt: isBuilt,
        nearest: nearest,
        offsetOf: offsetOf,
        onBuilt: onBuilt,
        acceptFocus: acceptFocus,
        attempts: attempts,
        stalledAt: stalledAt,
        later: step,
      );
    }

    _afterNextFrame(() => step(origin, 0, null));
  }

  /// A frame that nothing else asked for does not come by itself, and the
  /// move would wait for one.
  static void _afterNextFrame(VoidCallback callback) {
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) => callback());
    binding.scheduleFrame();
  }

  void _step({
    required int generation,
    required int index,
    required FocusNode origin,
    required bool Function() mounted,
    required int Function() itemCount,
    required ScrollPosition? Function() position,
    required bool Function(int index) isBuilt,
    required LazyRowMeasure? Function(int index) nearest,
    required void Function() onBuilt,
    required double? Function(int index)? offsetOf,
    required bool Function(FocusNode origin)? acceptFocus,
    required int attempts,
    required double? stalledAt,
    required void Function(FocusNode origin, int attempts, double? stalledAt)
    later,
  }) {
    if (generation != _generation || !mounted()) return;
    final current = FocusManager.instance.primaryFocus;
    // The origin's row leaves the tree when the scroll passes it, and focus
    // goes with it: that is the scroll of this move, not another move.
    final originGone = origin.context?.mounted != true;
    if (current != origin) {
      // The same key can move focus before this step runs. A text field
      // taking the caret, or a change after the first step, is a different
      // move.
      final sameMove = attempts == 0 || originGone;
      if (!sameMove || acceptFocus == null || !acceptFocus(origin)) return;
      if (current != null) origin = current;
    }
    final count = itemCount();
    if (index < 0 || index >= count) return;
    if (isBuilt(index)) {
      onBuilt();
      return;
    }
    if (attempts > _stepLimit) return;

    final scroll = position();
    if (scroll == null || !scroll.hasContentDimensions) return;
    final start = offsetOf?.call(index);
    if (start != null) {
      final exact = start.clamp(scroll.minScrollExtent, scroll.maxScrollExtent);
      if ((exact - scroll.pixels).abs() > 1) {
        scroll.jumpTo(exact);
        _afterNextFrame(() => later(origin, attempts + 1, null));
        return;
      }
      // The row is in the laid-out range and the next layout builds it. One
      // that a frame left unbuilt is not going to be.
      if (stalledAt == exact) return;
      _afterNextFrame(() => later(origin, attempts + 1, exact));
      return;
    }
    final place = nearest(index);
    final towardEnd = place == null ? index > 0 : index >= place.index;
    var target = _estimate(
      scroll,
      index: index,
      place: place,
      towardEnd: towardEnd,
    );
    final opposite =
        towardEnd ? target < scroll.pixels - 1 : target > scroll.pixels + 1;
    final alreadyThere = (target - scroll.pixels).abs() <= 1;
    if (opposite || alreadyThere) {
      final extent = place?.extent ?? 0;
      if (extent <= 0) return;
      target = (scroll.pixels + (towardEnd ? extent : -extent)).clamp(
        scroll.minScrollExtent,
        scroll.maxScrollExtent,
      );
      // The scroll cannot move until a layout grows its extent. Waiting one
      // frame is still the same move, since a newer key has already cancelled
      // it; an extent that the frame left as it was is not going to grow.
      if ((target - scroll.pixels).abs() <= 1) {
        final edge =
            towardEnd ? scroll.maxScrollExtent : scroll.minScrollExtent;
        if (stalledAt == edge) return;
        _afterNextFrame(() => later(origin, attempts + 1, edge));
        return;
      }
    }
    scroll.jumpTo(target);
    _afterNextFrame(() => later(origin, attempts + 1, null));
  }

  double _estimate(
    ScrollPosition scroll, {
    required int index,
    required LazyRowMeasure? place,
    required bool towardEnd,
  }) {
    if (place == null) {
      return towardEnd ? scroll.maxScrollExtent : scroll.minScrollExtent;
    }
    final distance = (index - place.index) * place.extent;
    return (place.offset + distance).clamp(
      scroll.minScrollExtent,
      scroll.maxScrollExtent,
    );
  }
}
