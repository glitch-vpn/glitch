// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';
import 'keyboard_focus.dart' show GlitchFocusRing;
import 'tv_focus.dart';

/// The identity of each of [items] for a list whose entries have none of their
/// own: an item compared by `==` (an object without an override is its own
/// identity), told apart from an earlier occurrence of itself by how many came
/// before it.
List<Object> tvIdentityKeys(List<Object> items) {
  final seen = <Object, int>{};
  return [
    for (final item in items)
      (item, seen.update(item, (count) => count + 1, ifAbsent: () => 0)),
  ];
}

/// What the anchor of a lazy list reads as to a test. It has no semantics of
/// its own: it holds the focus for a moment, and a focused node with no label
/// would lend its focus to the section title around the list.
const tvLazyAnchorLabel = 'tv lazy list anchor';

/// The focus node of a [TvLazyRow]. `TvScreen` knows a lazy list by it: the
/// rows of one [walk] are one stop of the screen's order, entered through
/// [TvLazyWalk.enter] and left by ↑ from the first row.
class TvLazyRowNode extends FocusNode {
  TvLazyRowNode({required this.walk, super.debugLabel});

  final TvLazyWalk walk;
}

/// How the D-pad walks a lazy list of [TvLazyRow]s, one row per press however
/// many presses come before a frame does.
///
/// Rows are told apart by the identity of what they show, not by their place:
/// the screen hands the walk the identities in order through [update] on every
/// build, and a row built for one of them registers itself. A press moves a
/// heading, the row the walk is going to, from where the last press left it;
/// the focus follows only once that row is built, by scrolling toward it a
/// half viewport per frame while it is not. So the focus is never handed to a
/// row that does not exist, and the row the focus stands on is the one drawn
/// ringed until the move lands, or none while the focus waits for it at the
/// [TvLazyAnchor] (a lazy list drops what leaves its cache, and a focus node
/// outliving its row hands the focus to the root scope).
///
/// A move is the walk's own only while the focus is on the anchor, on one of
/// its rows or on no one (the root scope): a press of ← that went to the lead,
/// a dialog or a toast that took the focus, drops the move, so the walk never
/// takes the focus back from where it went.
///
/// A screen makes one walk per list, wraps the list in its [TvLazyAnchor],
/// hands it to every row, and disposes it.
class TvLazyWalk {
  List<Object> _keys = const [];
  Map<Object, int> _indexOf = const {};
  final _rows = <Object, _TvLazyRowState>{};

  Object? _stood;
  int _stoodIndex = 0;
  Object? _heading;
  bool _landOnLastChild = false;
  bool _scrolling = false;
  bool _focusLostWithRow = false;
  int _revealRun = 0;
  bool _disposed = false;

  /// Holds the focus while a move scrolls toward a row not built yet.
  final _anchor = FocusNode(skipTraversal: true, debugLabel: tvLazyAnchorLabel);

  /// Tells the walk the identities the list shows, in order. The screen calls
  /// this from its build, before the rows are built.
  void update(List<Object> keys) {
    _keys = keys;
    _indexOf = {for (final (index, key) in keys.indexed) key: index};
    if (_stood case final stood? when _indexOf[stood] != null) {
      final index = _indexOf[stood]!;
      if (index != _stoodIndex && _rows[stood]?.node.hasFocus == true) {
        _scheduleReveal();
      }
      _stoodIndex = index;
    }
    if (_heading case final heading? when !_indexOf.containsKey(heading)) {
      _heading = null;
    }
  }

  void dispose() {
    _disposed = true;
    _anchor.dispose();
  }

  /// Whether the focus stands on the list's first row with no move on its way
  /// and the list scrolled to its top, with whatever stands above that row in
  /// the scroll view: the one place ↑ leaves the list from. A row focused but
  /// not yet scrolled to is not it, or a held ↑ would pass on to the stop above
  /// before the first row was ever drawn ringed.
  bool get isOnFirstRow {
    if (_heading != null || _keys.isEmpty || _stood != _keys.first) {
      return false;
    }
    final row = _rows[_stood];
    final position =
        row == null ? null : Scrollable.maybeOf(row.context)?.position;
    return row != null &&
        row.node.hasFocus &&
        row.isLaidOut &&
        position != null &&
        position.pixels - position.minScrollExtent < 0.5;
  }

