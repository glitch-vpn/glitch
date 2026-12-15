// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_folders.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(portableDataDirectory)
final portableDataDirectoryProvider = PortableDataDirectoryProvider._();

final class PortableDataDirectoryProvider
    extends $FunctionalProvider<Directory?, Directory?, Directory?>
    with $Provider<Directory?> {
  PortableDataDirectoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'portableDataDirectoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$portableDataDirectoryHash();

  @$internal
  @override
  $ProviderElement<Directory?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Directory? create(Ref ref) {
    return portableDataDirectory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Directory? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Directory?>(value),
    );
  }
}

String _$portableDataDirectoryHash() =>
    r'771c90457bb7630639b9dda5575a815b2f29e688';

@ProviderFor(appFolders)
final appFoldersProvider = AppFoldersProvider._();

final class AppFoldersProvider
    extends $FunctionalProvider<AppFolders, AppFolders, AppFolders>
    with $Provider<AppFolders> {
  AppFoldersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appFoldersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appFoldersHash();

  @$internal
  @override
  $ProviderElement<AppFolders> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppFolders create(Ref ref) {
    return appFolders(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppFolders value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppFolders>(value),
    );
  }
}

String _$appFoldersHash() => r'd207130551b8295b8b92cdd571693edf6cb7b2ce';
