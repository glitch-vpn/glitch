// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routing_reconnect.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Starts the connection again on the current selection with nobody having
/// pressed for it, so a change the running session has not taken takes hold.
/// Null where it was not begun, since something else is under way whose end
/// asks again. A failure leaves the VPN as it was where nothing had to be
/// stopped for the change, and otherwise ends it as a failed connect does.
/// Settings never imports the home feature: the composition root wires this to
/// the home's own (`lib/app/app_container.dart`), and where nothing is wired it
/// does nothing. `keepsRules` is for a change nobody asked for: one that would cost
/// the running session a geo rule is not made (`RulesWouldBeLost`).

@ProviderFor(routingReconnect)
final routingReconnectProvider = RoutingReconnectProvider._();

/// Starts the connection again on the current selection with nobody having
/// pressed for it, so a change the running session has not taken takes hold.
/// Null where it was not begun, since something else is under way whose end
/// asks again. A failure leaves the VPN as it was where nothing had to be
/// stopped for the change, and otherwise ends it as a failed connect does.
/// Settings never imports the home feature: the composition root wires this to
/// the home's own (`lib/app/app_container.dart`), and where nothing is wired it
/// does nothing. `keepsRules` is for a change nobody asked for: one that would cost
/// the running session a geo rule is not made (`RulesWouldBeLost`).

final class RoutingReconnectProvider
    extends
        $FunctionalProvider<
          Future<Result<void, ConnectFailure>?> Function({bool keepsRules}),
          Future<Result<void, ConnectFailure>?> Function({bool keepsRules}),
          Future<Result<void, ConnectFailure>?> Function({bool keepsRules})
        >
    with
        $Provider<
          Future<Result<void, ConnectFailure>?> Function({bool keepsRules})
        > {
  /// Starts the connection again on the current selection with nobody having
  /// pressed for it, so a change the running session has not taken takes hold.
  /// Null where it was not begun, since something else is under way whose end
  /// asks again. A failure leaves the VPN as it was where nothing had to be
  /// stopped for the change, and otherwise ends it as a failed connect does.
  /// Settings never imports the home feature: the composition root wires this to
  /// the home's own (`lib/app/app_container.dart`), and where nothing is wired it
  /// does nothing. `keepsRules` is for a change nobody asked for: one that would cost
  /// the running session a geo rule is not made (`RulesWouldBeLost`).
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
  $ProviderElement<
    Future<Result<void, ConnectFailure>?> Function({bool keepsRules})
  >
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Future<Result<void, ConnectFailure>?> Function({bool keepsRules}) create(
    Ref ref,
  ) {
    return routingReconnect(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Future<Result<void, ConnectFailure>?> Function({bool keepsRules}) value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<
        Future<Result<void, ConnectFailure>?> Function({bool keepsRules})
      >(value),
    );
  }
}

String _$routingReconnectHash() => r'a0c2223ae487e36d62bef0c31c1dab63e1278933';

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

/// Reconnects the session with this routing on its own servers, so that it takes
/// up the geo files it lacked. A failure is the core's, which went back to that
/// session. Wired as [routingReconnect] is.

@ProviderFor(geoFilesReconnect)
final geoFilesReconnectProvider = GeoFilesReconnectProvider._();

/// Reconnects the session with this routing on its own servers, so that it takes
/// up the geo files it lacked. A failure is the core's, which went back to that
/// session. Wired as [routingReconnect] is.

final class GeoFilesReconnectProvider
    extends
        $FunctionalProvider<
          Future<Result<GeoFilesReconnect, SwitchFailed>> Function(
            SessionRouting session,
          ),
          Future<Result<GeoFilesReconnect, SwitchFailed>> Function(
            SessionRouting session,
          ),
          Future<Result<GeoFilesReconnect, SwitchFailed>> Function(
            SessionRouting session,
          )
        >
    with
        $Provider<
          Future<Result<GeoFilesReconnect, SwitchFailed>> Function(
            SessionRouting session,
          )
        > {
  /// Reconnects the session with this routing on its own servers, so that it takes
  /// up the geo files it lacked. A failure is the core's, which went back to that
  /// session. Wired as [routingReconnect] is.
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
  $ProviderElement<
    Future<Result<GeoFilesReconnect, SwitchFailed>> Function(
      SessionRouting session,
    )
  >
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Future<Result<GeoFilesReconnect, SwitchFailed>> Function(
    SessionRouting session,
  )
  create(Ref ref) {
    return geoFilesReconnect(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Future<Result<GeoFilesReconnect, SwitchFailed>> Function(
      SessionRouting session,
    )
    value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<
        Future<Result<GeoFilesReconnect, SwitchFailed>> Function(
          SessionRouting session,
        )
      >(value),
    );
  }
}

String _$geoFilesReconnectHash() => r'9703fa707cc5cacc9cb5f8f9c8e0bbb24c7f61e7';
