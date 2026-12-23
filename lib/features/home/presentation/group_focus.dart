// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/repositories/server_group.dart';

/// Keep a keyboard stop on its group across insertions. If the group leaves,
/// bring Auto back into the viewport before asking its row for focus.
mixin GroupFocus<T extends StatefulWidget> on State<T> {
  final _auto = FocusNode(canRequestFocus: false, skipTraversal: true);
  final groupSearch = GlitchSearchController();

  @override
  void dispose() {
    _auto.dispose();
    super.dispose();
  }

  Widget autoRow(Widget child) => Focus(
    focusNode: _auto,
    canRequestFocus: false,
    skipTraversal: true,
    child: child,
  );

  Widget groupRow(GroupKey key, Widget child) =>
      _GroupRow(key: ValueKey(key), owner: this, group: key, child: child);

  bool lostGroup(Iterable<GroupKey> keys, {bool openRemoved = false}) {
    // Read off the focus tree: the focused widget may belong to a screen that
    // leaves in this very frame, and its ancestors cannot be looked up.
    final focused = FocusManager.instance.primaryFocus;
    final row =
        focused?.ancestors
            .whereType<_GroupNode>()
            .where((node) => node.owner == this)
            .firstOrNull;
    if (!openRemoved && (row == null || keys.contains(row.group))) return false;
    final origin = row == null ? null : focused?.context;
    final scroll = origin == null ? null : Scrollable.maybeOf(origin)?.position;
    void focusAuto(Duration _) {
      if (!mounted) return;
      final node = _auto.traversalDescendants.firstOrNull;
      if (node == null) {
        if (context.shellMode
            case ShellMode.desktopSimple || ShellMode.desktopAdvanced) {
          groupSearch.focus();
        }
        return;
      }
      node.requestFocus();
      if (node.context case final target?) bringScrollTargetIntoView(target);
    }

    WidgetsBinding.instance.addPostFrameCallback((time) {
      if (!mounted) return;
      if (_auto.context == null &&
          scroll != null &&
          scroll.hasPixels &&
          scroll.pixels > 0) {
        scroll.jumpTo(0);
        WidgetsBinding.instance.addPostFrameCallback(focusAuto);
      } else {
        focusAuto(time);
      }
    });
    return true;
  }
}

class _GroupNode extends FocusNode {
  _GroupNode(this.owner, this.group)
    : super(canRequestFocus: false, skipTraversal: true);

  final Object owner;
  final GroupKey group;
}

class _GroupRow extends StatefulWidget {
  const _GroupRow({
    required super.key,
    required this.owner,
    required this.group,
    required this.child,
  });

  final Object owner;
  final GroupKey group;
  final Widget child;

  @override
  State<_GroupRow> createState() => _GroupRowState();
}

class _GroupRowState extends State<_GroupRow> {
  late final _node = _GroupNode(widget.owner, widget.group);

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    child: widget.child,
  );
}
