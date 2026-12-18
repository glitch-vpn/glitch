// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show PingResult, VpnEngine;
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:flutter/foundation.dart' show VoidCallback, visibleForTesting;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/l10n/notification_texts.dart';
import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/ping_runs.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/net/first_fetch.dart';
import '../../../data/net/response_policy.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/sources/parse_failure.dart';
import '../../../data/sources/routing_link_import.dart';
import '../../../data/vpn/engine_support.dart' show engineFor;
import '../../../data/vpn/link_verdicts.dart';
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/routing_rules_service.dart';
import '../../../data/vpn/service_resume.dart';
import '../../../data/vpn/session_geo.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/live_session.dart';

part 'home_notifier.g.dart';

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

/// A geo-preparation failure rides its own signal, not the connect result: the
/// connect reporter speaks on failure alone, and a session without its geo files
/// still connects. The warning reads the same whatever the cause, so the shell
/// toasts on each increment and the count carries no more than the fact.
@Riverpod(keepAlive: true)
class GeoPrepWarning extends _$GeoPrepWarning {
  @override
  int build() => 0;

  void raise() => state = state + 1;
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

/// What a new subscription holds once its first fetch has landed, read off the
/// stored row: the group's name, how many servers arrived, and the facts the
/// provider reported. A fact the provider did not report is null.
class AddedSubscription {
  const AddedSubscription({
    required this.providerId,
    required this.name,
    required this.serverCount,
    this.trafficTotal,
    this.refillAt,
    this.expiresAt,
  });

  final int providerId;
  final String name;
  final int serverCount;

  /// Null when the provider reported no limit, or asked for its traffic to be
  /// hidden.
  final int? trafficTotal;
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

/// The group exists, empty; [failure] is what the last try came to.
final class FirstFetchFailed extends FirstFetch {
  const FirstFetchFailed(this.providerId, this.failure);

  final int providerId;
  final FetchFailure failure;
}

/// What a manual subscription refresh refused: each server entry that did not
/// parse, and why the response's routing profile was not applied. Carried
/// apart from [RefreshOutcome] so the relocation address on the outcome never
/// crosses into the widget layer.
///
/// [fetchFailed] is a fetch that did not come back with servers; it is not a
/// refusal of an entry, so [isEmpty] ignores it.
class RefreshRefusals {
  const RefreshRefusals({
    this.refused = const [],
    this.routingRefused,
    this.fetchFailed = false,
  });

  static const empty = RefreshRefusals();

  final List<ParseFailure> refused;
  final RoutingLinkRefusal? routingRefused;
  final bool fetchFailed;

  bool get isEmpty => refused.isEmpty && routingRefused == null;
  bool get isNotEmpty => !isEmpty;
}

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

typedef VpnStartConsent = Future<bool> Function();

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

  ServerSelection? _pendingPick;

  ConnectionMode? _startingMode;

  /// The mode to keep if a pending start has yet to finish reading settings.
  ConnectionMode? _modeToKeep;

  /// The start handed to the core until it answers. A later one waits for
  /// it and then asks whether it still stands: of the picks made
  /// meanwhile only the last reaches the core, and a disconnect leaves none
  /// waiting behind it.
  Future<void>? _startInCore;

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

  /// The one ping run in progress, of any kind, and what waits for it to end.
  _PingRequest? _openRun;
  _PingRequest? _nextRun;
  _ServersRequest? _nextServers;
  var _driving = false;
  final _openSessions = <_GroupPingSession>[];
  final _openArrivals = <_ArrivingPings>[];

  @override
  HomeState build() {
    final statuses = ref
        .watch(vpnServiceProvider)
        .onStatusChanged
        .listen(_releaseOnDrop);
    ref.onDispose(statuses.cancel);
    final moves = ref
        .watch(configRepositoryProvider)
        .selectionInputChanges
        .listen((_) => unawaited(_followStoredSelection()));
    ref.onDispose(moves.cancel);
    ref.onDispose(_endOpenPings);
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
  /// its servers has to lift without the user asking for anything.
  void _releaseOnDrop(VpnStatusUpdate update) {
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
      case VpnStatus.connecting ||
          VpnStatus.connected ||
          VpnStatus.disconnecting:
        break;
    }
  }

