// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reduce_motion.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the device is weak enough that Reduce motion is on until the person
/// chooses: Android's own low-RAM flag, or total memory under
/// [weakDeviceMemoryBytes]. A 32-bit userspace alone does not count, since many
/// televisions that run well have one. Every other platform reports nothing and
/// reads as not weak. Asked once per process.

@ProviderFor(isWeakDevice)
final isWeakDeviceProvider = IsWeakDeviceProvider._();

/// Whether the device is weak enough that Reduce motion is on until the person
/// chooses: Android's own low-RAM flag, or total memory under
/// [weakDeviceMemoryBytes]. A 32-bit userspace alone does not count, since many
/// televisions that run well have one. Every other platform reports nothing and
/// reads as not weak. Asked once per process.

final class IsWeakDeviceProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the device is weak enough that Reduce motion is on until the person
  /// chooses: Android's own low-RAM flag, or total memory under
  /// [weakDeviceMemoryBytes]. A 32-bit userspace alone does not count, since many
  /// televisions that run well have one. Every other platform reports nothing and
  /// reads as not weak. Asked once per process.
  IsWeakDeviceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isWeakDeviceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isWeakDeviceHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return isWeakDevice(ref);
  }
}

String _$isWeakDeviceHash() => r'c8ebe921dd6c1c4bbf7c1a8a1a9d2b353dcde2e5';

/// Whether Reduce motion is on: the person's choice once made, otherwise the
/// device's verdict. While the preferences load there is no choice yet, so the
/// verdict decides.

@ProviderFor(reduceMotion)
final reduceMotionProvider = ReduceMotionProvider._();

/// Whether Reduce motion is on: the person's choice once made, otherwise the
/// device's verdict. While the preferences load there is no choice yet, so the
/// verdict decides.

final class ReduceMotionProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether Reduce motion is on: the person's choice once made, otherwise the
  /// device's verdict. While the preferences load there is no choice yet, so the
  /// verdict decides.
  ReduceMotionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reduceMotionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reduceMotionHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return reduceMotion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$reduceMotionHash() => r'982bb9bd99f1794fab60f0b9fc18b3048935c7ed';
