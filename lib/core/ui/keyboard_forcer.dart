// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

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
