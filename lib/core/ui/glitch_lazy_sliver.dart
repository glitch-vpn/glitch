// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'glitch_lazy_row_reveal.dart';
import 'keyboard_focus.dart';
import 'glitch_prefix_extent_list.dart';
import 'row_order_hold.dart';
import 'row_order_move.dart';
import 'row_order_way.dart';
import 'sliver_held_heads.dart';

/// The row at [index] heads the rows after it, up to [end], the index past the
/// last of them. A head with none has its own next index for an end.
typedef LazyRowHead = ({int index, int end});

/// A sliver list whose rows build as they scroll into view.
///
/// A row that is not built has no focus node. Tab, Shift+Tab and the arrows
/// move onto it through [GlitchLazyRowReveal], and from the list's ends onto
/// the stops before and after it. Shift+Tab lands on the row's last stop, as
/// reading backwards does; an arrow key lands on the row itself.
class GlitchLazySliver extends StatefulWidget {
  const GlitchLazySliver({
    required this.itemCount,
    required this.itemBuilder,
    required this.gap,
    this.itemExtent,
    this.itemExtentAt,
    this.itemKey,
    this.wrapsBeforeRows = true,
    this.heads = const [],
    this.headRowsGap = 0,
    this.ground,
    this.takesKeys = true,
    this.isChosen,
    super.key,
  }) : assert(
         itemExtent == null || itemExtentAt == null,
         'Give one extent for every row, or an extent per row',
       ),
       assert(
         heads.length == 0 ||
             itemExtentAt != null && gap == 0 && ground != null,
         'Heads hold in a list that knows where every row stands',
       ),
       assert(
         isChosen == null ||
             itemKey != null &&
                 ground != null &&
                 (itemExtentAt != null || itemExtent != null),
         'A row moves in a list that knows its key and where it stands',
       );

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double gap;

  /// The extent of every row, known before the row is built. A jump then
  /// lays out the rows in view.
  final double? itemExtent;

  /// The extent of the row at an index, when the rows differ and each extent
  /// is known before the row is built.
  final double Function(int index)? itemExtentAt;

  /// The key of the row at [index], when the row carries one. A reorder finds
  /// the row by it, so the row's state stays with its item.
  final LocalKey? Function(int index)? itemKey;

  /// Shift+Tab on the first stop of the scope wraps to the last row. Off when
  /// that stop belongs to an order that continues outside the list.
  final bool wrapsBeforeRows;

  /// The rows that head others, in order. Each holds at the top of the view
  /// while its rows scroll under it. Built are those near the view, the one that
  /// holds and the one with the focus. A [SliverHeldHeadRoom] stands
  /// before the list in its scroll view for them.
  final List<LazyRowHead> heads;

  /// The room at the end of a head's last row, which stays clear between the
  /// held head and the row that pushes it out.
  final double headRowsGap;

  /// What a held head stands on, and a row on its way to another place.
  final Color? ground;

  /// Tab and the arrows reach every row, built or not. Off for a list whose page
  /// moves the focus itself.
  final bool takesKeys;

  /// Whether the row at an index is the chosen one, or null for one that is not
  /// ranked, a head or Auto. A list below a [RowOrderOwner] has it: its rows go
  /// to their places in a new order ([RowOrderMove]), the chosen one over the
  /// others, and a finger on them or a scroll keeps them where they are
  /// ([RowOrderHold]).
  final bool? Function(int index)? isChosen;

  @override
  State<GlitchLazySliver> createState() => _GlitchLazySliverState();
}

