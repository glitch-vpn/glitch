// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_shell.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The shell the device itself draws: the television's, the phone's, or the
/// desktop's Standard window ([ShellMode.desktopBeforeSettings]), which the
/// Home style then widens to the Advanced one. Read by what the shell is
/// chosen from, so a new kind of device is added here once.

@ProviderFor(deviceShell)
final deviceShellProvider = DeviceShellProvider._();

/// The shell the device itself draws: the television's, the phone's, or the
/// desktop's Standard window ([ShellMode.desktopBeforeSettings]), which the
/// Home style then widens to the Advanced one. Read by what the shell is
/// chosen from, so a new kind of device is added here once.

final class DeviceShellProvider
    extends $FunctionalProvider<ShellMode, ShellMode, ShellMode>
    with $Provider<ShellMode> {
  /// The shell the device itself draws: the television's, the phone's, or the
  /// desktop's Standard window ([ShellMode.desktopBeforeSettings]), which the
  /// Home style then widens to the Advanced one. Read by what the shell is
  /// chosen from, so a new kind of device is added here once.
  DeviceShellProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceShellProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceShellHash();

  @$internal
  @override
  $ProviderElement<ShellMode> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShellMode create(Ref ref) {
    return deviceShell(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShellMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShellMode>(value),
    );
  }
}

String _$deviceShellHash() => r'd6bcd7e39af3eabc7bd1c517fc5f1f0de298f131';
