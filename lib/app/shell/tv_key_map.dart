// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/ui/tv_focus.dart';

/// The remote's keys for every route under it: the arrows move the focus in
/// their direction and OK activates, on the press alone. It stands above the
/// navigator, so a drawer, sheet, dialog or pushed screen is under it as the
/// home page is.
///
/// A node's own key handler runs before this layer, so Home's D-pad order
/// (`TvHome`) wins wherever it handles a key.
///
/// A text field types under `TvTypingField`, which takes these keys out of this
/// layer's reach.
class TvKeyMap extends StatelessWidget {
  const TvKeyMap({required this.enabled, required this.child, super.key});

  /// False off the television, where the platform's own keys stand.
  final bool enabled;

  final Widget child;

  static final _shortcuts = <ShortcutActivator, Intent>{
    const SingleActivator(
      LogicalKeyboardKey.arrowUp,
    ): const DirectionalFocusIntent(TraversalDirection.up),
    const SingleActivator(
      LogicalKeyboardKey.arrowDown,
    ): const DirectionalFocusIntent(TraversalDirection.down),
    const SingleActivator(
      LogicalKeyboardKey.arrowLeft,
    ): const DirectionalFocusIntent(TraversalDirection.left),
    const SingleActivator(
      LogicalKeyboardKey.arrowRight,
    ): const DirectionalFocusIntent(TraversalDirection.right),
    for (final key in tvSelectKeys)
      SingleActivator(key): const ActivateIntent(),
  };

  /// A repeat of OK is no second press: Android sends one from half a second
  /// on while the key is held, and a long OK that has moved the focus on would
  /// otherwise activate what it moved to.
  static KeyEventResult _swallowSelectRepeat(FocusNode _, KeyEvent event) =>
      event is KeyRepeatEvent && tvSelectKeys.contains(event.logicalKey)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;

  @override
  Widget build(BuildContext context) =>
      enabled
          ? Shortcuts(
            shortcuts: _shortcuts,
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _swallowSelectRepeat,
              child: child,
            ),
          )
          : child;
}
