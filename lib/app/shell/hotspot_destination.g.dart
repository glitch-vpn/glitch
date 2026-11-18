// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotspot_destination.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the desktop rail carries the Wi-Fi hotspot's screen (K2): while its
/// switch is on, where Windows offers a hotspot. A hotspot that failed to start
/// keeps its item, since its screen says why; one the system cannot host has
/// none.

@ProviderFor(hotspotShown)
final hotspotShownProvider = HotspotShownProvider._();

/// Whether the desktop rail carries the Wi-Fi hotspot's screen (K2): while its
/// switch is on, where Windows offers a hotspot. A hotspot that failed to start
/// keeps its item, since its screen says why; one the system cannot host has
/// none.

final class HotspotShownProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the desktop rail carries the Wi-Fi hotspot's screen (K2): while its
  /// switch is on, where Windows offers a hotspot. A hotspot that failed to start
  /// keeps its item, since its screen says why; one the system cannot host has
  /// none.
  HotspotShownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hotspotShownProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hotspotShownHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hotspotShown(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hotspotShownHash() => r'049b278641ec100c9619c50c7b0018f80df21b9d';
