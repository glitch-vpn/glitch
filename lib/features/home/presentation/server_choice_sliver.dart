// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../../core/ui/glitch_lazy_row_reveal.dart';

/// The rows of a server choice, built as they scroll into view.
///
/// A row that is not built has no focus node. Tab, Shift+Tab and the arrows
/// move onto it through [GlitchLazyRowReveal], and from the list's ends onto
/// the stops before and after it. Crossing backwards lands on the row's last
/// stop.
class ServerChoiceSliver extends StatefulWidget {
  const ServerChoiceSliver({
    required this.itemCount,
    required this.itemBuilder,
    required this.gap,
    this.itemKey,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double gap;

  /// The key of the row at [index], when the row carries one. A reorder finds
  /// the row by it, so the row's state stays with its server.
  final LocalKey? Function(int index)? itemKey;

  @override
  State<ServerChoiceSliver> createState() => _ServerChoiceSliverState();
}

class _ServerChoiceSliverState extends State<ServerChoiceSliver> {
  final _slots = <int, BuildContext>{};
  final _reveal = GlitchLazyRowReveal();

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
    _reveal.cancel();
    super.dispose();
  }

  void _note(int index, BuildContext slot, bool present) {
    if (present) {
      _slots[index] = slot;
    } else if (_slots[index] == slot) {
      _slots.remove(index);
    }
  }

  bool _onHardwareKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
    final focus = FocusManager.instance.primaryFocus;
    final focusContext = focus?.context;
    if (focus == null || focusContext == null || !mounted) return false;
    if (!_inListGroup(focusContext)) return false;

    final key = event.logicalKey;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    final tab = key == LogicalKeyboardKey.tab;
    final forward = key == LogicalKeyboardKey.arrowDown || (tab && !shift);
    final backward = key == LogicalKeyboardKey.arrowUp || (tab && shift);
    if (!forward && !backward) return false;

    final index = _indexOf(focusContext);
    if (index == null) {
      if (!tab) return false;
      return _fromOutside(focus, forward: forward);
    }
    if (tab && _readingStaysInList(focus, forward: forward)) return false;

    final target = index + (forward ? 1 : -1);
    if (target < 0 || target >= widget.itemCount) return false;
    _goTo(target, backward: backward, origin: focus);
    return true;
  }

  /// A key on a stop before or after the rows. Traversal that would land on
  /// a built row and skip the rows that are not built is taken here instead.
  bool _fromOutside(FocusNode focus, {required bool forward}) {
    final sorted = _sorted(focus);
    final place = sorted.indexOf(focus);
    if (place < 0) return false;
    final neighbor = _rowFrom(sorted, place, forward: forward);
    if (neighbor == null) {
      return _onWrap(focus, sorted, forward: forward);
    }
    if (forward) {
      if (neighbor == 0) return false;
      _goTo(0, backward: false, origin: focus);
      return true;
    }
    final last = widget.itemCount - 1;
    if (last < 0 || neighbor == last) return false;
    _goTo(last, backward: true, origin: focus);
    return true;
  }

  /// Tab or Shift+Tab at the edge of the scope. A wrap that would land inside
  /// the built window is sent to the true first or last row.
  bool _onWrap(
    FocusNode focus,
    List<FocusNode> sorted, {
    required bool forward,
  }) {
    if (widget.itemCount == 0) return false;
    final wanted = forward ? 0 : widget.itemCount - 1;
    final edge = sorted.isEmpty ? null : (forward ? sorted.first : sorted.last);
    final edgeContext = edge?.context;
    final edgeIndex = edgeContext == null ? null : _indexOf(edgeContext);
    // The edge stop is already the true first or last row, so traversal can
    // land on it. Any other wrap would land inside the built window.
    if (edge != focus && edgeIndex == wanted) return false;
    _goTo(wanted, backward: !forward, origin: focus);
    return true;
  }

