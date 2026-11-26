// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_exit.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Leaves the app from inside it, as the TV Home's Exit does. The VPN service
/// shares the process, so a running Routing Inspector recording is stopped
/// first, or the core would keep emitting until the next launch.

@ProviderFor(appExit)
final appExitProvider = AppExitProvider._();

/// Leaves the app from inside it, as the TV Home's Exit does. The VPN service
/// shares the process, so a running Routing Inspector recording is stopped
/// first, or the core would keep emitting until the next launch.

final class AppExitProvider
    extends
        $FunctionalProvider<
          Future<void> Function(),
          Future<void> Function(),
          Future<void> Function()
        >
    with $Provider<Future<void> Function()> {
  /// Leaves the app from inside it, as the TV Home's Exit does. The VPN service
  /// shares the process, so a running Routing Inspector recording is stopped
  /// first, or the core would keep emitting until the next launch.
  AppExitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appExitProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appExitHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function() create(Ref ref) {
    return appExit(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$appExitHash() => r'a78ee1e172e9aefef3e9382ad841b40c4e7fd06e';
