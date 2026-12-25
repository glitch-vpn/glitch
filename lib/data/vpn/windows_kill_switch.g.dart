// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'windows_kill_switch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Unknown state and connecting are not a hold here.
/// [windowsAutomaticTrafficAllowed] is false for both.

@ProviderFor(windowsKillSwitchHolds)
final windowsKillSwitchHoldsProvider = WindowsKillSwitchHoldsProvider._();

/// Unknown state and connecting are not a hold here.
/// [windowsAutomaticTrafficAllowed] is false for both.

final class WindowsKillSwitchHoldsProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Unknown state and connecting are not a hold here.
  /// [windowsAutomaticTrafficAllowed] is false for both.
  WindowsKillSwitchHoldsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsKillSwitchHoldsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsKillSwitchHoldsHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsKillSwitchHolds(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsKillSwitchHoldsHash() =>
    r'a390bba0db20340232a5f3e0689dd42c1f179bd9';

@ProviderFor(windowsAutomaticTrafficAllowed)
final windowsAutomaticTrafficAllowedProvider =
    WindowsAutomaticTrafficAllowedProvider._();

final class WindowsAutomaticTrafficAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  WindowsAutomaticTrafficAllowedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsAutomaticTrafficAllowedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsAutomaticTrafficAllowedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return windowsAutomaticTrafficAllowed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$windowsAutomaticTrafficAllowedHash() =>
    r'a1ec148d6b245dd163c88de707977919ef441a16';

@ProviderFor(WindowsKillSwitch)
final windowsKillSwitchProvider = WindowsKillSwitchProvider._();

final class WindowsKillSwitchProvider
    extends $NotifierProvider<WindowsKillSwitch, WindowsKillSwitchState> {
  WindowsKillSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsKillSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsKillSwitchHash();

  @$internal
  @override
  WindowsKillSwitch create() => WindowsKillSwitch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WindowsKillSwitchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WindowsKillSwitchState>(value),
    );
  }
}

String _$windowsKillSwitchHash() => r'379da42579e039ebe312bde421765b0f2c027e2b';

abstract class _$WindowsKillSwitch extends $Notifier<WindowsKillSwitchState> {
  WindowsKillSwitchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<WindowsKillSwitchState, WindowsKillSwitchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WindowsKillSwitchState, WindowsKillSwitchState>,
              WindowsKillSwitchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
