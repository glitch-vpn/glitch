// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'let_through_offer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the core knows how to let one download past the kill switch. It is
/// asked on Windows only.

@ProviderFor(fetchPassSupported)
final fetchPassSupportedProvider = FetchPassSupportedProvider._();

/// Whether the core knows how to let one download past the kill switch. It is
/// asked on Windows only.

final class FetchPassSupportedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the core knows how to let one download past the kill switch. It is
  /// asked on Windows only.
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

/// Whether the person can be asked to let one download of a subscription past
/// the kill switch: it is on and kept, and nothing is connected. While anything
/// is, the service lets a download past only with the link lost, and under a VPN
/// it is asked for only once an ordinary download has failed
/// ([afterFailedFetch]); under a proxy the block refuses that one unasked.

@ProviderFor(letThroughOffered)
final letThroughOfferedProvider = LetThroughOfferedFamily._();

/// Whether the person can be asked to let one download of a subscription past
/// the kill switch: it is on and kept, and nothing is connected. While anything
/// is, the service lets a download past only with the link lost, and under a VPN
/// it is asked for only once an ordinary download has failed
/// ([afterFailedFetch]); under a proxy the block refuses that one unasked.

final class LetThroughOfferedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the person can be asked to let one download of a subscription past
  /// the kill switch: it is on and kept, and nothing is connected. While anything
  /// is, the service lets a download past only with the link lost, and under a VPN
  /// it is asked for only once an ordinary download has failed
  /// ([afterFailedFetch]); under a proxy the block refuses that one unasked.
  LetThroughOfferedProvider._({
    required LetThroughOfferedFamily super.from,
    required bool super.argument,
  }) : super(
         retry: null,
         name: r'letThroughOfferedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$letThroughOfferedHash();

  @override
  String toString() {
    return r'letThroughOfferedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as bool;
    return letThroughOffered(ref, afterFailedFetch: argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LetThroughOfferedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$letThroughOfferedHash() => r'fe67fb2e4e54194bbfe83654a894e4c77241b258';

/// Whether the person can be asked to let one download of a subscription past
/// the kill switch: it is on and kept, and nothing is connected. While anything
/// is, the service lets a download past only with the link lost, and under a VPN
/// it is asked for only once an ordinary download has failed
/// ([afterFailedFetch]); under a proxy the block refuses that one unasked.

final class LetThroughOfferedFamily extends $Family
    with $FunctionalFamilyOverride<bool, bool> {
  LetThroughOfferedFamily._()
    : super(
        retry: null,
        name: r'letThroughOfferedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the person can be asked to let one download of a subscription past
  /// the kill switch: it is on and kept, and nothing is connected. While anything
  /// is, the service lets a download past only with the link lost, and under a VPN
  /// it is asked for only once an ordinary download has failed
  /// ([afterFailedFetch]); under a proxy the block refuses that one unasked.

  LetThroughOfferedProvider call({required bool afterFailedFetch}) =>
      LetThroughOfferedProvider._(argument: afterFailedFetch, from: this);

  @override
  String toString() => r'letThroughOfferedProvider';
}
