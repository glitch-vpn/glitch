// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_files.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(profileFiles)
final profileFilesProvider = ProfileFilesProvider._();

final class ProfileFilesProvider
    extends $FunctionalProvider<ProfileFiles, ProfileFiles, ProfileFiles>
    with $Provider<ProfileFiles> {
  ProfileFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileFilesHash();

  @$internal
  @override
  $ProviderElement<ProfileFiles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProfileFiles create(Ref ref) {
    return profileFiles(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileFiles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileFiles>(value),
    );
  }
}

String _$profileFilesHash() => r'e0d9f7f1aefaf363d2dfd46bbaa8f1098ea14553';
