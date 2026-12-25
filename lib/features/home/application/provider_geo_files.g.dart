// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_geo_files.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the line of [providerId] says of geo files: what a connect on the
/// choice would lack where all its servers are this provider's, null elsewhere.

@ProviderFor(providerGeoFiles)
final providerGeoFilesProvider = ProviderGeoFilesFamily._();

/// What the line of [providerId] says of geo files: what a connect on the
/// choice would lack where all its servers are this provider's, null elsewhere.

final class ProviderGeoFilesProvider
    extends $FunctionalProvider<GeoFileWait?, GeoFileWait?, GeoFileWait?>
    with $Provider<GeoFileWait?> {
  /// What the line of [providerId] says of geo files: what a connect on the
  /// choice would lack where all its servers are this provider's, null elsewhere.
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

String _$providerGeoFilesHash() => r'10b014cd61fc7ff15e57f953e3a5c13f33311fb4';

/// What the line of [providerId] says of geo files: what a connect on the
/// choice would lack where all its servers are this provider's, null elsewhere.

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

  /// What the line of [providerId] says of geo files: what a connect on the
  /// choice would lack where all its servers are this provider's, null elsewhere.

  ProviderGeoFilesProvider call(int providerId) =>
      ProviderGeoFilesProvider._(argument: providerId, from: this);

  @override
  String toString() => r'providerGeoFilesProvider';
}

/// What K4's note speaks of; null when no rule that a connect on the choice
/// would take waits for a file.

@ProviderFor(geoFilesInUse)
final geoFilesInUseProvider = GeoFilesInUseProvider._();

/// What K4's note speaks of; null when no rule that a connect on the choice
/// would take waits for a file.

final class GeoFilesInUseProvider
    extends $FunctionalProvider<GeoFilesInUse?, GeoFilesInUse?, GeoFilesInUse?>
    with $Provider<GeoFilesInUse?> {
  /// What K4's note speaks of; null when no rule that a connect on the choice
  /// would take waits for a file.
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

String _$geoFilesInUseHash() => r'5fe6c7d2484fc6dbc36744723ea246a2dfce1c40';
