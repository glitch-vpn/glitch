// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routing_reconnect.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The routing toast captures this action before its settings route closes.

@ProviderFor(routingReconnect)
final routingReconnectProvider = RoutingReconnectProvider._();

/// The routing toast captures this action before its settings route closes.

final class RoutingReconnectProvider
    extends
        $FunctionalProvider<
          Future<Result<void, ConnectFailure>> Function(),
          Future<Result<void, ConnectFailure>> Function(),
          Future<Result<void, ConnectFailure>> Function()
        >
    with $Provider<Future<Result<void, ConnectFailure>> Function()> {
  /// The routing toast captures this action before its settings route closes.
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

/// Replaces a session to apply proxy settings while the requested mode still
/// matches the panel's mode. The composition root supplies the Home action.

@ProviderFor(proxyPanelReconnect)
final proxyPanelReconnectProvider = ProxyPanelReconnectProvider._();

/// Replaces a session to apply proxy settings while the requested mode still
/// matches the panel's mode. The composition root supplies the Home action.

final class ProxyPanelReconnectProvider
    extends
        $FunctionalProvider<
          Future<Result<void, ConnectFailure>> Function(ConnectionMode),
          Future<Result<void, ConnectFailure>> Function(ConnectionMode),
          Future<Result<void, ConnectFailure>> Function(ConnectionMode)
        >
    with
        $Provider<
          Future<Result<void, ConnectFailure>> Function(ConnectionMode)
        > {
  /// Replaces a session to apply proxy settings while the requested mode still
  /// matches the panel's mode. The composition root supplies the Home action.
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
    Future<Result<void, ConnectFailure>> Function(ConnectionMode)
  >
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Future<Result<void, ConnectFailure>> Function(ConnectionMode) create(
    Ref ref,
  ) {
    return proxyPanelReconnect(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Future<Result<void, ConnectFailure>> Function(ConnectionMode) value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<
        Future<Result<void, ConnectFailure>> Function(ConnectionMode)
      >(value),
    );
  }
}

String _$proxyPanelReconnectHash() =>
    r'5d430b0d7ffdfab62af590428ed2da933cb7e0a1';
