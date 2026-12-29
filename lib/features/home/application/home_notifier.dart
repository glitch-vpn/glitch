// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show PingResult, VpnEngine, VpnSessionMark;
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, visibleForTesting;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/l10n/notification_texts.dart';
import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/ping_runs.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/geo/geo_defaults.dart' show builtInGeoFileAt;
import '../../../data/geo/geo_file_waits.dart';
import '../../../core/time/clock.dart';
import '../../../data/geo/geo_pipeline.dart' show GeoAssets;
import '../../../data/net/fetch_leave.dart';
import '../../../data/net/first_fetch.dart';
import '../../../data/net/no_servers.dart';
import '../../../data/net/response_policy.dart';
import '../../../data/net/subscription_refresher.dart' show RefreshOutcome;
import '../../../data/net/update_route.dart' show ServerSearch;
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/sources/harmless_settings.dart';
import '../../../data/sources/parse_failure.dart';
import '../../../data/sources/routing_link_import.dart';
import '../../../data/sources/share_link_server.dart'
    show carriesPastKillSwitch;
import '../../../data/vpn/autostart_permissions.dart';
import '../../../data/vpn/engine_support.dart' show engineFor, pinRefusing;
import '../../../data/vpn/link_verdicts.dart';
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/routing_rules_service.dart';
import '../../../data/vpn/service_resume.dart';
import '../../../data/vpn/session_geo.dart';
import '../../../data/vpn/session_routing.dart';
import '../../../data/vpn/vpn_consent_question.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../data/vpn/windows_service_presence.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/connect_cause.dart';
import '../../../data/live_session.dart';
import '../../../data/server_choice.dart' show usageOf;
import '../../../data/server_display_name.dart';
import '../../settings/application/routing_reconnect.dart'
    show GeoFilesReconnect;
import 'let_through_offer.dart';
import 'link_lost.dart';

part 'home_notifier.g.dart';
part 'silent_pool.dart';

/// True from launch until the core has said what it is doing: `initialize()`
/// replays a live session's status once it has registered the status port, and
/// says nothing when there is no tunnel, so the end of that call is the signal,
/// not the first event. Until then [connectionPhase] answers `disconnected`
/// only because nothing has answered yet.
@riverpod
bool coreCollecting(Ref ref) =>
    ref.watch(vpnInitializationProvider).isLoading &&
    ref.watch(reportedStatusProvider) == null &&
    ref.watch(connectionPhaseProvider) != ConnectionPhase.connecting;

/// The core has not spoken, or the saved servers are not read yet.
@riverpod
bool homeCollecting(Ref ref) {
  final groups = ref.watch(serverGroupsProvider());
  return ref.watch(coreCollectingProvider) ||
      (!groups.hasValue && !groups.hasError);
}

/// A warning about a session's geo rules rides its own signal, not the connect
/// result: the connect reporter speaks on failure alone, and a session without
/// its geo files still connects. The count tells one raise from the next with
/// the same words.
@Riverpod(keepAlive: true)
class SessionGeoWarning extends _$SessionGeoWarning {
  @override
  ({GeoWarning warning, int count})? build() => null;

  void raise(GeoWarning warning) =>
      state = (warning: warning, count: (state?.count ?? 0) + 1);

  /// The session that runs now lacks nothing.
  void withdraw() => state = null;
}

/// How the add stepper waits between a transient first fetch and its retry.
/// A provider of its own so a test need not sit out the seconds.
@Riverpod(keepAlive: true)
Future<void> Function(Duration) firstFetchWait(Ref ref) =>
    (delay) => Future<void>.delayed(delay);

/// [rejected] is what could not be parsed and [unstored] what parsed and the
/// store then refused — the first is the user's paste, the second is not, and
/// only one of them is worth re-reading.
class AddConfigOutcome {
  const AddConfigOutcome({
    required this.added,
    required this.duplicates,
    required this.rejected,
    required this.unstored,
  });

  final int added;
  final int duplicates;
  final List<ParseFailure> rejected;
  final List<UnstoredServer> unstored;

  bool get isEmpty =>
      added == 0 && duplicates == 0 && rejected.isEmpty && unstored.isEmpty;
}

/// What a subscription holds once the fetch that added it brought servers, read
/// off the stored row: the group's name, how many servers arrived, and the facts the
/// provider reported. A fact the provider did not report is null.
class AddedSubscription {
  const AddedSubscription({
    required this.providerId,
    required this.name,
    required this.serverCount,
    this.refused = const [],
    this.trafficTotal,
    this.trafficUsed = 0,
    this.state = SubscriptionState.ok,
    this.refillAt,
    this.expiresAt,
  });

  factory AddedSubscription.fromSubscription(
    SubscriptionWithProvider subscription, {
    required int serverCount,
    required List<ParseFailure> refused,
  }) => AddedSubscription(
    providerId: subscription.providerId,
    name: subscription.providerName,
    serverCount: serverCount,
    refused: refused,
    trafficTotal: subscription.hideTraffic ? null : subscription.trafficTotal,
    trafficUsed: usageOf(subscription).used,
    state: subscription.state,
    refillAt: subscription.refillAt,
    expiresAt: subscription.expiresAt,
  );

  final int providerId;
  final String name;
  final int serverCount;

  /// The entries of the answer that did not read.
  final List<ParseFailure> refused;

  /// Null when the provider reported no limit, or asked for its traffic to be
  /// hidden.
  final int? trafficTotal;
  final int trafficUsed;
  final SubscriptionState state;
  final DateTime? refillAt;
  final DateTime? expiresAt;
}

/// How a new subscription's first fetch ended.
sealed class FirstFetch {
  const FirstFetch();
}

final class FirstFetchLanded extends FirstFetch {
  const FirstFetchLanded(this.added);

  final AddedSubscription added;
}

/// The address brought no servers; [noServers] says why. The group exists, and
/// may hold servers an earlier fetch brought.
final class FirstFetchFailed extends FirstFetch {
  const FirstFetchFailed(this.providerId, this.noServers);

  final int providerId;
  final NoServers noServers;
}

/// What a manual subscription refresh refused: each server entry that did not
/// parse, and why the response's routing profile was not applied.
///
/// [fetchFailed] is a fetch that did not come back with servers; it is not a
/// refusal of an entry, so [isEmpty] ignores it.
class RefreshRefusals {
  const RefreshRefusals({
    this.providerId,
    this.skipped = false,
    this.offline = false,
    this.definitive = false,
    this.refused = const [],
    this.routingRefused,
    this.fetchFailed = false,
    this.createdRefusalNotice = false,
    this.refusalReason,
    this.chosenRoute,
  });

  static const empty = RefreshRefusals();

  /// The subscription that kept the answer after any join.
  final int? providerId;

  /// A duplicate press or a fetch overtaken by another write has no result.
  final bool skipped;
  final bool offline;
  final bool definitive;
  final List<ParseFailure> refused;
  final RoutingLinkRefusal? routingRefused;
  final bool fetchFailed;
  final bool createdRefusalNotice;
  final RefusalReason? refusalReason;

  /// The route the person chose, where a fetch over it got no answer from the
  /// address while there was a network to ask over.
  final UpdateRouteChoice? chosenRoute;

  bool get isEmpty => refused.isEmpty && routingRefused == null;
  bool get isNotEmpty => !isEmpty;
}

/// Each completed update keeps its provider, including the entries it refused.
typedef EveryRefresh = Map<int, RefreshRefusals>;

/// The provider an update ended at, what it came to, and the scheduler's last
/// answer of it by then.
typedef _ProviderAnswer =
    (int, Result<RefreshRefusals, RepositoryFailure>, RefreshOutcome?);

/// What a server picked from the list of [group] records as its origin: the
/// built-in group's key, and null for a provider's, whose list is the server's
/// own.
GroupKey? pickedFromOf(GroupKey group) => group.isBuiltIn ? group : null;

class HomeState {
  const HomeState({
    this.selection,
    this.refreshing = const {},
    this.pinging = const {},
    this.pingingServers = const {},
    this.pingingEveryProvider = false,
  });

  final ServerSelection? selection;
  final Set<int> refreshing;
  final Set<GroupKey> pinging;

  /// Servers whose own ping is running, the one button of a television row.
  final Set<int> pingingServers;

  /// A run over every provider is open; it measures them one after another,
  /// so [pinging] alone would blink off between two of them.
  final bool pingingEveryProvider;

  int? get selectedServerId => switch (selection) {
    SelectedServer(:final serverId) => serverId,
    SelectedBalancer() || SelectedAllProviders() || null => null,
  };

  GroupKey? get selectedGroupAuto => switch (selection) {
    SelectedBalancer(:final group) => group,
    SelectedServer() || SelectedAllProviders() || null => null,
  };

  bool get selectedAllProviders => selection?.choosesEveryProvider ?? false;

  /// Whether [group] is the row the choice stands in: the group whose Auto is
  /// the choice, or the group a server was picked from. A server picked from
  /// Favourites marks Favourites alone, and one picked under its provider marks
  /// that provider alone.
  bool choiceIsIn(ServerGroup group) => switch (selection) {
    SelectedBalancer(group: final key) => key == group.key,
    SelectedServer(:final serverId, :final pickedFrom) =>
      pickedFrom == pickedFromOf(group.key) &&
          (pickedFrom != null ||
              group.servers.any((server) => server.id == serverId)),
    SelectedAllProviders() || null => false,
  };

  /// Whether the row of server [serverId] in the list of [group] is the chosen
  /// one: the same server stands in its provider's list and in Favourites, and
  /// only the list it was picked from marks it.
  bool choosesServerIn(GroupKey group, int serverId) => switch (selection) {
    SelectedServer(serverId: final chosen, :final pickedFrom) =>
      chosen == serverId && pickedFrom == pickedFromOf(group),
    SelectedBalancer() || SelectedAllProviders() || null => false,
  };

  /// Whether the selection is one of the balancers rather than a pinned server.
  bool get balanced => switch (selection) {
    SelectedBalancer() || SelectedAllProviders() => true,
    SelectedServer() || null => false,
  };

  HomeState copyWith({
    Set<int>? refreshing,
    Set<GroupKey>? pinging,
    Set<int>? pingingServers,
    bool? pingingEveryProvider,
  }) => HomeState(
    selection: selection,
    refreshing: refreshing ?? this.refreshing,
    pinging: pinging ?? this.pinging,
    pingingServers: pingingServers ?? this.pingingServers,
    pingingEveryProvider: pingingEveryProvider ?? this.pingingEveryProvider,
  );

  HomeState withSelection(ServerSelection? selection) => HomeState(
    selection: selection,
    refreshing: refreshing,
    pinging: pinging,
    pingingServers: pingingServers,
    pingingEveryProvider: pingingEveryProvider,
  );
}

/// The connect button lives in the shell, so every destination acts through
/// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
/// through a connect.
@Riverpod(keepAlive: true)
class HomeController extends _$HomeController {
  /// Whether the stored selection has been read into state, which a default
  /// must wait for so it never replaces a choice still on its way in.
  bool _restored = false;

  /// The read of the stored selection under way, which a start waits for.
  Future<void>? _selectionRestore;

  /// The start under way, which a second Connect joins and answers with.
  Future<Result<void, ConnectFailure>>? _startUnderway;

  /// The session whose missing geo files a press has asked for.
  SessionRouting? _geoFilesAskedFor;

  /// The disconnect a cancel asked for, until it has returned. A Connect
  /// pressed while it runs waits for it, then starts.
  Future<void>? _stopping;

  /// The last start handed to the core, done once it answered. A later one
  /// waits for it and then asks whether it still stands: of the picks made
  /// meanwhile only the last reaches the core, and a disconnect leaves none
  /// waiting behind it.
  Future<void>? _startInCore;

  /// The choice before the replace under way, which the picks that take that
  /// replace over leave as it is.
  ServerSelection? _choiceBeforeReplace;
  ServerSelection? _requestedChoice;
  int _joinCount = 0;

  /// Counts the picks, so one that waited knows whether a newer one was made.
  var _picks = 0;

  bool get restoringSelection => _selectionRestore != null;

  /// Completes once the stored selection is in state; at once when none is
  /// being read.
  Future<void> get selectionRestored => _selectionRestore ?? Future.value();

  /// How long a run holds the results that arrive before showing them, so the
  /// screens update a few times a second rather than once per result.
  @visibleForTesting
  Duration pingShowWindow = const Duration(milliseconds: 300);

  /// How long a stopped run waits for the core to confirm the cancel before it
  /// ends anyway, stores what arrived and ignores what comes late.
  @visibleForTesting
  Duration pingCancelGrace = const Duration(seconds: 2);

  /// How long the repeat of an update that a connect cut waits for the VPN to
  /// carry it.
  @visibleForTesting
  Duration letOutWait = const Duration(seconds: 15);

  /// The one ping run in progress, of any kind, and what waits for it to end.
  _PingRequest? _openRun;
  _PingRequest? _nextRun;
  _ServersRequest? _nextServers;
  var _driving = false;
  final _openSessions = <_GroupPingSession>[];
  final _openArrivals = <_ArrivingPings>[];

  @override
  HomeState build() {
    final vpn = ref.watch(vpnServiceProvider);
    final statuses = vpn.onStatusChanged.listen(_followSession);
    ref.onDispose(statuses.cancel);
    final marks = vpn.onSessionMarkChanged.listen(
      (_) => ref.read(activeConnectionProvider).markTold(),
    );
    ref.onDispose(marks.cancel);
    whenTrafficPastTunnelEnds(ref, () {
      final open = _openRun;
      if (open == null) return;
      if (open.automatic) {
        _beginStop(open);
      } else if (open.session?.asksOthers ?? false) {
        open.session!.stop();
      }
    });
    final changes = vpn.onSessionChange.listen((change) {
      if (_stopping != null || vpn.status.status != VpnStatus.connected) {
        return;
      }
      final bool switched;
      switch (change) {
        case VpnSessionChangeSwitching():
          return;
        case VpnSessionChangeSwitched():
          switched = true;
        case VpnSessionChangeFailed(:final reason):
          if (!reason.leavesPreviousSessionRunning) return;
          switched = false;
      }
      final active = ref.read(activeConnectionProvider);
      final reconciliation = active.reconcileSwitch(
        change.id,
        switched: switched,
      );
      if (reconciliation is SwitchConfirmed &&
          active.routing?.awaited == null) {
        ref.read(sessionGeoWarningProvider.notifier).withdraw();
      }
      if (reconciliation case SwitchRestored(
        :final requested,
        previous: final previous?,
      ) when !_starts.pending && state.selection == requested) {
        unawaited(_select(previous));
      }
    });
    ref.onDispose(changes.cancel);
    final joins = ref.watch(configRepositoryProvider).subscriptionJoins.listen((
      change,
    ) {
      _joinCount++;
      _choiceBeforeReplace = change.follow(_choiceBeforeReplace);
      _requestedChoice = change.follow(_requestedChoice);
      final choice = change.follow(state.selection);
      if (choice != state.selection) state = state.withSelection(choice);
    });
    ref.onDispose(joins.cancel);
    final moves = ref
        .watch(configRepositoryProvider)
        .selectionInputChanges
        .listen((_) => unawaited(_followStoredSelection()));
    ref.onDispose(moves.cancel);
    ref.onDispose(() => unawaited(_unreadLists?.cancel()));
    ref.onDispose(_endOpenPings);
    // A failed connect was the connect of its choice.
    listenSelf((previous, next) {
      final chosen = previous?.selection;
      if (chosen == null) return;
      if (next.selection?.sameSessionAs(chosen) ?? false) return;
      _standingFailure.clear();
    });
    _restored = false;
    _startUnderway = null;
    _readSelection();
    return const HomeState();
  }

