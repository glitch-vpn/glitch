// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'window_seen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether a person can see the app's window: not hidden to the tray, not
/// minimised, and not reported hidden by the system's lifecycle.
///
/// Hide and minimise on a desktop window come from the window's own events.
/// The Windows embedder reports [AppLifecycleState.inactive] while that window
/// is visible and unfocused, so inactive stays seen there. Every platform
/// treats hidden, paused and detached as not seen. A phone treats inactive as
/// not seen too: that is the activity leaving the foreground.

@ProviderFor(WindowSeen)
final windowSeenProvider = WindowSeenProvider._();

/// Whether a person can see the app's window: not hidden to the tray, not
/// minimised, and not reported hidden by the system's lifecycle.
///
/// Hide and minimise on a desktop window come from the window's own events.
/// The Windows embedder reports [AppLifecycleState.inactive] while that window
/// is visible and unfocused, so inactive stays seen there. Every platform
/// treats hidden, paused and detached as not seen. A phone treats inactive as
/// not seen too: that is the activity leaving the foreground.
final class WindowSeenProvider extends $NotifierProvider<WindowSeen, bool> {
  /// Whether a person can see the app's window: not hidden to the tray, not
  /// minimised, and not reported hidden by the system's lifecycle.
  ///
  /// Hide and minimise on a desktop window come from the window's own events.
  /// The Windows embedder reports [AppLifecycleState.inactive] while that window
  /// is visible and unfocused, so inactive stays seen there. Every platform
  /// treats hidden, paused and detached as not seen. A phone treats inactive as
  /// not seen too: that is the activity leaving the foreground.
  WindowSeenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowSeenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowSeenHash();

  @$internal
  @override
  WindowSeen create() => WindowSeen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowSeenHash() => r'81833ef3992930daab06a5085102d61639999215';

/// Whether a person can see the app's window: not hidden to the tray, not
/// minimised, and not reported hidden by the system's lifecycle.
///
/// Hide and minimise on a desktop window come from the window's own events.
/// The Windows embedder reports [AppLifecycleState.inactive] while that window
/// is visible and unfocused, so inactive stays seen there. Every platform
/// treats hidden, paused and detached as not seen. A phone treats inactive as
/// not seen too: that is the activity leaving the foreground.

abstract class _$WindowSeen extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the window is the one in front. A toast's timer reads this and
/// nothing else: hidden, minimised or behind another window, it waits.
///
/// A phone has no window; in front there is the app resumed. A desktop window
/// that another window covers is still [windowSeenProvider] — focus and blur
/// are what say it is behind.

@ProviderFor(WindowInFront)
final windowInFrontProvider = WindowInFrontProvider._();

/// Whether the window is the one in front. A toast's timer reads this and
/// nothing else: hidden, minimised or behind another window, it waits.
///
/// A phone has no window; in front there is the app resumed. A desktop window
/// that another window covers is still [windowSeenProvider] — focus and blur
/// are what say it is behind.
final class WindowInFrontProvider
    extends $NotifierProvider<WindowInFront, bool> {
  /// Whether the window is the one in front. A toast's timer reads this and
  /// nothing else: hidden, minimised or behind another window, it waits.
  ///
  /// A phone has no window; in front there is the app resumed. A desktop window
  /// that another window covers is still [windowSeenProvider] — focus and blur
  /// are what say it is behind.
  WindowInFrontProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowInFrontProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowInFrontHash();

  @$internal
  @override
  WindowInFront create() => WindowInFront();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowInFrontHash() => r'005035bda694b7b597277370db099e4a314cc256';

/// Whether the window is the one in front. A toast's timer reads this and
/// nothing else: hidden, minimised or behind another window, it waits.
///
/// A phone has no window; in front there is the app resumed. A desktop window
/// that another window covers is still [windowSeenProvider] — focus and blur
/// are what say it is behind.

abstract class _$WindowInFront extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
