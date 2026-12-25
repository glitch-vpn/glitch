// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connect_cause.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the system says that the device has no network.

@ProviderFor(DeviceOffline)
final deviceOfflineProvider = DeviceOfflineProvider._();

/// Whether the system says that the device has no network.
final class DeviceOfflineProvider
    extends $NotifierProvider<DeviceOffline, bool> {
  /// Whether the system says that the device has no network.
  DeviceOfflineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceOfflineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceOfflineHash();

  @$internal
  @override
  DeviceOffline create() => DeviceOffline();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$deviceOfflineHash() => r'8027f7a34f2a7a180a03bbc4bcc953363dccf8f1';

/// Whether the system says that the device has no network.

abstract class _$DeviceOffline extends $Notifier<bool> {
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

/// The failed connect that Home, the tray and the notification tell of. It
/// stands until the next start, a change of the connection's mode or
/// port, a disconnect or a choice of another server ([clear]).

@ProviderFor(StandingConnectFailure)
final standingConnectFailureProvider = StandingConnectFailureProvider._();

/// The failed connect that Home, the tray and the notification tell of. It
/// stands until the next start, a change of the connection's mode or
/// port, a disconnect or a choice of another server ([clear]).
final class StandingConnectFailureProvider
    extends $NotifierProvider<StandingConnectFailure, ConnectFailure?> {
  /// The failed connect that Home, the tray and the notification tell of. It
  /// stands until the next start, a change of the connection's mode or
  /// port, a disconnect or a choice of another server ([clear]).
  StandingConnectFailureProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'standingConnectFailureProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$standingConnectFailureHash();

  @$internal
  @override
  StandingConnectFailure create() => StandingConnectFailure();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectFailure? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectFailure?>(value),
    );
  }
}

String _$standingConnectFailureHash() =>
    r'501fb9aea281c7ce50e138792e28c7dd110f2e42';

/// The failed connect that Home, the tray and the notification tell of. It
/// stands until the next start, a change of the connection's mode or
/// port, a disconnect or a choice of another server ([clear]).

abstract class _$StandingConnectFailure extends $Notifier<ConnectFailure?> {
  ConnectFailure? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ConnectFailure?, ConnectFailure?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ConnectFailure?, ConnectFailure?>,
              ConnectFailure?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Why there is no VPN, or no traffic in it; null when there is nothing to say.
/// Of a server that does not answer nothing is known. Over a session no network
/// is said once its link is down, since a server on the local network needs no
/// way out of it.

@ProviderFor(connectCause)
final connectCauseProvider = ConnectCauseProvider._();

/// Why there is no VPN, or no traffic in it; null when there is nothing to say.
/// Of a server that does not answer nothing is known. Over a session no network
/// is said once its link is down, since a server on the local network needs no
/// way out of it.

final class ConnectCauseProvider
    extends $FunctionalProvider<ConnectCause?, ConnectCause?, ConnectCause?>
    with $Provider<ConnectCause?> {
  /// Why there is no VPN, or no traffic in it; null when there is nothing to say.
  /// Of a server that does not answer nothing is known. Over a session no network
  /// is said once its link is down, since a server on the local network needs no
  /// way out of it.
  ConnectCauseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectCauseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectCauseHash();

  @$internal
  @override
  $ProviderElement<ConnectCause?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectCause? create(Ref ref) {
    return connectCause(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectCause? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectCause?>(value),
    );
  }
}

String _$connectCauseHash() => r'4487815906594c614d692a33f82717a69e7ac0ed';
