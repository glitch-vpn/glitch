// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../theme/glitch_motion.dart';
import 'row_order_way.dart';

/// Whether those of [before] that are still in [now] stand in the same order
/// there, whatever came and went among them.
bool keepsOrder<Line>(List<Line> before, List<Line> now) {
  if (listEquals(before, now)) return true;
  final linesBefore = before.toSet();
  final lines = now.toSet();
  return listEquals(
    before.where(lines.contains).toList(),
    now.where(linesBefore.contains).toList(),
  );
}

/// The state that ranks the rows of the lists below it, and alone knows when
/// their order is a new one.
abstract interface class RowOrderOwner {
  RowOrderClock get rowOrderClock;

  /// The nearest one over [context], or null over a list that nobody ranks.
  static RowOrderClock? clockOver(BuildContext context) {
    RowOrderClock? clock;
    context.visitAncestorElements((element) {
      if (element case StatefulElement(state: final RowOrderOwner owner)) {
        clock = owner.rowOrderClock;
      }
      return clock == null;
    });
    return clock;
  }
}

/// The time after a new order came, one for every list and column it is seen in
/// (K8): 300 ms, in which the rows go to their places and a press chooses
/// nothing.
///
/// [begin] is called while the owner builds, and what is below it is built after
/// it: a list whose rows stand in another order at another [turn] has the new one.
class RowOrderClock extends ChangeNotifier {
  RowOrderClock() {
    _progress
      ..addListener(notifyListeners)
      ..addStatusListener((status) {
        if (status.isCompleted) settle();
      });
  }

  final _progress = AnimationController(
    vsync: const _Vsync(),
    duration: GlitchMotion.gaugeEase,
    animationBehavior: AnimationBehavior.preserve,
  );

  /// Another number for every new order.
  int get turn => _turn;
  int _turn = 0;

  /// The new order has just come, and a press chooses nothing.
  bool get runs => _runs;
  bool _runs = false;

  /// A pick replaced the list, so even rows mounted after the pick are guarded.
  bool get replacesRows => _runs && _replacesRows;
  bool _replacesRows = false;

  /// The rows go to their places, where Reduce motion lets them.
  bool get moves => _runs && _moves;
  bool _moves = false;

  /// The rows were still on their way to the order before.
  bool get cutShort => _cutShort;
  bool _cutShort = false;

  /// How far the rows are on their way.
  double get share => _runs ? _shareAt(_progress.value) : 1;

  /// The frame that brings the new order is not over.
  bool _begins = false;

  static double _shareAt(double progress) =>
      GlitchMotion.stateCurve.transform(progress);

  /// The lists of one page may each have a new order in the same frame, and go
  /// together.
  void begin({required bool moves, bool replacesRows = false}) {
    if (_begins) return;
    _begins = true;
    _cutShort = _runs;
    _progress.value = 0;
    _turn++;
    _runs = true;
    _replacesRows = replacesRows;
    _moves = moves;
    // From when the new order is seen: the frame that lays it out may be long.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _begins = false;
      if (_runs) _progress.forward();
    });
  }

  /// Every row in its place.
  void settle() {
    if (!_runs) return;
    _runs = false;
    _progress.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _runs = false;
    _progress.dispose();
    super.dispose();
  }
}

/// The owner's state may have a ticker of its own for something else.
class _Vsync implements TickerProvider {
  const _Vsync();

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}

/// Where the rows of one list come from as they go to a new order by [clock].
class RowOrderMove {
  RowOrderMove(this.clock) : _turn = clock.turn;

  /// The most rows that move; the order of a longer list changes at once.
  static const mostRows = 30;

  final RowOrderClock clock;

  int _turn;
  bool _changed = false;
  Map<int, double> _from = const {};
  List<RowRun> _runs = const [];
  double _listFrom = 0;
  double _step = 0;
  double _viewport = 0;

  /// Where the rows were painted last, by their index.
  Map<int, double> _tops = const {};

  /// The room after a row that belongs to its step of the list.
  double get gap => _gap;
  double _gap = 0;

  /// The rows that go over the others, the last over all.
  List<int> get foremost => _foremost;
  List<int> _foremost = const [];

  /// The list has just changed its order, and a press chooses nothing.
  bool get runs =>
      clock.replacesRows || (_changed && _turn == clock.turn && clock.runs);

  /// The rows are painted on their way.
  bool get paints => runs && clock.moves && _from.isNotEmpty;

  /// Whether a new order has come since the last call.
  bool takeTurn() {
    if (_turn == clock.turn) return false;
    final onTheWay = _changed && _turn == clock.turn - 1 && clock.cutShort;
    if (!onTheWay) _tops = const {};
    _turn = clock.turn;
    _changed = false;
    _from = const {};
    return true;
  }

  /// [from] is where in a view [viewport] high the row now at each index stood,
  /// empty where the order changes at once. See [rowsOnTheirWay] for the rest.
  void start({
    Map<int, double> from = const {},
    List<RowRun> runs = const [],
    double listFrom = 0,
    double step = 0,
    double viewport = 0,
    double gap = 0,
    List<int> foremost = const [],
  }) {
    _changed = true;
    _from = from;
    _runs = runs;
    _listFrom = listFrom;
    _step = step;
    _tops = const {};
    _viewport = viewport;
    _gap = gap;
    _foremost = foremost;
  }

  /// The list has other rows now: each stands in its place.
  void forgetPlaces() {
    _from = const {};
    _tops = const {};
  }

  /// Whether the row at [index], [extent] tall, was in sight before.
  bool wasInSight(int index, double extent) => switch (_from[index]) {
    final from? => from + extent > 0 && from < _viewport,
    null => false,
  };

  /// The rows in a list whose rows start at [offsets] and which starts at
  /// [listTop] in the view, by [rowsOnTheirWay].
  List<RowOnItsWay> rowsNow(List<double> offsets, double listTop) {
    final rows = rowsOnTheirWay(
      from: _from,
      offsets: offsets,
      runs: _runs,
      listFrom: _listFrom,
      listTo: listTop,
      viewport: _viewport,
      step: _step,
      share: clock.share,
    );
    _tops = {for (final row in rows) row.index: row.top};
    return rows;
  }

  /// Where the row that was at [index] was painted last on its way, before the
  /// turn just taken, or null for one that stood in its place.
  double? topBefore(int index) => _tops[index];
}

/// The part of a scroll that keeps the place of the list after it as its rows
/// change, the row with the keyboard's focus among them.
abstract interface class RowPlaceKeeper {}
