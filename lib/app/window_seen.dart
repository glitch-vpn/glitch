// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:window_manager/window_manager.dart';

import '../core/ui/toast_in_front.dart';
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

/// Whether the window is the one in front. A toast's timer reads this and
/// nothing else: hidden, minimised or behind another window, it waits.
///
/// A phone has no window; in front there is the app resumed. A desktop window
/// that another window covers is still [windowSeenProvider] — focus and blur
/// are what say it is behind.
@Riverpod(keepAlive: true)
class WindowInFront extends _$WindowInFront with WindowListener {
  bool _focused = true;
  bool _resumed = true;

  /// A blur or a focus has arrived, so a late answer from [isFocused] is stale.
  bool _heardFocus = false;
  int _focusQuery = 0;

  @override
  bool build() {
    if (hasDesktopWindow) {
      windowManager.addListener(this);
      ref.onDispose(() => windowManager.removeListener(this));
      _readInitialFocus();
      // Listening publishes in the turn the window is hidden or minimised.
      // A watch would rebuild on the next frame and ask again whether the
      // window is focused.
      ref.listen(windowSeenProvider, (_, _) => _publish());
      return ref.read(windowSeenProvider) && _focused;
    }
    _resumed = _appResumed(WidgetsBinding.instance.lifecycleState);
    final lifecycle = AppLifecycleListener(
      onStateChange: (next) {
        _resumed = _appResumed(next);
        _publish();
      },
    );
    ref.onDispose(lifecycle.dispose);
    return _resumed;
  }

  /// A binding that has not reported a state yet has not left the foreground.
  static bool _appResumed(AppLifecycleState? lifecycle) =>
      lifecycle == null || lifecycle == AppLifecycleState.resumed;

  /// The window may already be behind another when this starts. A later blur
  /// or focus wins over an answer that lands after it.
  void _readInitialFocus() {
    final query = ++_focusQuery;
    windowManager.isFocused().then((focused) {
      if (!ref.mounted || _heardFocus || query != _focusQuery) return;
      _focused = focused;
      _publish();
    }, onError: (Object _, StackTrace _) {});
  }

  @override
  void onWindowEvent(String eventName) {
    switch (eventName) {
      case 'blur':
        _focused = false;
      case 'focus':
        _focused = true;
      default:
        return;
    }
    _heardFocus = true;
    _publish();
  }

  void _publish() {
    if (!ref.mounted) return;
    final inFront =
        hasDesktopWindow ? ref.read(windowSeenProvider) && _focused : _resumed;
    if (state != inFront) state = inFront;
  }
}

/// Hands [windowInFrontProvider] to the toast layer. The layer lives in the
/// kit and does not reach the window itself. The notifier updates in the same
/// turn as the provider, so a countdown stops before the next frame.
class WindowInFrontScope extends ConsumerStatefulWidget {
  const WindowInFrontScope({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<WindowInFrontScope> createState() => _WindowInFrontScopeState();
}

class _WindowInFrontScopeState extends ConsumerState<WindowInFrontScope> {
  final _inFront = ValueNotifier<bool>(true);
  var _hasProviderValue = false;

  @override
  void dispose() {
    _inFront.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(windowInFrontProvider, (previous, next) {
      _inFront.value = next;
    });
    if (!_hasProviderValue) {
      _hasProviderValue = true;
      _inFront.value = ref.read(windowInFrontProvider);
    }
    ref.watch(windowInFrontProvider);
    return ToastInFront(inFront: _inFront, child: widget.child);
  }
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
