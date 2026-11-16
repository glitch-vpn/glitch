// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'television.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the device is a television. Only Android can be one; a platform
/// that cannot answer reads as not a television, so the phone and desktop
/// shells stay as they are.

@ProviderFor(isTelevision)
final isTelevisionProvider = IsTelevisionProvider._();

/// Whether the device is a television. Only Android can be one; a platform
/// that cannot answer reads as not a television, so the phone and desktop
/// shells stay as they are.

final class IsTelevisionProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the device is a television. Only Android can be one; a platform
  /// that cannot answer reads as not a television, so the phone and desktop
  /// shells stay as they are.
  IsTelevisionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isTelevisionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isTelevisionHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return isTelevision(ref);
  }
}

String _$isTelevisionHash() => r'1c60d428826c73beee6d551e7ce3310d7e48672e';