  /// The stop a further key press moves from, including a move still landing.
  Object? get currentKey => _heading ?? _stood;

  /// Moves within the list to a named stop, such as the start of a date group.
  void goTo(Object key) {
    if (!_indexOf.containsKey(key)) return;
    _heading = key;
    _landOnLastChild = false;
    _settle();
  }

  /// Keeps the focus at the anchor until the jump lays out the first stop.
  void goToStart(ScrollPosition position) {
    if (_keys.isEmpty) return;
    _heading = _keys.first;
    _landOnLastChild = false;
    _focusLostWithRow = false;
    _scrolling = true;
    _anchor.requestFocus();
    position.jumpTo(position.minScrollExtent);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scrolling = false;
      _settle();
    });
  }

  /// Focuses a built stop when the page returns from a level opened over it.
  void focusBuilt(Object key) => _rows[key]?.node.requestFocus();

  KeyEventResult _onAnchorKey(FocusNode node, KeyEvent event) {
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    return switch (tvDirectionOf(event)) {
      TvDirection.up => move(-1, toLastChild: true),
      TvDirection.down => move(1),
      TvDirection.left || TvDirection.right || null =>
        isTvSelect(event) ? KeyEventResult.handled : KeyEventResult.ignored,
    };
  }

  /// Puts the focus on the row last stood on if it is in view, else on the
  /// first row in view; false where the list has no row built.
  bool enter() {
    final rows = _builtRows();
    if (rows.isEmpty) return false;
    final stood = _stood == null ? null : _rows[_stood];
    final target =
        (stood != null && stood.isInView ? stood : null) ??
        rows.firstWhere((row) => row.isInView, orElse: () => rows.first);
    _heading = null;
    target.node.requestFocus();
    return true;
  }

  /// A ↑ or ↓ press: [delta] rows from where the walk was heading, or from the
  /// row the focus is on. ↑ at the first row is not taken, so it goes on to
  /// leave the list; every other press is taken, even where it moves nothing.
  KeyEventResult move(int delta, {bool toLastChild = false}) {
    final fromKey = _heading ?? _stood;
    final from =
        fromKey == null ? _stoodIndex : _indexOf[fromKey] ?? _stoodIndex;
    var to = from + delta;
    if (to < 0) {
      if (_heading == null) {
        if (isOnFirstRow) return KeyEventResult.ignored;
        // The first row has the focus but is not scrolled to yet.
        _scheduleReveal();
        return KeyEventResult.handled;
      }
      to = 0;
    }
    if (_keys.isEmpty) return KeyEventResult.handled;
    if (to >= _keys.length && _heading == null) return KeyEventResult.handled;
    to = math.min(to, _keys.length - 1);
    _heading = _keys[to];
    _landOnLastChild = toLastChild;
    _settle();
    return KeyEventResult.handled;
  }

  List<_TvLazyRowState> _builtRows() => [
    for (final row in _rows.values)
      if (row.isLaidOut) row,
  ]..sort(
    (a, b) => (_indexOf[a.widget.itemKey] ?? 0).compareTo(
      _indexOf[b.widget.itemKey] ?? 0,
    ),
  );

  ScrollPosition? get _position {
    final stood = _stood == null ? null : _rows[_stood];
    for (final row in [if (stood != null) stood, ..._rows.values]) {
      if (row.isLaidOut) return Scrollable.maybeOf(row.context)?.position;
    }
    return null;
  }

  /// Lands the heading: focuses its row once that is laid out, else scrolls a
  /// half viewport toward it and tries again after the frame.
  void _settle() {
    final heading = _heading;
    if (heading == null || _scrolling || _disposed) return;
    if (!_ownsFocus) {
      _heading = null;
      return;
    }
    final row = _rows[heading];
    if (row != null && row.isLaidOut) {
      _heading = null;
      final stop = _landOnLastChild ? row.childStops.lastOrNull : null;
      (stop ?? row.node).requestFocus();
      return;
    }
    final position = _position;
    if (position == null) {
      _giveUp();
      return;
    }
    // The row the focus is on may leave the list's cache with the scroll, and a
    // focus node whose row is gone hands the focus to the root scope, so the focus
    // waits at the anchor until the heading is built.
    if (_stoodHoldsFocus) _anchor.requestFocus();
    final before = position.pixels;
    position.jumpTo(_offsetToBuild(heading, position));
    if (position.pixels == before) {
      _giveUp();
      return;
    }
    _scrolling = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scrolling = false;
      _settle();
    });
  }

  /// Drops a move that cannot land, and gives the focus back to a row if it
  /// waits at the anchor.
  void _giveUp() {
    _heading = null;
    if (_anchor.hasPrimaryFocus) enter();
  }

  /// Whether the focus is where a move of this walk may take it from: on the
  /// anchor, on a row of the walk, or on no one.
  bool get _ownsFocus {
    final focus = FocusManager.instance.primaryFocus;
    return focus == null ||
        focus == FocusManager.instance.rootScope ||
        focus == _anchor ||
        _stoodHoldsFocus;
  }

  bool get _stoodHoldsFocus {
    final focus = FocusManager.instance.primaryFocus;
    return focus != null &&
        [
          focus,
          ...focus.ancestors,
        ].whereType<TvLazyRowNode>().any((node) => node.walk == this);
  }

  /// Where to scroll for the row of [heading], which is not built, to be: its
  /// place estimated from the built row nearest to it in the list, the rows
  /// between at the built rows' mean height, and the viewport centred on it. A
  /// lazy list builds the first row of a sliver it has no room for, so the
  /// built rows are not a run, and the nearest one may stand either side. An
  /// estimate the scroll is already at moves half a viewport toward the
  /// heading instead, so that every frame gets closer.
  double _offsetToBuild(Object heading, ScrollPosition position) {
    final target = _indexOf[heading] ?? 0;
    final built = _builtRows();
    int distance(_TvLazyRowState row) =>
        ((_indexOf[row.widget.itemKey] ?? 0) - target).abs();
    final nearest = built.reduce((a, b) => distance(b) < distance(a) ? b : a);
    final nearestIndex = _indexOf[nearest.widget.itemKey] ?? 0;
    final mean =
        built.map((row) => row.extent(position.axis)).reduce((a, b) => a + b) /
        built.length;
    final estimate =
        (nearest.scrollOffset ?? position.pixels) +
        (target - nearestIndex) * mean;
    var offset = estimate - position.viewportDimension / 2;
    if ((offset - position.pixels).abs() < 1) {
      offset =
          position.pixels +
          (target > nearestIndex ? 1 : -1) * position.viewportDimension / 2;
    }
    return offset.clamp(position.minScrollExtent, position.maxScrollExtent);
  }

  void _focused(Object key, _TvLazyRowState row) {
    _stood = key;
    _stoodIndex = _indexOf[key] ?? _stoodIndex;
    _focusLostWithRow = false;
    if (_heading == key) _heading = null;
    _scheduleReveal();
  }

  void _rowDisposed(Object key, _TvLazyRowState row) {
    if (_rows[key] == row) _rows.remove(key);
    if (_stood == key && row._holdsFocus) {
      _focusLostWithRow = true;
      SchedulerBinding.instance.addPostFrameCallback((_) => _restoreFocus());
    }
  }

  /// A listing that changed under the focus rebuilt its row: the focus goes
  /// back to the item it stood on, or where that item stood if it is gone.
  void _restoreFocus() {
    if (!_focusLostWithRow || _disposed || _keys.isEmpty) return;
    if (_stoodHoldsFocus || _heading != null) {
      _focusLostWithRow = false;
      return;
    }
    _focusLostWithRow = false;
    _landOnLastChild = false;
    final stood = _stood;
    _heading =
        stood != null && _indexOf.containsKey(stood)
            ? stood
            : _keys[math.min(_stoodIndex, _keys.length - 1)];
    _settle();
  }

  void _scheduleReveal() {
    final run = ++_revealRun;
    SchedulerBinding.instance.addPostFrameCallback((_) => _reveal(run, 0));
  }

  /// Scrolls the row the focus stands on into view with its ring, and looks
  /// again once the scroll ends: a move that came while it ran, or rows laid
  /// out by it, may have left the row short of where it should be. A newer
  /// focus replaces the run, and no run starts while a move is on its way.
  void _reveal(int run, int attempt) {
    if (_disposed || run != _revealRun || _heading != null || attempt > 3) {
      return;
    }
    final row = _stood == null ? null : _rows[_stood];
    if (row == null || !row.node.hasFocus || !row.isLaidOut) return;
    final position = Scrollable.maybeOf(row.context)?.position;
    // The first row brings the top of the scroll view with it.
    final target =
        _stood == _keys.first ? position?.minScrollExtent : row.revealOffset;
    if (position == null || target == null) return;
    if ((target - position.pixels).abs() < 0.5) return;

    void again() {
      SchedulerBinding.instance
        ..addPostFrameCallback((_) => _reveal(run, attempt + 1))
        ..scheduleFrame();
    }

    // A scroll still running from the row before is behind a held arrow, so
    // this one jumps: the ring is never left outside the list.
    if (position.isScrollingNotifier.value ||
        MediaQuery.disableAnimationsOf(row.context)) {
      position.jumpTo(target);
      again();
    } else {
      position
          .animateTo(
            target,
            duration: TvLayout.focusScroll,
            curve: TvLayout.focusScrollCurve,
          )
          .then((_) => again());
    }
  }
}

