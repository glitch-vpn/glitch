// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_connect.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Pins the randomness of Connect's look, so a picture of Home repeats. Only a
/// test pins it (`docs/code-style.md` §5.7); the app is unseeded.

@ProviderFor(connectSeed)
final connectSeedProvider = ConnectSeedProvider._();

/// Pins the randomness of Connect's look, so a picture of Home repeats. Only a
/// test pins it (`docs/code-style.md` §5.7); the app is unseeded.

final class ConnectSeedProvider extends $FunctionalProvider<int?, int?, int?>
    with $Provider<int?> {
  /// Pins the randomness of Connect's look, so a picture of Home repeats. Only a
  /// test pins it (`docs/code-style.md` §5.7); the app is unseeded.
  ConnectSeedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectSeedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectSeedHash();

  @$internal
  @override
  $ProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int? create(Ref ref) {
    return connectSeed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$connectSeedHash() => r'd740205a1c987b162d2cdd2be61058d30765026d';
