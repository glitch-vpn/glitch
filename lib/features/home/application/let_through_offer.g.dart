// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'let_through_offer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the core knows how to let one download past the kill switch.

@ProviderFor(fetchPassSupported)
final fetchPassSupportedProvider = FetchPassSupportedProvider._();

/// Whether the core knows how to let one download past the kill switch.

final class FetchPassSupportedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the core knows how to let one download past the kill switch.
  FetchPassSupportedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fetchPassSupportedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fetchPassSupportedHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return fetchPassSupported(ref);
  }
}

String _$fetchPassSupportedHash() =>
    r'f8102323ed0b0cebad727e2070a732dceb6bfad1';

/// Whether the service would let one download of a subscription past the kill
/// switch: it is on and kept, and nothing is connected or the link is lost.

@ProviderFor(letThroughOffered)
final letThroughOfferedProvider = LetThroughOfferedProvider._();

/// Whether the service would let one download of a subscription past the kill
/// switch: it is on and kept, and nothing is connected or the link is lost.

final class LetThroughOfferedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the service would let one download of a subscription past the kill
  /// switch: it is on and kept, and nothing is connected or the link is lost.
  LetThroughOfferedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'letThroughOfferedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$letThroughOfferedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return letThroughOffered(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$letThroughOfferedHash() => r'a054457e660d36d40587122d3c4f8f9a7cd28bcf';