/// Wraps the lazy list of [walk]: the place the focus waits while the walk
/// scrolls toward a row that is not built yet, where OK does nothing since no
/// row is drawn ringed. Every walk has one, around the rows it walks.
class TvLazyAnchor extends StatelessWidget {
  const TvLazyAnchor({required this.walk, required this.child, super.key});

  final TvLazyWalk walk;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: walk._anchor,
    includeSemantics: false,
    onKeyEvent: walk._onAnchorKey,
    child: child,
  );
}

/// One row of a lazy list the D-pad stands on, which a [TvLazyWalk] walks (K35):
/// F1's ring round it, drawn outside and over whatever edge is there, [builder]
/// told whether it holds the focus so it can lift its own fill, and OK running
/// [onSelect] on the row drawn ringed. ↑ and ↓ are the walk's, so a row takes
/// no keys of its own.
///
/// [itemKey] is the identity of what the row shows and [TvLazyWalk.update]
/// holds the same identities in order. The row scrolls itself into view when it
/// is reached, through the walk, keeping [clearBelow] of the viewport free
/// under it for a fade the list ends in.
class TvLazyRow extends StatefulWidget {
  TvLazyRow({
    required this.walk,
    required this.itemKey,
    required this.radius,
    required this.builder,
    this.label,
    this.debugLabel,
    this.clearAbove = 0,
    this.clearBelow = 0,
    this.onSelect,
    this.onKeyEvent,
    this.keepChildSemantics = false,
    this.checked,
    this.allowsChildFocus = false,
  }) : super(key: ValueKey(itemKey));

