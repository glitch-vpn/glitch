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
/// The Windows embedder reports neither the hide nor the minimise as a
/// lifecycle `hidden` (only `inactive` on minimise), so the window's own
/// events decide, and the lifecycle adds the platforms that do say it. True
/// wherever there is no desktop window.

@ProviderFor(WindowSeen)
final windowSeenProvider = WindowSeenProvider._();

/// Whether a person can see the app's window: not hidden to the tray, not
/// minimised, and not reported hidden by the system's lifecycle.
///
/// The Windows embedder reports neither the hide nor the minimise as a
/// lifecycle `hidden` (only `inactive` on minimise), so the window's own
/// events decide, and the lifecycle adds the platforms that do say it. True
/// wherever there is no desktop window.
final class WindowSeenProvider extends $NotifierProvider<WindowSeen, bool> {
  /// Whether a person can see the app's window: not hidden to the tray, not
  /// minimised, and not reported hidden by the system's lifecycle.
  ///
  /// The Windows embedder reports neither the hide nor the minimise as a
  /// lifecycle `hidden` (only `inactive` on minimise), so the window's own
  /// events decide, and the lifecycle adds the platforms that do say it. True
  /// wherever there is no desktop window.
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

String _$windowSeenHash() => r'a9e18e99717af1734eede085d68886f6684ac6f3';

/// Whether a person can see the app's window: not hidden to the tray, not
/// minimised, and not reported hidden by the system's lifecycle.
///
/// The Windows embedder reports neither the hide nor the minimise as a
/// lifecycle `hidden` (only `inactive` on minimise), so the window's own
/// events decide, and the lifecycle adds the platforms that do say it. True
/// wherever there is no desktop window.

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

String _$windowInFrontHash() => r'b40b8abcfc000c3a5828d665a662a7b4ffdee2fe';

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