  Future<void> _readSelection() {
    late final Future<void> reading;
    reading = _restoreSelection().whenComplete(() {
      if (identical(_selectionRestore, reading)) _selectionRestore = null;
    });
    return _selectionRestore = reading;
  }

  /// Subscriptions and timers end with the controller. What arrived is stored
  /// when the store is still open; the state is not touched once it is gone.
  void _endOpenPings() {
    _openRun?.stopping = true;
    _dismiss(_nextRun);
    _dismiss(_nextServers);
    _nextRun = null;
    _nextServers = null;
    for (final session in [..._openSessions]) {
      session.stop();
    }
    for (final arriving in [..._openArrivals]) {
      arriving.abandon();
    }
  }

  /// A tunnel that dies on its own carries nothing any more, so the guard over
  /// its servers has to lift without the user asking for anything. One that
  /// comes up can be another isolate's, which is then taken on.
  void _followSession(VpnStatusUpdate update) {
    switch (update.status) {
      case VpnStatus.disconnected || VpnStatus.error:
        final active = ref.read(activeConnectionProvider);
        // The app stopping on purpose ends the session even during the
        // handshake, where a drop is the previous tunnel the core tears down
        // and is left alone.
        if (ref.read(vpnServiceProvider).stoppingOnPurpose) {
          active.ended();
        } else {
          active.dropped();
        }
      case VpnStatus.connecting || VpnStatus.connected:
        unawaited(ref.read(activeConnectionProvider).adoptReported());
      case VpnStatus.disconnecting:
        break;
    }
  }

  /// [consentGranted], here and on every other press that replaces a session:
  /// Android has just granted the VPN consent for this press, which stands even
  /// where the grant cannot be read.
  Future<Result<void, ConnectFailure>> selectServer(
    int serverId, {
    GroupKey? pickedFrom,
    bool consentGranted = false,
  }) => _choose(
    SelectedServer(serverId, pickedFrom: pickedFrom),
    consentGranted: consentGranted,
  );

  Future<Result<void, ConnectFailure>> selectGroupAuto(
    GroupKey group, {
    bool consentGranted = false,
  }) => _choose(SelectedBalancer(group), consentGranted: consentGranted);

  Future<Result<void, ConnectFailure>> selectAllProviders({
    bool consentGranted = false,
  }) => _choose(const SelectedAllProviders(), consentGranted: consentGranted);

  /// The selection is what the tunnel runs on, so picking another node while
  /// one is up moves the tunnel onto it. Leaving it to the next connect would
  /// keep traffic on a node the user has just navigated away from.
  Future<Result<void, ConnectFailure>> _choose(
    ServerSelection selection, {
    required bool consentGranted,
  }) async {
    final pick = ++_picks;
    if (!startsSession(selection)) return _storeChoice(selection);

    Result<void, ConnectFailure> stored = const Ok(null);
    final moved = await _bringingGeoFiles(
      _replaceSession(
        before: () async {
          if (pick == _picks) stored = await _storeChoice(selection);
        },
        consentGranted: consentGranted,
      ),
    );
    return switch (moved) {
      Err() => moved,
      Ok() => stored,
    };
  }

  /// Whether a pick of [selection] starts a session on it, rather than only
  /// being stored for the next connect.
  bool startsSession(ServerSelection selection) {
    final current = state.selection;
    return (current == null ||
            !current.sameSessionAs(selection) ||
            ref.read(activeConnectionProvider).switchOutcomeUnconfirmed) &&
        _sessionWanted;
  }

  /// Why [selection] cannot be connected as the store stands now: no server is
  /// left behind it, or the store does not answer. Null where it can.
  Future<ConnectFailure?> pickRefusal(ServerSelection selection) async {
    try {
      final groups = await ref.read(configRepositoryProvider).loadProviders();
      final pool = connectPoolFor(
        selection,
        groups,
        parse: ref.read(storedLinkCacheProvider).parse,
      );
      return pool == null ? _emptyPoolFailure(selection, groups) : null;
    } on StoreFailure {
      return const ConfigsUnreadable();
    }
  }

  /// Why nothing is left of [selection]: there is no server, or no link of it
  /// reads.
  ConnectFailure _emptyPoolFailure(
    ServerSelection selection,
    List<ProviderWithServers> groups,
  ) =>
      storedServersOf(
            selection,
            groups,
          ).any((group) => group.servers.isNotEmpty)
          ? const NoEngineCarriesGroup()
          : const NothingSelected();

  /// Whether choosing [mode] starts a session in it now, rather than only being
  /// stored for the next connect.
  bool modeStartsSession(ConnectionMode mode) =>
      _sessionWanted && (_starts.pending || _startedMode != mode);

  /// The mode the running session was started in, which stays System proxy where
  /// [runningProxyProvider] calls it a plain proxy: that one asks for no login.
  ConnectionMode? get _startedMode {
    final running = ref.read(runningSessionModeProvider);
    return running == ConnectionMode.proxy
        ? ref.read(activeConnectionProvider).proxy?.mode ?? running
        : running;
  }

  /// Whether a start takes the place of a VPN that is up, which needs no
  /// consent of its own.
  bool get replacesRunningVpn =>
      _stopping == null && ref.read(connectedTunnelProvider);

  /// What Home calls [selection], for the toast that a refused change leaves
  /// the running server in place.
  Future<String> _nameOf(ServerSelection? selection) async {
    if (selection case SelectedServer(:final serverId)) {
      final db = ref.read(appDatabaseProvider);
      final server =
          await (db.select(db.servers)
            ..where((row) => row.id.equals(serverId))).getSingleOrNull();
      if (server != null) return serverDisplayName(server);
    }
    return t.serverSelection.auto.title;
  }

  Future<Result<void, ConnectFailure>> _storeChoice(
    ServerSelection selection,
  ) async {
    final stored = await _select(selection);
    if (stored case Ok()) await _stampProvider(selection);
    return stored;
  }

  /// A stamp the store refuses costs the picker its order, not the pick: the
  /// store-failure path has logged it, and the selection and the move go on.
  Future<void> _stampProvider(ServerSelection selection) =>
      ref.read(configRepositoryProvider).markSelectionUsed(selection);

  StandingConnectFailure get _standingFailure =>
      ref.read(standingConnectFailureProvider.notifier);

  /// Read off the service rather than off [connectionPhaseProvider]: that one
  /// can still be waiting on the replay of a running tunnel.
  bool get _sessionIsUp => switch (ref.read(vpnServiceProvider).status.status) {
    VpnStatus.connected || VpnStatus.connecting => true,
    VpnStatus.disconnecting ||
    VpnStatus.disconnected ||
    VpnStatus.error => false,
  };

  /// Whether a session runs or is being started. One that a disconnect is
  /// ending still reports itself up until the core has stopped.
  bool get _sessionWanted =>
      _starts.pending || (_sessionIsUp && _stopping == null);

  /// Puts a session on the current selection in the place of the running one,
  /// in one call of the core, which keeps the device's traffic in between. The
  /// replace exists from here on, before [before] is awaited, so a disconnect
  /// the user asks for meanwhile cancels it.
  ///
  /// The selection is read after [before], so the last pick is the one the new
  /// session carries. A session that is being stopped is waited for, and the
  /// new one starts fresh after it. [forChange] is a replace nobody pressed for:
  /// one refused before the core was asked leaves a running tunnel, not a proxy,
  /// whose port or login may be the change. [keepsRules] gives one up that would
  /// cost the running session a geo rule ([RulesWouldBeLost]).
  Future<Result<void, ConnectFailure>> _replaceSession({
    required bool consentGranted,
    bool forChange = false,
    bool keepsRules = false,
    bool whileSilent = false,
    Future<void> Function()? before,
  }) {
    final active = ref.read(activeConnectionProvider);
    final starts = _starts;
    final stopping = _stopping;
    // A reconnect during service recovery has no standing tunnel to switch.
    final replacing =
        stopping == null &&
        (ref.read(vpnServiceProvider).status.status == VpnStatus.connected ||
            ref.read(sessionStartProvider) == PendingStart.replacing);
    final takesOver = ref.read(sessionStartProvider) == PendingStart.replacing;
    if (!takesOver) _choiceBeforeReplace = state.selection;
    return _startUnderway = _asOneStart(replaces: replacing, (
      cancelsAtStart,
    ) async {
      // Over a session that outlived the app, a pick can come before the stored
      // choice, which a refusal puts back.
      if (state.selection == null) {
        await _selectionRestore;
        if (!ref.mounted) return const Ok(null);
        if (!takesOver) _choiceBeforeReplace = state.selection;
      }
      await before?.call();
      if (_wasInterrupted(cancelsAtStart)) return const Ok(null);
      _requestedChoice = state.selection;
      await active.restored;
      if (!await _stopDone(stopping, cancelsAtStart)) return const Ok(null);
      if (_wasInterrupted(cancelsAtStart)) return const Ok(null);
      if (stopping != null && _fellBack) return const Ok(null);
      final result = await _startTunnel(
        state.selection,
        cancelsAtStart: cancelsAtStart,
        replaces: true,
        disclosed: consentGranted,
        forChange: forChange,
        keepsRules: keepsRules,
        whileSilent: whileSilent,
      );
      if (result case Err(:final failure) when failure.keepsRunningSession) {
        if (_wasInterrupted(cancelsAtStart)) return const Ok(null);
        // Refused before it reached the core, it can leave an earlier start
        // there, whose answer decides what runs.
        await _startInCore;
        if (_wasInterrupted(cancelsAtStart)) return const Ok(null);
        if (!_sessionIsUp && failure.cause != null) return result;
        if (!_sessionIsUp &&
            (failure is ReplaceRefused ||
                failure is RulesWouldBeLost ||
                failure is SwitchFailed)) {
          // The session the core left running was lost meanwhile, which is told
          // as that loss. The choice stands for the next start.
          active.dropped();
          ref.read(switchChromeProvider.notifier).dismiss();
          return const Ok(null);
        }
        final running = active.selection;
        // A proxy an earlier process left can have no choice on record. After
        // an unconfirmed switch the choice stays the one it asked for, which
        // the late answer confirms or takes back.
        final kept =
            running ??
            (active.proxy != null || active.switchOutcomeUnconfirmed
                ? _choiceBeforeReplace
                : null);
        final restore =
            kept != null && kept != state.selection ? _select(kept) : null;
        ref.read(switchChromeProvider.notifier).dismiss();
        starts.end(cancelsAtStart);
        final restored = await restore;
        if (_wasInterrupted(cancelsAtStart)) return const Ok(null);
        if (restored case Err()) return restored;
        final untold = forChange && failure is ReplaceRefused;
        if (untold || failure is SwitchFailed && running != null) {
          final name = running == null ? null : await _nameOf(running);
          if (_wasInterrupted(cancelsAtStart) || !_sessionIsUp) {
            return const Ok(null);
          }
          return Err(SwitchFailed(name));
        }
      }
      return result;
    });
  }

  /// Puts the running session on the current selection again in the chosen mode.
  Future<Result<void, ConnectFailure>> reconnect({
    bool consentGranted = false,
  }) {
    unawaited(_resume.end());
    return _bringingGeoFiles(_replaceSession(consentGranted: consentGranted));
  }

  /// Puts the running session on the current selection again with nobody having
  /// pressed for it, for a change it has not taken. One that does not come
  /// up ends as a failed connect does, unless the core or a refusal before it left
  /// the running tunnel. Null while something else is under way.
  ///
  /// With [keepsRules], for a change nobody asked for, it is not made where the
  /// new session would go without a geo rule that is in force now
  /// ([RulesWouldBeLost]). With [whileSilent], a returning link or a lost
  /// network cancels the replacement, and every running group must stay.
  Future<Result<void, ConnectFailure>?> reconnectForChange({
    bool keepsRules = false,
    bool whileSilent = false,
  }) async {
    await selectionRestored;
    if (!ref.mounted ||
        whileSilent && !ref.read(linkLostProvider) ||
        _starts.pending ||
        _stopping != null ||
        _resume.ongoing ||
        ref.read(vpnConsentQuestionProvider.notifier).stands ||
        ref.read(vpnServiceProvider).status.switching != null ||
        !ref.read(activeConnectionProvider).confirmed) {
      return null;
    }
    return _replaceSession(
      consentGranted: false,
      forChange: true,
      keepsRules: keepsRules,
      whileSilent: whileSilent,
    );
  }

  /// Reconnects [session], the running one, on its own servers with nobody having
  /// pressed for it, so that it takes up the geo files it lacked. It changes
  /// that very session under its standing tunnel or changes nothing. A failure is
  /// the core's answer that the new session did not start, and names what goes on.
  Future<Result<GeoFilesReconnect, SwitchFailed>> reconnectForGeoFiles(
    SessionRouting session,
  ) async {
    final AppPreferences preferences;
    try {
      await selectionRestored;
      preferences = await ref.read(settingsRepositoryProvider).read();
    } on StoreFailure {
      return const Ok(GeoFilesReconnect.notInPlace);
    }
    if (!ref.mounted || _starts.pending) {
      return const Ok(GeoFilesReconnect.waits);
    }
    final awaited = session.awaited;
    if (awaited == null || preferences.sessionProxy != null) {
      return const Ok(GeoFilesReconnect.notInPlace);
    }
    if (_obstacleToGeoFiles(session) case final obstacle?) {
      return Ok(obstacle);
    }
    final mark = await ref.read(activeConnectionProvider).recordedSessionMark();
    if (!ref.mounted || _starts.pending) {
      return const Ok(GeoFilesReconnect.waits);
    }
    if (_obstacleToGeoFiles(session) case final obstacle?) {
      return Ok(obstacle);
    }
    if (mark == null) return const Ok(GeoFilesReconnect.notInPlace);

    final attempt = _GeoFilesAttempt(session, awaited, mark);
    final active = ref.read(activeConnectionProvider);
    final starts = _starts;
    _choiceBeforeReplace = state.selection;
    final start =
        _startUnderway = _asOneStart(replaces: true, (cancelsAtStart) async {
          try {
            return await _connect(
              state.selection!,
              active,
              cancelsAtStart: cancelsAtStart,
              allowElevation: false,
              replaces: true,
              disclosed: false,
              proxyRefusal: null,
              vpnRefusal: null,
              forGeoFiles: attempt,
            );
          } finally {
            if (starts.cancelledSince(cancelsAtStart)) {
              attempt.putOff = true;
            } else {
              active.preparationEnded();
            }
          }
        });
    try {
      if (await start case Err(failure: SwitchFailed()) when _sessionIsUp) {
        return Err(SwitchFailed(await _nameOf(active.selection)));
      }
    } on Object {
      // The session that was running goes on, as after any refusal.
    }
    return Ok(
      attempt.putOff ? GeoFilesReconnect.putOff : GeoFilesReconnect.ended,
    );
  }

