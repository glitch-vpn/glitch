// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/glitch_tokens.dart';

/// The rows of a server choice, built as they scroll into view.
///
/// A row that is not built has no focus node, so Tab and the arrows stop at
/// the last one that is. The key then scrolls the next row into view and moves
/// the focus there once it exists.
class ServerChoiceSliver extends StatefulWidget {
  const ServerChoiceSliver({
    required this.itemCount,
    required this.itemBuilder,
    required this.gap,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double gap;

  @override
  State<ServerChoiceSliver> createState() => _ServerChoiceSliverState();
}

class _ServerChoiceSliverState extends State<ServerChoiceSliver> {
  final _slots = <int, BuildContext>{};

  void _note(int index, BuildContext slot, bool present) {
    if (present) {
      _slots[index] = slot;
    } else if (_slots[index] == slot) {
      _slots.remove(index);
    }
  }

  KeyEventResult _onKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    final tab = key == LogicalKeyboardKey.tab;
    final forward = key == LogicalKeyboardKey.arrowDown || (tab && !shift);
    final backward = key == LogicalKeyboardKey.arrowUp || (tab && shift);
    if (!forward && !backward) return KeyEventResult.ignored;

    final current = FocusManager.instance.primaryFocus;
    if (current == null || current.context == null) {
      return KeyEventResult.ignored;
    }
    if (_builtBeyond(index, forward: forward)) {
      return KeyEventResult.ignored;
    }
    // Tab still walks the controls of this row. An arrow leaves the row, so a
    // star beside the name is not a reason to stay.
    if (tab && _readingStaysInList(current, forward: forward)) {
      return KeyEventResult.ignored;
    }

    final target = index + (forward ? 1 : -1);
    if (target < 0 || target >= widget.itemCount) {
      return KeyEventResult.ignored;
    }
    _reveal(target, forward: forward);
    return KeyEventResult.handled;
  }

  /// Whether a built row lies past [index] in the direction of travel. The
  /// ordinary traversal reaches it, and scrolling would skip it.
  bool _builtBeyond(int index, {required bool forward}) {
    for (final entry in _slots.entries) {
      if (forward ? entry.key <= index : entry.key >= index) continue;
      final slot = entry.value;
      if (!slot.mounted) continue;
      if (_firstFocusable(slot) != null) return true;
    }
    return false;
  }

  /// Whether the next stop in reading order is still one of these rows. Tab
  /// inside a row, from its name to its star, must not scroll.
  bool _readingStaysInList(FocusNode current, {required bool forward}) {
    final scope = current.nearestScope;
    if (scope == null) return false;
    final sorted =
        ReadingOrderTraversalPolicy()
            .sortDescendants(scope.traversalDescendants, current)
            .toList();
    final place = sorted.indexOf(current);
    if (place < 0) return false;
    final next = forward ? place + 1 : place - 1;
    if (next < 0 || next >= sorted.length) return false;
    final context = sorted[next].context;
    return context != null && _indexOf(context) != null;
  }

  void _reveal(int index, {required bool forward, int tries = 0}) {
    if (!mounted || tries > 8) return;
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null || !position.hasContentDimensions) return;

    // The scroll extent is the whole panel, head and search included, and the
    // list's own rows share one height, so a row's place in the list is its
    // place in that extent. A short estimate grows once the jump lays out
    // more rows, and the next try reads it again.
    final fraction =
        widget.itemCount <= 1 ? 0.0 : index / (widget.itemCount - 1);
    final target = fraction * position.maxScrollExtent;
    final extent =
        context.tokens.metrics.listRow + context.tokens.metrics.listGap;
    if ((position.pixels - target).abs() > 1) {
      position.jumpTo(target);
    } else if (tries > 0) {
      final nudged = (position.pixels + (forward ? extent : -extent)).clamp(
        0.0,
        position.maxScrollExtent,
      );
      if (nudged != position.pixels) position.jumpTo(nudged);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final slot = _slots[index];
      if (slot == null || !slot.mounted) {
        _reveal(index, forward: forward, tries: tries + 1);
        return;
      }
      final node = _firstFocusable(slot);
      if (node == null) {
        final next = index + (forward ? 1 : -1);
        if (next < 0 || next >= widget.itemCount) return;
        _reveal(next, forward: forward, tries: tries + 1);
        return;
      }
      node.requestFocus();
      final nodeContext = node.context;
      if (nodeContext == null || !nodeContext.mounted) return;
      Scrollable.ensureVisible(
        nodeContext,
        alignmentPolicy:
            forward
                ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
                : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: widget.itemCount,
      separatorBuilder: (_, _) => SizedBox(height: widget.gap),
      itemBuilder:
          (context, index) => _ChoiceSlot(
            key: ValueKey(index),
            index: index,
            onSlot: _note,
            onKey: _onKey,
            child: widget.itemBuilder(context, index),
          ),
    );
  }
}

class _ChoiceSlot extends StatefulWidget {
  const _ChoiceSlot({
    required this.index,
    required this.onSlot,
    required this.onKey,
    required this.child,
    super.key,
  });

  final int index;
  final void Function(int index, BuildContext slot, bool present) onSlot;
  final KeyEventResult Function(int index, KeyEvent event) onKey;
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
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: (_, event) => widget.onKey(widget.index, event),
    child: widget.child,
  );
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

FocusNode? _firstFocusable(BuildContext root) {
  final scope = Focus.maybeOf(root, scopeOk: true);
  final nearest = scope?.nearestScope;
  if (nearest == null) return null;
  FocusNode? found;
  var top = double.infinity;
  for (final node in nearest.traversalDescendants) {
    final nodeContext = node.context;
    if (nodeContext == null || !node.canRequestFocus || node.skipTraversal) {
      continue;
    }
    if (!_contains(root, nodeContext)) continue;
    final dy = node.rect.top;
    if (dy < top) {
      top = dy;
      found = node;
    }
  }
  return found;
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
