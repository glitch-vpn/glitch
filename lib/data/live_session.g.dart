// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The newest status the core reported, null until it has said one. Held as
/// state, not relayed as a stream (`docs/map/data.md`, *A live stream is held
/// as state, never relayed to a screen*).

@ProviderFor(ReportedStatus)
final reportedStatusProvider = ReportedStatusProvider._();

/// The newest status the core reported, null until it has said one. Held as
/// state, not relayed as a stream (`docs/map/data.md`, *A live stream is held
/// as state, never relayed to a screen*).
final class ReportedStatusProvider
    extends $NotifierProvider<ReportedStatus, VpnStatusUpdate?> {
  /// The newest status the core reported, null until it has said one. Held as
  /// state, not relayed as a stream (`docs/map/data.md`, *A live stream is held
  /// as state, never relayed to a screen*).
  ReportedStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportedStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportedStatusHash();

  @$internal
  @override
  ReportedStatus create() => ReportedStatus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VpnStatusUpdate? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VpnStatusUpdate?>(value),
    );
  }
}

String _$reportedStatusHash() => r'a2c9c4baecd6a7a071a3c3d250245132e519d0c7';

/// The newest status the core reported, null until it has said one. Held as
/// state, not relayed as a stream (`docs/map/data.md`, *A live stream is held
/// as state, never relayed to a screen*).

abstract class _$ReportedStatus extends $Notifier<VpnStatusUpdate?> {
  VpnStatusUpdate? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VpnStatusUpdate?, VpnStatusUpdate?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VpnStatusUpdate?, VpnStatusUpdate?>,
              VpnStatusUpdate?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The newest session figures the core reported, null until its first report.

@ProviderFor(ReportedStats)
final reportedStatsProvider = ReportedStatsProvider._();

/// The newest session figures the core reported, null until its first report.
final class ReportedStatsProvider
    extends $NotifierProvider<ReportedStats, VpnStats?> {
  /// The newest session figures the core reported, null until its first report.
  ReportedStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportedStatsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportedStatsHash();

  @$internal
  @override
  ReportedStats create() => ReportedStats();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VpnStats? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VpnStats?>(value),
    );
  }
}

String _$reportedStatsHash() => r'ffd21b58b1316a8bb0f1680ce38070a8355e1aa9';

/// The newest session figures the core reported, null until its first report.

abstract class _$ReportedStats extends $Notifier<VpnStats?> {
  VpnStats? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VpnStats?, VpnStats?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VpnStats?, VpnStats?>,
              VpnStats?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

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

/// A requested start and any moves of the tunnel onto another session. The
/// core has no status for the work before it is asked to start. Whatever
/// begins takes over from what was prepared before it, and a disconnect ends
/// all of it: the work that was taken over finds so through [cancelledSince]
/// and starts nothing.

@ProviderFor(SessionMove)
final sessionMoveProvider = SessionMoveProvider._();

/// A requested start and any moves of the tunnel onto another session. The
/// core has no status for the work before it is asked to start. Whatever
/// begins takes over from what was prepared before it, and a disconnect ends
/// all of it: the work that was taken over finds so through [cancelledSince]
/// and starts nothing.
final class SessionMoveProvider
    extends $NotifierProvider<SessionMove, ({int moves, bool starting})> {
  /// A requested start and any moves of the tunnel onto another session. The
  /// core has no status for the work before it is asked to start. Whatever
  /// begins takes over from what was prepared before it, and a disconnect ends
  /// all of it: the work that was taken over finds so through [cancelledSince]
  /// and starts nothing.
  SessionMoveProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionMoveProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionMoveHash();

  @$internal
  @override
  SessionMove create() => SessionMove();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({int moves, bool starting}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({int moves, bool starting})>(value),
    );
  }
}

String _$sessionMoveHash() => r'dac93f309c4cc225d9b216dcc97860648c355a2d';

/// A requested start and any moves of the tunnel onto another session. The
/// core has no status for the work before it is asked to start. Whatever
/// begins takes over from what was prepared before it, and a disconnect ends
/// all of it: the work that was taken over finds so through [cancelledSince]
/// and starts nothing.

abstract class _$SessionMove extends $Notifier<({int moves, bool starting})> {
  ({int moves, bool starting}) build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<({int moves, bool starting}), ({int moves, bool starting})>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ({int moves, bool starting}),
                ({int moves, bool starting})
              >,
              ({int moves, bool starting}),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(sessionMoving)
final sessionMovingProvider = SessionMovingProvider._();

final class SessionMovingProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  SessionMovingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionMovingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionMovingHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return sessionMoving(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sessionMovingHash() => r'834767b8fe9540f248a19570d58115298f87b1a6';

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

String _$connectionPhaseHash() => r'b47e96aa15a361f7b06779af1eef5e1340d7fa09';
