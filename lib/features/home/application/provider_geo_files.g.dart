// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_geo_files.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the rules of [providerId] wait for, null when their files are there.
/// Home says that files come and not how much of them, so a download under way
/// reads the same from its first byte to its last.

@ProviderFor(providerGeoFiles)
final providerGeoFilesProvider = ProviderGeoFilesFamily._();

/// What the rules of [providerId] wait for, null when their files are there.
/// Home says that files come and not how much of them, so a download under way
/// reads the same from its first byte to its last.

final class ProviderGeoFilesProvider
    extends $FunctionalProvider<GeoFileWait?, GeoFileWait?, GeoFileWait?>
    with $Provider<GeoFileWait?> {
  /// What the rules of [providerId] wait for, null when their files are there.
  /// Home says that files come and not how much of them, so a download under way
  /// reads the same from its first byte to its last.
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

String _$providerGeoFilesHash() => r'0264aeeeb24b77fcbc32ef9722753448f0933328';

/// What the rules of [providerId] wait for, null when their files are there.
/// Home says that files come and not how much of them, so a download under way
/// reads the same from its first byte to its last.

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

  /// What the rules of [providerId] wait for, null when their files are there.
  /// Home says that files come and not how much of them, so a download under way
  /// reads the same from its first byte to its last.

  ProviderGeoFilesProvider call(int providerId) =>
      ProviderGeoFilesProvider._(argument: providerId, from: this);

  @override
  String toString() => r'providerGeoFilesProvider';
}

/// Whose geo files K4's line speaks of; null when the providers in use wait for
/// none. Of several it is one whose files did not come, then one whose files are
/// coming.

@ProviderFor(geoFilesInUse)
final geoFilesInUseProvider = GeoFilesInUseProvider._();

/// Whose geo files K4's line speaks of; null when the providers in use wait for
/// none. Of several it is one whose files did not come, then one whose files are
/// coming.

final class GeoFilesInUseProvider
    extends $FunctionalProvider<GeoFilesInUse?, GeoFilesInUse?, GeoFilesInUse?>
    with $Provider<GeoFilesInUse?> {
  /// Whose geo files K4's line speaks of; null when the providers in use wait for
  /// none. Of several it is one whose files did not come, then one whose files are
  /// coming.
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

String _$geoFilesInUseHash() => r'ce938be2617cca2cd274e08d3bed2dbe0d8e8f48';
