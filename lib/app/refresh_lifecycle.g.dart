// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refresh_lifecycle.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs the subscription scheduler while the app is foregrounded and cancels its
/// timer in the background, so no sweep of this timer starts there; on Android
/// the periodic job (`BackgroundRefreshWorker`) refreshes what is due meanwhile.
/// Watched from the composition root; nothing else reads it.

@ProviderFor(refreshLifecycle)
final refreshLifecycleProvider = RefreshLifecycleProvider._();

/// Runs the subscription scheduler while the app is foregrounded and cancels its
/// timer in the background, so no sweep of this timer starts there; on Android
/// the periodic job (`BackgroundRefreshWorker`) refreshes what is due meanwhile.
/// Watched from the composition root; nothing else reads it.

final class RefreshLifecycleProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Runs the subscription scheduler while the app is foregrounded and cancels its
  /// timer in the background, so no sweep of this timer starts there; on Android
  /// the periodic job (`BackgroundRefreshWorker`) refreshes what is due meanwhile.
  /// Watched from the composition root; nothing else reads it.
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

String _$refreshLifecycleHash() => r'7c294b15215868403c4adfb01335961ab3e34418';
