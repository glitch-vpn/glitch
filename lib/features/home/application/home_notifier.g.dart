// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(vpnStatus)
final vpnStatusProvider = VpnStatusProvider._();

final class VpnStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<VpnStatusUpdate>,
          VpnStatusUpdate,
          Stream<VpnStatusUpdate>
        >
    with $FutureModifier<VpnStatusUpdate>, $StreamProvider<VpnStatusUpdate> {
  VpnStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vpnStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vpnStatusHash();

  @$internal
  @override
  $StreamProviderElement<VpnStatusUpdate> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<VpnStatusUpdate> create(Ref ref) {
    return vpnStatus(ref);
  }
}

String _$vpnStatusHash() => r'b6c4d24cca6fb92709b9014682a8dbcbc22ef01e';

@ProviderFor(vpnStats)
final vpnStatsProvider = VpnStatsProvider._();

final class VpnStatsProvider
    extends
        $FunctionalProvider<AsyncValue<VpnStats>, VpnStats, Stream<VpnStats>>
    with $FutureModifier<VpnStats>, $StreamProvider<VpnStats> {
  VpnStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vpnStatsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vpnStatsHash();

  @$internal
  @override
  $StreamProviderElement<VpnStats> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<VpnStats> create(Ref ref) {
    return vpnStats(ref);
  }
}

String _$vpnStatsHash() => r'3b91f09de04c6fea7be67f2b8e0e89c27294d4d2';

/// The core pushes the live pool as an event — on every balancer re-pick, and
/// again when `initialize()` re-registers the status port — and reports nothing
/// once a session ends, so the status stream is what clears the last report.

@ProviderFor(ReportedSelectionController)
final reportedSelectionControllerProvider =
    ReportedSelectionControllerProvider._();

/// The core pushes the live pool as an event — on every balancer re-pick, and
/// again when `initialize()` re-registers the status port — and reports nothing
/// once a session ends, so the status stream is what clears the last report.
final class ReportedSelectionControllerProvider
    extends
        $NotifierProvider<ReportedSelectionController, VpnServerSelection?> {
  /// The core pushes the live pool as an event — on every balancer re-pick, and
  /// again when `initialize()` re-registers the status port — and reports nothing
  /// once a session ends, so the status stream is what clears the last report.
  ReportedSelectionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportedSelectionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportedSelectionControllerHash();

  @$internal
  @override
  ReportedSelectionController create() => ReportedSelectionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VpnServerSelection? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VpnServerSelection?>(value),
    );
  }
}

String _$reportedSelectionControllerHash() =>
    r'daea2344a6085501aff7ecf0747baf771cab5265';

/// The core pushes the live pool as an event — on every balancer re-pick, and
/// again when `initialize()` re-registers the status port — and reports nothing
/// once a session ends, so the status stream is what clears the last report.

abstract class _$ReportedSelectionController
    extends $Notifier<VpnServerSelection?> {
  VpnServerSelection? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VpnServerSelection?, VpnServerSelection?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VpnServerSelection?, VpnServerSelection?>,
              VpnServerSelection?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Which node the tunnel is on, which is not always the one it was started
/// from: a balancer moves its pick during a session, and a reconnect onto a new
/// selection lands before the app is told.

@ProviderFor(liveConnection)
final liveConnectionProvider = LiveConnectionProvider._();

/// Which node the tunnel is on, which is not always the one it was started
/// from: a balancer moves its pick during a session, and a reconnect onto a new
/// selection lands before the app is told.

final class LiveConnectionProvider
    extends
        $FunctionalProvider<LiveConnection?, LiveConnection?, LiveConnection?>
    with $Provider<LiveConnection?> {
  /// Which node the tunnel is on, which is not always the one it was started
  /// from: a balancer moves its pick during a session, and a reconnect onto a new
  /// selection lands before the app is told.
  LiveConnectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveConnectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveConnectionHash();

  @$internal
  @override
  $ProviderElement<LiveConnection?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LiveConnection? create(Ref ref) {
    return liveConnection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveConnection? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveConnection?>(value),
    );
  }
}

String _$liveConnectionHash() => r'3b5a904c84b6b78f0b8ef76e9ce1882375e6adb3';

