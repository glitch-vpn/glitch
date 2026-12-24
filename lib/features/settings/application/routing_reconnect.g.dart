// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routing_reconnect.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Starts the connection again on the current selection, so a routing change
/// takes hold now. Settings never imports the home feature: the shell wires
/// this to the home's own reconnect (`lib/app/app_container.dart`), and where
/// nothing is wired it does nothing. The result is what the caller reports.

@ProviderFor(routingReconnect)
final routingReconnectProvider = RoutingReconnectProvider._();

/// Starts the connection again on the current selection, so a routing change
/// takes hold now. Settings never imports the home feature: the shell wires
/// this to the home's own reconnect (`lib/app/app_container.dart`), and where
/// nothing is wired it does nothing. The result is what the caller reports.

final class RoutingReconnectProvider
    extends
        $FunctionalProvider<
          Future<Result<void, ConnectFailure>> Function(),
          Future<Result<void, ConnectFailure>> Function(),
          Future<Result<void, ConnectFailure>> Function()
        >
    with $Provider<Future<Result<void, ConnectFailure>> Function()> {
  /// Starts the connection again on the current selection, so a routing change
  /// takes hold now. Settings never imports the home feature: the shell wires
  /// this to the home's own reconnect (`lib/app/app_container.dart`), and where
  /// nothing is wired it does nothing. The result is what the caller reports.
  RoutingReconnectProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routingReconnectProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routingReconnectHash();

  @$internal
  @override
  $ProviderElement<Future<Result<void, ConnectFailure>> Function()>
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Future<Result<void, ConnectFailure>> Function() create(Ref ref) {
    return routingReconnect(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Future<Result<void, ConnectFailure>> Function() value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Future<Result<void, ConnectFailure>> Function()>(
            value,
          ),
    );
  }
}

String _$routingReconnectHash() => r'c51dd9be2097276901a22ba7aaba2b65cfa0b691';

/// What the proxy's panel calls once it has closed, with the settings it was
/// opened on: a running session takes up the stored ones. Wired as
/// [routingReconnect] is.

@ProviderFor(proxyPanelReconnect)
final proxyPanelReconnectProvider = ProxyPanelReconnectProvider._();

/// What the proxy's panel calls once it has closed, with the settings it was
/// opened on: a running session takes up the stored ones. Wired as
/// [routingReconnect] is.

final class ProxyPanelReconnectProvider
    extends
        $FunctionalProvider<
          Future<Result<void, ConnectFailure>> Function(ProxySettings opened),
          Future<Result<void, ConnectFailure>> Function(ProxySettings opened),
          Future<Result<void, ConnectFailure>> Function(ProxySettings opened)
        >
    with
        $Provider<
          Future<Result<void, ConnectFailure>> Function(ProxySettings opened)
        > {
  /// What the proxy's panel calls once it has closed, with the settings it was
  /// opened on: a running session takes up the stored ones. Wired as
  /// [routingReconnect] is.
  ProxyPanelReconnectProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'proxyPanelReconnectProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$proxyPanelReconnectHash();

  @$internal
  @override
  $ProviderElement<
    Future<Result<void, ConnectFailure>> Function(ProxySettings opened)
  >
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Future<Result<void, ConnectFailure>> Function(ProxySettings opened) create(
    Ref ref,
  ) {
    return proxyPanelReconnect(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Future<Result<void, ConnectFailure>> Function(ProxySettings opened) value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<
        Future<Result<void, ConnectFailure>> Function(ProxySettings opened)
      >(value),
    );
  }
}

String _$proxyPanelReconnectHash() =>
    r'a66dbb5c6ba3a043c28d0ae534e3649128076ed8';

/// Reconnects the session with this routing on its own servers, so that it takes
/// up the geo files it lacked. The person hears nothing of how it goes. Wired as
/// [routingReconnect] is.

@ProviderFor(geoFilesReconnect)
final geoFilesReconnectProvider = GeoFilesReconnectProvider._();

/// Reconnects the session with this routing on its own servers, so that it takes
/// up the geo files it lacked. The person hears nothing of how it goes. Wired as
/// [routingReconnect] is.

final class GeoFilesReconnectProvider
    extends
        $FunctionalProvider<
          Future<GeoFilesReconnect> Function(SessionRouting session),
          Future<GeoFilesReconnect> Function(SessionRouting session),
          Future<GeoFilesReconnect> Function(SessionRouting session)
        >
    with $Provider<Future<GeoFilesReconnect> Function(SessionRouting session)> {
  /// Reconnects the session with this routing on its own servers, so that it takes
  /// up the geo files it lacked. The person hears nothing of how it goes. Wired as
  /// [routingReconnect] is.
  GeoFilesReconnectProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoFilesReconnectProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoFilesReconnectHash();

  @$internal
  @override
  $ProviderElement<Future<GeoFilesReconnect> Function(SessionRouting session)>
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Future<GeoFilesReconnect> Function(SessionRouting session) create(Ref ref) {
    return geoFilesReconnect(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Future<GeoFilesReconnect> Function(SessionRouting session) value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<
        Future<GeoFilesReconnect> Function(SessionRouting session)
      >(value),
    );
  }
}

String _$geoFilesReconnectHash() => r'2dc1d56e3a42c407fbd70ba8bf366bb29bf65ad5';
