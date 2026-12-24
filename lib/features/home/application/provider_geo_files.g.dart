// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_geo_files.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the rules of [providerId] wait for, null when their files are there or
/// a connect on the choice would not take them.

@ProviderFor(providerGeoFiles)
final providerGeoFilesProvider = ProviderGeoFilesFamily._();

/// What the rules of [providerId] wait for, null when their files are there or
/// a connect on the choice would not take them.

final class ProviderGeoFilesProvider
    extends $FunctionalProvider<GeoFileWait?, GeoFileWait?, GeoFileWait?>
    with $Provider<GeoFileWait?> {
  /// What the rules of [providerId] wait for, null when their files are there or
  /// a connect on the choice would not take them.
  ProviderGeoFilesProvider._({
    required ProviderGeoFilesFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'providerGeoFilesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$providerGeoFilesHash();

  @override
  String toString() {
    return r'providerGeoFilesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<GeoFileWait?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeoFileWait? create(Ref ref) {
    final argument = this.argument as int;
    return providerGeoFiles(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoFileWait? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoFileWait?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProviderGeoFilesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$providerGeoFilesHash() => r'de06994d019641ad9b18411f715ebaff61060d7b';

/// What the rules of [providerId] wait for, null when their files are there or
/// a connect on the choice would not take them.

final class ProviderGeoFilesFamily extends $Family
    with $FunctionalFamilyOverride<GeoFileWait?, int> {
  ProviderGeoFilesFamily._()
    : super(
        retry: null,
        name: r'providerGeoFilesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the rules of [providerId] wait for, null when their files are there or
  /// a connect on the choice would not take them.

  ProviderGeoFilesProvider call(int providerId) =>
      ProviderGeoFilesProvider._(argument: providerId, from: this);

  @override
  String toString() => r'providerGeoFilesProvider';
}

/// Whose geo files K4's note speaks of; null when the provider in use waits for
/// none, and under a pool of several providers, where no provider's rules apply.

@ProviderFor(geoFilesInUse)
final geoFilesInUseProvider = GeoFilesInUseProvider._();

/// Whose geo files K4's note speaks of; null when the provider in use waits for
/// none, and under a pool of several providers, where no provider's rules apply.

final class GeoFilesInUseProvider
    extends $FunctionalProvider<GeoFilesInUse?, GeoFilesInUse?, GeoFilesInUse?>
    with $Provider<GeoFilesInUse?> {
  /// Whose geo files K4's note speaks of; null when the provider in use waits for
  /// none, and under a pool of several providers, where no provider's rules apply.
  GeoFilesInUseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoFilesInUseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoFilesInUseHash();

  @$internal
  @override
  $ProviderElement<GeoFilesInUse?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeoFilesInUse? create(Ref ref) {
    return geoFilesInUse(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoFilesInUse? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoFilesInUse?>(value),
    );
  }
}

String _$geoFilesInUseHash() => r'0bb0a07fd8db241b4853055ef4853eee1da4d536';