/// The ids the connect handed the core, which the core's own position is read
/// against. They survive the process, so a relaunch over a live tunnel has them
/// once the store answers.

@ProviderFor(HandedOverServers)
final handedOverServersProvider = HandedOverServersProvider._();

/// The ids the connect handed the core, which the core's own position is read
/// against. They survive the process, so a relaunch over a live tunnel has them
/// once the store answers.
final class HandedOverServersProvider
    extends $NotifierProvider<HandedOverServers, List<int>?> {
  /// The ids the connect handed the core, which the core's own position is read
  /// against. They survive the process, so a relaunch over a live tunnel has them
  /// once the store answers.
  HandedOverServersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'handedOverServersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$handedOverServersHash();

  @$internal
  @override
  HandedOverServers create() => HandedOverServers();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<int>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<int>?>(value),
    );
  }
}

String _$handedOverServersHash() => r'1bd2541d3c0295e8fda578e705bb7e5b05451235';

/// The ids the connect handed the core, which the core's own position is read
/// against. They survive the process, so a relaunch over a live tunnel has them
/// once the store answers.

abstract class _$HandedOverServers extends $Notifier<List<int>?> {
  List<int>? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<int>?, List<int>?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<int>?, List<int>?>,
              List<int>?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Last used first and never used last; a tie keeps the store's own order.
///
/// Not `whenData`: a stream that fails before its first value is loading with
/// the error attached, and `whenData` hands that on as plain loading.

@ProviderFor(providersByLastUse)
final providersByLastUseProvider = ProvidersByLastUseProvider._();

/// Last used first and never used last; a tie keeps the store's own order.
///
/// Not `whenData`: a stream that fails before its first value is loading with
/// the error attached, and `whenData` hands that on as plain loading.

final class ProvidersByLastUseProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProviderWithServers>>,
          AsyncValue<List<ProviderWithServers>>,
          AsyncValue<List<ProviderWithServers>>
        >
    with $Provider<AsyncValue<List<ProviderWithServers>>> {
  /// Last used first and never used last; a tie keeps the store's own order.
  ///
  /// Not `whenData`: a stream that fails before its first value is loading with
  /// the error attached, and `whenData` hands that on as plain loading.
  ProvidersByLastUseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'providersByLastUseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$providersByLastUseHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ProviderWithServers>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ProviderWithServers>> create(Ref ref) {
    return providersByLastUse(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ProviderWithServers>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<ProviderWithServers>>>(value),
    );
  }
}

String _$providersByLastUseHash() =>
    r'a2bda9e1239e1a9bae099ef719b163e8d3914cc3';

/// The core reports the exit addresses only while a session is up and goes
/// silent when one ends, so the status stream is what clears the last report.

@ProviderFor(ExternalAddressesController)
final externalAddressesControllerProvider =
    ExternalAddressesControllerProvider._();

/// The core reports the exit addresses only while a session is up and goes
/// silent when one ends, so the status stream is what clears the last report.
final class ExternalAddressesControllerProvider
    extends $NotifierProvider<ExternalAddressesController, ExternalAddresses> {
  /// The core reports the exit addresses only while a session is up and goes
  /// silent when one ends, so the status stream is what clears the last report.
  ExternalAddressesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'externalAddressesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$externalAddressesControllerHash();

  @$internal
  @override
  ExternalAddressesController create() => ExternalAddressesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExternalAddresses value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExternalAddresses>(value),
    );
  }
}

String _$externalAddressesControllerHash() =>
    r'c7ae0bcf34f5767b38c5550afdfca2001b21f181';

/// The core reports the exit addresses only while a session is up and goes
/// silent when one ends, so the status stream is what clears the last report.

abstract class _$ExternalAddressesController
    extends $Notifier<ExternalAddresses> {
  ExternalAddresses build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ExternalAddresses, ExternalAddresses>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ExternalAddresses, ExternalAddresses>,
              ExternalAddresses,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(connectionPhase)
final connectionPhaseProvider = ConnectionPhaseProvider._();

final class ConnectionPhaseProvider
    extends
        $FunctionalProvider<ConnectionPhase, ConnectionPhase, ConnectionPhase>
    with $Provider<ConnectionPhase> {
  ConnectionPhaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionPhaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionPhaseHash();

  @$internal
  @override
  $ProviderElement<ConnectionPhase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectionPhase create(Ref ref) {
    return connectionPhase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionPhase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionPhase>(value),
    );
  }
}