class _GlitchLazySliverState extends State<GlitchLazySliver>
    with SingleTickerProviderStateMixin {
  /// How many rows with no focus stop one move passes over before it gives up.
  static const _emptyRowsSkipped = 8;

  final _slots = <int, BuildContext>{};
  final _reveal = GlitchLazyRowReveal();

  /// Where the row keys read so far sit, of the rows this build was given.
  /// A list of thousands is rebuilt on every letter of a search, and the rows
  /// it asks after stand near its top, so [_itemIndexOf] reads only as far.
  final _indexByKey = <LocalKey, int>{};
  int _keysRead = 0;

  /// Where each child starts, for rows that differ in extent.
  Float64List? _offsets;

  /// Where each of [GlitchLazySliver.heads] stood at the last build, by its key.
  Map<LocalKey, HeldHeadPlace> _headPlaces = const {};

  /// The rows' way to a new order, in a list below a [RowOrderOwner].
  RowOrderMove? _move;

  /// The heads that were in sight before the change, by their place in
  /// [GlitchLazySliver.heads] now. They stay built until it ends.
  Set<int> _leavingHeads = const {};

  ScrollPosition? _followed;

  /// The key of the row that holds the focus.
  Key? _focusedRow;

  /// A pointer took the focus while a reveal was in flight. The reveal and
  /// the key's trailing refocus both leave that focus where the pointer put it.
  bool _pointerTookFocus = false;

  /// Counts the navigation keys this list took. A move that began before the
  /// latest key is over, however it was going to end.
  int _keysTaken = 0;

  @override
  void initState() {
    super.initState();
    if (!widget.takesKeys) return;
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final clock = RowOrderOwner.clockOver(context);
    assert(
      clock == null || widget.isChosen != null,
      'A list of ranked rows says which is the chosen one',
    );
    if (clock != _move?.clock) {
      _move?.clock.removeListener(_onClock);
      _move = clock == null ? null : RowOrderMove(clock);
      clock?.addListener(_onClock);
    }
    if (clock == null) return;
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _followed) return;
    _followed?.isScrollingNotifier.removeListener(_onScrolling);
    _followed = position?..isScrollingNotifier.addListener(_onScrolling);
    if (_followed != null) _onScrolling();
  }

  void _onScrolling() {
    if (_followed!.isScrollingNotifier.value) {
      if (_move!.runs) _move!.clock.settle();
      RowOrderHold.instance.hold(this);
    } else {
      RowOrderHold.instance.release(this);
    }
  }

  void _onClock() {
    if (_move!.clock.runs || _leavingHeads.isEmpty) return;
    setState(() => _leavingHeads = const {});
  }

  @override
  void didUpdateWidget(GlitchLazySliver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_move case final move?) _followOrder(oldWidget, move);
  }

  /// Starts the rows' way where [before] had them in another order and the owner
  /// says it is a new one. Rows that came or went, or the same ones in the order
  /// of a search or an update, stand in their places at once.
  void _followOrder(GlitchLazySliver before, RowOrderMove move) {
    final isNew = move.takeTurn();
    if (isNew) _leavingHeads = const {};
    if (!isNew && !move.runs) return;
    final count = widget.itemCount;
    final countBefore = before.itemCount;
    final keys = [for (var index = 0; index < count; index++) _keyOf(index)];
    final keysBefore = [
      for (var index = 0; index < countBefore; index++) before.itemKey!(index),
    ];
    if (listEquals(keys, keysBefore)) return;
    if (!isNew) {
      _leavingHeads = const {};
      return move.forgetPlaces();
    }

    final indexBefore = {
      for (final (index, key) in keysBefore.indexed) key: index,
    };
    final render = context.findRenderObject();
    final offsets = _offsets;
    if (offsets == null || render is! RenderSliver || render.geometry == null) {
      return move.start();
    }

    final constraints = render.constraints;
    final step = widget.gap == 0 ? 1 : 2;
    final origin =
        RenderPrefixExtentList.startInView(constraints) +
        constraints.scrollOffset;

    /// Where in the view the row with [key] stood, and its height.
    ({double top, double extent}) placeBefore(LocalKey? key) {
      final child = indexBefore[key]! * step;
      return (
        top:
            origin +
            (_headPlaces[key]?.topAt(constraints.scrollOffset) ??
                offsets[child] - constraints.scrollOffset),
        extent: offsets[child + 1] - offsets[child],
      );
    }

    final focused = _focusedAmong(indexBefore);
    final focusedIndex = focused == null ? -1 : keys.indexOf(focused);
    if (focusedIndex >= 0) {
      _keepInSight(focusedIndex, before: placeBefore(focused), render: render);
    }

    final chosen = <int>[];
    var ranked = 0;
    var serverExtent = 0.0;
    for (var index = 0; index < count; index++) {
      final isChosen = widget.isChosen!(index);
      if (isChosen == null) continue;
      ranked++;
      serverExtent = math.max(serverExtent, _extentAt(index)!);
      if (isChosen) chosen.add(index);
    }
    if (!move.clock.moves ||
        ranked > RowOrderMove.mostRows ||
        count != countBefore ||
        !keys.every(indexBefore.containsKey)) {
      return move.start();
    }

    final from = <int, double>{};
    for (final (index, key) in keys.indexed) {
      final (:top, extent: _) = placeBefore(key);
      // One on its way goes on from where it is.
      from[index * step] = move.topBefore(indexBefore[key]! * step) ?? top;
    }
    final viewport = constraints.viewportMainAxisExtent;
    _leavingHeads = {
      for (final (place, head) in widget.heads.indexed)
        if (from[head.index]! < viewport &&
            from[head.index]! + placeBefore(keys[head.index]).extent > 0)
          place,
    };
    final last = offsets.length - 1;
    move.start(
      from: from,
      runs: [
        for (final (:first, :end, :still) in runsOfRows(keysBefore, keys))
          (first: first * step, end: math.min(end * step, last), still: still),
      ],
      listFrom: origin - constraints.scrollOffset,
      step: serverExtent + widget.gap,
      viewport: viewport,
      gap: widget.gap,
      foremost: [
        for (final index in chosen) index * step,
        if (focusedIndex >= 0) focusedIndex * step,
      ],
    );
  }

  /// Scrolls after the row with the keyboard's focus, now at [index], by as
  /// little as shows it whole where the new order takes it out of sight. It is
  /// done before the list is laid out, so the row is built where it goes and
  /// keeps the focus. A page that keeps the list's place does this itself.
  void _keepInSight(
    int index, {
    required ({double top, double extent}) before,
    required RenderSliver render,
  }) {
    final position = _position();
    final viewport = RenderAbstractViewport.maybeOf(render);
    if (!widget.takesKeys ||
        !GlitchFocusVisibility.instance.visible ||
        position == null ||
        viewport == null ||
        _hasPlaceKeeper(viewport)) {
      return;
    }
    final height = render.constraints.viewportMainAxisExtent;
    if (before.top + before.extent <= 0 || before.top >= height) return;

    var start = render.constraints.precedingScrollExtent;
    for (var row = 0; row < index; row++) {
      start += _extentAt(row)! + widget.gap;
    }
    final top = start - position.pixels;
    final shown = top.clamp(0.0, math.max(0.0, height - _extentAt(index)!));
    if (shown == top) return;
    position.correctPixels(
      (start - shown).clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  static bool _hasPlaceKeeper(RenderObject viewport) {
    var found = false;
    viewport.visitChildren((sliver) => found |= sliver is RowPlaceKeeper);
    return found;
  }

  LocalKey? _keyOf(int index) => widget.itemKey!(index);

  /// The one of [rows] that holds the focus.
  LocalKey? _focusedAmong(Map<LocalKey?, int> rows) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || !focused.mounted) return null;
    LocalKey? row;
    focused.visitAncestorElements((element) {
      if (element == context) return false;
      final key = element.widget.key;
      if (key is LocalKey && rows.containsKey(key)) row = key;
      return true;
    });
    return row;
  }

  @override
  void dispose() {
    if (_move case final move?) {
      _followed?.isScrollingNotifier.removeListener(_onScrolling);
      RowOrderHold.instance.release(this);
      move.clock.removeListener(_onClock);
    }
    if (widget.takesKeys) {
      HardwareKeyboard.instance.removeHandler(_onHardwareKey);
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
      _reveal.cancel();
    }
    super.dispose();
  }

  void _onPointer(PointerEvent event) {
    if (event is! PointerDownEvent) return;
    _pointerTookFocus = true;
    _reveal.cancel();
  }

  void _note(int index, BuildContext slot, bool present) {
    if (present) {
      _slots[index] = slot;
    } else if (_slots[index] == slot) {
      _slots.remove(index);
    }
  }

  void _noteFocus(Key? row, bool focused) {
    if (focused) {
      _focusedRow = row;
    } else if (_focusedRow == row) {
      _focusedRow = null;
    }
  }

  bool _onHardwareKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
    final focus = FocusManager.instance.primaryFocus;
    final focusContext = focus?.context;
    if (focus == null || focusContext == null || !mounted) return false;

    final key = event.logicalKey;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    final tab = key == LogicalKeyboardKey.tab;
    final forward = key == LogicalKeyboardKey.arrowDown || (tab && !shift);
    final backward = key == LogicalKeyboardKey.arrowUp || (tab && shift);
    final sideways =
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight;
    if (!forward && !backward && !sideways) return false;
    // A caret moves with the arrows: a rename in a row keeps them.
    if (!tab && _inTextField(focusContext)) return false;
    // The key belongs to the list whose row holds it. A neighbour, or a list
    // nested in this one's row, handles its own.
    if (_inAnotherList(focusContext)) return false;
    // A navigation key starts its own move, and ends the one under way. A
    // pointer that holds the focus does not stop this key from taking it.
    _pointerTookFocus = false;
    _keysTaken++;
    _reveal.cancel();
    final index = _indexOf(focusContext);
    if (sideways) {
      // Left and Right move the focus within a row, or out of it, and are
      // traversal's, which picks by position: beside a held head's controls
      // stand those of the rows behind it.
      return index != null &&
          _isHeld(index) &&
          _goBeside(focus, forward: key == LogicalKeyboardKey.arrowRight);
    }

    if (index == null) {
      if (!tab) return false;
      // A stop beside the list in another group, the details column after
      // it, only enters the list backwards, onto its last row.
      if (!_inListGroup(focusContext)) {
        return backward && _fromOutside(focus, forward: false, wraps: false);
      }
      return _fromOutside(focus, forward: forward);
    }
    if (tab && _readingStaysInList(focus, forward: forward)) {
      // Traversal does not scroll to a control of a head half pushed out.
      return _isHeld(index) && _goBeside(focus, forward: forward);
    }

    final target = _rowAt(index + (forward ? 1 : -1));
    if (target == null) {
      return backward && _isHeld(index) && _leaveBefore(focus);
    }
    _goTo(
      target,
      backward: backward,
      lastStop: tab && backward,
      keyInFlight: true,
      origin: focus,
    );
    return true;
  }

  /// Whether the row at [index] is a head that stands at the top of the view,
  /// off its own place.
  bool _isHeld(int index) {
    if (widget.heads.isEmpty) return false;
    final render = context.findRenderObject();
    if (render is! RenderSliver || !render.attached) return false;
    return _headPlaces[widget.itemKey?.call(index)]?.heldAt(
          render.constraints.scrollOffset,
        ) ??
        false;
  }

  /// One control along in the row that holds [focus].
  bool _goBeside(FocusNode focus, {required bool forward}) {
    final stops = _stopsBeside(focus);
    final next = stops.indexOf(focus) + (forward ? 1 : -1);
    if (next >= 0 && next < stops.length) {
      _focusAfterTraversal(stops[next], origin: focus);
    } else {
      _focusAfterTraversal(focus, origin: focus);
    }
    return true;
  }

  /// Back from the list's first row, held, to the stop before the list. By
  /// position the rows behind it would come first.
  bool _leaveBefore(FocusNode focus) {
    final before = _sorted(
      focus,
    ).lastWhereOrNull((node) => _rowOfNode(node) == null && _sideOf(node) < 0);
    if (before == null) return false;
    _focusAfterTraversal(before, origin: focus);
    return true;
  }

  /// Traversal of the key in flight runs after its handler, and what it picked
  /// gives way to [node].
  void _focusAfterTraversal(FocusNode node, {required FocusNode origin}) {
    final key = _keysTaken;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || key != _keysTaken || !_moveContinues(origin)) return;
      _focus(node);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// A key on a stop before or after the rows. Traversal that would land on
  /// a built row and skip the rows that are not built is taken here instead.
  /// A next stop that is another control, with no rows between it and this
  /// one, is traversal's.
  bool _fromOutside(
    FocusNode focus, {
    required bool forward,
    bool wraps = true,
  }) {
    if (_nextInOwnGroup(focus, forward: forward)) return false;
    final sorted = _sorted(focus);
    final place = sorted.indexOf(focus);
    if (place < 0) return false;
    final next = place + (forward ? 1 : -1);
    if (next < 0 || next >= sorted.length) {
      if (!wraps || (!forward && _leavesBeforeRows(sorted, place))) {
        return false;
      }
      if (_rowsBetween(focus, null, forward: forward)) {
        return _enter(focus, forward: forward);
      }
      return _onWrap(focus, sorted, forward: forward);
    }
    final neighbor = _rowOfNode(sorted[next]);
    if (neighbor == null) {
      return _rowsBetween(focus, sorted[next], forward: forward) &&
          _enter(focus, forward: forward);
    }
    final wanted = _entryRow(forward: forward);
    if (wanted == null || neighbor == wanted) return false;
    return _enter(focus, forward: forward);
  }

  /// Whether [focus], a stop in a group of its own beside the list, has a
  /// stop after it (before it, going back) in that group: traversal finishes a
  /// group before it leaves it, so the key is its.
  bool _nextInOwnGroup(FocusNode focus, {required bool forward}) {
    final focusContext = focus.context;
    final scope = focus.nearestScope;
    if (focusContext == null || scope == null || _inListGroup(focusContext)) {
      return false;
    }
    final group = FocusTraversalGroup.maybeOf(focusContext);
    final own = [
      for (final node in scope.traversalDescendants)
        if (node.canRequestFocus &&
            !node.skipTraversal &&
            node.context != null &&
            FocusTraversalGroup.maybeOf(node.context!) == group)
          node,
    ];
    final policy = FocusTraversalGroup.of(focusContext);
    // ignore: invalid_use_of_protected_member
    final ordered = policy.sortDescendants(own, focus).toList();
    final place = ordered.indexOf(focus);
    if (place < 0) return false;
    return forward ? place < ordered.length - 1 : place > 0;
  }

  /// The row a move onto the list from [forward] lands on: its first going
  /// forward, its last going back.
  int? _entryRow({required bool forward}) =>
      forward ? _rowAt(0) : _rowAt(widget.itemCount - 1);

  bool _enter(FocusNode origin, {required bool forward}) {
    final wanted = _entryRow(forward: forward);
    if (wanted == null) return false;
    _goTo(
      wanted,
      backward: !forward,
      lastStop: !forward,
      keyInFlight: true,
      origin: origin,
    );
    return true;
  }

  /// Whether the rows lie between [focus] and [other], the next stop in the
  /// direction of the key or null past the end of the order, judging by where
  /// the stops stand: a row that is not built has no focus node to place the
  /// list in the order.
  bool _rowsBetween(
    FocusNode focus,
    FocusNode? other, {
    required bool forward,
  }) {
    final focusContext = focus.context;
    if (focusContext == null) return false;
    if (forward) {
      return _sideOf(focus) < 0 && (other == null || _sideOf(other) >= 0);
    }
    // A stop in another group that cannot be placed stands beside the list,
    // the details after it; one that can be placed stands where it is.
    final side = _sideOf(focus);
    final after = side > 0 || (side == 0 && !_inListGroup(focusContext));
    return after && (other == null || _sideOf(other) < 0);
  }

  /// Where [node] stands against the rows: -1 before them, 1 after them, 0
  /// where it cannot be told. In the list's own scroll that is by scroll
  /// offset, which holds for a list below the viewport too. Elsewhere the
  /// traversal orders the screen gives both decide, and without them where
  /// the scroll view stands on the screen.
  int _sideOf(FocusNode node) {
    final render = context.findRenderObject();
    final nodeContext = node.context;
    final nodeRender = nodeContext?.findRenderObject();
    if (render is! RenderSliver ||
        !render.attached ||
        nodeContext == null ||
        nodeRender == null) {
      return 0;
    }
    final viewport = RenderAbstractViewport.maybeOf(render);
    if (viewport == null) return 0;
    if (RenderAbstractViewport.maybeOf(nodeRender) == viewport) {
      final start = render.constraints.precedingScrollExtent;
      final end = start + (render.geometry?.scrollExtent ?? 0);
      final nodeHeight = nodeRender is RenderBox ? nodeRender.size.height : 0;
      final offset = viewport.getOffsetToReveal(nodeRender, 0).offset;
      if (offset + nodeHeight <= start + 1) return -1;
      if (offset >= end - 1) return 1;
      return 0;
    }
    final mine = FocusTraversalOrder.maybeOf(context);
    final theirs = FocusTraversalOrder.maybeOf(nodeContext);
    if (mine != null && theirs != null) {
      if (mine.runtimeType != theirs.runtimeType) return 0;
      return theirs.compareTo(mine).sign;
    }
    if (mine != null || theirs != null) return 0;
    final RenderObject scrollView = viewport;
    if (scrollView is! RenderBox) return 0;
    final area = MatrixUtils.transformRect(
      scrollView.getTransformTo(null),
      Offset.zero & scrollView.size,
    );
    final rect = node.rect;
    if (rect.bottom <= area.top + 1) return -1;
    if (rect.top >= area.bottom - 1) return 1;
    return 0;
  }

  /// Shift+Tab on the scope's first stop, with rows after it, goes on out of
  /// the list when [GlitchLazySliver.wrapsBeforeRows] is off.
  bool _leavesBeforeRows(List<FocusNode> sorted, int place) {
    if (widget.wrapsBeforeRows) return false;
    for (var after = place + 1; after < sorted.length; after++) {
      if (_rowOfNode(sorted[after]) != null) return true;
    }
    return false;
  }

  /// Tab or Shift+Tab at the edge of the scope. A wrap that would land on a
  /// row is sent to the true first or last row, scrolled into view.
  bool _onWrap(
    FocusNode focus,
    List<FocusNode> sorted, {
    required bool forward,
  }) {
    if (widget.itemCount == 0 || sorted.isEmpty) return false;
    final wanted = _entryRow(forward: forward);
    final edge = forward ? sorted.first : sorted.last;
    final edgeIndex = _rowOfNode(edge);
    // An edge that is another control is where traversal lands rightly. One
    // that is a row is taken here even when it is the true first or last: it
    // can be built and outside the view, and traversal does not scroll to it.
    if (wanted == null || edgeIndex == null) return false;
    _goTo(
      wanted,
      backward: !forward,
      lastStop: !forward,
      keyInFlight: true,
      origin: focus,
    );
    return true;
  }

  /// [keyInFlight] says the key's own traversal has yet to run, and may land
  /// on another row. A move that went on after a reveal has no traversal left
  /// and leaves a click's focus where it is.
  void _goTo(
    int index, {
    required bool backward,
    required bool lastStop,
    required bool keyInFlight,
    required FocusNode origin,
  }) {
    final step = backward ? -1 : 1;
    final key = _keysTaken;
    var cursor = index;
    for (var hop = 0; hop < _emptyRowsSkipped; hop++) {
      if (!mounted || _rowAt(cursor) == null) return;
      if (!_moveContinues(origin)) return;
      final slot = _slots[cursor];
      if (slot == null || !slot.mounted) {
        _reveal.start(
          index: cursor,
          origin: origin,
          mounted: () => mounted,
          itemCount: () => widget.itemCount,
          position: _position,
          isBuilt: _built,
          nearest: _nearest,
          offsetOf: _offsetOfRow,
          onBuilt:
              () => _goTo(
                cursor,
                backward: backward,
                lastStop: lastStop,
                keyInFlight: false,
                origin: origin,
              ),
          acceptFocus: _moveContinues,
        );
        return;
      }
      final node = lastStop ? _lastFocusable(slot) : _firstFocusable(slot);
      if (node != null) {
        _focus(node);
        if (!keyInFlight) return;
        // Traversal of this same key runs after the handler and can land on a
        // built row. Put the focus back on the row this move asked for.
        final landed = cursor;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _pointerTookFocus || key != _keysTaken) return;
          final current = FocusManager.instance.primaryFocus;
          if (current == null || current == node) return;
          if (!_moveContinues(origin)) return;
          // The traversal's own scroll can take the row out of the tree, and
          // the move then starts over from where the view now stands.
          if (!_built(landed)) {
            _goTo(
              landed,
              backward: backward,
              lastStop: lastStop,
              keyInFlight: false,
              origin: origin,
            );
            return;
          }
          _focus(node);
        });
        return;
      }
      cursor += step;
    }
  }

  /// The row at [index], when the list has one there.
  int? _rowAt(int index) =>
      index < 0 || index >= widget.itemCount ? null : index;

  /// The header's close control and these rows share the drawer's group, and
  /// not always one focus scope.
  bool _inListGroup(BuildContext focusContext) {
    final group = FocusTraversalGroup.maybeOf(context);
    return group != null && FocusTraversalGroup.maybeOf(focusContext) == group;
  }

  /// Whether the move that started on [origin] still owns the focus: it is
  /// on [origin], or traversal of this key or the scroll that unmounted
  /// [origin] took it elsewhere. The search taking the caret is a new move.
  bool _moveContinues(FocusNode origin) {
    if (_pointerTookFocus) return false;
    final current = FocusManager.instance.primaryFocus;
    if (current == origin) return true;
    final currentContext = current?.context;
    if (current == null || currentContext == null) {
      return origin.context?.mounted != true;
    }
    return !_inTextField(currentContext);
  }

  ScrollPosition? _position() => Scrollable.maybeOf(context)?.position;

  bool _built(int index) {
    final slot = _slots[index];
    return slot != null && slot.mounted;
  }

  LazyRowMeasure? _nearest(int target) {
    int? index;
    for (final entry in _slots.entries) {
      if (!entry.value.mounted) continue;
      if (index == null ||
          (entry.key - target).abs() < (index - target).abs()) {
        index = entry.key;
      }
    }
    if (index == null) return null;
    final render = _slots[index]!.findRenderObject();
    if (render is! RenderBox || !render.hasSize || !render.attached) {
      return null;
    }
    final viewport = RenderAbstractViewport.maybeOf(render);
    if (viewport == null) return null;
    return (
      index: index,
      offset: viewport.getOffsetToReveal(render, 0).offset,
      extent: render.size.height + widget.gap,
    );
  }

  /// Where the row at [index] starts in the scroll, for rows whose extents
  /// are known, which is exact where an estimate from the rows built is not.
  double? _offsetOfRow(int index) {
    final render = context.findRenderObject();
    if (render is! RenderSliver || !render.attached) return null;
    final double start;
    if (widget.itemExtent case final extent?) {
      start = index * (extent + widget.gap);
    } else if (_offsets case final offsets?) {
      start = offsets[widget.gap != 0 ? index * 2 : index];
    } else {
      return null;
    }
    return render.constraints.precedingScrollExtent + start;
  }

  List<FocusNode> _sorted(FocusNode focus) {
    final scope = focus.nearestScope;
    if (scope == null) return const [];
    // The group's own order, the drawer's header included. The policy keeps
    // the sort for its own traversal; the list is that order, read only.
    final policy = FocusTraversalGroup.of(focus.context!);
    // ignore: invalid_use_of_protected_member
    final sorted = policy.sortDescendants(scope.traversalDescendants, focus);
    return [
      for (final node in sorted)
        if (node.canRequestFocus && !node.skipTraversal) node,
    ];
  }

  /// Whether the next stop in reading order is still one of these rows. Tab
  /// inside a row, from its name to its star, must not scroll.
  bool _readingStaysInList(FocusNode current, {required bool forward}) {
    // By position a held head stands among the rows behind it, and the way back
    // to the top among a server's controls, so there only the row's own are read.
    if (widget.heads.isNotEmpty || widget.isChosen != null) {
      final stops = _stopsBeside(current);
      return current != (forward ? stops.last : stops.first);
    }
    final scope = current.nearestScope;
    if (scope == null) return false;
    final sorted = _readingOrder.ordered(scope.traversalDescendants, current);
    final place = sorted.indexOf(current);
    if (place < 0) return false;
    final next = forward ? place + 1 : place - 1;
    if (next < 0 || next >= sorted.length) return false;
    final nodeContext = sorted[next].context;
    return nodeContext != null && _indexOf(nodeContext) != null;
  }

  /// The stops of the row that holds [focus], in reading order.
  List<FocusNode> _stopsBeside(FocusNode focus) =>
      _focusablesIn(_slots[_rowOfNode(focus)]!);

  /// The nearest row slot belongs to another list: this key is not ours.
  bool _inAnotherList(BuildContext focusContext) {
    var another = false;
    focusContext.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is _LazySlot) {
        another = widget.owner != this;
        return false;
      }
      return true;
    });
    return another;
  }

  int? _indexOf(BuildContext context) {
    int? index;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is! _LazySlot) return true;
      if (widget.owner == this) index = widget.index;
      return false;
    });
    return index;
  }

  int? _rowOfNode(FocusNode node) {
    final nodeContext = node.context;
    return nodeContext == null ? null : _indexOf(nodeContext);
  }

  LocalKey _keyAt(int index, Key? childKey) =>
      widget.itemKey?.call(index) ?? _slotKey(childKey, index);

  /// Where a built row moved to. The list matches children by index unless
  /// this says which index now holds the row's key.
  int? _itemIndexOf(Key key) {
    final itemKey = widget.itemKey;
    if (itemKey == null) return key is _SlotIndex ? key.index : null;
    // A row with no key of its own is found by no other index, and looking for
    // one would read every row's.
    if (key is! LocalKey || key is _SlotIndex) return null;
    var index = _indexByKey[key];
    while (index == null && _keysRead < widget.itemCount) {
      final read = itemKey(_keysRead);
      if (read != null) _indexByKey[read] = _keysRead;
      if (read == key) index = _keysRead;
      _keysRead++;
    }
    return index;
  }

  void _focus(FocusNode node) {
    node.requestFocus();
    final nodeContext = node.context;
    if (nodeContext == null || !nodeContext.mounted) return;
    // A held head that is being pushed out comes back whole.
    final row = _indexOf(nodeContext);
    bringScrollTargetIntoView(
      row != null && _isHeld(row) ? _slots[row]! : nodeContext,
    );
  }

  Widget _item(BuildContext context, int index) {
    if (_isHead(index)) {
      // The head stands over this room.
      return SizedBox(key: _keyAt(index, null));
    }
    return _row(context, index);
  }

  bool _isHead(int index) {
    final heads = widget.heads;
    final place = lowerBound(heads, (
      index: index,
      end: 0,
    ), compare: (head, other) => head.index.compareTo(other.index));
    return place < heads.length && heads[place].index == index;
  }

  Widget _row(BuildContext context, int index) {
    final child = widget.itemBuilder(context, index);
    if (!widget.takesKeys) {
      return KeyedSubtree(key: _keyAt(index, child.key), child: child);
    }
    return _LazySlot(
      key: _keyAt(index, child.key),
      index: index,
      owner: this,
      onSlot: _note,
      onFocus: _noteFocus,
      child: child,
    );
  }

  double? _extentAt(int index) =>
      widget.itemExtent ?? widget.itemExtentAt?.call(index);

  @override
  Widget build(BuildContext context) {
    _indexByKey.clear();
    _keysRead = 0;
    _offsets = null;
    final known = widget.itemExtent != null || widget.itemExtentAt != null;
    if (!known) {
      if (widget.gap == 0) {
        return SliverList.builder(
          itemCount: widget.itemCount,
          findChildIndexCallback: _itemIndexOf,
          itemBuilder: _item,
        );
      }
      return SliverList.separated(
        itemCount: widget.itemCount,
        findItemIndexCallback: _itemIndexOf,
        separatorBuilder: (_, _) => SizedBox(height: widget.gap),
        itemBuilder: _item,
      );
    }
    if (widget.gap == 0 &&
        widget.itemExtent != null &&
        widget.isChosen == null) {
      return SliverFixedExtentList.builder(
        itemCount: widget.itemCount,
        itemExtent: widget.itemExtent!,
        findChildIndexCallback: _itemIndexOf,
        itemBuilder: _item,
      );
    }
    final gap = widget.gap;
    final separated = gap != 0;
    final childCount =
        separated ? math.max(0, widget.itemCount * 2 - 1) : widget.itemCount;
    final offsets = Float64List(childCount + 1);
    for (var childIndex = 0; childIndex < childCount; childIndex++) {
      final extent =
          separated && childIndex.isOdd
              ? gap
              : _extentAt(separated ? childIndex ~/ 2 : childIndex)!;
      offsets[childIndex + 1] = offsets[childIndex] + extent;
    }
    _offsets = offsets;
    final list = SliverPrefixExtentList(
      offsets: offsets,
      orderMove: _move,
      ground: widget.ground,
      delegate: SliverChildBuilderDelegate(
        (context, childIndex) {
          if (separated && childIndex.isOdd) return SizedBox(height: gap);
          final index = separated ? childIndex ~/ 2 : childIndex;
          return _item(context, index);
        },
        childCount: childCount,
        findChildIndexCallback: (key) {
          final index = _itemIndexOf(key);
          if (index == null) return null;
          return separated ? index * 2 : index;
        },
      ),
    );
    if (widget.heads.isEmpty) return list;

    final places = [
      for (final (:index, :end) in widget.heads)
        HeldHeadPlace(
          start: offsets[index],
          extent: offsets[index + 1] - offsets[index],
          rowsEnd:
              end > index + 1
                  ? offsets[end] - widget.headRowsGap
                  : offsets[index + 1],
        ),
    ];
    final keys = [for (final head in widget.heads) _keyAt(head.index, null)];
    _headPlaces = Map.fromIterables(keys, places);

    // The same widget for the same head, so a scroll builds only one that comes.
    final headAt = <int, Widget>{};
    var shown = const <int>[];
    SliverHeldHeads? built;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final needed = _headsToBuild(places, keys, constraints);
        if (built case final built? when listEquals(needed, shown)) {
          return built;
        }
        shown = needed;
        return built = SliverHeldHeads(
          list: list,
          places: [for (final head in needed) places[head]],
          background: widget.ground!,
          heads: [
            for (final head in needed)
              headAt[head] ??= _heldHead(head, keys[head]),
          ],
        );
      },
    );
  }

  Widget _heldHead(int head, LocalKey key) => RepaintBoundary(
    key: key,
    child: IndexedSemantics(
      index: widget.heads[head].index,
      child: Builder(
        builder: (context) => _row(context, widget.heads[head].index),
      ),
    ),
  );

  /// Which of [GlitchLazySliver.heads] to build, in order: those within the
  /// cached stretch, the one that holds over it, and the one with the focus,
  /// which would lose it unbuilt.
  List<int> _headsToBuild(
    List<HeldHeadPlace> places,
    List<LocalKey> keys,
    SliverConstraints constraints,
  ) {
    /// The first head that starts at or past [offset].
    int firstFrom(double offset) => lowerBound(
      places,
      HeldHeadPlace(start: offset, extent: 0, rowsEnd: 0),
      compare: (place, wanted) => place.start.compareTo(wanted.start),
    );

    final scrolled = constraints.scrollOffset;
    final from = scrolled + constraints.cacheOrigin;
    final near = [
      for (
        // The head before the stretch may reach into it.
        var head = math.max(0, firstFrom(from) - 1);
        head < places.length &&
            places[head].start < from + constraints.remainingCacheExtent;
        head++
      )
        head,
    ];
    final holding = firstFrom(scrolled) - 1;
    final focused = keys.indexWhere((key) => key == _focusedRow);
    return {
      ...near,
      ..._leavingHeads,
      if (holding >= 0) holding,
      if (focused >= 0) focused,
    }.sorted((one, other) => one.compareTo(other));
  }
}

