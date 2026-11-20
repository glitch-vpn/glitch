// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/platform_channels.dart';

part 'keyboard_forcer.g.dart';

/// Shows the system keyboard forced. Android TV's keyboard takes the remote's
/// arrows and OK only then, and Flutter shows it unforced. Anywhere else the
/// keyboard is as Flutter shows it.
typedef KeyboardForcer = Future<void> Function();

/// Asks the host for [method], which does nothing where the host has no keyboard
/// to act on.
Future<void> _askTelevision(String method) async {
  try {
    await televisionChannel.invokeMethod<void>(method);
  } on PlatformException {
    // The keyboard stays as Flutter showed it.
  } on MissingPluginException {
    // No Android host.
  }
}

@Riverpod(keepAlive: true)
KeyboardForcer keyboardForcer(Ref ref) => () async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  await _askTelevision('showKeyboardForced');
};

/// Tells the app when the system keyboard hides itself. Android TV's keyboard
/// floats and takes the first Back without any inset or key reaching the app, so
/// the host (`KeyboardBackWatcher` in `MainActivity.kt`) takes that Back before
/// the keyboard does, hides the keyboard and says `keyboardHidden`. The host
/// reports only that Back. Anywhere else the host has nothing to say.
///
/// The television channel has one handler on the Dart side. It lives here, and
/// every listener is called from it; the host watches while any listener does.
class KeyboardWatcher {
  final _listeners = <VoidCallback>[];

  bool get _hosted =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Calls [onHidden] each time the host reports its Back hide, until the
  /// returned function stops it.
  VoidCallback listen(VoidCallback onHidden) {
    if (!_hosted) return () {};
    if (_listeners.isEmpty) {
      televisionChannel.setMethodCallHandler((call) async {
        if (call.method != 'keyboardHidden') return;
        for (final listener in List.of(_listeners)) {
          listener();
        }
      });
      unawaited(_askTelevision('watchKeyboard'));
    }
    _listeners.add(onHidden);
    return () {
      if (!_listeners.remove(onHidden) || _listeners.isNotEmpty) return;
      televisionChannel.setMethodCallHandler(null);
      unawaited(_askTelevision('stopWatchingKeyboard'));
    };
  }

  /// Says the app no longer treats the keyboard as up, so the host's next Back
  /// is not taken for it.
  void keyboardHandled() {
    if (_hosted) unawaited(_askTelevision('keyboardHandled'));
  }
}

@Riverpod(keepAlive: true)
KeyboardWatcher keyboardWatcher(Ref ref) => KeyboardWatcher();