  final TvLazyWalk walk;
  final Object itemKey;

  /// The element's own corner radius, scaled.
  final double radius;
  final Widget Function(BuildContext context, bool focused) builder;

  /// What a screen reader says.
  final String? label;
  final String? debugLabel;
  final double clearAbove;
  final double clearBelow;
  final VoidCallback? onSelect;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;
  final bool keepChildSemantics;

  /// Set when the row is a checkbox.
  final bool? checked;
  final bool allowsChildFocus;

  @override
  State<TvLazyRow> createState() => _TvLazyRowState();
}

class _TvLazyRowState extends State<TvLazyRow> {
  late final TvLazyRowNode node = TvLazyRowNode(
    walk: widget.walk,
    debugLabel: widget.debugLabel ?? widget.label,
  );

  List<FocusNode> get childStops =>
      widget.allowsChildFocus ? node.traversalDescendants.toList() : const [];

  /// The ring has been drawn since the focus arrived. An OK before that would
  /// act on a row the screen has not shown ringed.
  bool _ringDrawn = true;

  /// The node held the focus when it last told. The row's own focus widget has
  /// detached by the time the row is disposed, which has taken the focus off
  /// the node, so only this still says that the row went with the focus.
  bool _holdsFocus = false;

  @override
  void initState() {
    super.initState();
    widget.walk._rows[widget.itemKey] = this;
    node.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.walk._rowDisposed(widget.itemKey, this);
    node
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!mounted) return;
    _holdsFocus = node.hasFocus;
    if (node.hasFocus) {
      _ringDrawn = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _ringDrawn = true);
      widget.walk._focused(widget.itemKey, this);
    }
    setState(() {});
  }

  double extent(Axis axis) {
    final size = (context.findRenderObject()! as RenderBox).size;
    return axis == Axis.vertical ? size.height : size.width;
  }

  /// Where the row's leading edge stands along its scroll view.
  double? get scrollOffset {
    final box = context.findRenderObject();
    final viewport =
        box is RenderBox ? RenderAbstractViewport.maybeOf(box) : null;
    if (box is! RenderBox || viewport == null) return null;
    return viewport.getOffsetToReveal(box, 0).offset;
  }

  /// Whether the row is laid out in the frame on screen: a row a lazy list
  /// keeps alive past its cache is built but not laid out.
  bool get isLaidOut {
    if (!mounted) return false;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    for (RenderObject? at = box; at != null; at = at.parent) {
      if (at.parentData case final SliverMultiBoxAdaptorParentData data) {
        return !data.keptAlive;
      }
    }
    return true;
  }

  /// Where the scroll position must be for the row to show with its ring and
  /// the clear space under it, the nearest to where it is; null when the row
  /// is in no scroll view.
  double? get revealOffset {
    if (!mounted) return null;
    final box = context.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (box is! RenderBox || position == null) return null;
    final viewport = RenderAbstractViewport.maybeOf(box) as RenderObject?;
    if (viewport == null) return null;
    final reach = GlitchFocusRing.reach(context.tokens.metrics);
    final rect = Rect.fromLTRB(
      -reach,
      -reach - widget.clearAbove,
      box.size.width + reach,
      box.size.height + reach + widget.clearBelow,
    );
    // The viewport's estimated reveal offset can include the size of a pinned
    // header in a sliver group. Compare the laid-out row to the viewport.
    final target = MatrixUtils.transformRect(
      box.getTransformTo(viewport),
      rect,
    );
    final bounds = viewport.paintBounds;
    final (leading, trailing) = switch (position.axisDirection) {
      AxisDirection.down => (
        target.top - bounds.top,
        target.bottom - bounds.bottom,
      ),
      AxisDirection.up => (
        bounds.bottom - target.bottom,
        bounds.top - target.top,
      ),
      AxisDirection.right => (
        target.left - bounds.left,
        target.right - bounds.right,
      ),
      AxisDirection.left => (
        bounds.right - target.right,
        bounds.left - target.left,
      ),
    };
    final atStart = position.pixels + leading;
    final atEnd = position.pixels + trailing;
    return position.pixels
        .clamp(math.min(atStart, atEnd), math.max(atStart, atEnd))
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
  }

  /// Whether the row shows whole with its ring where the list stands.
  bool get isInView {
    final position = Scrollable.maybeOf(context)?.position;
    final target = revealOffset;
    return position != null &&
        target != null &&
        (target - position.pixels).abs() < 0.5;
  }

  KeyEventResult _onKeyEvent(KeyEvent event) {
    switch (tvDirectionOf(event)) {
      case TvDirection.up || TvDirection.down:
        final delta = tvDirectionOf(event) == TvDirection.up ? -1 : 1;
        if (widget.allowsChildFocus && widget.walk._heading == null) {
          final stops = [node, ...childStops];
          final next =
              stops.indexOf(FocusManager.instance.primaryFocus!) + delta;
          if (next >= 0 && next < stops.length) {
            stops[next].requestFocus();
            return KeyEventResult.handled;
          }
        }
        return widget.walk.move(delta, toLastChild: delta < 0);
      case TvDirection.left || TvDirection.right || null:
        break;
    }
    if (isTvSelect(event) && widget.onSelect != null) {
      if (_ringDrawn) widget.onSelect!();
      return KeyEventResult.handled;
    }
    return widget.onKeyEvent?.call(event) ?? KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final focused = node.hasFocus;

    return Semantics(
      container: true,
      button: widget.onSelect != null && widget.checked == null,
      checked: widget.checked,
      focusable: true,
      focused: focused,
      label: widget.label,
      onTap: widget.onSelect,
      child: ExcludeSemantics(
        excluding: !widget.keepChildSemantics,
        child: TvFocusFrame(
          node: node,
          ringed: node.hasPrimaryFocus,
          radius: widget.radius,
          onKeyEvent: _onKeyEvent,
          child: ExcludeFocus(
            excluding: !widget.allowsChildFocus,
            child: widget.builder(context, focused),
          ),
        ),
      ),
    );
  }
}
