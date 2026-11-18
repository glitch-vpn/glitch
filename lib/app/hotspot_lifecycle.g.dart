// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotspot_lifecycle.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Brings the Windows hotspot back when the app starts with its switch on, and
/// stops it when the app quits, so a hotspot never outlives the app that owns
/// its block. Waits for the core to load first: starting asks it to repair
/// Windows' sharing. Watched from the composition root; nothing else reads it.

@ProviderFor(hotspotLifecycle)
final hotspotLifecycleProvider = HotspotLifecycleProvider._();

/// Brings the Windows hotspot back when the app starts with its switch on, and
/// stops it when the app quits, so a hotspot never outlives the app that owns
/// its block. Waits for the core to load first: starting asks it to repair
/// Windows' sharing. Watched from the composition root; nothing else reads it.

final class HotspotLifecycleProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Brings the Windows hotspot back when the app starts with its switch on, and
  /// stops it when the app quits, so a hotspot never outlives the app that owns
  /// its block. Waits for the core to load first: starting asks it to repair
  /// Windows' sharing. Watched from the composition root; nothing else reads it.
  HotspotLifecycleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hotspotLifecycleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hotspotLifecycleHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return hotspotLifecycle(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$hotspotLifecycleHash() => r'adc2c21aa21ad57f7971c06ae18c457bf99b2912';
