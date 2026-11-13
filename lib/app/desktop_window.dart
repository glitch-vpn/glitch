// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
/// client area to hold the shell's frame. Its `WM_NCCALCSIZE` handler holds the
/// other copy of both numbers.
const _resizeBorder = 8;

/// The same handler takes one more pixel off the top from build 22000, through
/// a version check whose name says the opposite (`IsWindows11OrGreater`).
const _topInsetFromBuild = 22000;

typedef WindowBounds = ({Size size, Size minimum});

/// The logical size and minimum to hand `window_manager` so the client area
/// holds [frame] at [ratio], never smaller at any scale.
///
/// The frame is rounded up to whole physical pixels and the border added. The
/// plugin truncates logical × ratio for the size, so the size carries half a
/// pixel more and lands on the whole one. It truncates the minimum to whole
/// logical pixels before scaling, so the minimum is rounded up to the next
/// whole logical pixel; where that overshoots the size, the window comes out a
/// physical pixel larger than the frame rather than a pixel smaller.
@visibleForTesting
WindowBounds windowBounds(Size frame, double ratio, {required int topInset}) {
  final width = (frame.width * ratio).ceil() + 2 * _resizeBorder;
  final height = (frame.height * ratio).ceil() + _resizeBorder + topInset;
  return (
    size: Size((width + 0.5) / ratio, (height + 0.5) / ratio),
    minimum: Size(
      (width / ratio).ceilToDouble(),
      (height / ratio).ceilToDouble(),
    ),
  );
}

WindowBounds _boundsFor(ShellMode mode) {
  final frame = mode.frame;
  if (defaultTargetPlatform != TargetPlatform.windows) {
    return (size: frame, minimum: frame);
  }

  final build = int.tryParse(
    RegExp(r'Build (\d+)').firstMatch(Platform.operatingSystemVersion)?[1] ??
        '',
  );
  return windowBounds(
    frame,
    windowManager.getDevicePixelRatio(),
    topInset: (build ?? 0) >= _topInsetFromBuild ? 1 : 0,
  );
}

/// The Windows runner deliberately leaves the window hidden
/// (`flutter_window.cpp`) so it is never shown at a stale size before this
/// runs. Skipping this leaves a running process with no visible window.
Future<void> showDesktopWindow(ShellMode mode) async {
  if (!hasDesktopWindow) return;

  await windowManager.ensureInitialized();
  final bounds = _boundsFor(mode);
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      size: bounds.size,
      minimumSize: bounds.minimum,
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

/// Runs resizes one at a time, in the order they were asked for:
/// `window_manager` drives one process-wide window, so two in flight can land
/// out of order and leave it below the minimum it just took. One that fails is
/// reported by its error's type and code, and the next still runs.
@visibleForTesting
class WindowResizes {
  WindowResizes(this._apply);

  final Future<void> Function(ShellMode mode) _apply;
  Future<void> _pending = Future.value();

  Future<void> add(ShellMode mode) =>
      _pending = _pending.then((_) async {
        try {
          await _apply(mode);
        } catch (error) {
          debugPrint(
            'window resize to ${mode.name} failed: ${_describe(error)}',
          );
        }
      });
}

/// A platform error's message is the plugin's own text, so only its code goes
/// out, the way the connect path reports one.
String _describe(Object error) => switch (error) {
  PlatformException(:final code) => 'PlatformException($code)',
  _ => '${error.runtimeType}',
};

final _resizes = WindowResizes(_applyFrame);

Future<void> resizeToShell(ShellMode mode) => _resizes.add(mode);

/// Switching shells resets the window to the new shell's frame, whatever size
/// it had been dragged to.
Future<void> _applyFrame(ShellMode mode) async {
  if (!hasDesktopWindow) return;

  final bounds = _boundsFor(mode);
  await windowManager.setMinimumSize(bounds.minimum);
  await windowManager.setSize(bounds.size);
}

Future<void> startWindowDrag() async {
  if (hasDesktopWindow) await windowManager.startDragging();
}

Future<void> minimizeWindow() async {
  if (hasDesktopWindow) await windowManager.minimize();
}

/// Holds every way the window closes — the title bar's × (`closeWindow`),
/// Alt+F4, the taskbar's Close — until [beforeClose] has finished, then ends
/// the process. A [beforeClose] that fails or outlasts [timeout] does not keep
/// the window open.
Future<void> guardWindowClose(
  Future<void> Function() beforeClose, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  if (!hasDesktopWindow) return;

  await windowManager.setPreventClose(true);
  windowManager.addListener(
    WindowCloseGuard(
      beforeClose: beforeClose,
      destroy: windowManager.destroy,
      timeout: timeout,
    ),
  );
}

@visibleForTesting
class WindowCloseGuard with WindowListener {
  WindowCloseGuard({
    required this.beforeClose,
    required this.destroy,
    required this.timeout,
  });

  final Future<void> Function() beforeClose;
  final Future<void> Function() destroy;
  final Duration timeout;
  bool _closing = false;

  @override
  Future<void> onWindowClose() async {
    if (_closing) return;
    _closing = true;
    try {
      await beforeClose().timeout(timeout);
    } catch (error) {
      debugPrint('clean-up before closing failed: ${_describe(error)}');
    }
    await destroy();
  }
}

Future<void> closeWindow() async {
  if (hasDesktopWindow) await windowManager.close();
}