String _$connectionPhaseHash() => r'712b3e440bd8e9376a5017a8487b2248040e36c1';

/// A geo-preparation failure rides its own signal, not the connect result: the
/// connect reporter speaks on failure alone, and a session without its geo files
/// still connects. The warning reads the same whatever the cause, so the shell
/// toasts on each increment and the count carries no more than the fact.

@ProviderFor(GeoPrepWarning)
final geoPrepWarningProvider = GeoPrepWarningProvider._();

/// A geo-preparation failure rides its own signal, not the connect result: the
/// connect reporter speaks on failure alone, and a session without its geo files
/// still connects. The warning reads the same whatever the cause, so the shell
/// toasts on each increment and the count carries no more than the fact.
final class GeoPrepWarningProvider
    extends $NotifierProvider<GeoPrepWarning, int> {
  /// A geo-preparation failure rides its own signal, not the connect result: the
  /// connect reporter speaks on failure alone, and a session without its geo files
  /// still connects. The warning reads the same whatever the cause, so the shell
  /// toasts on each increment and the count carries no more than the fact.
  GeoPrepWarningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoPrepWarningProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoPrepWarningHash();

  @$internal
  @override
  GeoPrepWarning create() => GeoPrepWarning();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$geoPrepWarningHash() => r'ba60801940805049ed4ddc66da79ad614a1cefd5';

/// A geo-preparation failure rides its own signal, not the connect result: the
/// connect reporter speaks on failure alone, and a session without its geo files
/// still connects. The warning reads the same whatever the cause, so the shell
/// toasts on each increment and the count carries no more than the fact.

abstract class _$GeoPrepWarning extends $Notifier<int> {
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

/// A subscription's first fetch runs after the add sheet has closed, so a
/// failure has nowhere to report but the shell. The provider group already
/// carries the error state and a refresh control; this only tells the user the
/// automatic try did not land.

@ProviderFor(SubscriptionRefreshWarning)
final subscriptionRefreshWarningProvider =
    SubscriptionRefreshWarningProvider._();

/// A subscription's first fetch runs after the add sheet has closed, so a
/// failure has nowhere to report but the shell. The provider group already
/// carries the error state and a refresh control; this only tells the user the
/// automatic try did not land.
final class SubscriptionRefreshWarningProvider
    extends $NotifierProvider<SubscriptionRefreshWarning, int> {
  /// A subscription's first fetch runs after the add sheet has closed, so a
  /// failure has nowhere to report but the shell. The provider group already
  /// carries the error state and a refresh control; this only tells the user the
  /// automatic try did not land.
  SubscriptionRefreshWarningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionRefreshWarningProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionRefreshWarningHash();

  @$internal
  @override
  SubscriptionRefreshWarning create() => SubscriptionRefreshWarning();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$subscriptionRefreshWarningHash() =>
    r'90721288d25ec52fb070e3ceae44fb0dcbffbf05';

/// A subscription's first fetch runs after the add sheet has closed, so a
/// failure has nowhere to report but the shell. The provider group already
/// carries the error state and a refresh control; this only tells the user the
/// automatic try did not land.

abstract class _$SubscriptionRefreshWarning extends $Notifier<int> {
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

/// The connect button lives in the shell, so every destination acts through
/// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
/// through a connect.

@ProviderFor(HomeController)
final homeControllerProvider = HomeControllerProvider._();

/// The connect button lives in the shell, so every destination acts through
/// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
/// through a connect.
final class HomeControllerProvider
    extends $NotifierProvider<HomeController, HomeState> {
  /// The connect button lives in the shell, so every destination acts through
  /// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
  /// through a connect.
  HomeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeControllerHash();

  @$internal
  @override
  HomeController create() => HomeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeState>(value),
    );
  }
}

String _$homeControllerHash() => r'ba12f1fb325a7b741e6cd9a01b6ac1546be86986';

/// The connect button lives in the shell, so every destination acts through
/// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
/// through a connect.

abstract class _$HomeController extends $Notifier<HomeState> {
  HomeState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HomeState, HomeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HomeState, HomeState>,
              HomeState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
