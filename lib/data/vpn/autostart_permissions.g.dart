// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'autostart_permissions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(systemPermissionReads)
final systemPermissionReadsProvider = SystemPermissionReadsProvider._();

final class SystemPermissionReadsProvider
    extends
        $FunctionalProvider<
          SystemPermissionReads,
          SystemPermissionReads,
          SystemPermissionReads
        >
    with $Provider<SystemPermissionReads> {
  SystemPermissionReadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemPermissionReadsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemPermissionReadsHash();

  @$internal
  @override
  $ProviderElement<SystemPermissionReads> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SystemPermissionReads create(Ref ref) {
    return systemPermissionReads(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SystemPermissionReads value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SystemPermissionReads>(value),
    );
  }
}

String _$systemPermissionReadsHash() =>
    r'a3ac79a7423f09cde3cf9f4d2e01a04a78c7649b';

/// Bumps when the app returns to the foreground, which is when the permission
/// rows read the system again.

@ProviderFor(PermissionRefresh)
final permissionRefreshProvider = PermissionRefreshProvider._();

/// Bumps when the app returns to the foreground, which is when the permission
/// rows read the system again.
final class PermissionRefreshProvider
    extends $NotifierProvider<PermissionRefresh, int> {
  /// Bumps when the app returns to the foreground, which is when the permission
  /// rows read the system again.
  PermissionRefreshProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'permissionRefreshProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$permissionRefreshHash();

  @$internal
  @override
  PermissionRefresh create() => PermissionRefresh();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$permissionRefreshHash() => r'01995d24f0dbe11a766163a7b2670f91faced5b0';

/// Bumps when the app returns to the foreground, which is when the permission
/// rows read the system again.

abstract class _$PermissionRefresh extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// VPN consent. Null means it cannot be checked.

@ProviderFor(vpnConsent)
final vpnConsentProvider = VpnConsentProvider._();

/// VPN consent. Null means it cannot be checked.

final class VpnConsentProvider
    extends $FunctionalProvider<AsyncValue<bool?>, bool?, FutureOr<bool?>>
    with $FutureModifier<bool?>, $FutureProvider<bool?> {
  /// VPN consent. Null means it cannot be checked.
  VpnConsentProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vpnConsentProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vpnConsentHash();

  @$internal
  @override
  $FutureProviderElement<bool?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool?> create(Ref ref) {
    return vpnConsent(ref);
  }
}

String _$vpnConsentHash() => r'94dccd7cbe1ca5a75b0a020bebfd619d7bc3b150';

/// Battery usage. Null means it cannot be checked.

@ProviderFor(batteryState)
final batteryStateProvider = BatteryStateProvider._();

/// Battery usage. Null means it cannot be checked.

final class BatteryStateProvider
    extends
        $FunctionalProvider<
          AsyncValue<VpnBatteryState?>,
          VpnBatteryState?,
          FutureOr<VpnBatteryState?>
        >
    with $FutureModifier<VpnBatteryState?>, $FutureProvider<VpnBatteryState?> {
  /// Battery usage. Null means it cannot be checked.
  BatteryStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'batteryStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$batteryStateHash();

  @$internal
  @override
  $FutureProviderElement<VpnBatteryState?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<VpnBatteryState?> create(Ref ref) {
    return batteryState(ref);
  }
}

String _$batteryStateHash() => r'1c7bad66fe1f43491a70ad48b5ea5cb8bc81abc9';

/// Notifications allowed. Null means it cannot be checked.

@ProviderFor(notificationPermission)
final notificationPermissionProvider = NotificationPermissionProvider._();

/// Notifications allowed. Null means it cannot be checked.

final class NotificationPermissionProvider
    extends $FunctionalProvider<AsyncValue<bool?>, bool?, FutureOr<bool?>>
    with $FutureModifier<bool?>, $FutureProvider<bool?> {
  /// Notifications allowed. Null means it cannot be checked.
  NotificationPermissionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPermissionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPermissionHash();

  @$internal
  @override
  $FutureProviderElement<bool?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool?> create(Ref ref) {
    return notificationPermission(ref);
  }
}

String _$notificationPermissionHash() =>
    r'1251e02206e3f9cde8d23377eff19761b2143914';

/// MIUI or HyperOS Autostart. Null where it is not read.

@ProviderFor(xiaomiAutostart)
final xiaomiAutostartProvider = XiaomiAutostartProvider._();

/// MIUI or HyperOS Autostart. Null where it is not read.

final class XiaomiAutostartProvider
    extends
        $FunctionalProvider<
          AsyncValue<XiaomiAutostart?>,
          XiaomiAutostart?,
          FutureOr<XiaomiAutostart?>
        >
    with $FutureModifier<XiaomiAutostart?>, $FutureProvider<XiaomiAutostart?> {
  /// MIUI or HyperOS Autostart. Null where it is not read.
  XiaomiAutostartProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'xiaomiAutostartProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$xiaomiAutostartHash();

  @$internal
  @override
  $FutureProviderElement<XiaomiAutostart?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<XiaomiAutostart?> create(Ref ref) {
    return xiaomiAutostart(ref);
  }
}

String _$xiaomiAutostartHash() => r'a2fad6a1fb106a2745856fc1d69a925d9651957b';

/// Opens MIUI's autostart list, and the app's info page when that list
/// cannot be opened.

@ProviderFor(openXiaomiAutostart)
final openXiaomiAutostartProvider = OpenXiaomiAutostartProvider._();

/// Opens MIUI's autostart list, and the app's info page when that list
/// cannot be opened.

final class OpenXiaomiAutostartProvider
    extends
        $FunctionalProvider<
          Future<void> Function(),
          Future<void> Function(),
          Future<void> Function()
        >
    with $Provider<Future<void> Function()> {
  /// Opens MIUI's autostart list, and the app's info page when that list
  /// cannot be opened.
  OpenXiaomiAutostartProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openXiaomiAutostartProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openXiaomiAutostartHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function() create(Ref ref) {
    return openXiaomiAutostart(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$openXiaomiAutostartHash() =>
    r'7808793e794d6375cb8c7d04300c2f12c63c57f2';
