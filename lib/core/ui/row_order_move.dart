// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../theme/glitch_motion.dart';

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

  /// The rows go to their places, where Reduce motion lets them.
  bool get moves => _runs && _moves;
  bool _moves = false;

  /// How far the rows are on their way.
  double get share => _runs ? _shareAt(_progress.value) : 1;

  /// How far they were on the one before when this one came.
  double get shareBefore => _shareBefore;
  double _shareBefore = 1;

  /// The frame that brings the new order is not over.
  bool _begins = false;

  static double _shareAt(double progress) =>
      GlitchMotion.stateCurve.transform(progress);

  /// The lists of one page may each have a new order in the same frame, and go
  /// together.
  void begin({required bool moves}) {
    if (_begins) return;
    _begins = true;
    _shareBefore = share;
    _progress.value = 0;
    _turn++;
    _runs = true;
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

/// How a row [extent] tall goes from [from] to [place], both tops in a view
/// [viewport] high, once [share] of the time curve is over: its top now, and by
/// [over] which of the rows it meets it goes over. Null for one that is not
/// drawn. The whole of how the movement looks is here, and nothing else knows.
///
/// None goes farther than a view and itself: a row from farther off comes in
/// over the view's edge, and one that goes farther leaves over it. The one that
/// goes farther goes over.
({double top, double over})? rowOnItsWay({
  required double from,
  required double place,
  required double extent,
  required double viewport,
  required double share,
}) {
  bool inSight(double top) => top + extent > 0 && top < viewport;
  final arrives = inSight(place);
  if (!arrives && !inSight(from)) return null;
  final reach = viewport + extent;
  final way = (place - from).clamp(-reach, reach);
  final start = arrives ? place - way : from;
  return (top: start + way * share, over: way.abs());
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
  double _viewport = 0;

  /// The room after a row that belongs to its step of the list.
  double get gap => _gap;
  double _gap = 0;

  /// The rows that go over the others, the last over all.
  List<int> get foremost => _foremost;
  List<int> _foremost = const [];

  /// The list has just changed its order, and a press chooses nothing.
  bool get runs => _changed && _turn == clock.turn && clock.runs;

  /// The rows are painted on their way.
  bool get paints => runs && clock.moves && _from.isNotEmpty;

  /// Whether a new order has come since the last call.
  bool takeTurn() {
    if (_turn == clock.turn) return false;
    final onTheWay = _changed && _turn == clock.turn - 1;
    if (!onTheWay || clock.shareBefore == 1) _from = const {};
    _turn = clock.turn;
    _changed = false;
    return true;
  }

  /// [from] is where in a view [viewport] high the row now at each index stood,
  /// empty where the order changes at once.
  void start({
    Map<int, double> from = const {},
    double viewport = 0,
    double gap = 0,
    List<int> foremost = const [],
  }) {
    _changed = true;
    _from = from;
    _viewport = viewport;
    _gap = gap;
    _foremost = foremost;
  }

  /// The list has other rows now: each stands in its place.
  void forgetPlaces() => _from = const {};

  /// Whether the row at [index], [extent] tall, was in sight before.
  bool wasInSight(int index, double extent) => switch (_from[index]) {
    final from? => from + extent > 0 && from < _viewport,
    null => false,
  };

  /// The row at [index] on its way to [place], by [rowOnItsWay].
  ({double top, double over})? of(int index, double place, double extent) =>
      _of(index, place, extent, clock.share);

  /// Where it was on its way when [clock] began the turn just taken, or null for
  /// one that stood in its place.
  double? topBefore(int index, double place, double extent) =>
      _of(index, place, extent, clock.shareBefore)?.top;

  ({double top, double over})? _of(
    int index,
    double place,
    double extent,
    double share,
  ) => switch (_from[index]) {
    final from? => rowOnItsWay(
      from: from,
      place: place,
      extent: extent,
      viewport: _viewport,
      share: share,
    ),
    null => null,
  };
}

/// The part of a scroll that keeps the place of the list after it as its rows
/// change, the row with the keyboard's focus among them.
abstract interface class RowPlaceKeeper {}
