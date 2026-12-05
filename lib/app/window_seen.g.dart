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
