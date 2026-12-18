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

/// The proxy handed to the core, including on reattach. Read
/// [connectionPhaseProvider] alongside it when the listener must be up.

@ProviderFor(RunningProxy)
final runningProxyProvider = RunningProxyProvider._();

/// The proxy handed to the core, including on reattach. Read
/// [connectionPhaseProvider] alongside it when the listener must be up.
final class RunningProxyProvider
    extends $NotifierProvider<RunningProxy, SessionProxy?> {
  /// The proxy handed to the core, including on reattach. Read
  /// [connectionPhaseProvider] alongside it when the listener must be up.
  RunningProxyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'runningProxyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$runningProxyHash();

  @$internal
  @override
  RunningProxy create() => RunningProxy();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionProxy? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionProxy?>(value),
    );
  }
}

String _$runningProxyHash() => r'd3ca2feb4c24e9a662ff2856b1f661a19bbf8c16';

/// The proxy handed to the core, including on reattach. Read
/// [connectionPhaseProvider] alongside it when the listener must be up.

abstract class _$RunningProxy extends $Notifier<SessionProxy?> {
  SessionProxy? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SessionProxy?, SessionProxy?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SessionProxy?, SessionProxy?>,
              SessionProxy?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The kind [ActiveConnection] learned from the plugin, or from a start in
/// this process. Listeners of the handover hear a kind that changed with it.

@ProviderFor(HeldSessionKind)
final heldSessionKindProvider = HeldSessionKindProvider._();

/// The kind [ActiveConnection] learned from the plugin, or from a start in
/// this process. Listeners of the handover hear a kind that changed with it.
final class HeldSessionKindProvider
    extends $NotifierProvider<HeldSessionKind, HeldSession> {
  /// The kind [ActiveConnection] learned from the plugin, or from a start in
  /// this process. Listeners of the handover hear a kind that changed with it.
  HeldSessionKindProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'heldSessionKindProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$heldSessionKindHash();

  @$internal
  @override
  HeldSessionKind create() => HeldSessionKind();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HeldSession value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HeldSession>(value),
    );
  }
}

String _$heldSessionKindHash() => r'02a23a2126a1c181aea25174baf6a43693c4bf5b';

/// The kind [ActiveConnection] learned from the plugin, or from a start in
/// this process. Listeners of the handover hear a kind that changed with it.

abstract class _$HeldSessionKind extends $Notifier<HeldSession> {
  HeldSession build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HeldSession, HeldSession>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HeldSession, HeldSession>,
              HeldSession,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(connectedTunnel)
final connectedTunnelProvider = ConnectedTunnelProvider._();

final class ConnectedTunnelProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  ConnectedTunnelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectedTunnelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectedTunnelHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return connectedTunnel(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$connectedTunnelHash() => r'4195a2d2f78c916963ec84c62e0384e817d34ac4';

/// The mode of the session that is up, or null while Android has not said and
/// no proxy is on record. A change of mode compares this with the one chosen.

@ProviderFor(runningSessionMode)
final runningSessionModeProvider = RunningSessionModeProvider._();

/// The mode of the session that is up, or null while Android has not said and
/// no proxy is on record. A change of mode compares this with the one chosen.

final class RunningSessionModeProvider
    extends
        $FunctionalProvider<ConnectionMode?, ConnectionMode?, ConnectionMode?>
    with $Provider<ConnectionMode?> {
  /// The mode of the session that is up, or null while Android has not said and
  /// no proxy is on record. A change of mode compares this with the one chosen.
  RunningSessionModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'runningSessionModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$runningSessionModeHash();

  @$internal
  @override
  $ProviderElement<ConnectionMode?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectionMode? create(Ref ref) {
    return runningSessionMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionMode? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionMode?>(value),
    );
  }
}

String _$runningSessionModeHash() =>
    r'bdc3b0598d41482accb7abc371d07cc8b0f2301c';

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

/// The start under way, from the press or the pick to the core's answer. The
/// core has no status for the work before it is asked to start. Whatever
/// begins takes over from what was prepared before it, and a disconnect ends
/// all of it: the work that was taken over finds so through [cancelledSince]
/// and starts nothing.

@ProviderFor(SessionStart)
final sessionStartProvider = SessionStartProvider._();

/// The start under way, from the press or the pick to the core's answer. The
/// core has no status for the work before it is asked to start. Whatever
/// begins takes over from what was prepared before it, and a disconnect ends
/// all of it: the work that was taken over finds so through [cancelledSince]
/// and starts nothing.
final class SessionStartProvider
    extends $NotifierProvider<SessionStart, PendingStart> {
  /// The start under way, from the press or the pick to the core's answer. The
  /// core has no status for the work before it is asked to start. Whatever
  /// begins takes over from what was prepared before it, and a disconnect ends
  /// all of it: the work that was taken over finds so through [cancelledSince]
  /// and starts nothing.
  SessionStartProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionStartProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionStartHash();

  @$internal
  @override
  SessionStart create() => SessionStart();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PendingStart value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PendingStart>(value),
    );
  }
}

String _$sessionStartHash() => r'7a1f435a4f2c3025a5f3378a2cea4fd4e80abf5d';

/// The start under way, from the press or the pick to the core's answer. The
/// core has no status for the work before it is asked to start. Whatever
/// begins takes over from what was prepared before it, and a disconnect ends
/// all of it: the work that was taken over finds so through [cancelledSince]
/// and starts nothing.

abstract class _$SessionStart extends $Notifier<PendingStart> {
  PendingStart build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PendingStart, PendingStart>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PendingStart, PendingStart>,
              PendingStart,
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

String _$connectionPhaseHash() => r'1e631708ff4a75b0e079e5d1884ae4feab109bc1';
