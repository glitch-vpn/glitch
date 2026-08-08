// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart';

const _initialSize = Size(971, 852);
const _minimumSize = Size(380, 640);

bool get _isDesktop =>
    Platform.isWindows || Platform.isLinux || Platform.isMacOS;

/// The Windows runner deliberately leaves the window hidden
/// (`flutter_window.cpp`) so it is never shown at a stale size before this
/// runs. Skipping this leaves a running process with no visible window.
Future<void> showDesktopWindow() async {
  if (!_isDesktop) return;

  await windowManager.ensureInitialized();
  await windowManager.waitUntilReadyToShow(
    const WindowOptions(
      size: _initialSize,
      minimumSize: _minimumSize,
      center: true,
      title: 'Glitch',
    ),
    () async {
      await windowManager.show();
      await windowManager.focus();
    },
  );
}
