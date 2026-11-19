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

@Riverpod(keepAlive: true)
KeyboardForcer keyboardForcer(Ref ref) => () async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await televisionChannel.invokeMethod<void>('showKeyboardForced');
  } on PlatformException {
    // The keyboard stays as Flutter showed it.
  } on MissingPluginException {
    // No Android host.
  }
};

/// Tells the app when the system keyboard hides itself. Android TV's keyboard
/// floats and takes the first Back without any inset or key reaching the app, so
/// the host watches it and says so. Calls [onHidden] each time the keyboard goes
/// from shown to hidden until the returned function stops it. Anywhere else the
/// host has nothing to say.
typedef KeyboardWatcher = VoidCallback Function(VoidCallback onHidden);

@Riverpod(keepAlive: true)
KeyboardWatcher keyboardWatcher(Ref ref) => (onHidden) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return () {};

  Future<void> tell(String method) async {
    try {
      await televisionChannel.invokeMethod<void>(method);
    } on PlatformException {
      // No keyboard to watch.
    } on MissingPluginException {
      // No Android host.
    }
  }

  televisionChannel.setMethodCallHandler((call) async {
    if (call.method == 'keyboardHidden') onHidden();
  });
  unawaited(tell('watchKeyboard'));
  return () {
    televisionChannel.setMethodCallHandler(null);
    unawaited(tell('stopWatchingKeyboard'));
  };
};
