// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

/// The rows from [first] up to [end] between two places that no row passes. In
/// one that is [still] each kept its place.
typedef RowRun = ({int first, int end, bool still});

/// A row that [leaves] the view stays under all the others.
typedef RowOnItsWay = ({int index, double top, bool leaves});

/// The runs of a list whose rows were [before] and are [now] the same ones in
/// another order.
List<RowRun> runsOfRows(List<Object?> before, List<Object?> now) {
  final runs = <RowRun>[];
  final unmatched = <Object?>{};
  var first = 0;
  var still = true;
  for (var index = 0; index < now.length; index++) {
    if (before[index] != now[index]) {
      still = false;
      for (final row in [before[index], now[index]]) {
        if (!unmatched.remove(row)) unmatched.add(row);
      }
    }
    if (unmatched.isNotEmpty) continue;
    runs.add((first: first, end: index + 1, still: still));
    first = index + 1;
    still = true;
  }
  return runs;
}

/// Two rows next to each other are never farther apart, in steps of the list.
const _mostApart = 1.5;

/// Rows with tops nearer than this stand on one another.
const _together = 0.01;

/// Where the rows of a list are in a view [viewport] high with [share] of the
/// time curve over, for those in sight before or after. All there is to how the
/// movement looks is here.
///
/// The row at each index stood at [from] in the view and starts at [offsets] in
/// the list, which has one more entry, its end. The list itself started at
/// [listFrom] in the view and starts at [listTo]; [step] is a server's row with
/// the room after it.
///
/// A row goes straight to its place, from no farther off than a view and itself.
/// One whose place is out of sight stands where it was until the others cover it.
/// So that the view does not stand empty, two next to each other are never more
/// than 1.5 steps apart: what is over goes to the others in their run, by one
/// factor.
List<RowOnItsWay> rowsOnTheirWay({
  required Map<int, double> from,
  required List<double> offsets,
  required List<RowRun> runs,
  required double listFrom,
  required double listTo,
  required double viewport,
  required double step,
  required double share,
}) {
  bool inSight(double top, double extent) => top + extent > 0 && top < viewport;
  final shift = (listTo - listFrom) * share;
  final rows = <RowOnItsWay>[];
  for (final run in runs) {
    final inRun = <RowOnItsWay>[];
    for (var index = run.first; index < run.end; index++) {
      // The room between two rows is no row.
      final old = from[index];
      if (old == null) continue;
      final place = listTo + offsets[index];
      final extent = offsets[index + 1] - offsets[index];
      final arrives = inSight(place, extent);
      if (!arrives && !inSight(old, extent)) continue;
      final reach = viewport + extent;
      final way = (place - old).clamp(-reach, reach);
      inRun.add((
        index: index,
        top: arrives ? place - way * (1 - share) : old,
        leaves: !arrives,
      ));
    }
    if (!run.still && inRun.isNotEmpty && step > 0) {
      _closeUp(
        inRun,
        start: math.max(0, listFrom + offsets[run.first] + shift) - step,
        end: math.min(viewport, listFrom + offsets[run.end] + shift),
        step: step,
      );
    }
    rows.addAll(inRun);
  }
  return rows;
}

/// Brings those of [rows] between [start] and [end] no farther apart than
/// [_mostApart] steps, in the order they are in.
void _closeUp(
  List<RowOnItsWay> rows, {
  required double start,
  required double end,
  required double step,
}) {
  final most = _mostApart * step;
  if (end - start <= most) return;
  final moving = [
    for (final (place, row) in rows.indexed)
      if (!row.leaves) place,
  ]..sort((one, other) => rows[one].top.compareTo(rows[other].top));
  final stops =
      {
          for (final row in rows)
            if (row.leaves && row.top > start && row.top < end) row.top,
          end,
        }.toList()
        ..sort();
  // Reserve enough moving rows to fill each span between fixed ones.
  final needed = <int>[];
  var last = start;
  for (final stop in stops) {
    needed.add(((stop - last) / most).ceil() - 1);
    last = stop;
  }
  var remaining = needed.fold(0, (sum, count) => sum + count);
  var first = 0;
  for (final (index, stop) in stops.indexed) {
    remaining -= needed[index];
    var next = first;
    while (next < moving.length && rows[moving[next]].top < stop) {
      next++;
    }
    final least = math.min(first + needed[index], moving.length);
    next = next.clamp(least, math.max(least, moving.length - remaining));
    _space(rows, moving.sublist(first, next), start, stop, most);
    first = next;
    start = stop;
  }
}

void _space(
  List<RowOnItsWay> rows,
  List<int> inside,
  double start,
  double end,
  double most,
) {
  if (inside.isEmpty || end - start <= most) return;
  final apart = <double>[];
  var last = start;
  for (final place in inside) {
    final top = rows[place].top.clamp(start, end);
    apart.add(top - last);
    last = top;
  }
  apart.add(end - last);
  if (apart.reduce(math.max) <= most) return;

  final widestFirst = [...apart]..sort((one, other) => other.compareTo(one));
  final fills =
      widestFirst.where((gap) => gap > _together).length * most > end - start;
  var room = end - start;
  var rest = room;
  var factor = 1.0;
  for (final gap in widestFirst) {
    if (gap <= _together) break;
    factor = room / rest;
    if (factor * gap <= most) break;
    room -= most;
    rest -= gap;
  }

  final together = {
    if (!fills)
      for (var index = 1; index < inside.length; index++)
        if (rows[inside[index]].top - rows[inside[index - 1]].top <= _together)
          index,
  };
  var top = start;
  for (final (order, place) in inside.indexed) {
    final gap = apart[order];
    top +=
        fills
            ? math.min(factor * gap, most)
            : together.contains(order)
            ? 0
            : (end - start) / (apart.length - together.length);
    rows[place] = (index: rows[place].index, top: top, leaves: false);
  }
}