/// Reading order inside one row: the name, then the star, then the menu.
class _ReadingOrder extends ReadingOrderTraversalPolicy {
  List<FocusNode> ordered(Iterable<FocusNode> nodes, FocusNode current) =>
      sortDescendants(nodes, current).toList();
}

final _readingOrder = _ReadingOrder();

/// The slot follows the child's key, so a reorder keeps the row's state —
/// an inline rename, the focus — on that item. A child with no key is the
/// index, and that key is not a server id.
LocalKey _slotKey(Key? childKey, int index) =>
    childKey is LocalKey && childKey is! GlobalKey
        ? childKey
        : _SlotIndex(index);

class _SlotIndex extends LocalKey {
  const _SlotIndex(this.index);

  final int index;

  @override
  bool operator ==(Object other) => other is _SlotIndex && other.index == index;

  @override
  int get hashCode => index.hashCode;
}

class _LazySlot extends StatefulWidget {
  const _LazySlot({
    required this.index,
    required this.owner,
    required this.onSlot,
    required this.onFocus,
    required this.child,
    super.key,
  });

  final int index;

  /// The list the row belongs to: a key reaching a row of another list, or of
  /// a list inside this one's row, is not this list's.
  final State owner;
  final void Function(int index, BuildContext slot, bool present) onSlot;
  final void Function(Key? row, bool focused) onFocus;
  final Widget child;

