// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refresh_lifecycle.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The foreground sweep and the daily check, each behind its own gate of the
/// Windows kill switch. Android's
/// `BackgroundRefreshWorker` has its own lifecycle.

@ProviderFor(refreshLifecycle)
final refreshLifecycleProvider = RefreshLifecycleProvider._();

/// The foreground sweep and the daily check, each behind its own gate of the
/// Windows kill switch. Android's
/// `BackgroundRefreshWorker` has its own lifecycle.

final class RefreshLifecycleProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// The foreground sweep and the daily check, each behind its own gate of the
  /// Windows kill switch. Android's
  /// `BackgroundRefreshWorker` has its own lifecycle.
  RefreshLifecycleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'refreshLifecycleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$refreshLifecycleHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return refreshLifecycle(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$refreshLifecycleHash() => r'faaf2daa530cdf45c22b4d1c97110ffb3c766aa3';
