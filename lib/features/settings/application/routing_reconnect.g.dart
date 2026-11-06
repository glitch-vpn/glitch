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
/// nothing is wired it does nothing.

@ProviderFor(routingReconnect)
final routingReconnectProvider = RoutingReconnectProvider._();

/// Starts the connection again on the current selection, so a routing change
/// takes hold now. Settings never imports the home feature: the shell wires
/// this to the home's own reconnect (`lib/app/app_container.dart`), and where
/// nothing is wired it does nothing.

final class RoutingReconnectProvider
    extends
        $FunctionalProvider<
          Future<void> Function(),
          Future<void> Function(),
          Future<void> Function()
        >
    with $Provider<Future<void> Function()> {
  /// Starts the connection again on the current selection, so a routing change
  /// takes hold now. Settings never imports the home feature: the shell wires
  /// this to the home's own reconnect (`lib/app/app_container.dart`), and where
  /// nothing is wired it does nothing.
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
  $ProviderElement<Future<void> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function() create(Ref ref) {
    return routingReconnect(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$routingReconnectHash() => r'6da96a6951320b58d965fc17ed82869276e93d3f';
