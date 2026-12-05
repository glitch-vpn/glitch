// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:window_manager/window_manager.dart';

import 'desktop_window.dart';

part 'window_seen.g.dart';

/// Whether a person can see the app's window: not hidden to the tray, not
/// minimised, and not reported hidden by the system's lifecycle.
///
/// The Windows embedder reports neither the hide nor the minimise as a
/// lifecycle `hidden` (only `inactive` on minimise), so the window's own
/// events decide, and the lifecycle adds the platforms that do say it. True
/// wherever there is no desktop window.
@Riverpod(keepAlive: true)
class WindowSeen extends _$WindowSeen with WindowListener {
  bool _hidden = false;
  bool _minimized = false;
  bool _lifecycleHidden = false;

  @override
  bool build() {
    if (hasDesktopWindow) {
      windowManager.addListener(this);
      final lifecycle = AppLifecycleListener(
        onStateChange: (state) {
          _lifecycleHidden = switch (state) {
            AppLifecycleState.hidden ||
            AppLifecycleState.paused ||
            AppLifecycleState.detached => true,
            AppLifecycleState.resumed || AppLifecycleState.inactive => false,
          };
          _publish();
        },
      );
      ref.onDispose(() {
        windowManager.removeListener(this);
        lifecycle.dispose();
      });
    }
    return true;
  }

  void startHidden() {
    _hidden = true;
    _publish();
  }

  @override
  void onWindowEvent(String eventName) {
    switch (eventName) {
      case 'hide':
        _hidden = true;
      case 'show':
        _hidden = false;
      case 'minimize':
        _minimized = true;
      case 'restore':
        _minimized = false;
      default:
        return;
    }
    _publish();
  }

  void _publish() => state = !_hidden && !_minimized && !_lifecycleHidden;
}

/// Runs no animation below it while the window is not seen: every ticker under
/// it is muted, and the clocks that tick on a timer read the same
/// [TickerMode]. Shown again, the tree below rebuilds in the current state.
class WindowSeenTickers extends ConsumerWidget {
  const WindowSeenTickers({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      TickerMode(enabled: ref.watch(windowSeenProvider), child: child);
}
