// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'licence_catalogue_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Flutter's registry, read when the list opens and let go when it closes.

@ProviderFor(licenceCatalogue)
final licenceCatalogueProvider = LicenceCatalogueProvider._();

/// Flutter's registry, read when the list opens and let go when it closes.

final class LicenceCatalogueProvider
    extends
        $FunctionalProvider<
          AsyncValue<LicenceCatalogue>,
          LicenceCatalogue,
          FutureOr<LicenceCatalogue>
        >
    with $FutureModifier<LicenceCatalogue>, $FutureProvider<LicenceCatalogue> {
  /// Flutter's registry, read when the list opens and let go when it closes.
  LicenceCatalogueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'licenceCatalogueProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$licenceCatalogueHash();

  @$internal
  @override
  $FutureProviderElement<LicenceCatalogue> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LicenceCatalogue> create(Ref ref) {
    return licenceCatalogue(ref);
  }
}

String _$licenceCatalogueHash() => r'fa0ee7cf00cf6e52ac7bc1949c46394eeb230807';

/// The address «Source code» opens: the repository at the running version's
/// tag, where the core and the engines are reached by their pinned refs.

@ProviderFor(licencesSourceUrl)
final licencesSourceUrlProvider = LicencesSourceUrlProvider._();

/// The address «Source code» opens: the repository at the running version's
/// tag, where the core and the engines are reached by their pinned refs.

final class LicencesSourceUrlProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The address «Source code» opens: the repository at the running version's
  /// tag, where the core and the engines are reached by their pinned refs.
  LicencesSourceUrlProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'licencesSourceUrlProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$licencesSourceUrlHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return licencesSourceUrl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$licencesSourceUrlHash() => r'04c62d8e9de710a32a2ea68d8f29a4613007c6c5';
