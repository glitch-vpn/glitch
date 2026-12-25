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

/// The home's own pick, with its VPN disclosure and its report of a failure.
/// Wired as [routingReconnect] is.

@ProviderFor(serverPick)
final serverPickProvider = ServerPickProvider._();

/// The home's own pick, with its VPN disclosure and its report of a failure.
/// Wired as [routingReconnect] is.

final class ServerPickProvider
    extends $FunctionalProvider<ServerPick, ServerPick, ServerPick>
    with $Provider<ServerPick> {
  /// The home's own pick, with its VPN disclosure and its report of a failure.
  /// Wired as [routingReconnect] is.
  ServerPickProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverPickProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverPickHash();

  @$internal
  @override
  $ProviderElement<ServerPick> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ServerPick create(Ref ref) {
    return serverPick(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ServerPick value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ServerPick>(value),
    );
  }
}

String _$serverPickHash() => r'595e834ea3f65a112c730b3df2b775afe696594d';
