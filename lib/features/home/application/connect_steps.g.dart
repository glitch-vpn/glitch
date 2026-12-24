// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connect_steps.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The subscription update offered for the current failed connection.

@ProviderFor(ServerRecoveryUpdate)
final serverRecoveryUpdateProvider = ServerRecoveryUpdateProvider._();

/// The subscription update offered for the current failed connection.
final class ServerRecoveryUpdateProvider
    extends
        $NotifierProvider<
          ServerRecoveryUpdate,
          ({bool loading, int serverId})?
        > {
  /// The subscription update offered for the current failed connection.
  ServerRecoveryUpdateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverRecoveryUpdateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverRecoveryUpdateHash();

  @$internal
  @override
  ServerRecoveryUpdate create() => ServerRecoveryUpdate();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({bool loading, int serverId})? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({bool loading, int serverId})?>(
        value,
      ),
    );
  }
}

String _$serverRecoveryUpdateHash() =>
    r'89b93dc50a2e404651a4380b2518043e9ec16970';

/// The subscription update offered for the current failed connection.

abstract class _$ServerRecoveryUpdate
    extends $Notifier<({bool loading, int serverId})?> {
  ({bool loading, int serverId})? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ({bool loading, int serverId})?,
              ({bool loading, int serverId})?
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ({bool loading, int serverId})?,
                ({bool loading, int serverId})?
              >,
              ({bool loading, int serverId})?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(connectSteps)
final connectStepsProvider = ConnectStepsProvider._();

final class ConnectStepsProvider
    extends $FunctionalProvider<ConnectSteps, ConnectSteps, ConnectSteps>
    with $Provider<ConnectSteps> {
  ConnectStepsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectStepsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectStepsHash();

  @$internal
  @override
  $ProviderElement<ConnectSteps> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectSteps create(Ref ref) {
    return connectSteps(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectSteps value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectSteps>(value),
    );
  }
}

String _$connectStepsHash() => r'357164acad79618ae644e80118a192b60758055f';

/// Presses of the cause's button in the tray's menu, each a number of its own.
/// The shell takes the step, since most of them open something in the window.

@ProviderFor(ConnectStepRequests)
final connectStepRequestsProvider = ConnectStepRequestsProvider._();

/// Presses of the cause's button in the tray's menu, each a number of its own.
/// The shell takes the step, since most of them open something in the window.
final class ConnectStepRequestsProvider
    extends $NotifierProvider<ConnectStepRequests, int> {
  /// Presses of the cause's button in the tray's menu, each a number of its own.
  /// The shell takes the step, since most of them open something in the window.
  ConnectStepRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectStepRequestsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectStepRequestsHash();

  @$internal
  @override
  ConnectStepRequests create() => ConnectStepRequests();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$connectStepRequestsHash() =>
    r'59844cf98f6169f0c2df2cfdd88ff3c9e8e5c1a0';

/// Presses of the cause's button in the tray's menu, each a number of its own.
/// The shell takes the step, since most of them open something in the window.

abstract class _$ConnectStepRequests extends $Notifier<int> {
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
