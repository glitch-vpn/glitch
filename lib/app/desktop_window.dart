// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart';

import '../core/layout/shell_mode.dart';

/// Read through `defaultTargetPlatform`, so a test can stand in for either.
bool get hasDesktopWindow => switch (defaultTargetPlatform) {
  TargetPlatform.windows ||
  TargetPlatform.linux ||
  TargetPlatform.macOS => true,
  TargetPlatform.android ||
  TargetPlatform.iOS ||
  TargetPlatform.fuchsia => false,
};

/// With the title bar hidden, `window_manager` keeps the system's resize border
/// inside the window's own rectangle on Windows — this many physical pixels on
/// the left, the right and the bottom — so the window is grown by it for the
/// client area to be the shell's frame. Its `WM_NCCALCSIZE` handler holds the
/// other copy of both numbers.
const _resizeBorder = 8;

/// The same handler takes one more pixel off the top from build 22000, through
/// a version check whose name says the opposite (`IsWindows11OrGreater`).
const _topInsetFromBuild = 22000;

/// The window's size and minimum for a shell: its frame as the client area.
Size _windowSize(ShellMode mode) {
  final frame = mode.frame;
  if (defaultTargetPlatform != TargetPlatform.windows) return frame;

  final build = int.tryParse(
    RegExp(r'Build (\d+)').firstMatch(Platform.operatingSystemVersion)?[1] ??
        '',
  );
  final top = (build ?? 0) >= _topInsetFromBuild ? 1 : 0;
  final ratio = windowManager.getDevicePixelRatio();
  return Size(
    frame.width + 2 * _resizeBorder / ratio,
    frame.height + (_resizeBorder + top) / ratio,
  );
}

/// The Windows runner deliberately leaves the window hidden
/// (`flutter_window.cpp`) so it is never shown at a stale size before this
/// runs. Skipping this leaves a running process with no visible window.
Future<void> showDesktopWindow(ShellMode mode) async {
  if (!hasDesktopWindow) return;

  await windowManager.ensureInitialized();
  final size = _windowSize(mode);
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      size: size,
      minimumSize: size,
      center: true,
      title: 'Glitch',
      // The top bar draws the wordmark and the window's own controls, so a
      // system frame above it would be a second title bar.
      titleBarStyle: TitleBarStyle.hidden,
    ),
    () async {
      await windowManager.show();
      await windowManager.focus();
    },
  );
}

/// `window_manager` drives one process-wide window, so two resizes in flight
/// can land out of order and leave it below the minimum it just took.
Future<void> _pending = Future.value();

Future<void> resizeToShell(ShellMode mode) =>
    _pending = _pending.then((_) => _applyFrame(mode));

/// Switching shells resets the window to the new shell's frame, whatever size
/// it had been dragged to.
Future<void> _applyFrame(ShellMode mode) async {
  if (!hasDesktopWindow) return;

  final size = _windowSize(mode);
  await windowManager.setMinimumSize(size);
  await windowManager.setSize(size);
}

Future<void> startWindowDrag() async {
  if (hasDesktopWindow) await windowManager.startDragging();
}

Future<void> minimizeWindow() async {
  if (hasDesktopWindow) await windowManager.minimize();
}

Future<void> closeWindow() async {
  if (hasDesktopWindow) await windowManager.close();
}
