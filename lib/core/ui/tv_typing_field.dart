// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'keyboard_forcer.dart';
import 'tv_focus.dart';

/// A text field a remote types in on a television. Android TV's keyboard takes
/// the remote's D-pad and OK only when shown forced, so the keyboard is forced
/// each time the field gains the focus and when OK reaches the app, which means
/// it was dismissed. The arrows and OK are answered "not handled": the keyboard
/// has them, and a key it leaves (the end of a row) is the embedding's caret.
/// While the keyboard is [keyboardHidden] the arrows are the app's own order
/// again, and only OK asks for the keyboard.
class TvTypingField extends ConsumerWidget {
  const TvTypingField({
    required this.child,
    this.enabled = true,
    this.mayShowKeyboard,
    this.keyboardHidden = false,
    super.key,
  });

  final Widget child;
  final bool enabled;

  /// Whether the app has put the keyboard away: the arrows leave the field.
  final bool keyboardHidden;

  /// Asked whenever the field would show the keyboard. [fromKey] is an OK the
  /// app received, which means the keyboard was dismissed; otherwise it is the
  /// field gaining the focus. Answering false leaves the keyboard down. It is
  /// told the keyboard is shown when it answers true.
  final bool Function({required bool fromKey})? mayShowKeyboard;

  static final _arrows = {
    LogicalKeyboardKey.arrowUp: TraversalDirection.up,
    LogicalKeyboardKey.arrowDown: TraversalDirection.down,
    LogicalKeyboardKey.arrowLeft: TraversalDirection.left,
    LogicalKeyboardKey.arrowRight: TraversalDirection.right,
  };

  static final _typing = <ShortcutActivator, Intent>{
    for (final key in [..._arrows.keys, ...tvSelectKeys])
      SingleActivator(key): const DoNothingAndStopPropagationIntent(),
  };

  /// A text field's own directional action ignores an intent that does not say
  /// otherwise, so the app's arrows would stop at the field.
  static final _hidden = <ShortcutActivator, Intent>{
    for (final MapEntry(:key, :value) in _arrows.entries)
      SingleActivator(key): DirectionalFocusIntent(
        value,
        ignoreTextFields: false,
      ),
    for (final key in tvSelectKeys)
      SingleActivator(key): const DoNothingAndStopPropagationIntent(),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void showKeyboard({required bool fromKey}) {
      if (mayShowKeyboard?.call(fromKey: fromKey) == false) return;
      unawaited(ref.read(keyboardForcerProvider)());
    }

    return Shortcuts(
      shortcuts: enabled ? (keyboardHidden ? _hidden : _typing) : const {},
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) {
          if (enabled && focused) showKeyboard(fromKey: false);
        },
        onKeyEvent: (_, event) {
          if (enabled && isTvSelect(event)) showKeyboard(fromKey: true);
          return KeyEventResult.ignored;
        },
        child: child,
      ),
    );
  }
}