  /// What keeps the app from reconnecting [session] by itself now. Null where
  /// nothing does.
  GeoFilesReconnect? _obstacleToGeoFiles(SessionRouting session) {
    final active = ref.read(activeConnectionProvider);
    final vpn = ref.read(vpnServiceProvider);
    if (!identical(active.routing, session) ||
        !active.confirmed ||
        _stopping != null ||
        _resume.ongoing ||
        vpn.status.switching != null ||
        ref.read(reportedStatsProvider)?.linkUp == false) {
      return GeoFilesReconnect.waits;
    }
    final running = active.selection;
    final onChoice =
        running != null && (state.selection?.sameSessionAs(running) ?? false);
    return active.proxy == null &&
            active.heldSession.mode == ConnectionMode.vpn &&
            onChoice
        ? null
        : GeoFilesReconnect.notInPlace;
  }

  Future<AddConfigOutcome> addConfigs(
    String blob, {
    String? wireguardConfigName,
  }) async {
    final result = await ref
        .read(configRepositoryProvider)
        .addConfigs(blob, wireguardConfigName: wireguardConfigName);
    final added = result.added.firstOrNull;
    if (added != null) unawaited(_measureAfterAdd(added.providerId));
    return AddConfigOutcome(
      added: result.added.length,
      duplicates: result.duplicates,
      rejected: result.rejected,
      unstored: result.unstored,
    );
  }

  /// A server just added, or a subscription whose first fetch brought servers,
  /// shows a ping without a tap on the pulse. The run
  /// happens beside the add, so a refused or failed one leaves the badges as
  /// they are and the add unaffected.
  Future<void> _measureAfterAdd(int providerId) async {
    if (!ref.read(windowsTrafficPastTunnelAllowedProvider)) return;
    // A run already open is left to finish. Calling the group's ping would
    // stop it.
    if (_openRun != null || _nextRun != null) return;
    try {
      await _queueRun(
        _GroupRequest(ProviderGroupKey(providerId))..automatic = true,
      );
    } on Object {
      // The pulse measures again on request.
    }
  }

