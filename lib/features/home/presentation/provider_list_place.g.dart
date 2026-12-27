// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_list_place.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(providerListPlace)
final providerListPlaceProvider = ProviderListPlaceProvider._();

final class ProviderListPlaceProvider
    extends
        $FunctionalProvider<
          ProviderListPlace,
          ProviderListPlace,
          ProviderListPlace
        >
    with $Provider<ProviderListPlace> {
  ProviderListPlaceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'providerListPlaceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$providerListPlaceHash();

  @$internal
  @override
  $ProviderElement<ProviderListPlace> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProviderListPlace create(Ref ref) {
    return providerListPlace(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProviderListPlace value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProviderListPlace>(value),
    );
  }
}

String _$providerListPlaceHash() => r'a2903fd52527e7330b84e699d4ff897bc0f8a19f';
