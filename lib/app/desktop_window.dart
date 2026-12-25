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

/// The physical pixels a window may take on its screen: the work area, and past
/// its sides and bottom the resize border, which is invisible.
typedef WindowSpace = ({int left, int top, int width, int height});

/// The logical size and minimum to hand `window_manager` so the client area
/// holds [frame] at [ratio], never smaller at any scale, or as much of it as
/// [space] does.
///
/// The frame is rounded up to whole physical pixels and the border added. The
/// plugin truncates logical × ratio for the size, so the size carries half a
/// pixel more and lands on the whole one. It truncates the minimum to whole
/// logical pixels before scaling, so the minimum is rounded up to the next
/// whole logical pixel; where that overshoots the size, the window comes out a
/// physical pixel larger than the frame rather than a pixel smaller. Only a
/// minimum that would pass [space] that way is rounded down.
@visibleForTesting
WindowBounds windowBounds(
  Size frame,
  double ratio, {
  required int topInset,
  WindowSpace? space,
}) {
  final width = _side(
    (frame.width * ratio).ceil() + 2 * _resizeBorder,
    ratio,
    longest: space?.width,
  );
  final height = _side(
    (frame.height * ratio).ceil() + _resizeBorder + topInset,
    ratio,
    longest: space?.height,
  );
  return (
    size: Size(width.size, height.size),
    minimum: Size(width.minimum, height.minimum),
  );
}

({double size, double minimum}) _side(
  int pixels,
  double ratio, {
  required int? longest,
}) {
  final held = math.min(pixels, longest ?? pixels);
  final minimum = (held / ratio).ceilToDouble();
  final passesSpace = longest != null && (minimum * ratio).truncate() > longest;
  return (
    size: (held + 0.5) / ratio,
    minimum: passesSpace ? minimum - 1 : minimum,
  );
}

WindowBounds _boundsFor(ShellMode mode, {WindowSpace? space}) {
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
    space: space,
  );
}

/// The Windows runner deliberately leaves the window hidden
/// (`flutter_window.cpp`) so it is never shown at a stale size before this
/// runs. A sign-in launch prepares the same window without revealing it.
Future<void> showDesktopWindow(ShellMode mode, {bool reveal = true}) async {
  if (!hasDesktopWindow) return;

  await windowManager.ensureInitialized();
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      size: _boundsFor(mode).size,
      center: true,
      title: t.appName,
      // The top bar draws the wordmark and the window's own controls, so a
      // system frame above it would be a second title bar.
      titleBarStyle: TitleBarStyle.hidden,
    ),
  );
  // Centring chooses the screen, and only then is the room on it known.
  await resizeToShell(mode);
  if (reveal) await revealDesktopWindow();
}

Future<void> revealDesktopWindow() async {
  await windowManager.show();
  await windowManager.focus();
}

/// Shows the window with the app's first frame on it. Before that frame the
/// window is black, for as long as the computer needs to draw it.
Future<void> revealDrawnWindow() async {
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  await revealDesktopWindow();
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

/// Gives the window the shell's frame, whatever size it had been dragged to, or
/// as much of it as the screen the window is on holds, and keeps it there.
Future<void> _applyFrame(ShellMode mode) async {
  if (!hasDesktopWindow) return;

  final space = await _spaceIfKnown();
  final bounds = _boundsFor(mode, space: space);
  await windowManager.setMinimumSize(bounds.minimum);
  // One call for both, so the window never crosses onto a neighbouring screen
  // on the way.
  await windowManager.setBounds(
    null,
    size: bounds.size,
    position:
        space == null ? null : await _positionInSpaceIfKnown(bounds, space),
  );
}

/// The room on the window's screen, from the work area the runner reports as
/// left, top, right and bottom in physical pixels. A window whose screen cannot
/// be found out still takes its frame.
Future<WindowSpace?> _spaceIfKnown() async {
  if (defaultTargetPlatform != TargetPlatform.windows) return null;
  try {
    final area = await deviceChannel.invokeListMethod<int>('windowWorkArea');
    if (area == null) return null;
    final [left, top, right, bottom] = area;
    return (
      left: left - _resizeBorder,
      top: top,
      width: right - left + 2 * _resizeBorder,
      height: bottom - top + _resizeBorder,
    );
  } catch (error) {
    debugPrint('window screen failed: ${_describe(error)}');
    return null;
  }
}

/// A window whose place cannot be found out still takes its size, where it
/// stands: the minimum has changed by then.
Future<Offset?> _positionInSpaceIfKnown(
  WindowBounds bounds,
  WindowSpace space,
) async {
  try {
    return await _positionInSpace(bounds, space);
  } catch (error) {
    debugPrint('window placement failed: ${_describe(error)}');
    return null;
  }
}

/// Where the window has to go to be whole in [space] at [bounds], or null to
/// leave it where it is, as a maximised or minimised one is.
Future<Offset?> _positionInSpace(WindowBounds bounds, WindowSpace space) async {
  if (await windowManager.isMaximized() || await windowManager.isMinimized()) {
    return null;
  }

  final ratio = windowManager.getDevicePixelRatio();
  final current = await windowManager.getBounds();
  final x = (current.left * ratio).round();
  final y = (current.top * ratio).round();
  // The size the plugin and the minimum together give the window.
  int physical(double size, double minimum) => math.max(
    (size * ratio).truncate(),
    (minimum.truncate() * ratio).truncate(),
  );

  final width = physical(bounds.size.width, bounds.minimum.width);
  final height = physical(bounds.size.height, bounds.minimum.height);
  final keptX = x.clamp(space.left, space.left + space.width - width);
  final keptY = y.clamp(space.top, space.top + space.height - height);
  if (keptX == x && keptY == y) return null;

  // Half a pixel away from zero, which the plugin truncates back to the whole.
  double logical(int pixel) => (pixel + (pixel < 0 ? -0.5 : 0.5)) / ratio;
  return Offset(logical(keptX), logical(keptY));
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

Future<void> hideWindow() async {
  if (hasDesktopWindow) await windowManager.hide();
}