  /// Creates the provider group under the address' host and waits for its first
  /// fetch, retried for a few seconds while the failure is transient, so the
  /// stepper can show the servers that arrived. A fetch that brought no servers
  /// leaves the group, empty, and answers [FirstFetchFailed]; the scheduler
  /// tries it again until the user deletes it. An address that is stored already
  /// is that subscription, fetched anew.
  ///
  /// [onCreated] hears the id of a group this call created, and of no other: it
  /// is what an abandoned add deletes. [cancelled] ends the retries when the
  /// caller no longer wants the fetch.
  ///
  /// A connect or a disconnect under way behind the kill switch is waited for.
  /// While the switch holds then, nothing is stored or asked without
  /// [letThrough], the person's leave to pass it. That fetch is made once, and
  /// its leave cancels it.
  Future<Result<FirstFetch, RepositoryFailure>> addSubscription(
    String url, {
    void Function(int providerId)? onCreated,
    bool Function()? cancelled,
    FetchLeave? letThrough,
  }) async {
    if (letThrough == null) {
      if (_connectionDecidesTheWay) await connectionSettled();
      if (!ref.mounted) return const Err(SubscriptionUrlInvalid());
      if (_windowsKillSwitchHolds &&
          await windowsHoldsPressedDownload(ref.container)) {
        return const Err(KillSwitchHolding());
      }
    }
    final created = await ref
        .read(subscriptionRepositoryProvider)
        .createSubscription(url, onCreated: onCreated);
    switch (created) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        return _fetchAdded(
          value.providerId,
          cancelled: cancelled ?? () => false,
          letThrough: letThrough,
        );
    }
  }

  /// Puts [url] in place of the address of [providerId], a subscription that
  /// brought no servers, and fetches it as a new one is. Where [url] is another
  /// subscription's address already, that one is fetched and this one goes.
  /// Where the old address has brought servers meanwhile, it keeps them and
  /// [url] is added as [addSubscription] adds it, [onCreated] included.
  /// [letThrough] is [addSubscription]'s.
  Future<Result<FirstFetch, RepositoryFailure>> replaceSubscriptionLink(
    int providerId,
    String url, {
    void Function(int providerId)? onCreated,
    bool Function()? cancelled,
    FetchLeave? letThrough,
  }) async {
    if (letThrough == null) {
      if (_connectionDecidesTheWay) await connectionSettled();
      if (!ref.mounted) return const Err(SubscriptionUrlInvalid());
      if (_windowsKillSwitchHolds &&
          await windowsHoldsPressedDownload(ref.container)) {
        return const Err(KillSwitchHolding());
      }
    }
    final subscriptions = ref.read(subscriptionRepositoryProvider);
    final result = await ref
        .read(refreshSchedulerProvider)
        .changeAddress(
          providerId,
          () => subscriptions.replaceAddress(providerId, url),
        );
    if (!ref.mounted) return const Err(SubscriptionUrlInvalid());
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: HasServers()):
        return addSubscription(
          url,
          onCreated: onCreated,
          cancelled: cancelled,
          letThrough: letThrough,
        );
      case Ok(value: AlreadyStored(providerId: final other)):
        final deleted = await ref
            .read(configRepositoryProvider)
            .deleteProvider(providerId, onlyIfEmpty: true);
        if (deleted case Err(:final failure)) return Err(failure);
        if (!ref.mounted) return const Err(SubscriptionUrlInvalid());
        await _dropUnreachableSelection();
        providerId = other;
      case Ok(value: AddressReplaced()):
        break;
    }
    if (!ref.mounted) return const Err(SubscriptionUrlInvalid());
    return _fetchAdded(
      providerId,
      cancelled: cancelled ?? () => false,
      letThrough: letThrough,
    );
  }

  Future<Result<FirstFetch, RepositoryFailure>> _fetchAdded(
    int providerId, {
    required bool Function() cancelled,
    required FetchLeave? letThrough,
  }) async {
    final scheduler = ref.read(refreshSchedulerProvider);
    final refreshed =
        letThrough != null
            ? await scheduler.refreshNow(providerId, letThrough: letThrough)
            : await fetchFirstTime(
              () => scheduler.refreshNow(providerId),
              wait: ref.read(firstFetchWaitProvider),
              cancelled: () => !ref.mounted || cancelled(),
            );
    final NoServers? noServers;
    switch (refreshed) {
      case Ok(:final value):
        providerId = value.providerId;
        noServers = value.noServers;
      // The user stopped the add and its group is gone.
      case Err(failure: ProviderMissing()):
        noServers = null;
      case Err(:final failure):
        return Err(failure);
    }

    // The caller can leave while the fetch is open, so a gap here can land
    // after the container went away. The servers a group keeps through a fetch
    // that failed say nothing of the address just asked.
    final added =
        ref.mounted && noServers == null && letThrough?.end == null
            ? await _addedSubscription(providerId)
            : null;
    if (added != null && added.serverCount > 0) return Ok(_landed(added));
    return Ok(
      FirstFetchFailed(
        providerId,
        noServers ??
            const NoServers(
              NoServersReason.unreachable,
              failure: FetchFailure(FetchFailureKind.other),
            ),
      ),
    );
  }

  FirstFetchLanded _landed(AddedSubscription added) {
    unawaited(_measureAfterAdd(added.providerId));
    return FirstFetchLanded(added);
  }

  /// What «Subscription added» says of [providerId] once an update of a
  /// subscription kept with no servers has brought some, which are measured as
  /// after a first fetch; null while it has none, or its last fetch failed.
  Future<AddedSubscription?> arrivedSubscription(int providerId) async {
    final subscriptions = ref.read(subscriptionRepositoryProvider);
    if (subscriptions.noServersOf(providerId) != null) return null;
    final added = await _addedSubscription(providerId);
    if (added == null || added.serverCount == 0) return null;
    return _landed(added).added;
  }

  Future<AddedSubscription?> _addedSubscription(int providerId) async {
    final subscriptions =
        await ref.read(subscriptionRepositoryProvider).watchAll().first;
    final groups = await ref.read(configRepositoryProvider).loadProviders();
    if (!ref.mounted) return null;

    final subscription =
        subscriptions.where((row) => row.providerId == providerId).firstOrNull;
    final group =
        groups.where((group) => group.provider.id == providerId).firstOrNull;
    if (subscription == null || group == null) return null;

    return AddedSubscription.fromSubscription(
      subscription,
      serverCount:
          group.servers.where((server) => !server.pendingRemoval).length,
      refused: ref.read(refreshSchedulerProvider).refusedOf(providerId),
    );
  }

  /// Fetches at once the geo files that the user's own rules and those of
  /// [providerIds] wait for: a provider's answer can be long in coming, and the
  /// files are at addresses of their own.
  void _fetchAwaitedGeoFiles(Set<int> providerIds) {
    final waits = ref.read(geoFileWaitsProvider).value;
    _refreshGeoFiles({
      for (final waiting in waits?.rules ?? const <GeoWaitingRule>[])
        if (waiting.group.providerId case final providerId
            when providerId == null || providerIds.contains(providerId))
          waiting.url,
    });
  }

  void _refreshGeoFiles(Set<String> addresses, {bool Function()? stillWanted}) {
    if (addresses.isEmpty) return;
    unawaited(
      ref
          .read(geoGroupFetcherProvider)
          .refreshAwaited(addresses, stillWanted: stillWanted),
    );
  }

  /// Fetches the geo files the user's own rules wait for.
  Future<Result<void, RepositoryFailure>> refreshOwnGeoFiles() async {
    if (_windowsKillSwitchHolds &&
        await windowsHoldsPressedDownload(ref.container)) {
      return const Err(KillSwitchHolding());
    }
    _fetchAwaitedGeoFiles(const {});
    return const Ok(null);
  }

  /// Hands on the answer of [start], a start a person pressed for, and once its
  /// session is up fetches the geo files its rules lack: whatever their last
  /// download came to, since the network is another now, and where the user
  /// keeps background downloads to Wi-Fi too. A session gets one attempt,
  /// however many presses asked for it, and what is left of it goes with the
  /// session: past its end a file could leave outside the tunnel.
  Future<Result<void, ConnectFailure>> _bringingGeoFiles(
    Future<Result<void, ConnectFailure>> start,
  ) async {
    final result = await start;
    if (result is Ok && ref.mounted) unawaited(_fetchGeoFilesOfSession());
    return result;
  }

  Future<void> _fetchGeoFilesOfSession() async {
    final active = ref.read(activeConnectionProvider);
    final session = active.routing;
    if (session == null || identical(session, _geoFilesAskedFor)) return;
    _geoFilesAskedFor = session;

    final vpn = ref.read(vpnServiceProvider);
    if (vpn.status.status != VpnStatus.connected) {
      await vpn.onStatusChanged.firstWhere(
        (update) => switch (update.status) {
          VpnStatus.connected ||
          VpnStatus.disconnected ||
          VpnStatus.error => true,
          VpnStatus.connecting || VpnStatus.disconnecting => false,
        },
        orElse: () => vpn.status,
      );
      if (!ref.mounted) return;
    }
    final List<RuleGroupWithRules> groups;
    try {
      groups = await ref.read(ruleRepositoryProvider).loadGroups();
    } on StoreFailure {
      return;
    }
    bool stillRuns() =>
        ref.mounted && active.confirmed && identical(active.routing, session);
    if (!stillRuns()) return;
    final waits = GeoFileWaits.read(
      groups,
      ref.read(geoPipelineProvider).downloads,
    );
    _refreshGeoFiles({
      for (final waiting in waits.inForce(session.scope))
        // A newer release of these has a time of its own.
        if (builtInGeoFileAt(waiting.url) == null) waiting.url,
    }, stillWanted: stillRuns);
  }

  /// Goes through the scheduler so the response's `Retry-After` is recorded.
  /// Answers with what the response refused.
  ///
  /// [letThrough] is the person's leave to pass the kill switch, as in
  /// [addSubscription]; nothing but the subscription is fetched under it.
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
  }) {
    if (letThrough == null &&
        !ref.read(windowsDownloadsHeldProvider) &&
        !state.refreshing.contains(providerId)) {
      _fetchAwaitedGeoFiles({providerId});
    }
    return _refreshSubscription(providerId, letThrough: letThrough);
  }

  Future<Result<RefreshRefusals, RepositoryFailure>> _refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
  }) async {
    if (letThrough == null &&
        _windowsKillSwitchHolds &&
        await windowsHoldsPressedDownload(ref.container)) {
      return const Err(KillSwitchHolding());
    }
    // A second tap while the first fetch is open would dial the provider again
    // and stack a second toast over the first one's.
    if (state.refreshing.contains(providerId)) {
      return const Ok(RefreshRefusals(skipped: true));
    }

    state = state.copyWith(refreshing: {...state.refreshing, providerId});
    try {
      return await _askProvider(providerId, letThrough: letThrough);
    } finally {
      if (ref.mounted) _endRefreshing({providerId});
    }
  }

  void _endRefreshing(Set<int> providerIds) =>
      state = state.copyWith(
        refreshing: state.refreshing.difference(providerIds),
      );

  Future<Result<RefreshRefusals, RepositoryFailure>> _askProvider(
    int providerId, {
    required FetchLeave? letThrough,
    ServerSearch? throughItsServers,
  }) async {
    final refreshed = await ref
        .read(refreshSchedulerProvider)
        .refreshNow(
          providerId,
          letThrough: letThrough,
          throughItsServers: throughItsServers,
        );
    return switch (refreshed) {
      Ok(:final value) when value.isOvertaken => const Ok(
        RefreshRefusals(skipped: true),
      ),
      Ok(:final value) => Ok(
        RefreshRefusals(
          providerId: value.providerId,
          offline: value.noServers?.reason == NoServersReason.offline,
          definitive: switch (value.failure?.status) {
            final status? => SubscriptionRepository.isDefinitiveRefusal(status),
            null => false,
          },
          refused: value.refused,
          routingRefused: value.routingRefused,
          fetchFailed: value.failure != null,
          createdRefusalNotice: value.createdRefusalNotice,
          refusalReason: value.noServers?.refusalReason,
          chosenRoute:
              value.noServers?.reason == NoServersReason.unreachable
                  ? value.failure?.chosenRoute
                  : null,
        ),
      ),
      Err(:final failure) => Err(failure),
    };
  }

  /// What a press on Update does before anybody is asked about going round the
  /// kill switch. It waits for a connect or a disconnect under way. While the
  /// switch holds then and downloads go «Directly», it updates those of
  /// [providerIds] whose own servers bring the update: nothing goes round the
  /// switch and the address reaches nobody but the provider, so there is nothing
  /// to ask. The answers are of those that came. What did not come is neither
  /// stored nor told: it goes the ordinary way or is asked about.
  Future<EveryRefresh> refreshWithoutAsking(Set<int> providerIds) async {
    bool mayCarry() =>
        _windowsKillSwitchHolds &&
        (ref.read(windowsKillSwitchProvider).service ==
                WindowsServicePresence.stopped ||
            ref.read(windowsServiceCarriesRelaysProvider));
    final awaitsConnection = _connectionDecidesTheWay;
    if (!awaitsConnection && !mayCarry()) return const {};
    final waiting = providerIds.difference(state.refreshing);
    final answers = <int, RefreshRefusals>{};
    state = state.copyWith(refreshing: {...state.refreshing, ...waiting});
    try {
      if (awaitsConnection) {
        await connectionSettled();
        if (!ref.mounted || !mayCarry()) return const {};
      }
      final queue = (await _withServersToCarry(waiting)).iterator;
      final newStopwatch = ref.read(newStopwatchProvider);
      final elapsed = newStopwatch()..start();
      Future<void> tryInTurn() async {
        // One time for them all, however many there are and whatever they
        // bring: the person waits for the question about the rest.
        while (ref.mounted) {
          final left = ServerSearch.defaultLimit - elapsed.elapsed;
          if (left <= Duration.zero || !queue.moveNext()) return;
          final id = queue.current;
          final result = await _askProvider(
            id,
            letThrough: null,
            throughItsServers: ServerSearch(
              limit: left,
              stopwatch: newStopwatch(),
            ),
          );
          if (result case Ok(
            :final value,
          ) when !value.fetchFailed && !value.skipped) {
            answers[value.providerId ?? id] = value;
          }
        }
      }

      await Future.wait([
        for (var n = 0; n < _ownServersTogether; n++) tryInTurn(),
      ]);
    } finally {
      if (ref.mounted) _endRefreshing(waiting);
    }
    return answers;
  }

  /// Three at once, since the service has four relays to give past the kill
  /// switch.
  static const _ownServersTogether = 3;

  /// Those of [providerIds] that have a server which can carry a download past
  /// the kill switch, once the service that opens the relays is known to run.
  Future<Set<int>> _withServersToCarry(Set<int> providerIds) async {
    final Set<int> able;
    try {
      final preferences = await ref.read(settingsRepositoryProvider).read();
      if (preferences.updateRoute != UpdateRouteChoice.directly) {
        // A stopped service is started for the chosen server here, where the
        // button already turns.
        if (ref.mounted) await windowsHoldsPressedDownload(ref.container);
        return const {};
      }
      final groups = [
        for (final group
            in await ref.read(configRepositoryProvider).loadProviders())
          if (providerIds.contains(group.provider.id)) group,
      ];
      if (!ref.mounted) return const {};
      final engines = await ref.read(vpnServiceProvider).enginesCarrying([
        for (final group in groups)
          for (final server in group.servers) server.rawLink,
      ], preferences.engineMode);
      able = {
        for (final group in groups)
          if (group.servers.any(
            (server) =>
                engines.containsKey(server.rawLink) &&
                carriesPastKillSwitch(server.protocol, server.rawLink),
          ))
            group.provider.id,
      };
    } on StoreFailure {
      return const {};
    }
    if (able.isEmpty || !ref.mounted) return const {};
    await ref.read(windowsKillSwitchProvider.notifier).startStoppedService();
    return ref.mounted && ref.read(windowsServiceCarriesRelaysProvider)
        ? able
        : const {};
  }

  /// Fetches every subscription now, all together: they are different hosts,
  /// so one slow provider does not hold up the rest. Only completed updates
  /// contribute an answer. An open fetch is not started again.
  ///
  /// With [letThrough], the person's one answer made into a leave for each
  /// subscription that can have one, they go past the kill switch in turn, and
  /// no geo file with them. The first to find no service ends the round: the
  /// leave says so, and it and those behind it have no answer. Those of [except]
  /// are left as they are. Once [stillWanted] says no, nothing the connect cut
  /// is asked for again.
  Future<Result<EveryRefresh, RepositoryFailure>> refreshEverySubscription({
    Map<int, FetchLeave>? letThrough,
    Set<int> except = const {},
    bool Function() stillWanted = _always,
  }) async {
    if (letThrough == null &&
        _windowsKillSwitchHolds &&
        await windowsHoldsPressedDownload(ref.container)) {
      return const Err(KillSwitchHolding());
    }
    final List<ProviderWithServers> groups;
    try {
      groups = await ref.read(configRepositoryProvider).loadProviders();
    } on StoreFailure catch (failure) {
      return Err(StoreUnavailable(failure));
    }

    final providerIds = {
      for (final group in groups)
        if (group.provider.kind == ProviderKind.subscription &&
            !except.contains(group.provider.id))
          group.provider.id,
    };
    final List<_ProviderAnswer> results;
    if (letThrough == null) {
      _fetchAwaitedGeoFiles(providerIds);
      results = await _refreshTogether(providerIds);
    } else {
      results = await _refreshInTurn(
        providerIds,
        letThrough,
        stillWanted: stillWanted,
      );
    }
    if (!ref.mounted) return const Ok({});
    final scheduler = ref.read(refreshSchedulerProvider);
    final answers = <int, RefreshRefusals>{};
    for (final (id, result, answer) in results) {
      // A faster provider may already have answered a retry.
      if (scheduler.lastAnswer(id) != answer) continue;
      switch (result) {
        case Err(failure: KillSwitchHolding()) when letThrough == null:
          return const Err(KillSwitchHolding());
        case Err(failure: ProviderMissing()):
          continue;
        case Err():
          answers[id] = const RefreshRefusals(fetchFailed: true);
        case Ok(:final value):
          if (!value.skipped) answers[id] = value;
      }
    }
    return Ok(answers);
  }

  Future<List<_ProviderAnswer>> _refreshTogether(Iterable<int> providerIds) =>
      Future.wait([
        for (final providerId in providerIds)
          _refreshSubscription(
            providerId,
          ).then((result) => _answerOf(providerId, result)),
      ]);

  _ProviderAnswer _answerOf(
    int providerId,
    Result<RefreshRefusals, RepositoryFailure> result,
  ) {
    final owner = switch (result) {
      Ok(:final value) => value.providerId ?? providerId,
      Err() => providerId,
    };
    return (
      owner,
      result,
      ref.mounted ? ref.read(refreshSchedulerProvider).lastAnswer(owner) : null,
    );
  }

  /// One after another past the kill switch, each with its leave. Whatever has
  /// none, and what is left once a VPN is up, goes the ordinary way.
  Future<List<_ProviderAnswer>> _refreshInTurn(
    Set<int> providerIds,
    Map<int, FetchLeave> letThrough, {
    required bool Function() stillWanted,
  }) async {
    final waiting = providerIds.difference(state.refreshing);
    state = state.copyWith(refreshing: {...state.refreshing, ...waiting});
    final offer = ref.container.listen(letThroughOfferedProvider, (_, _) {});
    final results = <_ProviderAnswer>[];
    final ordinary = <int>{};
    Future<bool> goesPast() async {
      await connectionSettled();
      return ref.mounted && offer.read();
    }

    try {
      for (final providerId in waiting) {
        final leave = letThrough[providerId];
        if (leave == null || !await goesPast()) {
          ordinary.add(providerId);
          continue;
        }
        final result = await _askProvider(providerId, letThrough: leave);
        if (!ref.mounted) return results;
        switch (leave.end) {
          case NoServiceAnswer():
            return results;
          // A connect cuts the download it finds under way.
          case BrokenOff() || NotLetThrough() when !await goesPast():
            ordinary.add(providerId);
          case _:
            results.add(_answerOf(providerId, result));
            _endRefreshing({providerId});
        }
      }
    } finally {
      offer.close();
      if (ref.mounted) _endRefreshing(waiting);
    }
    if (!ref.mounted) return results;
    final elapsed = ref.read(newStopwatchProvider)()..start();
    return [
      ...results,
      ...await Future.wait([
        for (final providerId in ordinary)
          _refreshAfterConnect(providerId, elapsed, stillWanted: stillWanted),
      ]),
    ];
  }

  static bool _always() => true;

  /// An ordinary update that is made once more where the connect cut it too
  /// ([RefreshOutcome.wasCutOff]), as soon as the VPN carries it. [elapsed] runs
  /// for all that a connect left of one press: the repeats have what the first
  /// tries leave of the time any download has. One that is not over by then goes
  /// on by itself.
  Future<_ProviderAnswer> _refreshAfterConnect(
    int providerId,
    Stopwatch elapsed, {
    required bool Function() stillWanted,
  }) async {
    final first = _answerOf(providerId, await _refreshSubscription(providerId));
    final (owner, result, outcome) = first;
    final wasCutOff = switch (result) {
      Ok(:final value) => value.fetchFailed && (outcome?.wasCutOff ?? false),
      Err() => false,
    };
    if (!wasCutOff || !ref.mounted || state.refreshing.contains(owner)) {
      return first;
    }

    final limit = ref.read(subscriptionTransportProvider).totalTimeout;
    Duration left() => limit - elapsed.elapsed;
    state = state.copyWith(refreshing: {...state.refreshing, owner});
    try {
      final wait = left() < letOutWait ? left() : letOutWait;
      if (!await _isLetOutWithin(wait) || !ref.mounted || !stillWanted()) {
        return first;
      }
      final again = await _askProvider(owner, letThrough: null).timeout(left());
      return _answerOf(owner, again);
    } on TimeoutException {
      return first;
    } finally {
      if (ref.mounted) _endRefreshing({owner});
    }
  }

  Future<bool> _isLetOutWithin(Duration limit) async {
    final letOut = Completer<void>();
    final watch = ref.container.listen(windowsDownloadsKnownToPassProvider, (
      _,
      isKnownToPass,
    ) {
      if (isKnownToPass && !letOut.isCompleted) letOut.complete();
    }, fireImmediately: true);
    try {
      await letOut.future.timeout(limit);
      return true;
    } on TimeoutException {
      return false;
    } finally {
      watch.close();
    }
  }

  /// Completes once no connect or disconnect is under way.
  Future<void> connectionSettled() async {
    final settled = Completer<void>();
    final watch = ref.container.listen(connectionPhaseProvider, (_, phase) {
      switch (phase) {
        case ConnectionPhase.connecting ||
            ConnectionPhase.disconnecting ||
            ConnectionPhase.switching:
          break;
        case ConnectionPhase.disconnected ||
            ConnectionPhase.connected ||
            ConnectionPhase.error:
          if (!settled.isCompleted) settled.complete();
      }
    }, fireImmediately: true);
    try {
      await settled.future;
    } finally {
      watch.close();
    }
  }

  Future<Result<SavedServer, RepositoryFailure>> deleteServer(
    int serverId,
  ) async {
    final result = await ref
        .read(configRepositoryProvider)
        .deleteServer(serverId);
    switch (result) {
      case Ok():
        await _dropUnreachableSelection();
      case Err():
        break;
    }
    return result;
  }

  /// Deleting a group takes its servers with it, so a selection pointing into
  /// it survives as a row the connect button can no longer reach.
  Future<Result<void, RepositoryFailure>> deleteProvider(int providerId) async {
    final result = await ref
        .read(configRepositoryProvider)
        .deleteProvider(providerId);
    switch (result) {
      case Ok():
        await _dropUnreachableSelection();
      case Err():
        break;
    }
    return result;
  }

  Future<Result<void, RepositoryFailure>> restoreServer(SavedServer server) =>
      ref.read(configRepositoryProvider).restoreServer(server);

  /// One run through the links of every member of [key]'s group, whichever
  /// providers own them. Ping all on the group whose run is open stops it.
  /// Ping all on another group, or on every provider, stops the open run,
  /// waits for it to end and then starts this one. What has arrived is stored,
  /// and the servers not yet measured keep the latency they had.
  Future<Result<void, RepositoryFailure>> measureGroupPings(GroupKey key) {
    if (!ref.mounted) return Future.value(const Ok(null));
    final open = _openRun;
    if (open != null && open.measuring == key) return _stopRun(open);
    final waiting = _nextRun;
    if (waiting is _GroupRequest && waiting.key == key) {
      waiting.automatic = false;
      return waiting.result.future;
    }
    return _queueRun(_GroupRequest(key));
  }

  /// Measures every provider's servers, one provider after another. A second
  /// call stops the run and leaves the providers not yet reached as they were.
  /// A group's run open when this is called is stopped first.
  Future<Result<void, RepositoryFailure>> measureEveryProviderPings() {
    if (!ref.mounted) return Future.value(const Ok(null));
    final open = _openRun;
    if (open is _EveryProviderRequest) return _stopRun(open);
    final waiting = _nextRun;
    if (waiting is _EveryProviderRequest) return waiting.result.future;
    return _queueRun(_EveryProviderRequest());
  }

  Future<Result<void, RepositoryFailure>> measureServerPing(
    SavedServer server,
  ) => measureServersPings([server]);

  void measureServerWhenAddressMoved(
    SavedServer previous,
    SavedServer current,
  ) {
    if (previous.host == current.host && previous.port == current.port) return;
    if (!ref.read(windowsTrafficPastTunnelAllowedProvider)) return;
    unawaited(measureServersPings([current], automatic: true));
  }

  /// The latency of [servers] alone, for one server's «Check ping». A server
  /// the open run is still waiting on gets its result from that run, unless the
  /// app began it by itself: such a run does not look for cut servers, as a
  /// press does. The rest wait for the open run to end, which they never stop,
  /// and run together.
  Future<Result<void, RepositoryFailure>> measureServersPings(
    List<SavedServer> servers, {
    bool automatic = false,
  }) {
    if (!ref.mounted) return Future.value(const Ok(null));
    final queuedIds = _queuedServerIds;
    if (!automatic && servers.any((server) => queuedIds.contains(server.id))) {
      _nextServers?.automatic = false;
    }
    final joinsOpenRun = automatic || !(_openRun?.automatic ?? false);
    final awaited =
        joinsOpenRun
            ? {...state.pingingServers, ...ref.read(pingRunsProvider).waiting}
            : queuedIds;
    final measured = [
      for (final server in servers)
        if (!awaited.contains(server.id)) server,
    ];
    if (measured.isEmpty) return Future.value(const Ok(null));

    state = state.copyWith(
      pingingServers: {
        ...state.pingingServers,
        for (final server in measured) server.id,
      },
    );
    final queued = _nextServers ??= _ServersRequest()..automatic = automatic;
    queued.automatic &= automatic;
    queued.servers.addAll(measured);
    unawaited(_driveRuns());
    return queued.result.future.then(
      (result) =>
          !automatic &&
                  measured.every((server) => queued.leftOut.contains(server.id))
              ? _everyServerLeftOut
              : result,
    );
  }

  Set<int> get _queuedServerIds => {
    for (final server in _nextServers?.servers ?? const <SavedServer>[])
      server.id,
  };

  /// A run that starts ahead of a queued «Check ping» measures [serverIds]
  /// itself, so the check no longer asks for them and the rows keep one loader.
  void _dropQueuedChecks(Set<int> serverIds) {
    final queued = _nextServers;
    if (queued == null) return;
    final dropped = {
      for (final server in queued.servers)
        if (serverIds.contains(server.id)) server.id,
    };
    if (dropped.isEmpty) return;
    queued.servers.removeWhere((server) => dropped.contains(server.id));
    if (queued.servers.isEmpty) {
      _dismiss(queued);
      _nextServers = null;
    }
    state = state.copyWith(
      pingingServers: {...state.pingingServers}..removeAll(dropped),
    );
  }

  /// Answers the presses of a run that will not open.
  void _dismiss(_PingRequest? request) {
    if (request != null && !request.result.isCompleted) {
      request.result.complete(const Ok(null));
    }
  }

  /// Asks the open run to end, and answers once it has. A second ask while the
  /// stop is under way waits for the same end.
  Future<Result<void, RepositoryFailure>> _stopRun(_PingRequest open) async {
    _beginStop(open);
    try {
      await open.result.future;
    } on Object {
      // The run's own caller hears of its failure.
    }
    return const Ok(null);
  }

  void _beginStop(_PingRequest open) {
    if (open.stopping) return;
    open.stopping = true;
    open.session?.stop();
  }

  /// Makes [request] the run to open next, in place of one still waiting, and
  /// stops the run in progress. A run of «Check ping» is let finish, since the
  /// user asked for it.
  Future<Result<void, RepositoryFailure>> _queueRun(_PingRequest request) {
    _dismiss(_nextRun);
    _nextRun = request;
    final open = _openRun;
    switch (open) {
      case final _GroupRequest run:
        _beginStop(run);
      case final _EveryProviderRequest run:
        _beginStop(run);
      case final _ServersRequest run when run.onAnswer != null:
        _beginStop(run);
      case _ServersRequest() || null:
        break;
    }
    unawaited(_driveRuns());
    return request.result.future;
  }

  /// Opens the runs that wait, one after another: a group's or every
  /// provider's before «Check ping», which the user asked of a server in
  /// particular. Nothing else opens a run, so two presses can never open two.
  Future<void> _driveRuns() async {
    if (_driving) return;
    _driving = true;
    try {
      while (ref.mounted) {
        final _PingRequest? request;
        if (_nextRun case final next?) {
          request = next;
          _nextRun = null;
        } else if (_nextServers case final servers?) {
          request = servers;
          _nextServers = null;
        } else {
          return;
        }
        _openRun = request;
        try {
          request.result.complete(await _run(request));
        } on Object catch (error, stackTrace) {
          request.result.completeError(error, stackTrace);
        } finally {
          _openRun = null;
        }
      }
    } finally {
      _driving = false;
    }
  }

  Future<Result<void, RepositoryFailure>> _run(_PingRequest request) =>
      switch (request) {
        _GroupRequest(:final key) => _startGroupPing(key, request),
        _EveryProviderRequest() => _measureEveryProvider(request),
        _ServersRequest() => _measureServers(request),
      };

  Future<Result<void, RepositoryFailure>> _measureServers(
    _ServersRequest request,
  ) async {
    final ids = {for (final server in request.servers) server.id};
    final session = request.session = _GroupPingSession();
    try {
      return await _measureLinks(
        request.servers,
        session: session,
        automatic: request.automatic,
        onAnswer: request.onAnswer,
        onLeftOut: (serverIds) {
          request.leftOut = serverIds;
          state = state.copyWith(
            pingingServers: {...state.pingingServers}
              ..removeAll(serverIds.difference(_queuedServerIds)),
          );
        },
      );
    } finally {
      session.complete();
      if (ref.mounted) {
        state = state.copyWith(
          pingingServers: {...state.pingingServers}
            ..removeAll(ids.difference(_queuedServerIds)),
        );
      }
    }
  }

  Future<Result<void, RepositoryFailure>> _measureEveryProvider(
    _EveryProviderRequest request,
  ) async {
    final runs = ref.read(pingRunsProvider.notifier);
    state = state.copyWith(pingingEveryProvider: true);
    try {
      final List<ProviderWithServers> groups;
      try {
        groups = await ref.read(configRepositoryProvider).loadProviders();
      } on StoreFailure catch (failure) {
        return Err(StoreUnavailable(failure));
      }

      runs.beginEvery(
        groups.fold(0, (sum, group) => sum + group.servers.length),
      );
      var isAnyMeasured = false;
      var isAnyLeftOut = false;
      for (final group in groups) {
        if (request.stopping || !ref.mounted) break;
        final measured = await _startGroupPing(
          ProviderGroupKey(group.provider.id),
          request,
        );
        if (request.stopping || !ref.mounted) break;
        switch (measured) {
          case Err(failure: KillSwitchHolding()):
            isAnyLeftOut = true;
          case Err():
            return measured;
          case Ok():
            isAnyMeasured |= group.servers.isNotEmpty;
        }
      }
      return isAnyLeftOut && !isAnyMeasured
          ? const Err(KillSwitchHolding())
          : const Ok(null);
    } finally {
      runs.endEvery();
      if (ref.mounted) {
        state = state.copyWith(pingingEveryProvider: false);
      }
    }
  }

  Future<Result<void, RepositoryFailure>> _startGroupPing(
    GroupKey key,
    _PingRequest request,
  ) async {
    if (!ref.mounted) return const Ok(null);

    final session = _GroupPingSession();
    final runs = ref.read(pingRunsProvider.notifier);
    request.measuring = key;
    request.session = session;
    _openSessions.add(session);
    unawaited(
      session.done.future.whenComplete(() => _openSessions.remove(session)),
    );
    runs.beginGroup(key);
    if (ref.mounted) {
      state = state.copyWith(pinging: {...state.pinging, key});
    }
    try {
      final List<SavedServer> servers;
      final configs = ref.read(configRepositoryProvider);
      try {
        servers = switch (key) {
          ProviderGroupKey(:final providerId) =>
            (await configs.loadProvider(providerId))?.servers ?? const [],
          FavouritesGroupKey() =>
            serverGroupFor(key, await configs.loadProviders())?.servers ??
                const [],
        };
      } on StoreFailure catch (failure) {
        return Err(StoreUnavailable(failure));
      }
      if (!ref.mounted || session.stopRequested || servers.isEmpty) {
        return const Ok(null);
      }
      final measured = {for (final server in servers) server.id};
      runs.setServers(key, measured);
      if (!request.automatic) _dropQueuedChecks(measured);
      return await _measureLinks(
        servers,
        session: session,
        automatic: request.automatic,
        onArrived:
            (pings) =>
                runs.arrived(key, [for (final ping in pings) ping.serverId]),
        onLeftOut: (serverIds) => runs.arrived(key, serverIds),
      );
    } finally {
      request.measuring = null;
      request.session = null;
      session.complete();
      runs.endGroup(key);
      if (ref.mounted) {
        state = state.copyWith(pinging: {...state.pinging}..remove(key));
      }
    }
  }

  /// One run through the links of [servers], each on the engine a connect to it
  /// alone would take: under Auto the core picks xray for a link that xray
  /// refuses as unsafe and mihomo carries. What arrives is shown from
  /// memory a few times a second, through [onArrived] and the unstored
  /// results, and the store is written once with all of it when the run ends:
  /// every write to the servers re-reads them. A refusal that delivered
  /// nothing writes nothing, so the badges keep what they showed; results that
  /// arrived before a failure are written.
  ///
  /// Under a kill switch with no VPN up, a server whose link may have the core
  /// ask anybody but the server itself and a DNS server for its name
  /// ([holdsOnlyHarmlessSettings]) is left as not measured: [onLeftOut] hears of
  /// it before the others are asked, so its row stops waiting. A press that
  /// leaves out every server is answered by [_everyServerLeftOut]. One without
  /// encryption is asked: the ping shows on the way nothing but the ping address.
  Future<Result<void, RepositoryFailure>> _measureLinks(
    List<SavedServer> requested, {
    required _GroupPingSession session,
    required bool automatic,
    void Function(Iterable<ServerPing> pings)? onArrived,
    void Function()? onAnswer,
    void Function(Set<int> serverIds)? onLeftOut,
  }) async {
    final vpn = ref.read(vpnServiceProvider);
    final AppPreferences preferences;
    try {
      preferences = await ref.read(settingsRepositoryProvider).read();
    } on StoreFailure catch (failure) {
      return Err(StoreUnavailable(failure));
    }
    final pinned = engineFor(preferences.engineMode);
    final engines =
        pinned == null || onAnswer != null
            ? await vpn.enginesCarrying([
              for (final server in requested) server.rawLink,
            ], preferences.engineMode)
            : const <String, VpnEngine>{};
    if (!ref.mounted ||
        session.stopRequested ||
        automatic && !ref.read(windowsTrafficPastTunnelAllowedProvider)) {
      return const Ok(null);
    }
    var servers =
        onAnswer != null
            ? [
              for (final server in requested)
                if (engines.containsKey(server.rawLink)) server,
            ]
            : requested;
    final isPastTunnelAllowed = ref.read(
      windowsTrafficPastTunnelAllowedProvider,
    );
    if (!isPastTunnelAllowed ||
        defaultTargetPlatform == TargetPlatform.windows &&
            ref.read(windowsKillSwitchProvider).on) {
      final harmless = [
        for (final server in servers)
          if (holdsOnlyHarmlessSettings(server.rawLink)) server,
      ];
      if (isPastTunnelAllowed) {
        session.asksOthers = harmless.length < servers.length;
      } else {
        servers = harmless;
      }
    }
    if (servers.length < requested.length) {
      onLeftOut?.call(
        {for (final server in requested) server.id}
          ..removeAll([for (final server in servers) server.id]),
      );
    }
    if (servers.isEmpty) {
      return automatic || requested.isEmpty
          ? const Ok(null)
          : _everyServerLeftOut;
    }

    final unstored = ref.read(unstoredPingsProvider.notifier);
    final arriving = _ArrivingPings(
      servers: servers,
      window: pingShowWindow,
      onAnswer: onAnswer,
      save: ref.read(configRepositoryProvider).savePings,
      mounted: () => ref.mounted,
      cancelGrace: pingCancelGrace,
      done: session.done,
      onArrived: (pings) {
        if (onAnswer == null) unstored.add(pings);
        onArrived?.call(pings);
      },
      onWritten: (serverIds, {required stored}) {
        try {
          if (stored) {
            unstored.markStored(serverIds);
          } else {
            unstored.discard(serverIds);
          }
        } on Object {
          // The container was disposed with the controller.
        }
      },
    );
    _openArrivals.add(arriving);
    unawaited(
      arriving.finished.whenComplete(() => _openArrivals.remove(arriving)),
    );
    session.attach(arriving);
    if (session.stopRequested) {
      arriving.stop();
      return const Ok(null);
    }
    final links = [for (final server in servers) server.rawLink];
    final probeUrl = preferences.effectiveProbeAddress;
    final anyEngine = engines.values.firstOrNull;
    return arriving.collect(
      anyEngine == null
          ? vpn.measurePings(
            links,
            engine: pinned,
            probeUrl: probeUrl,
            checkCut: !automatic && onAnswer == null,
          )
          : vpn.measurePingsOnEngines(
            // What no engine carries fails on either.
            [for (final link in links) (link, engines[link] ?? anyEngine)],
            probeUrl: probeUrl,
            checkCut: !automatic && onAnswer == null,
          ),
    );
  }

  /// The answer to a press whose servers the kill switch lets nobody ping. A
  /// session that lost its link stands all the same, so it is told nothing.
  Result<void, RepositoryFailure> get _everyServerLeftOut =>
      ref.mounted &&
              ref.read(windowsKillSwitchProvider).on &&
              !ref.read(windowsAutomaticTrafficAllowedProvider)
          ? const Err(KillSwitchHolding())
          : const Ok(null);

  bool get _windowsKillSwitchHolds => ref.read(windowsKillSwitchHoldsProvider);

  /// The kill switch is on while a connect or a disconnect runs, so a download
  /// has no way until it ends.
  bool get _connectionDecidesTheWay =>
      !ref.read(windowsAutomaticTrafficAllowedProvider) &&
      ref.read(windowsKillSwitchProvider).on &&
      !_windowsKillSwitchHolds;

  ServiceResume get _resume => ref.read(serviceResumeProvider.notifier);

  SessionStart get _starts => ref.read(sessionStartProvider.notifier);

  /// Whether a disconnect, another start or the end of the app came over the
  /// start that read [cancelsAtStart].
  bool _wasInterrupted(int cancelsAtStart) =>
      !ref.mounted || _starts.cancelledSince(cancelsAtStart);

  /// A press while a start is being prepared joins it. Ending one is a
  /// [disconnect], which the press made on Connecting asks for.
  Future<Result<void, ConnectFailure>> connect() {
    final attempted = _resume.end();
    return _bringingGeoFiles(
      _connectSelection(previousAttempt: attempted, enablesService: true),
    );
  }

  /// [connect] for a press that found a proxy mode chosen, so no disclosure
  /// stood before it. With VPN chosen by the time it starts, it needs the
  /// consent to be there already.
  Future<Result<void, ConnectFailure>> connectWithoutDisclosure() {
    final attempted = _resume.end();
    return _bringingGeoFiles(
      _connectSelection(
        previousAttempt: attempted,
        enablesService: true,
        disclosed: false,
      ),
    );
  }

  /// For a start decided away from Home, the system's or the one after the
  /// service came back: the selection is read from the store here, since
  /// nothing may have restored it into state yet. [pressed] says a person
  /// asked for it, on the tile or the shortcut. [proxyRefusal] is what a
  /// start that only a VPN can answer returns where a proxy mode is chosen,
  /// and [vpnRefusal] what one decided for a proxy returns where the VPN is.
  Future<Result<void, ConnectFailure>> connectStoredSelection({
    bool allowElevation = true,
    ConnectFailure? proxyRefusal,
    ConnectFailure? vpnRefusal,
    bool pressed = false,
  }) {
    final start = _connectSelection(
      allowElevation: allowElevation,
      proxyRefusal: proxyRefusal,
      vpnRefusal: vpnRefusal,
    );
    return pressed ? _bringingGeoFiles(start) : start;
  }

  Future<Result<void, ConnectFailure>> _connectSelection({
    Future<bool>? previousAttempt,
    bool allowElevation = true,
    bool enablesService = false,
    bool disclosed = true,
    ConnectFailure? proxyRefusal,
    ConnectFailure? vpnRefusal,
  }) {
    final underway = _startUnderway;
    if (underway != null && _starts.pending) return underway;
    final stopping = _stopping;
    _requestedChoice = state.selection;
    return _startUnderway = _asOneStart(replaces: false, (
      cancelsAtStart,
    ) async {
      if (!await _stopDone(stopping, cancelsAtStart)) return const Ok(null);
      if (_wasInterrupted(cancelsAtStart)) return const Ok(null);
      if (previousAttempt != null) {
        final cameUp = await previousAttempt;
        if (!ref.mounted) return const Ok(null);
        if (cameUp && _sessionIsUp) {
          // The attempt this press took over from was cancelled before it could
          // settle its record.
          if (!_wasInterrupted(cancelsAtStart)) {
            ref.read(activeConnectionProvider).settled();
          }
          return const Ok(null);
        }
      }
      if (state.selection == null) {
        await (_selectionRestore ?? _readSelection());
        if (!ref.mounted) return const Ok(null);
      }
      await _settleDefault();
      if (_wasInterrupted(cancelsAtStart) || _fellBack) {
        return const Ok(null);
      }
      return _startTunnel(
        state.selection,
        cancelsAtStart: cancelsAtStart,
        allowElevation: allowElevation,
        enablesService: enablesService,
        disclosed: disclosed,
        proxyRefusal: proxyRefusal,
        vpnRefusal: vpnRefusal,
      );
    });
  }

  /// Waits for [stopping]. False when it failed and left its session up, which
  /// answers the start that waited: the choice goes back to what that session
  /// runs on, and whoever asked for the stop reports the failure.
  Future<bool> _stopDone(Future<void>? stopping, int cancelsAtStart) async {
    try {
      await stopping;
      return true;
    } catch (_) {
      if (!ref.mounted) return false;
      if (!_sessionIsUp) return true;
      final running = ref.read(activeConnectionProvider).selection;
      if (running != null &&
          running != state.selection &&
          !_starts.cancelledSince(cancelsAtStart)) {
        await _select(running);
      }
      return false;
    }
  }

  /// Whether the choice a waiting start was asked for has gone and the app put
  /// another in its place. A pick made meanwhile takes the start over instead.
  bool get _fellBack {
    final choice = _requestedChoice;
    return choice != null && !(state.selection?.sameSessionAs(choice) ?? false);
  }

  /// Ends a start that waits for a stop when nothing is left of the choice it
  /// was asked for. Whoever asked for the stop reports how that goes.
  void _endWaitingStart() {
    if (_stopping != null && _starts.pending) _endSession().ignore();
  }

  /// Holds [start] as the start under way until it answers, unless another
  /// takes over or a disconnect ends it.
  Future<Result<void, ConnectFailure>> _asOneStart(
    Future<Result<void, ConnectFailure>> Function(int cancelsAtStart) start, {
    required bool replaces,
  }) async {
    final starts = _starts;
    _stopAutoPing();
    final cancelsAtStart = starts.begin(replaces: replaces);
    try {
      final result = await start(cancelsAtStart);
      if (replaces &&
          result is Err &&
          ref.mounted &&
          starts.pending &&
          !starts.cancelledSince(cancelsAtStart)) {
        ref.read(switchChromeProvider.notifier).dismiss();
      }
      if (result case Err(
        :final failure,
      ) when ref.mounted && !starts.cancelledSince(cancelsAtStart)) {
        _standingFailure.tell(failure);
      }
      return result;
    } finally {
      if (ref.mounted && !starts.cancelledSince(cancelsAtStart)) {
        starts.end(cancelsAtStart);
        _startUnderway = null;
      }
    }
  }

  /// The tunnel is recorded before the core is asked rather than after: the
  /// core answers a failed handshake through the status stream, and that
  /// arrives while this call is still awaiting.
  Future<Result<void, ConnectFailure>> _startTunnel(
    ServerSelection? selection, {
    required int cancelsAtStart,
    bool allowElevation = true,
    bool enablesService = false,
    bool replaces = false,
    bool disclosed = true,
    ConnectFailure? proxyRefusal,
    ConnectFailure? vpnRefusal,
    bool forChange = false,
    bool keepsRules = false,
    bool whileSilent = false,
  }) async {
    _requestedChoice = selection;
    final active = ref.read(activeConnectionProvider);
    // A throw would otherwise leave the record standing with no status event
    // coming to clear it, and every later delete of that server is refused.
    try {
      final result =
          selection == null
              ? const Err<void, ConnectFailure>(NothingSelected())
              : await _connect(
                selection,
                active,
                cancelsAtStart: cancelsAtStart,
                allowElevation: allowElevation,
                enablesService: enablesService,
                replaces: replaces,
                disclosed: disclosed,
                proxyRefusal: proxyRefusal,
                vpnRefusal: vpnRefusal,
                keepsRules: keepsRules,
                asksFirst: !forChange,
                whileSilent: whileSilent,
              );
      if (_wasInterrupted(cancelsAtStart)) return const Ok(null);
      switch (result) {
        case Err(failure: VpnConsentMissing() || RulesWouldBeLost()):
          active.preparationEnded();
        // Its port or its login may be the change, and the settings would show
        // one the running listener does not have. A failure that is no cause of
        // a missing VPN leaves the person without one here.
        case Err(:final failure)
            when forChange &&
                _sessionIsUp &&
                active.proxy != null &&
                !whileSilent &&
                (failure.keepsRunningSession || failure.cause != null):
          await _endFailedStart(active, cancelsAtStart, replaces: replaces);
          if (failure.cause == null) return const Err(TunnelSetupFailed());
        case Err(failure: KillSwitchBlocksProxy() || AlwaysOnRequiresTunnel())
            when _sessionIsUp:
        case Err(failure: RuleUnbuildable()) when _sessionIsUp:
          active.preparationEnded();
        // The person has not left the running session for another.
        case Err(:final failure)
            when forChange && _sessionIsUp && !failure.keepsRunningSession:
          active.preparationEnded();
        case Err(failure: ReplaceRefused()) || Err(failure: SwitchFailed()):
        case Err(failure: SwitchUnconfirmed() || SwitchSuperseded()):
        case Err(failure: SwitchRecordNotSaved()):
        case Err(failure: SwitchSessionEnded()) ||
            Err(failure: StartCancelled()):
          break;
        case Err():
          await _endFailedStart(active, cancelsAtStart, replaces: replaces);
        case Ok():
          break;
      }
      return result;
    } catch (error) {
      // The app was closed in the middle, and nobody is left to tell.
      if (!ref.mounted) return const Ok(null);
      await _endFailedStart(active, cancelsAtStart, replaces: replaces);
      if (!forChange) rethrow;
      return Err(TunnelSetupFailed(cause: error.runtimeType.toString()));
    }
  }

  /// A replace that failed for a reason the running session does not outlive
  /// ends as a failed connect does: one the app refused before the core was
  /// asked would leave the old session running on a server or on proxy settings
  /// the user has left, so it is stopped. A fresh start that fails over a
  /// session has lost to another isolate's, whose record is not this one's to
  /// clear.
  Future<void> _endFailedStart(
    ActiveConnection active,
    int cancelsAtStart, {
    required bool replaces,
  }) async {
    if (_starts.cancelledSince(cancelsAtStart)) return;
    if (!replaces && _sessionIsUp) {
      active
        ..replaceRefused()
        ..preparationEnded();
      return;
    }
    if (replaces && _sessionIsUp) {
      await ref.read(vpnServiceProvider).disconnect();
      if (_wasInterrupted(cancelsAtStart)) return;
    }
    active.ended();
  }

  bool _leftSilent = false;

  void _stopAutoPing() {
    if (_openRun case final _ServersRequest run when run.onAnswer != null) {
      _beginStop(run);
    }
  }

  Future<bool> othersAnswer(Ref attempt) async {
    final active = ref.read(activeConnectionProvider);
    final choice = active.selection;
    final handed = active.handedOver?.toSet();
    if (choice == null || handed == null || _openRun != null) return false;
    try {
      final groups = await ref.read(configRepositoryProvider).loadProviders();
      if (!attempt.mounted || !ref.mounted || _openRun != null) return false;
      if (choice != state.selection || !active.confirmed) return false;
      final others = [
        for (final group in storedServersOf(choice, groups))
          for (final server in group.servers)
            if (!handed.contains(server.id)) server,
      ]..shuffle();
      if (others.isEmpty) return false;
      final remove = attempt.onDispose(_stopAutoPing);
      const limit = Duration(seconds: 30);
      return await _firstAnswers(others, limit).whenComplete(remove);
    } on StoreFailure {
      return false;
    }
  }

  Future<bool> _firstAnswers(List<SavedServer> servers, Duration within) async {
    final request = _ServersRequest()..servers.addAll(servers);
    var answers = 0;
    final shortWait = Timer(const Duration(seconds: 2), () {
      if (answers > 0) _beginStop(request);
    });
    final limit = Timer(within, () => _beginStop(request));
    request.onAnswer = () {
      if (++answers >= autoPoolSize || !shortWait.isActive) _beginStop(request);
    };
    try {
      return await _queueRun(request) is Ok && answers > 0;
    } on Object {
      // A ping failure must never end the session being replaced.
      return false;
    } finally {
      shortWait.cancel();
      limit.cancel();
    }
  }

  /// [cancelsAtStart] is read before the caller's first wait, so a disconnect
  /// or a takeover anywhere in the preparation starts nothing.
  Future<Result<void, ConnectFailure>> _connect(
    ServerSelection selection,
    ActiveConnection active, {
    required int cancelsAtStart,
    required bool allowElevation,
    bool enablesService = false,
    required bool replaces,
    required bool disclosed,
    required ConnectFailure? proxyRefusal,
    required ConnectFailure? vpnRefusal,
    bool keepsRules = false,
    bool asksFirst = false,
    bool whileSilent = false,
    bool answeredAfterLoss = false,
    bool asked = false,
    _GeoFilesAttempt? forGeoFiles,
  }) async {
    bool stillCurrent() => !_wasInterrupted(cancelsAtStart);
    final joins = _joinCount;
    Future<Result<void, ConnectFailure>> rebuild() {
      if (!stillCurrent()) return Future.value(const Ok(null));
      if (forGeoFiles != null) {
        forGeoFiles.putOff = true;
        return Future.value(const Err(StartCancelled()));
      }
      return _connect(
        _joinCount == joins ? selection : _requestedChoice ?? selection,
        active,
        cancelsAtStart: cancelsAtStart,
        allowElevation: allowElevation,
        enablesService: enablesService,
        replaces: replaces,
        disclosed: disclosed,
        proxyRefusal: proxyRefusal,
        vpnRefusal: vpnRefusal,
        keepsRules: keepsRules,
        asksFirst: asksFirst,
        whileSilent: whileSilent,
        answeredAfterLoss: answeredAfterLoss,
        asked: asked,
      );
    }

    final List<ProviderWithServers> groups;
    try {
      groups = await ref.read(configRepositoryProvider).loadProviders();
    } on StoreFailure {
      return const Err(ConfigsUnreadable());
    }

    // Routing, DNS and geo are in the same encrypted store the configs came
    // from, so a read that fails here is the same unavailability, not a
    // settings-specific one.
    final AppPreferences preferences;
    final List<RuleGroupWithRules> ruleGroups;
    try {
      preferences = await _startPreferences();
      ruleGroups = await ref.read(ruleRepositoryProvider).loadGroups();
    } on StoreFailure {
      return const Err(ConfigsUnreadable());
    }
    if (preferences.sessionProxy != null) {
      if (proxyRefusal != null) return Err(proxyRefusal);
    } else if (vpnRefusal != null) {
      return Err(vpnRefusal);
    } else if (await _lacksVpnConsent(
      active,
      replaces: replaces,
      disclosed: disclosed,
    )) {
      // The next Connect reads the grant again and shows the disclosure.
      if (ref.mounted) ref.invalidate(vpnConsentProvider);
      return const Err(VpnConsentMissing());
    }

    final parse = ref.read(storedLinkCacheProvider).parse;
    final built = connectPoolFor(
      selection,
      groups,
      xrayBalancerStrategy: preferences.xrayBalancerStrategy,
      mihomoBalancerStrategy: preferences.mihomoBalancerStrategy,
      parse: parse,
    );
    if (joins != _joinCount) return rebuild();
    if (built == null) return Err(_emptyPoolFailure(selection, groups));
    var available = const <VpnEngine>{};
    var verdicts = LinkVerdicts.empty;
    var fingerprint = built.fingerprint;
    if (selection is! SelectedServer) {
      final vpn = ref.read(vpnServiceProvider);
      if (vpn.coreUnavailable) return const Err(CoreUnavailable());
      available = await vpn.availableEngines();
      fingerprint = built.fingerprint ?? preferences.tlsFingerprint;
      final checked = await vpn.ensureLinkVerdicts(
        [for (final pooled in built.servers) pooled.parsed.rawLink],
        fingerprints: [fingerprint],
      );
      switch (checked) {
        case Ok(:final value):
          verdicts = value;
        case Err():
          return !stillCurrent()
              ? const Ok(null)
              : const Err(LinkCheckFailed());
      }
    }
    final pool = poolHandedOver(
      built,
      selection,
      available: available,
      mode: preferences.engineMode,
      verdicts: verdicts,
      fingerprint: fingerprint,
      afterLoss: whileSilent || answeredAfterLoss,
      asked: asked,
    );
    // A record made after the disconnect would refuse deletes with no session
    // and forget that the user disconnected.
    if (!stillCurrent()) return const Ok(null);
    if (joins != _joinCount) return rebuild();
    if (pool == null) {
      return Err(
        NoEngineCarriesGroup(
          pinnedEngine: pinRefusing(
            [for (final pooled in built.servers) pooled.parsed],
            available,
            preferences.engineMode,
            verdicts: verdicts,
            fingerprint: fingerprint,
          ),
        ),
      );
    }
    if (asksFirst && selection is! SelectedServer) {
      final ask = serversToAsk(
        built,
        pool,
        ref.read(clockProvider)(),
        afterLoss: _leftSilent,
        pinned: engineFor(preferences.engineMode),
        available: available,
        verdicts: verdicts,
        fingerprint: fingerprint,
      );
      final open = _openRun;
      if (ask.isNotEmpty && open != null) {
        await _stopRun(open);
        return rebuild();
      }
      asksFirst = false;
      if (ask.isNotEmpty) {
        if (await _firstAnswers(ask, const Duration(seconds: 6)) &&
            stillCurrent()) {
          asked = true;
          answeredAfterLoss = _leftSilent;
          _leftSilent = false;
        }
        return rebuild();
      }
    }
    active.preparing(pool.serverIds);

    // From here on a delete of these servers is refused. One made since the
    // configs were read leaves a pool that has to be built again.
    final Set<int> saved;
    try {
      saved = {
        for (final group
            in await ref.read(configRepositoryProvider).loadProviders())
          for (final server in group.servers) server.id,
      };
    } on StoreFailure {
      return const Err(ConfigsUnreadable());
    }
    if (!stillCurrent()) return const Ok(null);
    if (joins != _joinCount || !saved.containsAll(pool.serverIds)) {
      return rebuild();
    }

    final scope = serverScopeOf(selection, pool);

    final SessionGeo geo;
    final List<RuleGroupWithRules> resolved;
    switch (await _prepareGeo(ruleGroups, scope)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        geo = value.geo;
        resolved = value.resolved;
    }

    if (!stillCurrent()) return const Ok(null);
    final countedGroups = await withoutIdleAppRules(
      ruleGroups,
      ref.read(installedAppsSourceProvider),
    );
    if (!stillCurrent()) return const Ok(null);
    final ruleIds = {
      for (final group in resolved)
        for (final rule in group.rules) rule.id,
    };
    String digest(VpnEngine? engine, bool Function(RoutingRule rule) runs) =>
        routingDigest(
          groups: countedGroups,
          scope: scope,
          preferences: preferences,
          providers: groups,
          serverIds: pool.serverIds,
          mode: preferences.connectionMode,
          engine: engine,
          runs: runs,
        );
    bool carried(RoutingRule rule) => ruleIds.contains(rule.id);
    final geoLists = geo.lists;
    var routing = SessionRouting(
      scope: scope,
      digest: digest(null, carried),
      geoLists: geoLists,
    );

    final running = active.routing;
    if (whileSilent && running != null) {
      final before = groupsInForce(groups: ruleGroups, scope: running.scope);
      if (!before.every(geo.included.contains)) {
        return const Err(RulesWouldBeLost());
      }
    }
    // Without another change, mended files are all there is to reconnect for, and
    // each has to be mended: one that is bad every time costs no reconnect.
    final onlyMends = digest(running?.engine, carried) == running?.digest;
    var inPlaceOf = forGeoFiles?.mark;
    final rules = geo.against(
      running,
      out: ref.read(vpnServiceProvider).unreadGeoLists ?? const {},
    );
    if (keepsRules || forGeoFiles != null) {
      if (rules == null) return const Err(RulesWouldBeLost());
      if (rules.movesFile || onlyMends && !whileSilent) {
        inPlaceOf ??=
            preferences.sessionProxy == null
                ? await active.recordedSessionMark()
                : null;
        if (!stillCurrent()) return const Ok(null);
        if (inPlaceOf == null) return const Err(RulesWouldBeLost());
      }
    }
    var onOtherEngine = false;
    // What the app would reconnect with by itself, held against what the running
    // session has, or kept for when the files of this one have come.
    AwaitedGeoFiles? taken;
    final proxy = preferences.sessionProxy;
    final inCore = Completer<void>();
    var startAccepted = false;
    var recordRefused = false;
    GeoWarning? geoWarning;
    CatchAll? sessionCatchAll;
    try {
      final answer = await ref
          .read(vpnServiceProvider)
          .connect(
            servers: [for (final pooled in pool.servers) pooled.parsed],
            notification: notificationTexts(t, proxy: proxy),
            xrayBalancerStrategy: pool.xrayBalancerStrategy,
            mihomoBalancerStrategy: pool.mihomoBalancerStrategy,
            fingerprint: pool.fingerprint,
            groups: resolved,
            scope: scope,
            preferences: preferences,
            geoAssetsDir: geo.assets?.directory ?? '',
            geoRuleIdsWithoutFile: geo.ruleIdsWithoutFile,
            providers: groups,
            allowElevation: allowElevation,
            enablesService: enablesService,
            replace: replaces,
            inPlaceOf: inPlaceOf,
            mayLack:
                inPlaceOf == null
                    ? null
                    : {...rules!.mayLack, if (!onlyMends) ...rules.mends},
            onAssembled: (catchAll, engine, routes) {
              geoWarning = geo.warningUnder(catchAll);
              sessionCatchAll = catchAll;
              if (forGeoFiles != null || geo.waitsForFile) {
                taken = AwaitedGeoFiles(
                  asked: digest(engine, (_) => true),
                  connection: connectionDigest(
                    pool: pool,
                    fingerprint: pool.fingerprint,
                    preferences: preferences,
                    groups: ruleGroups,
                    scope: scope,
                    providers: groups,
                    parse: parse,
                  ),
                  engine: engine.name,
                  carried: carriedRules(
                    groups: ruleGroups,
                    scope: scope,
                    ruleIds: ruleIds,
                    routes: routes,
                  ),
                );
              }
              routing = SessionRouting(
                scope: scope,
                digest: digest(engine, carried),
                awaited: geo.waitsForFile ? taken : null,
                engine: engine,
                geoLists: geoLists,
              );
            },
            confirmStart: () async {
              await _startInCore;
              if (!stillCurrent()) return false;
              final stands =
                  await ref.read(vpnServiceProvider).systemStartStands();
              if (!stillCurrent()) return false;
              // The plugin refuses both, a cancelled system start and a start
              // over another isolate's session (BUSY), but only after the
              // record: it would forget the disconnect or replace that
              // session's.
              final recovered =
                  whileSilent &&
                  (ref.read(deviceOfflineProvider) ||
                      ref.read(reportedStatsProvider)?.linkUp == true ||
                      !active.confirmed);
              if (!stands || (!replaces && _sessionIsUp) || recovered) {
                active.preparationEnded();
                return false;
              }
              // It may refuse a list the running one reads, and only a change in
              // place finds that out beforehand.
              onOtherEngine =
                  keepsRules &&
                  inPlaceOf == null &&
                  geoLists.isNotEmpty &&
                  routing.engine != running?.engine;
              if (onOtherEngine) return false;
              if (forGeoFiles case final attempt?) {
                attempt.putOff = _lostItsSession(attempt);
                if (attempt.putOff ||
                    geo.waitsForFile ||
                    !attempt.awaited.isWidenedBy(taken!)) {
                  return false;
                }
              }
              _startInCore = inCore.future;
              final replacing = replaces && _sessionIsUp;
              final recorded = await active.started(
                pool.serverIds,
                selection: selection,
                proxy: proxy,
                routing: routing,
                replacing: replacing,
                inPlace: inPlaceOf != null,
                switchLinks: {
                  if (replacing)
                    for (final server in pool.servers)
                      server.saved.id: server.saved.rawLink,
                },
                stillCurrent: stillCurrent,
                lastLook: switch (forGeoFiles) {
                  null => null,
                  final attempt => () async {
                    final bool asStored;
                    try {
                      asStored = await _isStillStored(
                        taken!,
                        selection: selection,
                        scope: scope,
                        engine: routing.engine,
                        available: available,
                        verdicts: verdicts,
                      );
                    } on StoreFailure {
                      return false;
                    }
                    if (!stillCurrent()) return false;
                    attempt.putOff = !asStored || _lostItsSession(attempt);
                    return !attempt.putOff;
                  },
                },
              );
              if (!stillCurrent()) {
                if (recorded case Ok(value: ConnectionStartRecord.recorded)) {
                  active.replaceRefused();
                }
                return false;
              }
              switch (recorded) {
                case Err():
                  recordRefused = true;
                case Ok(value: ConnectionStartRecord.recorded):
                  startAccepted = true;
                case Ok(value: ConnectionStartRecord.cancelled):
                  break;
              }
              return startAccepted;
            },
          );
      if (recordRefused) return const Err(SwitchRecordNotSaved());
      if (onOtherEngine) return const Err(RulesWouldBeLost());
      if (answer case Err(failure: RulesWouldBeLost(:final unreadLists))) {
        ref.read(geoPipelineProvider).downloads.refuseLists(unreadLists);
      }
      // Before the next start, which takes the record over, goes to the core.
      switch (answer) {
        case Err(failure: SwitchUnconfirmed(:final requestId))
            when forGeoFiles != null:
          active.geoFilesUnconfirmed(requestId);
        case Err(failure: SwitchSuperseded()) when forGeoFiles != null:
          active.geoFilesUnconfirmed(null);
        // With no session up the status has told of its end already. What is on
        // record then, or where this attempt never got there, can be another's.
        case Err() when forGeoFiles != null:
          if (startAccepted && _sessionIsUp) active.replaceRefused();
        case Err(failure: AlwaysOnRequiresTunnel())
            when startAccepted && _sessionIsUp:
        case Err(failure: KillSwitchBlocksProxy()) when startAccepted:
        case Err(
          failure: ReplaceRefused() || RulesWouldBeLost() || SwitchFailed(),
        ):
          active.replaceRefused();
        case Err(failure: SwitchUnconfirmed(:final requestId)):
          active.switchUnconfirmed(requestId);
        case Err(failure: SwitchSuperseded()):
          active.switchUnconfirmed(null);
        case Err(failure: SwitchSessionEnded() || StartCancelled()):
          active.startEnded();
        case Ok() when startAccepted && _stopping == null:
          active.settled(keepPreparing: !stillCurrent());
          if (stillCurrent()) {
            final sessionWarning = ref.read(sessionGeoWarningProvider.notifier);
            if (geoWarning case final warning?) {
              sessionWarning.raise(warning);
            } else {
              sessionWarning.withdraw();
              if (sessionCatchAll case final catchAll?) {
                _warnOfUnreadLists(geo, catchAll, stillCurrent: stillCurrent);
              }
            }
          }
          if (replaces || proxy != null) await active.recorded;
          if (geo.assets case final assets? when stillCurrent()) {
            _pruneGeo(assets, stillCurrent);
          }
        // The start taking over can be refused before the core, and then only
        // this one knows that nothing runs.
        case Err() when startAccepted && !stillCurrent() && !_sessionIsUp:
          active.startEnded();
        case Ok() || Err():
          break;
      }
      return answer;
    } finally {
      inCore.complete();
    }
  }

  /// Whether the session [attempt] was begun for no longer runs as it did then.
  bool _lostItsSession(_GeoFilesAttempt attempt) =>
      _obstacleToGeoFiles(attempt.session) != null ||
      ref.read(vpnServiceProvider).sessionMark != attempt.mark;

  /// Whether the store still asks for what [taken] was built from. A write
  /// during the preparation leaves both it and the running session behind.
  Future<bool> _isStillStored(
    AwaitedGeoFiles taken, {
    required ServerSelection selection,
    required ServerScope scope,
    required VpnEngine? engine,
    required Set<VpnEngine> available,
    required LinkVerdicts verdicts,
  }) async {
    final settings = ref.read(settingsRepositoryProvider);
    final ruleRepository = ref.read(ruleRepositoryProvider);
    final configs = ref.read(configRepositoryProvider);
    final apps = ref.read(installedAppsSourceProvider);
    AppPreferences preferences;
    List<RuleGroupWithRules> rules;
    List<ProviderWithServers> providers;
    // A write that lands between these reads is missed by those before it.
    var overtaken = false;
    final writes = ref
        .read(appDatabaseProvider)
        .tableUpdates()
        .listen((_) => overtaken = true);
    try {
      do {
        overtaken = false;
        preferences = await settings.read();
        rules = await withoutIdleAppRules(
          await ruleRepository.loadGroups(),
          apps,
        );
        providers = await configs.loadProviders();
      } while (overtaken);
    } finally {
      unawaited(writes.cancel());
    }
    if (!ref.mounted) return false;
    final parse = ref.read(storedLinkCacheProvider).parse;
    final built = connectPoolFor(
      selection,
      providers,
      xrayBalancerStrategy: preferences.xrayBalancerStrategy,
      mihomoBalancerStrategy: preferences.mihomoBalancerStrategy,
      parse: parse,
    );
    if (built == null) return false;
    final pool = poolHandedOver(
      built,
      selection,
      available: available,
      mode: preferences.engineMode,
      verdicts: verdicts,
      fingerprint: built.fingerprint ?? preferences.tlsFingerprint,
    );
    if (pool == null || preferences.sessionProxy != null) return false;
    return taken.asked ==
            routingDigest(
              groups: rules,
              scope: scope,
              preferences: preferences,
              providers: providers,
              serverIds: pool.serverIds,
              mode: preferences.connectionMode,
              engine: engine,
              runs: (_) => true,
            ) &&
        taken.connection ==
            connectionDigest(
              pool: pool,
              fingerprint: pool.fingerprint,
              preferences: preferences,
              groups: rules,
              scope: scope,
              providers: providers,
              parse: parse,
            );
  }

  /// The core names the lists its engine could not read once the session is up,
  /// which can be after the start has been answered.
  void _warnOfUnreadLists(
    SessionGeo geo,
    CatchAll catchAll, {
    required bool Function() stillCurrent,
  }) {
    void tell(Set<String> lists) {
      if (!ref.mounted || !stillCurrent()) return;
      if (geo.warningWithoutLists(lists, catchAll) case final warning?) {
        ref.read(sessionGeoWarningProvider.notifier).raise(warning);
      }
    }

    unawaited(_unreadLists?.cancel());
    final vpn = ref.read(vpnServiceProvider);
    if (vpn.unreadGeoLists case final lists?) return tell(lists);
    _unreadLists = vpn.onUnreadGeoListsChanged.take(1).listen(tell);
  }

  StreamSubscription<Set<String>>? _unreadLists;

  /// The settings a start runs on. A proxy that asks for a login gets one here
  /// where none is stored, before anything is asked of the core.
  Future<AppPreferences> _startPreferences() async {
    final settings = ref.read(settingsRepositoryProvider);
    final stored = await settings.read();
    if (stored.connectionMode != ConnectionMode.proxy ||
        !stored.proxy.auth ||
        stored.proxy.credentials != null) {
      return stored;
    }
    final minted = await settings.ensureProxyCredentials();
    if (minted case Err()) throw const StoreUnwritable();
    return settings.read();
  }

  /// Whether a VPN start has neither the disclosure behind it nor a VPN to take
  /// over from, and Android does not report the consent. A read that did not
  /// answer counts as missing.
  Future<bool> _lacksVpnConsent(
    ActiveConnection active, {
    required bool replaces,
    required bool disclosed,
  }) async {
    final overTunnel = switch (active.heldSession) {
      HeldSession.tunnel || HeldSession.unreported => true,
      HeldSession.proxy || HeldSession.unknown => false,
    };
    if (disclosed || (replaces && overTunnel)) return false;
    return await ref.read(systemPermissionReadsProvider).vpnConsent() != true;
  }

  /// Builds the geo files the session's rules reference ([prepareSessionGeo])
  /// and resolves the rules against them. A rule whose file is missing is left
  /// out of the session, whoever wrote it, and [SessionGeo.warningUnder] says
  /// what the person is told of it. Only a rule no engine takes refuses the
  /// connect.
  Future<
    Result<
      ({SessionGeo geo, List<RuleGroupWithRules> resolved}),
      ConnectFailure
    >
  >
  _prepareGeo(List<RuleGroupWithRules> groups, ServerScope scope) async {
    final geo = await prepareSessionGeo(
      pipeline: () => ref.read(geoPipelineProvider),
      groups: groups,
      scope: scope,
    );
    final resolved = geo.resolve();
    final unbuildable = unbuildableRules(
      groupsInForce(groups: resolved, scope: scope),
    );
    if (unbuildable.isNotEmpty) {
      return Err(RuleUnbuildable(unbuildable.first.id));
    }

    return Ok((geo: geo, resolved: resolved));
  }

  /// Deletes the geo versions beside the one the session runs on. Only for a
  /// start the core has taken: until then the running session, or the one the
  /// core rolls back to, still reads its own version.
  void _pruneGeo(GeoAssets assets, bool Function() stillCurrent) {
    final pipeline = ref.read(geoPipelineProvider);
    unawaited(
      pipeline.pruneStale(
        keep: assets.directory,
        stillCurrent: () => ref.mounted && stillCurrent(),
      ),
    );
    unawaited(
      Future(() async {
        try {
          await pipeline.pruneUnreferencedSources();
        } on StoreFailure {
          // A start from the tile closes the store behind itself. The next one
          // sweeps again.
        }
      }),
    );
  }

  Future<void> disconnect() {
    _leftSilent |= ref.read(linkLostProvider);
    _standingFailure.clear();
    ref.read(activeConnectionProvider).disconnectAsked();
    return _endSessionAs((active) => active.stoppedByUser());
  }

  /// Another VPN app took the tunnel. The session ends, and this process
  /// does not remember a disconnect the user asked for.
  Future<void> takenByAnotherVpn() => _endSession();

  /// The app fell back to a selection nobody picked, so a session lost with its
  /// service is not connected again on it.
  void _endResumeOnFallback() {
    if (_resume.ongoing) unawaited(_endSession());
  }

  Future<void> _endSession() => _endSessionAs((active) => active.ended());

  /// The core stops in its own time, after a start that was in it, so the
  /// record is written only if no start has begun since the stop was asked: a
  /// later start's record is its own.
  Future<void> _endSessionAs(
    void Function(ActiveConnection active) record,
  ) async {
    final stopping = _stopSession(record);
    _stopping = stopping;
    try {
      await stopping;
    } finally {
      if (identical(_stopping, stopping)) _stopping = null;
    }
  }

  Future<void> _stopSession(
    void Function(ActiveConnection active) record,
  ) async {
    unawaited(_resume.end());
    final starts = _starts;
    final vpn = ref.read(vpnServiceProvider);
    // The start call returns once the core accepts it, so a start the core is
    // still making shows only in the status.
    final stopAsked = starts.stop(reported: vpn.status.status);
    _stopAutoPing();
    final active = ref.read(activeConnectionProvider);
    try {
      await vpn.disconnect();
      await vpn.waitForStop();
    } finally {
      starts.end(stopAsked);
    }
    if (!starts.cancelledSince(stopAsked)) record(active);
    await active.recorded;
  }

  /// A store that will not answer leaves the selection standing: this runs
  /// behind a delete that has already reported its own result, and the same
  /// failure reaches the user through the server list's error arm.
  Future<void> _dropUnreachableSelection() async {
    final selection = state.selection;
    if (selection == null) return;

    final List<ProviderWithServers> groups;
    try {
      groups = await ref.read(configRepositoryProvider).loadProviders();
    } on StoreFailure {
      return;
    }
    if (!ref.mounted) return;
    if (state.selection != selection) return;
    if (!_isConnectable(selection, groups)) _endWaitingStart();
    if (!_storeMayKeep(selection, groups)) {
      await _select(null);
      await _settleDefault();
    }
  }

  /// With no choice standing, the selection is Auto across every provider as
  /// soon as any server exists, so Home and Connect never meet «no server»
  /// while one does.
  Future<void> _settleDefault() async {
    if (!_restored || state.selection != null) return;

    final List<ProviderWithServers> groups;
    try {
      groups = await ref.read(configRepositoryProvider).loadProviders();
    } on StoreFailure {
      return;
    }
    if (!ref.mounted || state.selection != null) return;
    _endResumeOnFallback();
    if (!groups.any((group) => group.servers.isNotEmpty)) return;
    await _select(const SelectedAllProviders());
  }

  /// Follows the store after a write that may have moved it. With no choice
  /// standing it settles the default. A refresh, from the screen or the
  /// scheduler, that removed the selected server moved the stored pick to its
  /// group's Auto, and the state follows what the store holds. A tap sets the
  /// state ahead of the store, so a pinned choice is let go only once nothing
  /// backs it: no group holds the server, Favourites holds no server for its
  /// Auto, or a server picked from Favourites is no longer starred.
  Future<void> _followStoredSelection() async {
    final pinned = state.selection;
    if (pinned == null) return _settleDefault();
    final storeMayMoveIt = switch (pinned) {
      SelectedServer() || SelectedBalancer() => true,
      SelectedAllProviders() => false,
    };
    if (!storeMayMoveIt) return;

    final ServerSelection? stored;
    final List<ProviderWithServers> groups;
    try {
      stored = await ref.read(settingsRepositoryProvider).readSelection();
      groups = await ref.read(configRepositoryProvider).loadProviders();
    } on StoreFailure {
      return;
    }
    if (!ref.mounted || state.selection != pinned) return;
    if (stored == pinned) return;
    if (pinned is SelectedServer &&
        pinned.pickedFrom != null &&
        _isConnectable(pinned, groups)) {
      final stillHeld =
          serverGroupFor(
            pinned.pickedFrom!,
            groups,
          )?.servers.any((server) => server.id == pinned.serverId) ??
          false;
      if (!stillHeld) {
        state = state.withSelection(SelectedServer(pinned.serverId));
      }
      return;
    }
    if (_isConnectable(pinned, groups)) return;

    _endWaitingStart();
    _endResumeOnFallback();
    state = state.withSelection(stored);
    await _dropUnreachableSelection();
  }

  Future<Result<void, ConnectFailure>> _select(
    ServerSelection? selection,
  ) async {
    state = state.withSelection(selection);
    final stored = await ref
        .read(settingsRepositoryProvider)
        .setSelection(selection);
    return switch (stored) {
      Ok() => const Ok(null),
      Err() => const Err(SelectionNotSaved()),
    };
  }

  /// A tap during the restore is the newer answer, so a selection already in
  /// state ends it.
  ///
  /// This runs unwatched from `build`, so a store that will not answer is
  /// swallowed rather than raised: it reaches the user through the server
  /// list's error arm, and an unhandled async error on every cold start is
  /// what raising it here would buy.
  Future<void> _restoreSelection() async {
    try {
      int joins;
      do {
        joins = _joinCount;
        final stored =
            await ref.read(settingsRepositoryProvider).readSelection();
        if (!ref.mounted) return;
        if (stored != null && state.selection == null && joins == _joinCount) {
          await _adopt(stored);
        }
      } while (ref.mounted && state.selection == null && joins != _joinCount);
      if (!ref.mounted) return;
      _restored = true;
      await _settleDefault();
    } on StoreFailure {
      return;
    }
  }

  /// Takes the stored selection into state if something still backs it, and
  /// clears it from the store if not.
  Future<void> _adopt(ServerSelection stored) async {
    final joins = _joinCount;
    if (stored case SelectedBalancer(group: FavouritesGroupKey())) {
      // Whether a session still runs on the pool is known once the record an
      // earlier process left is read back, as the repository's writes wait for.
      await ref.read(activeConnectionProvider).restored;
    }
    final groups = await ref.read(configRepositoryProvider).loadProviders();
    if (!ref.mounted || state.selection != null || joins != _joinCount) return;

    if (_storeMayKeep(stored, groups)) {
      state = state.withSelection(stored);
    } else {
      await ref.read(settingsRepositoryProvider).setSelection(null);
    }
  }

  /// What the store may keep: a choice that [_isConnectable] reaches, and
  /// Favourites' Auto with no server left while a session runs on its pool,
  /// which the store holds until the session ends.
  bool _storeMayKeep(
    ServerSelection selection,
    List<ProviderWithServers> groups,
  ) =>
      _isConnectable(selection, groups) ||
      switch (selection) {
        SelectedBalancer(group: FavouritesGroupKey()) =>
          ref.read(activeConnectionProvider).isLive,
        _ => false,
      };

  bool _isConnectable(
    ServerSelection selection,
    List<ProviderWithServers> groups,
  ) => switch (selection) {
    SelectedServer(:final serverId) => groups
        .expand((group) => group.servers)
        .any((server) => server.id == serverId),
    SelectedBalancer(:final group) =>
      serverGroupFor(group, groups)?.members.isNotEmpty ?? false,
    SelectedAllProviders() => groups.any((group) => group.servers.isNotEmpty),
  };
}

