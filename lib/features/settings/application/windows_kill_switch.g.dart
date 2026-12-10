// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'windows_kill_switch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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

String _$windowsKillSwitchHash() => r'16d317ece7f4e7244df32fdef6015d44198e893b';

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