  void _goTo(int index, {required bool backward, required FocusNode origin}) {
    final step = backward ? -1 : 1;
    var cursor = index;
    for (var hop = 0; hop < 8; hop++) {
      if (!mounted || cursor < 0 || cursor >= widget.itemCount) return;
      final current = FocusManager.instance.primaryFocus;
      if (current == null) return;
      if (current != origin && !_sameKeyStillMoving(origin)) return;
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
          onBuilt: () => _goTo(cursor, backward: backward, origin: origin),
          acceptFocus: _sameKeyStillMoving,
        );
        return;
      }
      final node = backward ? _lastFocusable(slot) : _firstFocusable(slot);
      if (node != null) {
        _focus(node, backward: backward);
        // Traversal of this same key runs after the handler and can land on a
        // built row. Put the focus back on the row this move asked for.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || node.context == null) return;
          final current = FocusManager.instance.primaryFocus;
          if (current == null || current == node) return;
          if (current != origin && !_sameKeyStillMoving(origin)) return;
          _focus(node, backward: backward);
        });
        return;
      }
      cursor += step;
    }
  }

  /// The header's close control and these rows share the drawer's group, and
  /// not always one focus scope.
  bool _inListGroup(BuildContext focusContext) {
    final group = FocusTraversalGroup.maybeOf(context);
    return group != null && FocusTraversalGroup.maybeOf(focusContext) == group;
  }

  /// Traversal of the key that started the move lands on a built row. A focus
  /// change onto the search, or onto nothing, is a different move.
  bool _sameKeyStillMoving(FocusNode origin) {
    final current = FocusManager.instance.primaryFocus;
    final currentContext = current?.context;
    if (current == null || current == origin || currentContext == null) {
      return false;
    }
    // The search taking the caret is a new move. Traversal of this key can
    // land on another control of the panel before the row is built.
    if (currentContext.findAncestorWidgetOfExactType<EditableText>() != null) {
      return false;
    }
    return true;
  }

  ScrollPosition? _position() => Scrollable.maybeOf(context)?.position;

  bool _built(int index) {
    final slot = _slots[index];
    return slot != null && slot.mounted;
  }

  LazyRowMeasure? _nearest(int target) {
    int? index;
    var distance = 1 << 30;
    for (final entry in _slots.entries) {
      if (!entry.value.mounted) continue;
      final gap = (entry.key - target).abs();
      if (gap >= distance) continue;
      distance = gap;
      index = entry.key;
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

  int? _rowFrom(List<FocusNode> sorted, int place, {required bool forward}) {
    final step = forward ? 1 : -1;
    for (
      var index = place + step;
      index >= 0 && index < sorted.length;
      index += step
    ) {
      final nodeContext = sorted[index].context;
      if (nodeContext == null) continue;
      final row = _indexOf(nodeContext);
      if (row != null) return row;
    }
    return null;
  }

  /// Whether the next stop in reading order is still one of these rows. Tab
  /// inside a row, from its name to its star, must not scroll.
  bool _readingStaysInList(FocusNode current, {required bool forward}) {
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

  LocalKey _keyAt(int index, Key? childKey) =>
      widget.itemKey?.call(index) ?? _slotKey(childKey, index);

  /// Where a built row moved to. The list matches children by index unless
  /// this says which index now holds the row's key.
  int? _itemIndexOf(Key key) {
    final itemKey = widget.itemKey;
    if (itemKey == null) return key is _SlotIndex ? key.index : null;
    for (var index = 0; index < widget.itemCount; index++) {
      if ((itemKey(index) ?? _SlotIndex(index)) == key) return index;
    }
    return null;
  }

  void _focus(FocusNode node, {required bool backward}) {
    node.requestFocus();
    final nodeContext = node.context;
    if (nodeContext == null || !nodeContext.mounted) return;
    Scrollable.ensureVisible(
      nodeContext,
      alignmentPolicy:
          backward
              ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
              : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: widget.itemCount,
      findItemIndexCallback: _itemIndexOf,
      separatorBuilder: (_, _) => SizedBox(height: widget.gap),
      itemBuilder: (context, index) {
        final child = widget.itemBuilder(context, index);
        return _ChoiceSlot(
          key: _keyAt(index, child.key),
          index: index,
          onSlot: _note,
          child: child,
        );
      },
    );
  }
}

/// Reading order inside one row: the name, then the star, then the menu.
class _ReadingOrder extends ReadingOrderTraversalPolicy {
  List<FocusNode> ordered(Iterable<FocusNode> nodes, FocusNode current) =>
      sortDescendants(nodes, current).toList();
}

final _readingOrder = _ReadingOrder();

/// The slot follows the child's key, so a reorder keeps the row's state —
/// an inline rename, the focus — on that server. A child with no key is the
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

class _ChoiceSlot extends StatefulWidget {
  const _ChoiceSlot({
    required this.index,
    required this.onSlot,
    required this.child,
    super.key,
  });

  final int index;
  final void Function(int index, BuildContext slot, bool present) onSlot;
  final Widget child;

  @override
  State<_ChoiceSlot> createState() => _ChoiceSlotState();
}

class _ChoiceSlotState extends State<_ChoiceSlot> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.onSlot(widget.index, context, true);
  }

  @override
  void didUpdateWidget(_ChoiceSlot oldWidget) {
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
  Widget build(BuildContext context) => widget.child;
}

int? _indexOf(BuildContext context) {
  int? index;
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is _ChoiceSlot) {
      index = widget.index;
      return false;
    }
    return true;
  });
  return index;
}

FocusNode? _firstFocusable(BuildContext root) =>
    _edgeFocusable(root, first: true);

FocusNode? _lastFocusable(BuildContext root) =>
    _edgeFocusable(root, first: false);

FocusNode? _edgeFocusable(BuildContext root, {required bool first}) {
  final scope = Focus.maybeOf(root, scopeOk: true)?.nearestScope;
  if (scope == null) return null;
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
  if (inside.isEmpty) return null;
  final sorted = _readingOrder.ordered(inside, inside.first);
  return first ? sorted.first : sorted.last;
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
