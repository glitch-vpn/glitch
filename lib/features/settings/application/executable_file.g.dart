// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'executable_file.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(executableFile)
final executableFileProvider = ExecutableFileProvider._();

final class ExecutableFileProvider
    extends $FunctionalProvider<ExecutableFile, ExecutableFile, ExecutableFile>
    with $Provider<ExecutableFile> {
  ExecutableFileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'executableFileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$executableFileHash();

  @$internal
  @override
  $ProviderElement<ExecutableFile> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExecutableFile create(Ref ref) {
    return executableFile(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExecutableFile value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExecutableFile>(value),
    );
  }
}

String _$executableFileHash() => r'e1c4e68d56bd8249f176ae1d67dd0d6fc7d07b53';