/// Holds a run's results as they arrive. A server that was not measured keeps
/// the latency it had. [onArrived] hears them at most once per window. The store
/// is written once, when the run ends in any way, with every result that arrived;
/// a run that delivered nothing writes nothing.
class _ArrivingPings {
  _ArrivingPings({
    required List<SavedServer> servers,
    required Duration window,
    required Future<Result<void, RepositoryFailure>> Function(
      Iterable<ServerPing> pings,
    )
    save,
    required bool Function() mounted,
    required Duration cancelGrace,
    this.onAnswer,
    Completer<void>? done,
    void Function(Iterable<ServerPing> pings)? onArrived,
    void Function(Set<int> serverIds, {required bool stored})? onWritten,
  }) : _servers = servers,
       _window = window,
       _save = save,
       _mounted = mounted,
       _cancelGrace = cancelGrace,
       _done = done ?? Completer<void>(),
       _onArrived = onArrived,
       _onWritten = onWritten;

  final List<SavedServer> _servers;
  final Duration _window;
  final Future<Result<void, RepositoryFailure>> Function(
    Iterable<ServerPing> pings,
  )
  _save;
  final bool Function() _mounted;
  final Duration _cancelGrace;
  final void Function()? onAnswer;
  final void Function(Iterable<ServerPing> pings)? _onArrived;
  final void Function(Set<int> serverIds, {required bool stored})? _onWritten;

