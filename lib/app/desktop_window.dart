// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart';

import '../core/layout/shell_mode.dart';
import '../core/utils/platform_channels.dart';
import '../i18n/translations.g.dart';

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
/// runs. A sign-in launch prepares the same window without revealing it.
Future<void> showDesktopWindow(ShellMode mode, {bool reveal = true}) async {
  if (!hasDesktopWindow) return;

  await windowManager.ensureInitialized();
  final bounds = _boundsFor(mode);
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      size: bounds.size,
      minimumSize: bounds.minimum,
      center: true,
      title: t.appName,
      // The top bar draws the wordmark and the window's own controls, so a
      // system frame above it would be a second title bar.
      titleBarStyle: TitleBarStyle.hidden,
    ),
  );
  if (reveal) await revealDesktopWindow();
}

Future<void> revealDesktopWindow() async {
  await windowManager.show();
  await windowManager.focus();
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
/// it had been dragged to, and keeps it on the screen it is on.
Future<void> _applyFrame(ShellMode mode) async {
  if (!hasDesktopWindow) return;

  final bounds = _boundsFor(mode);
  await windowManager.setMinimumSize(bounds.minimum);
  // One call for both, so the window never crosses onto a neighbouring screen
  // on the way.
  await windowManager.setBounds(
    null,
    size: bounds.size,
    position: await _positionOnScreenIfKnown(bounds),
  );
}

/// A window whose place cannot be found out still takes its size, where it
/// stands: the minimum has changed by then.
Future<Offset?> _positionOnScreenIfKnown(WindowBounds bounds) async {
  try {
    return await _positionOnScreen(bounds);
  } catch (error) {
    debugPrint('window placement failed: ${_describe(error)}');
    return null;
  }
}

/// Where the window has to go to be whole on its screen at [bounds], or null to
/// leave it where it is. The runner reports the screen's work area as left, top,
/// right and bottom in physical pixels, and none for a maximised or minimised
/// window.
Future<Offset?> _positionOnScreen(WindowBounds bounds) async {
  if (defaultTargetPlatform != TargetPlatform.windows) return null;
  final area = await deviceChannel.invokeListMethod<int>('windowWorkArea');
  if (area == null) return null;

  final [left, top, right, bottom] = area;
  final ratio = windowManager.getDevicePixelRatio();
  final current = await windowManager.getBounds();
  final x = (current.left * ratio).round();
  final y = (current.top * ratio).round();
  // The size the plugin and the minimum together give the window.
  int physical(double size, double minimum) => math.max(
    (size * ratio).truncate(),
    (minimum.truncate() * ratio).truncate(),
  );

  // The resize border is invisible, so it may hang past the screen's sides and
  // bottom.
  final keptX = _keptInside(
    x,
    physical(bounds.size.width, bounds.minimum.width),
    left - _resizeBorder,
    right + _resizeBorder,
  );
  final keptY = _keptInside(
    y,
    physical(bounds.size.height, bounds.minimum.height),
    top,
    bottom + _resizeBorder,
  );
  if (keptX == x && keptY == y) return null;

  // Half a pixel away from zero, which the plugin truncates back to the whole.
  double logical(int pixel) => (pixel + (pixel < 0 ? -0.5 : 0.5)) / ratio;
  return Offset(logical(keptX), logical(keptY));
}

/// [start] moved as little as holds [extent] between [low] and [high]; an extent
/// longer than that stays where it starts.
int _keptInside(int start, int extent, int low, int high) =>
    extent > high - low ? start : start.clamp(low, high - extent);

Future<void> startWindowDrag() async {
  if (hasDesktopWindow) await windowManager.startDragging();
}

Future<void> minimizeWindow() async {
  if (hasDesktopWindow) await windowManager.minimize();
}

Future<void> closeWindow() async {
  if (hasDesktopWindow) await windowManager.close();
}

Future<void> hideWindow() async {
  if (hasDesktopWindow) await windowManager.hide();
}
