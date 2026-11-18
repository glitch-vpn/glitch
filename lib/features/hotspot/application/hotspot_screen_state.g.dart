// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotspot_screen_state.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Null until the stored settings have been read.

@ProviderFor(hotspotScreenState)
final hotspotScreenStateProvider = HotspotScreenStateProvider._();

/// Null until the stored settings have been read.

final class HotspotScreenStateProvider
    extends
        $FunctionalProvider<
          HotspotScreenState?,
          HotspotScreenState?,
          HotspotScreenState?
        >
    with $Provider<HotspotScreenState?> {
  /// Null until the stored settings have been read.
  HotspotScreenStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hotspotScreenStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hotspotScreenStateHash();

  @$internal
  @override
  $ProviderElement<HotspotScreenState?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HotspotScreenState? create(Ref ref) {
    return hotspotScreenState(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HotspotScreenState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HotspotScreenState?>(value),
    );
  }
}

String _$hotspotScreenStateHash() =>
    r'2186718e9dd091c05af5edb7b095a94e1e4de48d';
