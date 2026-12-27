// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/row_order_move.dart';
import 'country_server_list.dart';

/// A country's tab or row beside the servers, which goes to its place in a new
/// order of [countries] with the servers' own rows, by the same [RowOrderClock].
class CountryOnItsWay extends StatelessWidget {
  const CountryOnItsWay({
    required this.countries,
    required this.child,
    super.key,
  });

  final List<CountryServers> countries;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final servers = countries.fold(
      0,
      (count, country) => count + country.servers.length,
    );
    return _OnItsWay(
      clock: RowOrderOwner.clockOver(context)!,
      moves: servers <= RowOrderMove.mostRows,
      ground: context.tokens.colors.bg,
      child: child,
    );
  }
}

class _OnItsWay extends SingleChildRenderObjectWidget {
  const _OnItsWay({
    required this.clock,
    required this.moves,
    required this.ground,
    required super.child,
  });

  final RowOrderClock clock;
  final bool moves;
  final Color ground;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOnItsWay(clock, moves: moves, ground: ground);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderOnItsWay renderObject,
  ) =>
      renderObject
        ..moves = moves
        ..ground = ground
        ..followOrder();
}

/// Laid out at its place, and painted between it and where it was painted last.
class _RenderOnItsWay extends RenderProxyBox {
  _RenderOnItsWay(this._clock, {required this.moves, required Color ground})
    : _ground = ground,
      _turn = _clock.turn;

  /// The page's, and the country is keyed within it.
  final RowOrderClock _clock;
  bool moves;

  Color _ground;
  set ground(Color value) {
    if (_ground == value) return;
    _ground = value;
    markNeedsPaint();
  }

  int _turn;

  /// Where in its scroll the child stands, where it was painted last, and where
  /// its way began.
  Offset? _place;
  Offset? _painted;
  Offset? _from;

  bool get _runs => _clock.runs && _from != null && _from != _place;

  void followOrder() {
    if (_turn == _clock.turn) return;
    _turn = _clock.turn;
    _from = _painted;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _clock.addListener(_onClock);
  }

  @override
  void detach() {
    _clock.removeListener(_onClock);
    super.detach();
  }

  void _onClock() {
    if (_from != null) markNeedsPaint();
  }

  /// Where the child stands in what it scrolls with, whatever the scroll.
  Offset _placeInScroll() {
    final viewport = RenderAbstractViewport.maybeOf(this);
    if (viewport == null) return localToGlobal(Offset.zero);
    final place = localToGlobal(Offset.zero, ancestor: viewport);
    final reveal = viewport.getOffsetToReveal(this, 0).offset;
    return switch (viewport) {
      RenderViewportBase(:final axis) when axis == Axis.horizontal => Offset(
        reveal,
        place.dy,
      ),
      _ => Offset(place.dx, reveal),
    };
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final place = _place = _painted = _placeInScroll();
    if (!_clock.runs) _from = null;
    if (!_runs || !moves || !_clock.moves) {
      super.paint(context, offset);
      return;
    }
    final behind = (_from! - place) * (1 - _clock.share);
    _painted = place + behind;
    final now = offset + behind;
    context.canvas.drawRect(now & size, Paint()..color = _ground);
    super.paint(context, now);
  }

  /// A press as the countries change places chooses none.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!_runs || !size.contains(position)) {
      return super.hitTest(result, position: position);
    }
    result.add(BoxHitTestEntry(this, position));
    return true;
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent && _runs) _clock.settle();
  }
}
