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
class TvTypingField extends ConsumerWidget {
  const TvTypingField({
    required this.child,
    this.enabled = true,
    this.onKeyboardShown,
    super.key,
  });

  final Widget child;
  final bool enabled;

  /// Called whenever the field asks for the keyboard. [fromKey] is an OK the
  /// app received, which means the keyboard was dismissed; focus is the field
  /// gaining it. Returning false leaves the keyboard down.
  final bool Function(bool fromKey)? onKeyboardShown;

  static final _shortcuts = <ShortcutActivator, Intent>{
    for (final key in const [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
      ...tvSelectKeys,
    ])
      SingleActivator(key): const DoNothingAndStopPropagationIntent(),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void showKeyboard({required bool fromKey}) {
      if (onKeyboardShown?.call(fromKey) == false) return;
      unawaited(ref.read(keyboardForcerProvider)());
    }

    return Shortcuts(
      shortcuts: enabled ? _shortcuts : const {},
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
