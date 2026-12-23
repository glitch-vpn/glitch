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

String _$reportedStatsHash() => r'5bca46f624f111f393782f4fd0a09fb90632fb3a';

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
/// once a session ends. A standing swap may report its new pool on either
/// side of the success event.

@ProviderFor(ReportedSelectionController)
final reportedSelectionControllerProvider =
    ReportedSelectionControllerProvider._();

/// The core pushes the live pool as an event — on every balancer re-pick, and
/// again when `initialize()` re-registers the status port — and reports nothing
/// once a session ends. A standing swap may report its new pool on either
/// side of the success event.
final class ReportedSelectionControllerProvider
    extends
        $NotifierProvider<ReportedSelectionController, VpnServerSelection?> {
  /// The core pushes the live pool as an event — on every balancer re-pick, and
  /// again when `initialize()` re-registers the status port — and reports nothing
  /// once a session ends. A standing swap may report its new pool on either
  /// side of the success event.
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
    r'347bfd75ceb1be0696cc1a63e6a08b379a8640bb';

/// The core pushes the live pool as an event — on every balancer re-pick, and
/// again when `initialize()` re-registers the status port — and reports nothing
/// once a session ends. A standing swap may report its new pool on either
/// side of the success event.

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

String _$liveConnectionHash() => r'40cb19471a5c537b209353406618e2f051b9dd15';

/// A server change names its requested selection until it settles.

@ProviderFor(displayedLiveConnection)
final displayedLiveConnectionProvider = DisplayedLiveConnectionProvider._();

/// A server change names its requested selection until it settles.

final class DisplayedLiveConnectionProvider
    extends
        $FunctionalProvider<LiveConnection?, LiveConnection?, LiveConnection?>
    with $Provider<LiveConnection?> {
  /// A server change names its requested selection until it settles.
  DisplayedLiveConnectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'displayedLiveConnectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$displayedLiveConnectionHash();

  @$internal
  @override
  $ProviderElement<LiveConnection?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LiveConnection? create(Ref ref) {
    return displayedLiveConnection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveConnection? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveConnection?>(value),
    );
  }
}

String _$displayedLiveConnectionHash() =>
    r'e54398c6e3d6d3abfb246b405b8ddbb5f2a36490';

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
/// [connectionPhaseProvider] alongside it when the listener must be up. A System
/// proxy Windows no longer points at is a plain one here, so that nothing calls
/// it the system's; [ActiveConnection.proxy] keeps the mode it was started in.

@ProviderFor(RunningProxy)
final runningProxyProvider = RunningProxyProvider._();

