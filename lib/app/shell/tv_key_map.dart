// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/ui/tv_focus.dart';

/// The remote's keys for every route under it: the arrows move the focus in
/// their direction and OK activates. It stands above the navigator, so a
/// drawer, sheet, dialog or pushed screen is under it as the home page is.
///
/// A node's own key handler runs before this layer, so Home's D-pad order
/// (`TvHome`) wins wherever it handles a key.
///
/// A text field gives ↑ and ↓ up, since a remote has no other way out of it,
/// and keeps ← and → for its caret.
class TvKeyMap extends StatelessWidget {
  const TvKeyMap({required this.enabled, required this.child, super.key});

  /// False off the television, where the platform's own keys stand.
  final bool enabled;

  final Widget child;

  static final _shortcuts = <ShortcutActivator, Intent>{
    const SingleActivator(
      LogicalKeyboardKey.arrowUp,
    ): const DirectionalFocusIntent(
      TraversalDirection.up,
      ignoreTextFields: false,
    ),
    const SingleActivator(
      LogicalKeyboardKey.arrowDown,
    ): const DirectionalFocusIntent(
      TraversalDirection.down,
      ignoreTextFields: false,
    ),
    const _ArrowOutsideTextField(
      LogicalKeyboardKey.arrowLeft,
    ): const DirectionalFocusIntent(TraversalDirection.left),
    const _ArrowOutsideTextField(
      LogicalKeyboardKey.arrowRight,
    ): const DirectionalFocusIntent(TraversalDirection.right),
    for (final key in tvSelectKeys)
      SingleActivator(key): const ActivateIntent(),
  };

  @override
  Widget build(BuildContext context) =>
      enabled ? Shortcuts(shortcuts: _shortcuts, child: child) : child;
}

/// An arrow that is not taken while a text field holds the focus, so the
/// field's own caret shortcuts below this layer still get it.
class _ArrowOutsideTextField implements ShortcutActivator {
  const _ArrowOutsideTextField(this.key);

  final LogicalKeyboardKey key;

  @override
  Iterable<LogicalKeyboardKey> get triggers => [key];

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) {
    if (event is KeyUpEvent || event.logicalKey != key) return false;
    final focus = FocusManager.instance.primaryFocus;
    return focus?.context?.findAncestorStateOfType<EditableTextState>() == null;
  }

  @override
  String debugDescribeKeys() => key.debugName ?? key.keyLabel;
}
