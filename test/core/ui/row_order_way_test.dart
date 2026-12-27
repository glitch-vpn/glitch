// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/row_order_way.dart';

const _view = 480.0;
const _step = 64.0;
const _head = 32.0;

/// A list of heads, below 0, and servers, by its rows' numbers.
typedef _Rows = List<int>;

double _extent(int row) => row < 0 ? _head : _step;

List<double> _offsets(_Rows rows) {
  final offsets = [0.0];
  for (final row in rows) {
    offsets.add(offsets.last + _extent(row));
  }
  return offsets;
}

/// The longest stretch of the window with no row in it.
double _emptiest(_Rows before, _Rows now, double scroll, double share) {
  final offsetsBefore = _offsets(before);
  final offsets = _offsets(now);
  final rows = rowsOnTheirWay(
    from: {
      for (final (index, row) in now.indexed)
        index: offsetsBefore[before.indexOf(row)] - scroll,
    },
    offsets: offsets,
    runs: runsOfRows(before, now),
    listFrom: -scroll,
    listTo: -scroll,
    viewport: _view,
    step: _step,
    share: share,
  )..sort((one, other) => one.top.compareTo(other.top));

  final end = math.min(_view, offsets.last - scroll);
  for (final row in rows.where((row) => row.leaves)) {
    expect(row.top, offsetsBefore[before.indexOf(now[row.index])] - scroll);
  }
  var filled = 0.0;
  var empty = 0.0;
  for (final row in rows) {
    // At the end a row that leaves is gone.
    if (share == 1 && row.leaves) continue;
    empty = math.max(empty, math.min(row.top, end) - filled);
    filled = math.max(filled, row.top + _extent(now[row.index]));
  }
  return math.max(empty, end - filled);
}

/// [sizes] servers in as many countries, each under its head, in any order.
_Rows _byCountry(List<int> sizes, math.Random random) {
  var server = 0;
  final countries = [
    for (final (country, size) in sizes.indexed)
      [
        -1 - country,
        ...[for (var row = 0; row < size; row++) server++]..shuffle(random),
      ],
  ]..shuffle(random);
  return [for (final country in countries) ...country];
}

void main() {
  test('three rows meeting halfway keep the same top', () {
    final rows = rowsOnTheirWay(
      from: const {0: 2 * _step, 1: _step, 2: 0},
      offsets: _offsets([3, 2, 1]),
      runs: runsOfRows([1, 2, 3], [3, 2, 1]),
      listFrom: 0,
      listTo: 0,
      viewport: _view,
      step: _step,
      share: 0.5,
    );
    expect(rows.map((row) => row.top), everyElement(_step));
  });

  for (final (name, order) in [
    (
      '30 servers in 8 countries',
      (math.Random random) =>
          _byCountry(const [4, 4, 4, 4, 4, 4, 3, 3], random),
    ),
    (
      '5 servers in 3 countries',
      (math.Random random) => _byCountry(const [2, 2, 1], random),
    ),
    (
      '30 servers with no head',
      (math.Random random) =>
          [for (var row = 0; row < 30; row++) row]..shuffle(random),
    ),
  ]) {
    test(
      'the window is never emptier than at rest by more than a row, $name',
      () {
        final random = math.Random(7);
        for (var turn = 0; turn < 100; turn++) {
          final before = order(random);
          final now = order(random);
          final farthest = math.max(0.0, _offsets(now).last - _view);
          for (final scroll in {0.0, farthest * 0.45, farthest}) {
            final atRest = math.max(
              _emptiest(before, now, scroll, 0),
              _emptiest(before, now, scroll, 1),
            );
            for (var time = 0; time <= 300; time += 16) {
              expect(
                _emptiest(
                  before,
                  now,
                  scroll,
                  Curves.ease.transform(time / 300),
                ),
                lessThanOrEqualTo(atRest + _step + 0.01),
                reason: 'order $turn, from $scroll, at $time ms',
              );
            }
          }
        }
      },
    );
  }

  test('rows between two that keep their place change among themselves', () {
    expect(runsOfRows([1, 2, 3, 4, 5], [1, 3, 2, 4, 5]), [
      (first: 0, end: 1, still: true),
      (first: 1, end: 3, still: false),
      (first: 3, end: 4, still: true),
      (first: 4, end: 5, still: true),
    ]);
  });

  test('a row that leaves the window stands until it is covered', () {
    final rows = rowsOnTheirWay(
      from: {for (var row = 0; row < 20; row++) row: (row + 1) % 20 * _step},
      offsets: _offsets([for (var row = 0; row < 20; row++) row]),
      runs: const [(first: 0, end: 20, still: false)],
      listFrom: 0,
      listTo: 0,
      viewport: _view,
      step: _step,
      share: 0.5,
    );
    expect(rows.last, (index: 19, top: 0.0, leaves: true));
  });
}