  Future<Result<void, ConnectFailure>> selectServer(
    int serverId, {
    GroupKey? pickedFrom,
  }) => choose(SelectedServer(serverId, pickedFrom: pickedFrom));

  Future<Result<void, ConnectFailure>> selectGroupAuto(GroupKey group) =>
      choose(SelectedBalancer(group));

  Future<Result<void, ConnectFailure>> selectAllProviders() =>
      choose(const SelectedAllProviders());

  /// The selection is what the tunnel runs on, so picking another node while
  /// one is up moves the tunnel onto it. Leaving it to the next connect would
  /// keep traffic on a node the user has just navigated away from.
  Future<Result<void, ConnectFailure>> choose(
    ServerSelection selection, {
    VpnStartConsent? requestVpnConsent,
    VoidCallback? onPicked,
  }) {
    final current = state.selection;
    final moves =
        (current == null || !current.sameSessionAs(selection)) &&
        (_sessionIsUp || _starts.pending);
    final supersedesPick =
        _starts.pending && _pendingPick?.sameSessionAs(selection) == false;
    if (!moves && !supersedesPick) {
      onPicked?.call();
      return _storeChoice(selection);
    }
    if (!moves &&
        _sessionIsUp &&
        _startInCore == null &&
        (_startingMode == null ||
            _startingMode == ref.read(runningSessionModeProvider))) {
      return _startUnderway = _asOneStart(replaces: true, (cancelsAtStart) {
        ref.read(activeConnectionProvider).settled();
        onPicked?.call();
        if (_starts.cancelledSince(cancelsAtStart)) {
          return Future.value(const Ok(null));
        }
        return _storeChoice(selection);
      });
    }
    return _replaceSession(
      pick: selection,
      requestVpnConsent: requestVpnConsent,
      onPicked: onPicked,
    );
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

  /// Read off the service rather than off [connectionPhaseProvider]: that one
  /// can still be waiting on the replay of a running tunnel.
  bool get _sessionIsUp => switch (ref.read(vpnServiceProvider).status.status) {
    VpnStatus.connected || VpnStatus.connecting => true,
    VpnStatus.disconnecting ||
    VpnStatus.disconnected ||
    VpnStatus.error => false,
  };

  /// Puts a session on the current selection in the place of the running one,
  /// in one call of the core, which keeps the device's traffic in between.
  Future<Result<void, ConnectFailure>> _replaceSession({
    ServerSelection? pick,
    VpnStartConsent? requestVpnConsent,
    VoidCallback? onPicked,
    bool quickAction = false,
    ConnectionMode? mode,
  }) =>
      _startUnderway = _asOneStart(replaces: true, pick: pick, mode: mode, (
        cancelsAtStart,
      ) async {
        if (mode != null) {
          await _startInCore;
          if (!ref.mounted || _starts.cancelledSince(cancelsAtStart)) {
            return const Ok(null);
          }
          if (_sessionIsUp && ref.read(runningSessionModeProvider) == mode) {
            ref.read(activeConnectionProvider).settled();
            return const Ok(null);
          }
        }
        return _startSession(
          pick ?? state.selection,
          pick: pick,
          onPicked: onPicked,
          cancelsAtStart: cancelsAtStart,
          replaces: true,
          requestVpnConsent: requestVpnConsent,
          quickAction: quickAction,
        );
      });

  Future<Result<void, ConnectFailure>> changeConnectionMode(
    ConnectionMode mode, {
    required VpnStartConsent requestVpnConsent,
  }) async {
    if (_startInCore == null &&
        _sessionIsUp &&
        ref.read(runningSessionModeProvider) == mode) {
      if (!_starts.pending || _startingMode == mode) return const Ok(null);
      if (_startingMode == null) {
        _modeToKeep = mode;
        return const Ok(null);
      }
    }
    unawaited(_resume.end());
    return _replaceSession(mode: mode, requestVpnConsent: requestVpnConsent);
  }

  /// Puts the running session on the current selection again, for a change that
  /// only a new session picks up.
  Future<Result<void, ConnectFailure>> reconnect({
    VpnStartConsent? requestVpnConsent,
  }) {
    unawaited(_resume.end());
    return _replaceSession(requestVpnConsent: requestVpnConsent);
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
    if (!ref.read(windowsAutomaticTrafficAllowedProvider)) return;
    // A run already open is left to finish. Calling the group's ping would
    // stop it.
    if (_openRun != null || _nextRun != null) return;
    try {
      await measureGroupPings(ProviderGroupKey(providerId));
    } on Object {
      // The pulse measures again on request.
    }
  }

  /// Creates the provider group under the address' host and waits for its first
  /// fetch, retried for a few seconds while the failure is transient, so the
  /// stepper can show the servers that arrived. A fetch that did not land
  /// leaves the group, empty, and answers [FirstFetchFailed]; the scheduler
  /// retries it every hour until the user deletes it.
  ///
  /// [onCreated] hears the group's id as soon as it exists, and [cancelled]
  /// ends the retries when the caller no longer wants the fetch.
  Future<Result<FirstFetch, RepositoryFailure>> addSubscription(
    String url, {
    void Function(int providerId)? onCreated,
    bool Function()? cancelled,
  }) async {
    if (_windowsKillSwitchHolds) return const Err(KillSwitchHolding());
    final created = await ref
        .read(subscriptionRepositoryProvider)
        .createSubscription(url);
    switch (created) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        onCreated?.call(value.providerId);
        return Ok(
          await _fetchNewSubscription(
            value.providerId,
            cancelled: cancelled ?? () => false,
          ),
        );
    }
  }