  @override
  State<_LazySlot> createState() => _LazySlotState();
}

class _LazySlotState extends State<_LazySlot>
    with AutomaticKeepAliveClientMixin<_LazySlot> {
  bool _holdsFocus = false;

  /// A row that holds the focus stays built while it scrolls out of the
  /// cache: unbuilt, it would drop the focus back to the control before it.
  @override
  bool get wantKeepAlive => _holdsFocus;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.onSlot(widget.index, context, true);
  }

  @override
  void didUpdateWidget(_LazySlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      widget.onSlot(oldWidget.index, context, false);
    }
    widget.onSlot(widget.index, context, true);
  }

  @override
  void dispose() {
    widget.onSlot(widget.index, context, false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (hasFocus) {
        _holdsFocus = hasFocus;
        widget.onFocus(widget.key, hasFocus);
        updateKeepAlive();
      },
      child: widget.child,
    );
  }
}

/// The focus node of a text field belongs to its [EditableText], which is not
/// its own ancestor.
bool _inTextField(BuildContext context) =>
    context.widget is EditableText ||
    context.findAncestorWidgetOfExactType<EditableText>() != null;

FocusNode? _firstFocusable(BuildContext root) =>
    _edgeFocusable(root, first: true);

FocusNode? _lastFocusable(BuildContext root) =>
    _edgeFocusable(root, first: false);

FocusNode? _edgeFocusable(BuildContext root, {required bool first}) {
  final inside = _focusablesIn(root);
  return first ? inside.firstOrNull : inside.lastOrNull;
}

/// The focus stops under [root], in reading order.
List<FocusNode> _focusablesIn(BuildContext root) {
  final scope = Focus.maybeOf(root, scopeOk: true)?.nearestScope;
  if (scope == null) return const [];
  final inside =
      scope.traversalDescendants.where((node) {
        final nodeContext = node.context;
        if (nodeContext == null ||
            !node.canRequestFocus ||
            node.skipTraversal) {
          return false;
        }
        return _contains(root, nodeContext);
      }).toList();
  if (inside.isEmpty) return const [];
  return _readingOrder.ordered(inside, inside.first);
}

bool _contains(BuildContext ancestor, BuildContext descendant) {
  var found = false;
  descendant.visitAncestorElements((element) {
    if (element == ancestor) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}
