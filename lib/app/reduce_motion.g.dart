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

/// Whether the system has animations off, followed while the app runs. Flutter's
/// `disableAnimations` says so everywhere but Windows, whose embedder ignores
/// the «Animation effects» switch: there the runner answers and pushes it over
/// the device channel. A failed call reads as not disabled.

@ProviderFor(SystemAnimationsDisabled)
final systemAnimationsDisabledProvider = SystemAnimationsDisabledProvider._();

/// Whether the system has animations off, followed while the app runs. Flutter's
/// `disableAnimations` says so everywhere but Windows, whose embedder ignores
/// the «Animation effects» switch: there the runner answers and pushes it over
/// the device channel. A failed call reads as not disabled.
final class SystemAnimationsDisabledProvider
    extends $NotifierProvider<SystemAnimationsDisabled, bool> {
  /// Whether the system has animations off, followed while the app runs. Flutter's
  /// `disableAnimations` says so everywhere but Windows, whose embedder ignores
  /// the «Animation effects» switch: there the runner answers and pushes it over
  /// the device channel. A failed call reads as not disabled.
  SystemAnimationsDisabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemAnimationsDisabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemAnimationsDisabledHash();

  @$internal
  @override
  SystemAnimationsDisabled create() => SystemAnimationsDisabled();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$systemAnimationsDisabledHash() =>
    r'82f26f79e3a9c26ddadf49a1f0d352e421222ced';

/// Whether the system has animations off, followed while the app runs. Flutter's
/// `disableAnimations` says so everywhere but Windows, whose embedder ignores
/// the «Animation effects» switch: there the runner answers and pushes it over
/// the device channel. A failed call reads as not disabled.

abstract class _$SystemAnimationsDisabled extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether Reduce motion is on: the person's choice once made, otherwise on for
/// a weak device or when the system has animations off. While the preferences
/// load there is no choice yet, so that verdict decides.

@ProviderFor(reduceMotion)
final reduceMotionProvider = ReduceMotionProvider._();

/// Whether Reduce motion is on: the person's choice once made, otherwise on for
/// a weak device or when the system has animations off. While the preferences
/// load there is no choice yet, so that verdict decides.

final class ReduceMotionProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether Reduce motion is on: the person's choice once made, otherwise on for
  /// a weak device or when the system has animations off. While the preferences
  /// load there is no choice yet, so that verdict decides.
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

String _$reduceMotionHash() => r'379d706b7be44b90776f81f7b34a0979cfb8c5fe';
