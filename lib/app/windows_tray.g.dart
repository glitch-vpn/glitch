// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'windows_tray.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(trayConnection)
final trayConnectionProvider = TrayConnectionProvider._();

final class TrayConnectionProvider
    extends $FunctionalProvider<TrayConnection, TrayConnection, TrayConnection>
    with $Provider<TrayConnection> {
  TrayConnectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trayConnectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trayConnectionHash();

  @$internal
  @override
  $ProviderElement<TrayConnection> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TrayConnection create(Ref ref) {
    return trayConnection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TrayConnection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TrayConnection>(value),
    );
  }
}

String _$trayConnectionHash() => r'447e9bee76a415c697f906e9dd97969b442256ef';

@ProviderFor(windowsTray)
final windowsTrayProvider = WindowsTrayProvider._();

final class WindowsTrayProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  WindowsTrayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowsTrayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowsTrayHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return windowsTray(ref);
  }
}

String _$windowsTrayHash() => r'b466ed748eb442e65a1ffef9d218b52c252e7fb1';
