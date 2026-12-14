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
    r'edcf28426336e5854e1927cfda5e01a9145d8298';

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
    r'73fa81afe56c451af0bcecc315044c86c2752ded';

/// Turns «Launch at sign-in» on with the kill switch, so the row in General
/// reads on. The stored switch is what the sign-in registration follows.

@ProviderFor(killSwitchLaunchAtSignIn)
final killSwitchLaunchAtSignInProvider = KillSwitchLaunchAtSignInProvider._();

/// Turns «Launch at sign-in» on with the kill switch, so the row in General
/// reads on. The stored switch is what the sign-in registration follows.

final class KillSwitchLaunchAtSignInProvider
    extends
        $FunctionalProvider<
          Future<void> Function(),
          Future<void> Function(),
          Future<void> Function()
        >
    with $Provider<Future<void> Function()> {
  /// Turns «Launch at sign-in» on with the kill switch, so the row in General
  /// reads on. The stored switch is what the sign-in registration follows.
  KillSwitchLaunchAtSignInProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'killSwitchLaunchAtSignInProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$killSwitchLaunchAtSignInHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function() create(Ref ref) {
    return killSwitchLaunchAtSignIn(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$killSwitchLaunchAtSignInHash() =>
    r'82785e73227c5d0224661b98e3611a991e4140fe';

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

String _$windowsKillSwitchHash() => r'3ac39746291648c8834b0bb5c56cbec4550632e1';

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
