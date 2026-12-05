// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'windows_tray_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Windows owns these preferences. In particular, the startup entry itself is
/// the value of Launch at sign-in; there is no second copy in the app database.

@ProviderFor(WindowsTrayPreferences)
final windowsTrayPreferencesProvider = WindowsTrayPreferencesProvider._();

/// Windows owns these preferences. In particular, the startup entry itself is
/// the value of Launch at sign-in; there is no second copy in the app database.
final class WindowsTrayPreferencesProvider
    extends
        $AsyncNotifierProvider<WindowsTrayPreferences, WindowsTraySettings> {
  /// Windows owns these preferences. In particular, the startup entry itself is
  /// the value of Launch at sign-in; there is no second copy in the app database.
  WindowsTrayPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsTrayPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsTrayPreferencesHash();

  @$internal
  @override
  WindowsTrayPreferences create() => WindowsTrayPreferences();
}

String _$windowsTrayPreferencesHash() =>
    r'70e6f2a25ff10093f2641f0cd32840669e13c7db';

/// Windows owns these preferences. In particular, the startup entry itself is
/// the value of Launch at sign-in; there is no second copy in the app database.

abstract class _$WindowsTrayPreferences
    extends $AsyncNotifier<WindowsTraySettings> {
  FutureOr<WindowsTraySettings> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<WindowsTraySettings>, WindowsTraySettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<WindowsTraySettings>, WindowsTraySettings>,
              AsyncValue<WindowsTraySettings>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
