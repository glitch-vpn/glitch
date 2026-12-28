// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// One node a screen reader hears for the whole control: its name, role, state,
/// action and focus. What [child] itself reports is dropped, its focus with it
/// (`docs/map/app-ui.md`, *Widgets*), so the focus of the control inside is
/// said here again.
class ControlSemantics extends StatefulWidget {
  const ControlSemantics({
    required this.label,
    required this.onTap,
    required this.child,
    this.value,
    this.hint,
    this.button = false,
    this.selected,
    this.checked,
    this.toggled,
    this.oneOfGroup,
    this.expanded,
    super.key,
  });

  final String label;

  /// Null is a control that is drawn and does not answer.
  final VoidCallback? onTap;
  final Widget child;
  final String? value;
  final String? hint;
  final bool button;
  final bool? selected;

  /// Set when the control is a checkbox, or a radio with [oneOfGroup].
  final bool? checked;

  /// Set when the control is a switch.
  final bool? toggled;
  final bool? oneOfGroup;

  /// Set when the control opens and closes what stands under it.
  final bool? expanded;

  @override
  State<ControlSemantics> createState() => _ControlSemanticsState();
}

class _ControlSemanticsState extends State<ControlSemantics> {
  final _inside = FocusNode(
    debugLabel: 'control semantics',
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _focused = false;

  @override
  void dispose() {
    _inside.dispose();
    super.dispose();
  }

  void _focusControl() =>
      _inside.traversalDescendants.firstOrNull?.requestFocus();

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    // A disabled control has no action or focus to keep it apart from the
    // node beside it.
    return Semantics(
      container: true,
      button: widget.button,
      selected: widget.selected,
      checked: widget.checked,
      toggled: widget.toggled,
      inMutuallyExclusiveGroup: widget.oneOfGroup,
      expanded: widget.expanded,
      label: widget.label,
      value: widget.value,
      hint: widget.hint,
      enabled: enabled,
      focusable: enabled,
      focused: enabled ? _focused : null,
      onTap: widget.onTap,
      // `Focus` offers no such action on iOS either.
      onFocus:
          enabled && defaultTargetPlatform != TargetPlatform.iOS
              ? _focusControl
              : null,
      excludeSemantics: true,
      child: Focus(
        focusNode: _inside,
        includeSemantics: false,
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: widget.child,
      ),
    );
  }
}
