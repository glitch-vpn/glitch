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
/// The scroll moves toward that row by a built row's extent, and only toward
/// it: a short estimate steps onward, and never back to where it was. A newer
/// [start] or [cancel] drops the move. So does the list no longer having that
/// index, or focus leaving for a text field or for a later key.
class GlitchLazyRowReveal {
  int _generation = 0;

  void cancel() => _generation++;

  void start({
    required int index,
    required FocusNode origin,
    required bool Function() mounted,
    required int Function() itemCount,
    required ScrollPosition? Function() position,
    required bool Function(int index) isBuilt,
    required LazyRowMeasure? Function(int index) nearest,
    required void Function() onBuilt,
    bool Function(FocusNode origin)? acceptFocus,
  }) {
    final generation = ++_generation;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _step(
        generation: generation,
        index: index,
        origin: origin,
        mounted: mounted,
        itemCount: itemCount,
        position: position,
        isBuilt: isBuilt,
        nearest: nearest,
        onBuilt: onBuilt,
        acceptFocus: acceptFocus,
        towardEnd: null,
        attempts: 0,
      ),
    );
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
    required bool Function(FocusNode origin)? acceptFocus,
    required bool? towardEnd,
    required int attempts,
  }) {
    if (generation != _generation || !mounted()) return;
    final current = FocusManager.instance.primaryFocus;
    if (current == null) return;
    // The same key can move focus before this step runs. A text field taking
    // the caret, or a change after the first step, is a different move.
    if (current != origin) {
      if (attempts != 0 || acceptFocus == null || !acceptFocus(origin)) {
        return;
      }
      origin = current;
    }
    final count = itemCount();
    if (index < 0 || index >= count) return;
    if (isBuilt(index)) {
      onBuilt();
      return;
    }
    if (attempts > 24) return;

    final scroll = position();
    if (scroll == null || !scroll.hasContentDimensions) return;
    final place = nearest(index);
    final movingTowardEnd =
        towardEnd ?? (place == null ? index > 0 : index >= place.index);
    var target = _estimate(
      scroll,
      index: index,
      place: place,
      towardEnd: movingTowardEnd,
    );
    final opposite =
        movingTowardEnd
            ? target < scroll.pixels - 1
            : target > scroll.pixels + 1;
    final alreadyThere = (target - scroll.pixels).abs() <= 1;
    if (opposite || alreadyThere) {
      final extent = place?.extent ?? 0;
      if (extent <= 0) return;
      target = (scroll.pixels + (movingTowardEnd ? extent : -extent)).clamp(
        scroll.minScrollExtent,
        scroll.maxScrollExtent,
      );
      // The scroll cannot move until the next layout grows its extent. Waiting
      // is still the same move: a newer key has already cancelled it.
      if ((target - scroll.pixels).abs() <= 1) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _step(
            generation: generation,
            index: index,
            origin: origin,
            mounted: mounted,
            itemCount: itemCount,
            position: position,
            isBuilt: isBuilt,
            nearest: nearest,
            onBuilt: onBuilt,
            acceptFocus: acceptFocus,
            towardEnd: movingTowardEnd,
            attempts: attempts + 1,
          ),
        );
        return;
      }
    }
    scroll.jumpTo(target);

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _step(
        generation: generation,
        index: index,
        origin: origin,
        mounted: mounted,
        itemCount: itemCount,
        position: position,
        isBuilt: isBuilt,
        nearest: nearest,
        onBuilt: onBuilt,
        acceptFocus: acceptFocus,
        towardEnd: movingTowardEnd,
        attempts: attempts + 1,
      ),
    );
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