  Future<FirstFetch> _fetchNewSubscription(
    int providerId, {
    required bool Function() cancelled,
  }) async {
    final refresher = ref.read(subscriptionRefresherProvider);
    final refreshed = await fetchFirstTime(
      () => refresher.refresh(providerId),
      wait: ref.read(firstFetchWaitProvider),
      cancelled: () => !ref.mounted || cancelled(),
    );

    final failure = switch (refreshed) {
      Ok(:final value) => value.failure,
      Err() => const FetchFailure(FetchFailureKind.other),
    };
    // The caller can leave while the fetch is open, so a gap here can land
    // after the container went away.
    if (failure != null || !ref.mounted) {
      return FirstFetchFailed(
        providerId,
        failure ?? const FetchFailure(FetchFailureKind.other),
      );
    }

    final added = await _addedSubscription(providerId);
    return added == null
        ? FirstFetchFailed(
          providerId,
          const FetchFailure(FetchFailureKind.other),
        )
        : _landed(added);
  }

  FirstFetchLanded _landed(AddedSubscription added) {
    if (added.serverCount > 0) unawaited(_measureAfterAdd(added.providerId));
    return FirstFetchLanded(added);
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

    return AddedSubscription(
      providerId: providerId,
      name: subscription.providerName,
      serverCount: group.servers.length,
      trafficTotal: subscription.hideTraffic ? null : subscription.trafficTotal,
      refillAt: subscription.refillAt,
      expiresAt: subscription.expiresAt,
    );
  }

  /// Goes through the scheduler so the response's `Retry-After` is recorded.
  /// Answers with what the response refused. The address a relocation would
  /// move to stays off this answer: it reaches the move panel, masked until the
  /// user shows or copies it, and nowhere else.
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId,
  ) async {
    if (_windowsKillSwitchHolds) return const Err(KillSwitchHolding());
    // A second tap while the first fetch is open would dial the provider again
    // and stack a second toast over the first one's.
    if (state.refreshing.contains(providerId)) {
      return const Ok(RefreshRefusals.empty);
    }

    state = state.copyWith(refreshing: {...state.refreshing, providerId});
    try {
      final refreshed = await ref
          .read(refreshSchedulerProvider)
          .refreshNow(providerId);
      return switch (refreshed) {
        Ok(:final value) => Ok(
          RefreshRefusals(
            refused: value.refused,
            routingRefused: value.routingRefused,
            fetchFailed: value.failure != null,
          ),
        ),
        Err(:final failure) => Err(failure),
      };
    } finally {
      if (ref.mounted) {
        state = state.copyWith(
          refreshing: {...state.refreshing}..remove(providerId),
        );
      }
    }
  }

