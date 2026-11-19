// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'tv_focus.dart';

// The same name is `DEVICE_CHANNEL` in `MainActivity.kt`. Every TV text field
// shows its keyboard forced, so the call is the widget's own and no caller opts out.
const _channel = MethodChannel('io.github.glitchvpn/device');

/// A text field a remote types in on a television: the system keyboard is shown
/// forced, and the field's arrows and OK are not the app's.
///
/// Android TV's keyboard takes the remote's D-pad and OK only when it was shown
/// forced; Flutter shows it unforced, and then every key goes to the app and
/// the keyboard's highlight never leaves its first key. A key the keyboard does
/// not take (the end of a row) is answered "not handled", which the embedding
/// takes for the caret, so the app's own D-pad order stands aside until Back or
/// Done ends typing.
class TvTypingField extends StatefulWidget {
  const TvTypingField({required this.child, super.key});

  final Widget child;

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
  State<TvTypingField> createState() => _TvTypingFieldState();
}

class _TvTypingFieldState extends State<TvTypingField> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showForced());
  }

  Future<void> _showForced() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('showKeyboardForced');
    } on PlatformException {
      // The keyboard stays as Flutter showed it.
    } on MissingPluginException {
      // No Android host.
    }
  }

  @override
  Widget build(BuildContext context) =>
      Shortcuts(shortcuts: TvTypingField._shortcuts, child: widget.child);
}