  final _arrived = <ServerPing>[];
  var _shown = 0;
  final _seen = <int>{};
  final Completer<void> _done;
  Timer? _windowTimer;
  StreamSubscription<PingResult>? _subscription;
  var _closed = false;
  var _finishing = false;
  var _streamDone = false;
  var _stopRequested = false;
  RepositoryFailure? _saveFailure;
  Object? _unexpected;

  Future<void> get finished => _done.future;

  /// Ends the run. Results already taken are written; nothing after is. A
  /// second call while the first is under way changes nothing.
  void stop() {
    if (_closed || _finishing || _stopRequested) return;
    _stopRequested = true;
    _windowTimer?.cancel();
    _windowTimer = null;
    final subscription = _subscription;
    if (subscription == null) {
      unawaited(_finish());
      return;
    }
    _subscription = null;
    unawaited(_cancel(subscription));
  }

  /// Ends the run now, for a controller that is going away: what arrived is
  /// written without waiting for the core to confirm the cancel.
  void abandon() {
    if (_closed || _finishing) return;
    _stopRequested = true;
    _windowTimer?.cancel();
    _windowTimer = null;
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) unawaited(_cancelWithin(subscription));
    unawaited(_finish());
  }

  Future<void> _cancel(StreamSubscription<PingResult> subscription) async {
    await _cancelWithin(subscription);
    await _finish();
  }

  /// The core may take a while to confirm a cancel, or never do. The run ends
  /// after the grace either way, and a result that comes late is ignored.
  Future<void> _cancelWithin(
    StreamSubscription<PingResult> subscription,
  ) async {
    try {
      await subscription.cancel().timeout(_cancelGrace);
    } on Object {
      // Refused or unanswered, the run ends all the same.
    }
  }

  Future<Result<void, RepositoryFailure>> collect(
    Stream<PingResult> results,
  ) async {
    if (_stopRequested || _closed) return const Ok(null);
    _subscription = results.listen(
      _take,
      onError: _fail,
      onDone: () {
        _streamDone = true;
        unawaited(_finish());
      },
    );
    await _done.future;
    final subscription = _subscription;
    _subscription = null;
    // A stream that has already ended is not cancelled. That cancel future
    // does not finish, and it would hold the run open after the probe is done.
    if (subscription != null && !_streamDone) {
      await _cancelWithin(subscription);
    }
    if (_unexpected != null) throw _unexpected!;
    if (_saveFailure case final failure?) return Err(failure);
    return const Ok(null);
  }

  void _take(PingResult result) {
    if (_closed || _stopRequested) return;
    if (result.index < 0 || result.index >= _servers.length) return;
    if (!_seen.add(result.index) || !result.wasMeasured) return;
    final server = _servers[result.index];
    _arrived.add(
      ServerPing(
        serverId: server.id,
        alive: result.alive,
        delayMs: result.delayMs,
      ),
    );
    _windowTimer ??= Timer(_window, _show);
    if (result.alive) onAnswer?.call();
  }

  void _fail(Object error, StackTrace _) {
    if (error is! PingRunFailed) _unexpected = error;
  }

  void _show() {
    _windowTimer = null;
    if (_shown == _arrived.length) return;
    final batch = _arrived.sublist(_shown);
    _shown = _arrived.length;
    if (_mounted()) _onArrived?.call(batch);
  }

  Future<void> _finish() async {
    if (_closed || _finishing) {
      await _done.future;
      return;
    }
    _finishing = true;
    _closed = true;
    _windowTimer?.cancel();
    _show();
    await _write();
    if (!_done.isCompleted) _done.complete();
  }

  Future<void> _write() async {
    if (_arrived.isEmpty) return;
    final written = List<ServerPing>.of(_arrived);
    final serverIds = {for (final ping in written) ping.serverId};
    var stored = false;
    try {
      if (onAnswer != null && !written.any((ping) => ping.alive)) {
        _onWritten?.call(serverIds, stored: false);
        return;
      }
      switch (await _save(written)) {
        case Ok():
          stored = true;
        case Err(:final failure):
          _saveFailure = failure;
      }
    } on Object catch (error) {
      // A closed store throws. Once the controller is gone there is nowhere
      // to report it.
      if (_mounted()) _unexpected ??= error;
    }
    // The results belong to the run, so they are dropped or kept even when the
    // controller is no longer mounted. The store watch outlives the mount.
    _onWritten?.call(serverIds, stored: stored);
  }
}