  /// Fetches every subscription now, all together: they are different hosts,
  /// so one slow provider does not hold up the rest. Answers how many could
  /// not be updated; what a provider refused of its entries stays with the
  /// refresh of that provider alone. A subscription already being refreshed is
  /// not dialled again.
  Future<Result<int, RepositoryFailure>> refreshEverySubscription() async {
    if (_windowsKillSwitchHolds) return const Err(KillSwitchHolding());
    final List<ProviderWithServers> groups;
    try {
      groups = await ref.read(configRepositoryProvider).loadProviders();
    } on StoreFailure catch (failure) {
      return Err(StoreUnavailable(failure));
    }

    final results = await Future.wait([
      for (final group in groups)
        if (group.provider.kind == ProviderKind.subscription)
          refreshSubscription(group.provider.id),
    ]);
    for (final result in results) {
      if (result case Err(failure: KillSwitchHolding())) {
        return const Err(KillSwitchHolding());
      }
    }
    return Ok(
      results
          .where(
            (result) => switch (result) {
              Ok(:final value) => value.fetchFailed,
              Err() => true,
            },
          )
          .length,
    );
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
    if (_windowsKillSwitchHolds) {
      return Future.value(const Err(KillSwitchHolding()));
    }
    final waiting = _nextRun;
    if (waiting is _GroupRequest && waiting.key == key) {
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
    if (_windowsKillSwitchHolds) {
      return Future.value(const Err(KillSwitchHolding()));
    }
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
    if (!ref.read(windowsAutomaticTrafficAllowedProvider)) return;
    unawaited(measureServerPing(current));
  }

  /// The latency of [servers] alone, for one server's «Check ping». A server
  /// the open run is still waiting on gets its result from that run. The rest
  /// wait for the open run to end, which they never stop, and run together.
  Future<Result<void, RepositoryFailure>> measureServersPings(
    List<SavedServer> servers,
  ) {
    if (!ref.mounted) return Future.value(const Ok(null));
    if (_windowsKillSwitchHolds) {
      return Future.value(const Err(KillSwitchHolding()));
    }
    final waiting = ref.read(pingRunsProvider).waiting;
    final measured = [
      for (final server in servers)
        if (!state.pingingServers.contains(server.id) &&
            !waiting.contains(server.id))
          server,
    ];
    if (measured.isEmpty) return Future.value(const Ok(null));

    state = state.copyWith(
      pingingServers: {
        ...state.pingingServers,
        for (final server in measured) server.id,
      },
    );
    final queued = _nextServers ??= _ServersRequest();
    queued.servers.addAll(measured);
    unawaited(_driveRuns());
    return queued.result.future;
  }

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
    try {
      if (_windowsKillSwitchHolds) return const Err(KillSwitchHolding());
      return await _measureLinks(request.servers);
    } finally {
      if (ref.mounted) {
        state = state.copyWith(
          pingingServers: {...state.pingingServers}..removeAll(ids),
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
      for (final group in groups) {
        if (request.stopping || !ref.mounted) break;
        final measured = await _startGroupPing(
          ProviderGroupKey(group.provider.id),
          request,
        );
        if (request.stopping || !ref.mounted) break;
        if (measured case Err()) return measured;
      }
      return const Ok(null);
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
    if (_windowsKillSwitchHolds) return const Err(KillSwitchHolding());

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
      _dropQueuedChecks(measured);
      return await _measureLinks(
        servers,
        session: session,
        onArrived:
            (pings) =>
                runs.arrived(key, [for (final ping in pings) ping.serverId]),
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

  /// One run through the links of [servers]. What arrives is shown from
  /// memory a few times a second, through [onArrived] and the unstored
  /// results, and the store is written once with all of it when the run ends:
  /// every write to the servers re-reads them. A refusal that delivered
  /// nothing writes nothing, so the badges keep what they showed; results that
  /// arrived before a failure are written.
  Future<Result<void, RepositoryFailure>> _measureLinks(
    List<SavedServer> servers, {
    _GroupPingSession? session,
    void Function(Iterable<ServerPing> pings)? onArrived,
  }) async {
    final AppPreferences preferences;
    try {
      preferences = await ref.read(settingsRepositoryProvider).read();
    } on StoreFailure catch (failure) {
      return Err(StoreUnavailable(failure));
    }
    if (!ref.mounted || (session?.stopRequested ?? false)) {
      return const Ok(null);
    }

    final unstored = ref.read(unstoredPingsProvider.notifier);
    final arriving = _ArrivingPings(
      servers: servers,
      window: pingShowWindow,
      save: ref.read(configRepositoryProvider).savePings,
      mounted: () => ref.mounted,
      cancelGrace: pingCancelGrace,
      done: session?.done,
      onArrived: (pings) {
        unstored.add(pings);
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
    session?.attach(arriving);
    if (session?.stopRequested ?? false) {
      arriving.stop();
      return const Ok(null);
    }
    return arriving.collect(
      ref
          .read(vpnServiceProvider)
          .measurePings(
            [for (final server in servers) server.rawLink],
            engine: engineFor(preferences.engineMode),
            probeUrl: preferences.effectiveProbeAddress,
          ),
    );
  }

  bool get _windowsKillSwitchHolds => ref.read(windowsKillSwitchHoldsProvider);

  ServiceResume get _resume => ref.read(serviceResumeProvider.notifier);

  SessionStart get _starts => ref.read(sessionStartProvider.notifier);

  /// A press while a start is being prepared joins it. Ending one is a
  /// [disconnect], which the press made on Connecting asks for.
  Future<Result<void, ConnectFailure>> connect({
    VpnStartConsent? requestVpnConsent,
  }) {
    final attempted = _resume.end();
    return _connectSelection(
      previousAttempt: attempted,
      requestVpnConsent: requestVpnConsent,
    );
  }

  /// The Android tile and shortcut can arrive before the app has restored its
  /// selection or learned what the service is running.
  Future<Result<void, ConnectFailure>> connectFromQuickAction({
    required VpnStartConsent requestVpnConsent,
  }) async {
    final starts = _starts;
    final requestGeneration = starts.generation;
    await selectionRestored;
    if (!ref.mounted || starts.cancelledSince(requestGeneration)) {
      return const Err(StartCancelled());
    }
    await ref.read(activeConnectionProvider).restored;
    if (!ref.mounted ||
        starts.cancelledSince(requestGeneration) ||
        state.selection == null ||
        starts.pending) {
      return const Err(StartCancelled());
    }
    if (_sessionIsUp) {
      return _replaceSession(
        requestVpnConsent: requestVpnConsent,
        quickAction: true,
      );
    }
    return _connectSelection(
      requestVpnConsent: requestVpnConsent,
      quickAction: true,
    );
  }

  /// For a start with no press behind it, the system's or the one after the
  /// service came back: the selection is read from the store here, since
  /// nothing may have restored it into state yet.
  Future<Result<void, ConnectFailure>> connectStoredSelection({
    bool allowElevation = true,
    ConnectFailure? proxyRefusal,
    VpnStartConsent? requestVpnConsent,
  }) => _connectSelection(
    allowElevation: allowElevation,
    proxyRefusal: proxyRefusal,
    requestVpnConsent: requestVpnConsent,
  );

  Future<Result<void, ConnectFailure>> _connectSelection({
    Future<bool>? previousAttempt,
    bool allowElevation = true,
    ConnectFailure? proxyRefusal,
    VpnStartConsent? requestVpnConsent,
    bool quickAction = false,
  }) {
    final underway = _startUnderway;
    if (underway != null && _starts.pending) return underway;
    return _startUnderway = _asOneStart(replaces: false, (
      cancelsAtStart,
    ) async {
      if (previousAttempt != null && await previousAttempt && _sessionIsUp) {
        // The attempt this press took over from was cancelled before it could
        // settle its record.
        if (!_starts.cancelledSince(cancelsAtStart)) {
          ref.read(activeConnectionProvider).settled();
        }
        return const Ok(null);
      }
      if (state.selection == null) {
        await (_selectionRestore ?? _readSelection());
      }
      await _settleDefault();
      if (_starts.cancelledSince(cancelsAtStart)) return const Ok(null);
      return _startSession(
        state.selection,
        cancelsAtStart: cancelsAtStart,
        allowElevation: allowElevation,
        proxyRefusal: proxyRefusal,
        requestVpnConsent: requestVpnConsent,
        quickAction: quickAction,
      );
    });
  }

  /// Holds [start] as the start under way until it answers, unless another
  /// takes over or a disconnect ends it.
  Future<Result<void, ConnectFailure>> _asOneStart(
    Future<Result<void, ConnectFailure>> Function(int cancelsAtStart) start, {
    required bool replaces,
    ServerSelection? pick,
    ConnectionMode? mode,
  }) async {
    final starts = _starts;
    _pendingPick = pick;
    _startingMode = mode;
    _modeToKeep = null;
    final cancelsAtStart = starts.begin(replaces: replaces);
    try {
      return await start(cancelsAtStart);
    } finally {
      if (ref.mounted && !starts.cancelledSince(cancelsAtStart)) {
        starts.end(cancelsAtStart);
        _startUnderway = null;
        _pendingPick = null;
        _startingMode = null;
        _modeToKeep = null;
      }
    }
  }

  /// The same preferences decide whether this start needs VPN consent and
  /// what reaches the core. A refused prompt leaves the selection and live
  /// session as they were.
  Future<Result<void, ConnectFailure>> _startSession(
    ServerSelection? selection, {
    required int cancelsAtStart,
    bool allowElevation = true,
    bool replaces = false,
    ConnectFailure? proxyRefusal,
    VpnStartConsent? requestVpnConsent,
    bool quickAction = false,
    ServerSelection? pick,
    VoidCallback? onPicked,
  }) async {
    final active = ref.read(activeConnectionProvider);
    final starts = _starts;
    bool cancelled() => !ref.mounted || starts.cancelledSince(cancelsAtStart);

    Future<void> settleSupersededStart() async {
      if (replaces) {
        // A superseded start may still own a handover or guard a preparing pool.
        await _startInCore;
        if (!cancelled()) active.settled();
      }
    }

    final AppPreferences preferences;
    try {
      final stored = await ref.read(settingsRepositoryProvider).read();
      if (cancelled()) return const Ok(null);
      if (_modeToKeep case final mode? when mode != stored.connectionMode) {
        await settleSupersededStart();
        return const Ok(null);
      }
      _startingMode = stored.connectionMode;
      if (proxyRefusal != null && stored.sessionProxy != null) {
        return Err(proxyRefusal);
      }
      preferences = await _withProxyLogin(stored);
    } on StoreFailure {
      await settleSupersededStart();
      return const Err(ConfigsUnreadable());
    }
    if (cancelled()) return const Ok(null);
    final startsVpn = preferences.sessionProxy == null;
    if (quickAction && (_sessionIsUp || replaces)) {
      final runningProxy =
          active.heldSession == HeldSession.proxy || active.proxy != null;
      if (!replaces || !_sessionIsUp || !runningProxy || !startsVpn) {
        return const Err(StartCancelled());
      }
    }
    if (startsVpn && requestVpnConsent != null) {
      final bool granted;
      try {
        granted = await requestVpnConsent();
      } catch (_) {
        await settleSupersededStart();
        rethrow;
      }
      if (cancelled()) return const Ok(null);
      if (!granted) {
        await settleSupersededStart();
        return const Err(StartCancelled());
      }
    }
    Result<void, ConnectFailure> storedChoice = const Ok(null);
    if (pick != null) {
      onPicked?.call();
      if (cancelled()) return storedChoice;
      storedChoice = await _storeChoice(pick);
      if (cancelled()) return storedChoice;
    }
    // A throw would otherwise leave the record standing with no status event
    // coming to clear it, and every later delete of that server is refused.
    try {
      if (selection == null) {
        await _endFailedStart(active, cancelsAtStart, replaces: replaces);
        return const Err(NothingSelected());
      }
      final result = await _connect(
        selection,
        active,
        preferences: preferences,
        cancelsAtStart: cancelsAtStart,
        allowElevation: allowElevation,
        replaces: replaces,
      );
      if (cancelled()) return const Ok(null);
      switch (result) {
        case Err(failure: ReplaceRefused()):
          break;
        case Err(failure: AlwaysOnRequiresTunnel())
            when replaces && _sessionIsUp:
          break;
        case Err(failure: KillSwitchBlocksProxy()):
          active.settled();
        case Err():
          await _endFailedStart(active, cancelsAtStart, replaces: replaces);
        case Ok():
          active.settled();
      }
      return result is Err ? result : storedChoice;
    } catch (_) {
      await _endFailedStart(active, cancelsAtStart, replaces: replaces);
      rethrow;
    }
  }

  /// A replace the app refused before the core was asked leaves the old session
  /// running on a server the user has left, so it is stopped: a failed replace
  /// ends as a failed connect does.
  Future<void> _endFailedStart(
    ActiveConnection active,
    int cancelsAtStart, {
    required bool replaces,
  }) async {
    if (_starts.cancelledSince(cancelsAtStart)) return;
    if (replaces && _sessionIsUp) {
      await ref.read(vpnServiceProvider).disconnect();
      if (_starts.cancelledSince(cancelsAtStart)) return;
    }
    active.ended();
  }

  /// [cancelsAtStart] is read before the caller's first wait, so a disconnect
  /// or a takeover anywhere in the preparation starts nothing.
  Future<Result<void, ConnectFailure>> _connect(
    ServerSelection selection,
    ActiveConnection active, {
    required AppPreferences preferences,
    required int cancelsAtStart,
    required bool allowElevation,
    required bool replaces,
  }) async {
    final List<ProviderWithServers> groups;
    try {
      groups = await ref.read(configRepositoryProvider).loadProviders();
    } on StoreFailure {
      return const Err(ConfigsUnreadable());
    }

    // Routing, DNS and geo are in the same encrypted store the configs came
    // from, so a read that fails here is the same unavailability, not a
    // settings-specific one.
    final List<RuleGroupWithRules> ruleGroups;
    try {
      ruleGroups = await ref.read(ruleRepositoryProvider).loadGroups();
    } on StoreFailure {
      return const Err(ConfigsUnreadable());
    }

    final built = connectPoolFor(
      selection,
      groups,
      xrayBalancerStrategy: preferences.xrayBalancerStrategy,
      mihomoBalancerStrategy: preferences.mihomoBalancerStrategy,
      parse: ref.read(storedLinkCacheProvider).parse,
    );
    if (built == null) return const Err(NothingSelected());
    var available = const <VpnEngine>{};
    var verdicts = LinkVerdicts.empty;
    var fingerprint = built.fingerprint;
    if (selection.poolsAcrossProviders) {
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
          return _starts.cancelledSince(cancelsAtStart)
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
    );
    if (pool == null) {
      return Err(
        NoEngineCarriesGroup(
          protocols: {
            for (final pooled in built.servers) pooled.parsed.protocol,
          },
          available: available,
        ),
      );
    }
    // A record made after the disconnect would refuse deletes with no session
    // and forget that the user disconnected.
    if (_starts.cancelledSince(cancelsAtStart)) return const Ok(null);
    active.preparing(pool.serverIds);

    final scope = serverScopeOf(selection, pool);
    final inForce = groupsInForce(groups: ruleGroups, scope: scope);

    final geo = await _prepareGeo(groupsInForce: inForce);

    if (geo.refusesConnect) {
      return const Err(TunnelSetupFailed());
    }

    final resolved = geo.resolve(inForce);
    final unresolved = unresolvedRouteRules(inForce, resolved);
    if (unresolved.isNotEmpty) {
      return Err(RouteRuleUnresolved(unresolved.first.value));
    }

    if (_starts.cancelledSince(cancelsAtStart)) return const Ok(null);
    final inCore = Completer<void>();
    final handedOver = pool.serverIds;
    void restoreReplacedSession() {
      if (identical(active.handedOver, handedOver)) active.replaceRefused();
    }

    try {
      final answer = await ref
          .read(vpnServiceProvider)
          .connect(
            servers: [for (final pooled in pool.servers) pooled.parsed],
            notification: notificationTexts(t),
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
            replace: replaces,
            confirmStart: () async {
              await _startInCore;
              if (_starts.cancelledSince(cancelsAtStart)) return false;
              _startInCore = inCore.future;
              await active.started(handedOver, proxy: preferences.sessionProxy);
              if (!_starts.cancelledSince(cancelsAtStart)) return true;
              restoreReplacedSession();
              return false;
            },
          );
      // Before the next start, which takes the record over, goes to the core.
      if (answer case Err(failure: ReplaceRefused())) {
        restoreReplacedSession();
      } else if (answer case Err(
        failure: AlwaysOnRequiresTunnel(),
      ) when _sessionIsUp) {
        restoreReplacedSession();
      }
      return answer;
    } finally {
      if (identical(_startInCore, inCore.future)) _startInCore = null;
      inCore.complete();
    }
  }

  /// Auth on and no stored login: mint and store one before the connect can
  /// log, and tell the redactor. A store that refuses fails the start.
  Future<AppPreferences> _withProxyLogin(AppPreferences preferences) async {
    if (preferences.connectionMode != ConnectionMode.proxy ||
        !preferences.proxy.auth) {
      return preferences;
    }
    final service = ref.read(vpnServiceProvider);
    if (preferences.proxy.credentials != null) {
      service.rememberProxyCredentials(preferences.proxy.credentials);
      return preferences;
    }
    final ensured =
        await ref.read(settingsRepositoryProvider).ensureProxyCredentials();
    if (ensured case Err()) throw const StoreUnwritable();
    final stored = await ref.read(settingsRepositoryProvider).read();
    service.rememberProxyCredentials(stored.proxy.credentials);
    return stored;
  }

  /// Builds the geo files the session's rules reference ([prepareSessionGeo])
  /// and prunes the versions it replaces. A build that fails leaves the path
  /// empty and warns the shell, and a rule whose file is missing is left out of
  /// the session. A user's `block` or `proxy` rule without its file refuses the
  /// connect.
  Future<SessionGeo> _prepareGeo({
    required List<RuleGroupWithRules> groupsInForce,
  }) async {
    final geo = await prepareSessionGeo(
      pipeline: () => ref.read(geoPipelineProvider),
      groupsInForce: groupsInForce,
    );
    final assets = geo.assets;
    if (assets == null) {
      if (geo.buildFailed) ref.read(geoPrepWarningProvider.notifier).raise();
      return geo;
    }
    if (assets.unreadable.isNotEmpty) {
      ref.read(geoPrepWarningProvider.notifier).raise();
    }
    final pipeline = ref.read(geoPipelineProvider);
    unawaited(pipeline.pruneStale(keep: assets.directory));
    unawaited(
      ref
          .read(ruleRepositoryProvider)
          .geoUrlsInUse()
          .then(pipeline.pruneUnreferencedSources),
    );
    return geo;
  }

  Future<void> disconnect() =>
      _endSessionAs((active) => active.stoppedByUser());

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
    unawaited(_resume.end());
    final starts = _starts;
    final stopAsked = starts.cancel();
    final active = ref.read(activeConnectionProvider);
    try {
      await ref.read(vpnServiceProvider).disconnect();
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
      SelectedServer() => true,
      SelectedBalancer(group: FavouritesGroupKey()) => true,
      SelectedBalancer() || SelectedAllProviders() => false,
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
      final stored = await ref.read(settingsRepositoryProvider).readSelection();
      if (!ref.mounted) return;
      if (stored != null && state.selection == null) await _adopt(stored);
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
    if (stored case SelectedBalancer(group: FavouritesGroupKey())) {
      // Whether a session still runs on the pool is known once the record an
      // earlier process left is read back, as the repository's writes wait for.
      await ref.read(activeConnectionProvider).restored;
    }
    final groups = await ref.read(configRepositoryProvider).loadProviders();
    if (!ref.mounted || state.selection != null) return;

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

/// Holds a run's results as they arrive. [onArrived] hears them at most once
/// per window. The store is written once, when the run ends in any way, with
/// every result that arrived; a run that delivered nothing writes nothing.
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
    if (!_seen.add(result.index)) return;
    final server = _servers[result.index];
    _arrived.add(
      ServerPing(
        serverId: server.id,
        alive: result.alive,
        delayMs: result.delayMs,
      ),
    );
    _windowTimer ??= Timer(_window, _show);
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

/// A run of pings that a press asked for, and what every press that joined it
/// waits on.
sealed class _PingRequest {
  /// The answer to every press that asked for this run.
  final result = Completer<Result<void, RepositoryFailure>>();

  /// The group whose links are being measured now.
  GroupKey? measuring;

  /// The links being read now, which a stop ends.
  _GroupPingSession? session;

  /// A stop has been asked for, so no further group of the run starts.
  var stopping = false;
}

final class _GroupRequest extends _PingRequest {
  _GroupRequest(this.key);

  final GroupKey key;
}

final class _EveryProviderRequest extends _PingRequest {}

/// «Check ping» presses that wait for the open run, answered by one run.
final class _ServersRequest extends _PingRequest {
  final servers = <SavedServer>[];
}

/// The handle a run holds so a stop can reach it before
/// the links have been read, and after.
class _GroupPingSession {
  final done = Completer<void>();
  var stopRequested = false;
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
