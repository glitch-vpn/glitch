// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'self_update_platform.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(selfUpdatePlatform)
final selfUpdatePlatformProvider = SelfUpdatePlatformProvider._();

final class SelfUpdatePlatformProvider
    extends
        $FunctionalProvider<
          SelfUpdatePlatform,
          SelfUpdatePlatform,
          SelfUpdatePlatform
        >
    with $Provider<SelfUpdatePlatform> {
  SelfUpdatePlatformProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selfUpdatePlatformProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selfUpdatePlatformHash();

  @$internal
  @override
  $ProviderElement<SelfUpdatePlatform> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SelfUpdatePlatform create(Ref ref) {
    return selfUpdatePlatform(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SelfUpdatePlatform value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SelfUpdatePlatform>(value),
    );
  }
}

String _$selfUpdatePlatformHash() =>
    r'3285908243856c58e89dfbb675b4ad2431d781a3';