/// The proxy handed to the core, including on reattach. Read
/// [connectionPhaseProvider] alongside it when the listener must be up. A System
/// proxy Windows no longer points at is a plain one here, so that nothing calls
/// it the system's; [ActiveConnection.proxy] keeps the mode it was started in.
final class RunningProxyProvider
    extends $NotifierProvider<RunningProxy, SessionProxy?> {
  /// The proxy handed to the core, including on reattach. Read
  /// [connectionPhaseProvider] alongside it when the listener must be up. A System
  /// proxy Windows no longer points at is a plain one here, so that nothing calls
  /// it the system's; [ActiveConnection.proxy] keeps the mode it was started in.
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

String _$runningProxyHash() => r'179bc302d4c3e447a2fc5bec14e04ed3a010c1e5';

/// The proxy handed to the core, including on reattach. Read
/// [connectionPhaseProvider] alongside it when the listener must be up. A System
/// proxy Windows no longer points at is a plain one here, so that nothing calls
/// it the system's; [ActiveConnection.proxy] keeps the mode it was started in.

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

String _$connectedTunnelHash() => r'659402c14afec38122e4fa34fe859e73bf25745b';

/// The mode of the session that is up, or null while Android has not said and
/// no proxy is on record, and while a start has yet to hand its session over.
/// A change of mode compares this with the one chosen.

@ProviderFor(runningSessionMode)
final runningSessionModeProvider = RunningSessionModeProvider._();

/// The mode of the session that is up, or null while Android has not said and
/// no proxy is on record, and while a start has yet to hand its session over.
/// A change of mode compares this with the one chosen.

final class RunningSessionModeProvider
    extends
        $FunctionalProvider<ConnectionMode?, ConnectionMode?, ConnectionMode?>
    with $Provider<ConnectionMode?> {
  /// The mode of the session that is up, or null while Android has not said and
  /// no proxy is on record, and while a start has yet to hand its session over.
  /// A change of mode compares this with the one chosen.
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
    r'56ee131d45ca21542aa3ebc5f91164f364e84d7b';

/// The mode the words for the session take: the session's own until it has
/// stopped. With none up, or while its kind is not known, the chosen mode.

@ProviderFor(statusMode)
final statusModeProvider = StatusModeProvider._();

/// The mode the words for the session take: the session's own until it has
/// stopped. With none up, or while its kind is not known, the chosen mode.

final class StatusModeProvider
    extends $FunctionalProvider<ConnectionMode, ConnectionMode, ConnectionMode>
    with $Provider<ConnectionMode> {
  /// The mode the words for the session take: the session's own until it has
  /// stopped. With none up, or while its kind is not known, the chosen mode.
  StatusModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statusModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statusModeHash();

  @$internal
  @override
  $ProviderElement<ConnectionMode> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectionMode create(Ref ref) {
    return statusMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionMode>(value),
    );
  }
}

String _$statusModeHash() => r'996b2eec738761b645ab5797c8e501725939383a';

/// Whether the words for the session say proxy.

@ProviderFor(sessionReadsAsProxy)
final sessionReadsAsProxyProvider = SessionReadsAsProxyProvider._();

/// Whether the words for the session say proxy.

final class SessionReadsAsProxyProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the words for the session say proxy.
  SessionReadsAsProxyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionReadsAsProxyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionReadsAsProxyHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return sessionReadsAsProxy(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sessionReadsAsProxyHash() =>
    r'07d9be354147b9732ee70f39da3ba04a8cc17531';

/// Exit addresses belong to one session, including under a standing tunnel.

@ProviderFor(ExternalAddressesController)
final externalAddressesControllerProvider =
    ExternalAddressesControllerProvider._();

/// Exit addresses belong to one session, including under a standing tunnel.
final class ExternalAddressesControllerProvider
    extends $NotifierProvider<ExternalAddressesController, ExternalAddresses> {
  /// Exit addresses belong to one session, including under a standing tunnel.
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
    r'61e77d6f363616dbeb4d6a633097794d3c134eea';

/// Exit addresses belong to one session, including under a standing tunnel.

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

String _$sessionStartHash() => r'904fcb7b9465ba223f66bc1d32483e10fce18de9';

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

String _$connectionPhaseHash() => r'95b88b14cb0986e72528cf25980dee2780619f6a';

/// Whether the reported tunnel is up. A new status object with the same state
/// does not rebuild what watches this.

@ProviderFor(reportedConnected)
final reportedConnectedProvider = ReportedConnectedProvider._();

/// Whether the reported tunnel is up. A new status object with the same state
/// does not rebuild what watches this.

final class ReportedConnectedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the reported tunnel is up. A new status object with the same state
  /// does not rebuild what watches this.
  ReportedConnectedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportedConnectedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportedConnectedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return reportedConnected(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$reportedConnectedHash() => r'91f7bdfab3ed1a5a86b153c73bef459b7928b398';

/// Whether the error that stands now is a session that lost its tunnel.

@ProviderFor(TunnelLost)
final tunnelLostProvider = TunnelLostProvider._();

/// Whether the error that stands now is a session that lost its tunnel.
final class TunnelLostProvider extends $NotifierProvider<TunnelLost, bool> {
  /// Whether the error that stands now is a session that lost its tunnel.
  TunnelLostProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tunnelLostProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tunnelLostHash();

  @$internal
  @override
  TunnelLost create() => TunnelLost();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$tunnelLostHash() => r'cd880c52b6dd367aae3eac4c032d2e08e39dcc27';

/// Whether the error that stands now is a session that lost its tunnel.

abstract class _$TunnelLost extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether Home says «Switching» and the visor holds the loader. A change
/// under a standing tunnel waits [switchQuiet] first, and once shown the word
/// stays for [switchQuiet] after a successful change. A fallback says it as
/// soon as the tunnel goes down.

@ProviderFor(SwitchChrome)
final switchChromeProvider = SwitchChromeProvider._();

/// Whether Home says «Switching» and the visor holds the loader. A change
/// under a standing tunnel waits [switchQuiet] first, and once shown the word
/// stays for [switchQuiet] after a successful change. A fallback says it as
/// soon as the tunnel goes down.
final class SwitchChromeProvider extends $NotifierProvider<SwitchChrome, bool> {
  /// Whether Home says «Switching» and the visor holds the loader. A change
  /// under a standing tunnel waits [switchQuiet] first, and once shown the word
  /// stays for [switchQuiet] after a successful change. A fallback says it as
  /// soon as the tunnel goes down.
  SwitchChromeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'switchChromeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$switchChromeHash();

  @$internal
  @override
  SwitchChrome create() => SwitchChrome();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$switchChromeHash() => r'f49960f8dc812000ab80889e257116f5cdabcd6c';

/// Whether Home says «Switching» and the visor holds the loader. A change
/// under a standing tunnel waits [switchQuiet] first, and once shown the word
/// stays for [switchQuiet] after a successful change. A fallback says it as
/// soon as the tunnel goes down.

abstract class _$SwitchChrome extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The phase Home's status line reads. A quiet change still reads Connected;
/// a cancel of a start that has not finished reads Not connected.

@ProviderFor(statusPhase)
final statusPhaseProvider = StatusPhaseProvider._();

/// The phase Home's status line reads. A quiet change still reads Connected;
/// a cancel of a start that has not finished reads Not connected.

final class StatusPhaseProvider
    extends
        $FunctionalProvider<ConnectionPhase, ConnectionPhase, ConnectionPhase>
    with $Provider<ConnectionPhase> {
  /// The phase Home's status line reads. A quiet change still reads Connected;
  /// a cancel of a start that has not finished reads Not connected.
  StatusPhaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statusPhaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statusPhaseHash();

  @$internal
  @override
  $ProviderElement<ConnectionPhase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectionPhase create(Ref ref) {
    return statusPhase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionPhase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionPhase>(value),
    );
  }
}

String _$statusPhaseHash() => r'65791105b6af7953c1da23a172a268832e0b2678';

/// The phase Connect's look draws. A fallback's tunnel is down, so the look
/// is Connecting while the status line still says Switching.

@ProviderFor(connectControlPhase)
final connectControlPhaseProvider = ConnectControlPhaseProvider._();

/// The phase Connect's look draws. A fallback's tunnel is down, so the look
/// is Connecting while the status line still says Switching.

final class ConnectControlPhaseProvider
    extends
        $FunctionalProvider<ConnectionPhase, ConnectionPhase, ConnectionPhase>
    with $Provider<ConnectionPhase> {
  /// The phase Connect's look draws. A fallback's tunnel is down, so the look
  /// is Connecting while the status line still says Switching.
  ConnectControlPhaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectControlPhaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectControlPhaseHash();

  @$internal
  @override
  $ProviderElement<ConnectionPhase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectionPhase create(Ref ref) {
    return connectControlPhase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionPhase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionPhase>(value),
    );
  }
}

String _$connectControlPhaseHash() =>
    r'0ace6fd51020a2d8be26f4c0027ee41f9b411bbf';

/// The pool and node still carried while a session change is under way.

@ProviderFor(carriedConnection)
final carriedConnectionProvider = CarriedConnectionProvider._();

/// The pool and node still carried while a session change is under way.

final class CarriedConnectionProvider
    extends
        $FunctionalProvider<
          ({LiveConnection live, List<int>? servers}),
          ({LiveConnection live, List<int>? servers}),
          ({LiveConnection live, List<int>? servers})
        >
    with $Provider<({LiveConnection live, List<int>? servers})> {
  /// The pool and node still carried while a session change is under way.
  CarriedConnectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'carriedConnectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$carriedConnectionHash();

  @$internal
  @override
  $ProviderElement<({LiveConnection live, List<int>? servers})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({LiveConnection live, List<int>? servers}) create(Ref ref) {
    return carriedConnection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    ({LiveConnection live, List<int>? servers}) value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<({LiveConnection live, List<int>? servers})>(
            value,
          ),
    );
  }
}

String _$carriedConnectionHash() => r'aea98ec22c0c6591a27e22432a97c93faac38227';

/// The server the session was on when a change began. Later reports name the
/// server being asked for; this one stays, so the old row keeps Connected.

@ProviderFor(CarriedServer)
final carriedServerProvider = CarriedServerProvider._();

/// The server the session was on when a change began. Later reports name the
/// server being asked for; this one stays, so the old row keeps Connected.
final class CarriedServerProvider
    extends $NotifierProvider<CarriedServer, int?> {
  /// The server the session was on when a change began. Later reports name the
  /// server being asked for; this one stays, so the old row keeps Connected.
  CarriedServerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'carriedServerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$carriedServerHash();

  @$internal
  @override
  CarriedServer create() => CarriedServer();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$carriedServerHash() => r'0e5e8aa1b43976ca9ea60076c53d197bd4fec688';

/// The server the session was on when a change began. Later reports name the
/// server being asked for; this one stays, so the old row keeps Connected.

abstract class _$CarriedServer extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// What the session a stop is ending runs on, held until the stop is done: the
/// selection can move on meanwhile, and the core's report goes before it.

@ProviderFor(EndingConnection)
final endingConnectionProvider = EndingConnectionProvider._();

/// What the session a stop is ending runs on, held until the stop is done: the
/// selection can move on meanwhile, and the core's report goes before it.
final class EndingConnectionProvider
    extends $NotifierProvider<EndingConnection, LiveConnection?> {
  /// What the session a stop is ending runs on, held until the stop is done: the
  /// selection can move on meanwhile, and the core's report goes before it.
  EndingConnectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'endingConnectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$endingConnectionHash();

  @$internal
  @override
  EndingConnection create() => EndingConnection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveConnection? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveConnection?>(value),
    );
  }
}

String _$endingConnectionHash() => r'd7303ecf038cf642e4a709840d6bf1bf64843d44';

/// What the session a stop is ending runs on, held until the stop is done: the
/// selection can move on meanwhile, and the core's report goes before it.

abstract class _$EndingConnection extends $Notifier<LiveConnection?> {
  LiveConnection? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LiveConnection?, LiveConnection?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LiveConnection?, LiveConnection?>,
              LiveConnection?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
