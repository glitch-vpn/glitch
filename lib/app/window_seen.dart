// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/scheduler.dart';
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
/// Hide and minimise on a desktop window come from the window's own events.
/// The Windows embedder reports [AppLifecycleState.inactive] while that window
/// is visible and unfocused, so inactive stays seen there. Every platform
/// treats hidden, paused and detached as not seen. A phone treats inactive as
/// not seen too: that is the activity leaving the foreground.
@Riverpod(keepAlive: true)
class WindowSeen extends _$WindowSeen with WindowListener {
  bool _hidden = false;
  bool _minimized = false;
  bool _lifecycleHidden = false;

  @override
  bool build() {
    final desktopWindow = hasDesktopWindow;
    if (desktopWindow) windowManager.addListener(this);
    final lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _lifecycleHidden = _lifecycleHides(state, desktopWindow: desktopWindow);
        _publish();
      },
    );
    ref.onDispose(() {
      if (desktopWindow) windowManager.removeListener(this);
      lifecycle.dispose();
    });
    _lifecycleHidden = _lifecycleHides(
      WidgetsBinding.instance.lifecycleState,
      desktopWindow: desktopWindow,
    );
    return !_hidden && !_minimized && !_lifecycleHidden;
  }

  /// The window of this start is not shown yet: every animation is muted until
  /// [startShown] or the window's own show.
  void startHidden() {
    _hidden = true;
    _publish();
  }

  /// The window is about to be shown: animations run from the first frame on.
  void startShown() {
    _hidden = false;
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

  void _publish() {
    final seen = !_hidden && !_minimized && !_lifecycleHidden;
    if (state == seen) return;
    state = seen;
    // A paused app draws no frame, so a tree left dirty would keep its timers
    // until it was seen again. Build now so those timers cancel in this turn.
    if (!seen) _buildUnseenNow();
  }

  void _buildUnseenNow() {
    final binding = WidgetsBinding.instance;
    final owner = binding.buildOwner;
    final root = binding.rootElement;
    if (owner == null || root == null || owner.debugBuilding) return;
    switch (binding.schedulerPhase) {
      case SchedulerPhase.persistentCallbacks:
      case SchedulerPhase.midFrameMicrotasks:
      case SchedulerPhase.transientCallbacks:
        return;
      case SchedulerPhase.idle:
      case SchedulerPhase.postFrameCallbacks:
        owner.buildScope(root);
    }
  }
}

bool _lifecycleHides(AppLifecycleState? state, {required bool desktopWindow}) =>
    switch (state) {
      AppLifecycleState.hidden ||
      AppLifecycleState.paused ||
      AppLifecycleState.detached => true,
      AppLifecycleState.inactive => !desktopWindow,
      AppLifecycleState.resumed || null => false,
    };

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
  late final ValueNotifier<bool> _inFront;

  @override
  void initState() {
    super.initState();
    _inFront = ValueNotifier(ref.read(windowInFrontProvider));
  }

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