sealed class _PingRequest {
  /// The answer to every press that asked for this run.
  final result = Completer<Result<void, RepositoryFailure>>();

  /// The group whose links are being measured now.
  GroupKey? measuring;

  /// The links being read now, which a stop ends.
  _GroupPingSession? session;

  /// A background check that must stop when the Windows kill switch holds.
  /// Auto can still ask the service to check links with harmless settings.
  var automatic = false;

  /// A stop has been asked for, so no further group of the run starts.
  var stopping = false;
}

final class _GroupRequest extends _PingRequest {
  _GroupRequest(this.key);

  final GroupKey key;
}

final class _EveryProviderRequest extends _PingRequest {}

final class _ServersRequest extends _PingRequest {
  /// Auto counts replies before the next display batch to end its wait.
  void Function()? onAnswer;
  final servers = <SavedServer>[];

  /// Those of [servers] the kill switch lets nobody ping now.
  Set<int> leftOut = const {};
}

/// The handle a run holds so a stop can reach it before
/// the links have been read, and after.
class _GroupPingSession {
  final done = Completer<void>();
  var stopRequested = false;

  /// Whether a link of the run may have the core ask somebody besides its
  /// server, so the run ends once the kill switch holds with no VPN up.
  var asksOthers = false;
  _ArrivingPings? _arriving;

  void attach(_ArrivingPings arriving) {
    _arriving = arriving;
    if (stopRequested) arriving.stop();
  }

  void stop() {
    stopRequested = true;
    final arriving = _arriving;
    if (arriving == null) {
      if (!done.isCompleted) done.complete();
      return;
    }
    arriving.stop();
  }

  void complete() {
    if (!done.isCompleted) done.complete();
  }
}

/// A reconnect the app makes by itself for the geo files [session] lacked. The
/// core changes the session it calls [mark] and no other.
class _GeoFilesAttempt {
  _GeoFilesAttempt(this.session, this.awaited, this.mark);

  final SessionRouting session;
  final AwaitedGeoFiles awaited;
  final VpnSessionMark mark;

  /// Given up for a reason that passes, before the core was asked.
  bool putOff = false;
}
