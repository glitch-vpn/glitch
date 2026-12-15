// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show PingResult, VpnEngine;
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/l10n/notification_texts.dart';
import '../../../core/result.dart';
import '../../../data/data_providers.dart';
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
    ref.watch(reportedStatusProvider) == null;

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

/// An open ping of one group's servers. [stop] ends the core's run and stores
/// what has already arrived. [waiting] is the servers whose result is not
/// stored yet, so a row keeps its loader until that write lands.
class GroupPing {
  GroupPing({required this.stop, required this.done, this.waiting = const {}});

  final void Function() stop;
  final Future<void> done;
  final Set<int> waiting;

  GroupPing withWaiting(Set<int> waiting) =>
      GroupPing(stop: stop, done: done, waiting: waiting);
}

class HomeState {
  const HomeState({
    this.selection,
    this.refreshing = const {},
    this.pinging = const {},
    this.groupPings = const {},
    this.pingingServers = const {},
    this.pingingEveryProvider = false,
  });

  final ServerSelection? selection;
  final Set<int> refreshing;
  final Set<GroupKey> pinging;

  /// The open ping of each group, so a second press can stop that run.
  final Map<GroupKey, GroupPing> groupPings;

  /// Servers whose own ping is running, the one button of a television row.
  final Set<int> pingingServers;

  /// A run over every provider is open; it measures them one after another,
  /// so [pinging] alone would blink off between two of them.
  final bool pingingEveryProvider;

  /// Whether [serverId] is still waiting on the open ping of [group]. With no
  /// group, any open run: the list of every provider has no group of its own.
  bool serverAwaitsPing(GroupKey? group, int serverId) {
    if (group == null) {
      return groupPings.values.any((run) => run.waiting.contains(serverId));
    }
    return groupPings[group]?.waiting.contains(serverId) ?? false;
  }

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
    Map<GroupKey, GroupPing>? groupPings,
    Set<int>? pingingServers,
    bool? pingingEveryProvider,
  }) => HomeState(
    selection: selection,
    refreshing: refreshing ?? this.refreshing,
    pinging: pinging ?? this.pinging,
    groupPings: groupPings ?? this.groupPings,
    pingingServers: pingingServers ?? this.pingingServers,
    pingingEveryProvider: pingingEveryProvider ?? this.pingingEveryProvider,
  );

  HomeState withSelection(ServerSelection? selection) => HomeState(
    selection: selection,
    refreshing: refreshing,
    pinging: pinging,
    groupPings: groupPings,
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

  /// How long a run holds results before writing them. Every write re-reads
  /// the servers, so a run stores a batch on this window rather than one
  /// result at a time, and writes whatever remains when it ends.
  @visibleForTesting
  Duration groupPingSaveWindow = const Duration(milliseconds: 300);

  var _stopEveryProvider = false;
  GroupKey? _everyProviderGroup;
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
    unawaited(_restoreSelection());
    return const HomeState();
  }

  /// Subscriptions and timers end with the controller. What arrived is stored
  /// when the store is still open; the state is not touched once it is gone.
  void _endOpenPings() {
    _stopEveryProvider = true;
    for (final session in [..._openSessions]) {
      session.stop();
    }
    for (final arriving in [..._openArrivals]) {
      arriving.stop();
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
  }) => _choose(SelectedServer(serverId, pickedFrom: pickedFrom));

  Future<Result<void, ConnectFailure>> selectGroupAuto(GroupKey group) =>
      _choose(SelectedBalancer(group));

  Future<Result<void, ConnectFailure>> selectAllProviders() =>
      _choose(const SelectedAllProviders());

  /// The selection is what the tunnel runs on, so picking another node while
  /// one is up moves the tunnel onto it. Leaving it to the next connect would
  /// keep traffic on a node the user has just navigated away from.
  Future<Result<void, ConnectFailure>> _choose(
    ServerSelection selection,
  ) async {
    final current = state.selection;
    final moves =
        (current == null || !current.sameSessionAs(selection)) && _isLive();
    // The move exists from the pick on, before any await, so a disconnect the
    // user asks for while the pick is still being stored cancels it.
    final move = ref.read(sessionMoveProvider.notifier);
    final cancelsAtStart = moves ? move.begin() : null;
    try {
      final stored = await _select(selection);
      if (stored case Ok()) await _stampProvider(selection);
      if (cancelsAtStart == null) return stored;

      final moved = await _dropAndStart(cancelsAtStart);
      return switch (moved) {
        Err() => moved,
        Ok() => stored,
      };
    } finally {
      if (cancelsAtStart != null) move.end(cancelsAtStart);
    }
  }

  /// A stamp the store refuses costs the picker its order, not the pick: the
  /// store-failure path has logged it, and the selection and the move go on.
  Future<void> _stampProvider(ServerSelection selection) =>
      ref.read(configRepositoryProvider).markSelectionUsed(selection);

  /// Read off the service rather than off [connectionPhaseProvider]: that one
  /// is fed by the status stream alone and answers `disconnected` until the
  /// first event of the process arrives.
  ///
  /// A move in flight counts as live even though the service reports
  /// `disconnected` in the middle of one: a pick landing in that window would
  /// otherwise take the silent path and leave the tunnel on the node the move
  /// it interrupted was carrying.
  bool _isLive() {
    if (ref.read(sessionMovingProvider)) return true;
    final status = ref.read(vpnServiceProvider).status.status;
    return status == VpnStatus.connected || status == VpnStatus.connecting;
  }

  /// The core answers `connect()` with a silent return while a tunnel is up, so
  /// the running one has to be stopped first. Its own transition lock keeps the
  /// two calls in order, and it force-cleans from `disconnecting` itself, so
  /// waiting for the drop here would only add a queue beside that one.
  ///
  /// The node to start on is read after the drop rather than captured before
  /// it, so a pick made while the tunnel was coming down is the one the new
  /// session carries. A disconnect the user asks for during the move cancels
  /// it, so the new session is not started.
  Future<Result<void, ConnectFailure>> _reconnect() async {
    final move = ref.read(sessionMoveProvider.notifier);
    final cancelsAtStart = move.begin();
    try {
      return await _dropAndStart(cancelsAtStart);
    } finally {
      move.end(cancelsAtStart);
    }
  }

  Future<Result<void, ConnectFailure>> _dropAndStart(int cancelsAtStart) async {
    await ref.read(vpnServiceProvider).disconnect();
    if (ref.read(sessionMoveProvider.notifier).cancelledSince(cancelsAtStart)) {
      return const Ok(null);
    }
    final selection = state.selection;
    if (selection == null) return const Err(NothingSelected());
    return _startTunnel(selection);
  }

  /// Drops the running session and starts one on the current selection, for a
  /// change that only a new session picks up.
  Future<Result<void, ConnectFailure>> reconnect() => _reconnect();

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
    // stop it, and a second run would ask the core for two at once.
    if (state.pinging.isNotEmpty || state.pingingEveryProvider) return;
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
  /// Ping all on another group, or while every provider is being pinged,
  /// stops that open run and starts this one. What has arrived is stored,
  /// and the servers not yet measured keep the latency they had.
  /// [measureEveryProviderPings] does not come through here, or it would
  /// stop the group it is about to measure.
  Future<Result<void, RepositoryFailure>> measureGroupPings(
    GroupKey key,
  ) async {
    if (!ref.mounted) return const Ok(null);
    final open = state.groupPings[key];
    if (open != null) {
      if (state.pingingEveryProvider) _stopEveryProvider = true;
      await _stopGroupRun(key, open);
      return const Ok(null);
    }
    if (_windowsKillSwitchHolds) return const Err(KillSwitchHolding());
    if (state.pingingEveryProvider ||
        state.pinging.isNotEmpty ||
        state.groupPings.isNotEmpty) {
      await _stopOpenGroupRuns();
      if (!ref.mounted) return const Ok(null);
    }
    return _startGroupPing(key);
  }

  Future<void> _stopGroupRun(GroupKey key, GroupPing open) async {
    open.stop();
    await open.done;
    if (ref.mounted) _endGroupPing(key, open.done);
  }

  Future<void> _stopOpenGroupRuns() async {
    _stopEveryProvider = true;
    final runs = Map<GroupKey, GroupPing>.of(state.groupPings);
    for (final run in runs.values) {
      run.stop();
    }
    for (final entry in runs.entries) {
      await entry.value.done;
      if (ref.mounted) _endGroupPing(entry.key, entry.value.done);
    }
  }

  Future<Result<void, RepositoryFailure>> _startGroupPing(GroupKey key) async {
    if (!ref.mounted) return const Ok(null);
    if (_windowsKillSwitchHolds) return const Err(KillSwitchHolding());

    final session = _GroupPingSession();
    _openSessions.add(session);
    unawaited(
      session.done.future.whenComplete(() => _openSessions.remove(session)),
    );
    state = state.copyWith(
      pinging: {...state.pinging, key},
      groupPings: {
        ...state.groupPings,
        key: GroupPing(stop: session.stop, done: session.done.future),
      },
    );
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
      _setGroupWaiting(key, {for (final server in servers) server.id});
      return await _measureLinks(
        servers,
        session: session,
        onStored: (serverIds) => _dropAwaitedServers(key, serverIds),
      );
    } finally {
      session.complete();
      if (ref.mounted) _endGroupPing(key, session.done.future);
    }
  }

  void _setGroupWaiting(GroupKey key, Set<int> waiting) {
    if (!ref.mounted) return;
    final open = state.groupPings[key];
    if (open == null) return;
    state = state.copyWith(
      groupPings: {...state.groupPings, key: open.withWaiting(waiting)},
    );
  }

  void _dropAwaitedServers(GroupKey key, Set<int> serverIds) {
    if (!ref.mounted) return;
    final open = state.groupPings[key];
    if (open == null) return;
    final waiting = {...open.waiting}..removeAll(serverIds);
    if (waiting.length == open.waiting.length) return;
    state = state.copyWith(
      groupPings: {...state.groupPings, key: open.withWaiting(waiting)},
    );
  }

  /// Drops [key]'s run once that run is the one still open. A stop and the
  /// run's own end both call it, and whichever lands second leaves a newer
  /// run alone.
  void _endGroupPing(GroupKey key, Future<void> done) {
    if (!ref.mounted) return;
    if (!identical(state.groupPings[key]?.done, done)) return;
    state = state.copyWith(
      pinging: {...state.pinging}..remove(key),
      groupPings: {...state.groupPings}..remove(key),
    );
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

  /// The latency of [servers] alone, for one server's «Check ping». A server a
  /// run is already open on is left out of this one.
  Future<Result<void, RepositoryFailure>> measureServersPings(
    List<SavedServer> servers,
  ) async {
    if (_windowsKillSwitchHolds) return const Err(KillSwitchHolding());
    final measured = [
      for (final server in servers)
        if (!state.pingingServers.contains(server.id)) server,
    ];
    if (measured.isEmpty) return const Ok(null);

    final ids = {for (final server in measured) server.id};
    state = state.copyWith(pingingServers: {...state.pingingServers, ...ids});
    try {
      return await _measureLinks(measured);
    } finally {
      if (ref.mounted) {
        state = state.copyWith(
          pingingServers: {...state.pingingServers}..removeAll(ids),
        );
      }
    }
  }

  /// One run through the links of [servers], stored as the results arrive. A
  /// batch is written on [groupPingSaveWindow], and whatever remains when the
  /// run ends: every write re-reads the servers. One write is in flight at a
  /// time. A refusal that delivered nothing stores nothing, so the badges
  /// keep what they showed; results that arrived before a failure are stored.
  Future<Result<void, RepositoryFailure>> _measureLinks(
    List<SavedServer> servers, {
    _GroupPingSession? session,
    void Function(Set<int> serverIds)? onStored,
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

    final arriving = _ArrivingPings(
      servers: servers,
      window: groupPingSaveWindow,
      save: ref.read(configRepositoryProvider).savePings,
      mounted: () => ref.mounted,
      done: session?.done,
      onStored: onStored,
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

  /// Measures every provider's servers, one provider after another, so the
  /// core is never asked for two runs at once. A second call stops the run
  /// and leaves the providers not yet reached as they were. A group's own
  /// run already open is left alone.
  Future<Result<void, RepositoryFailure>> measureEveryProviderPings() async {
    if (state.pingingEveryProvider) {
      _stopEveryProvider = true;
      final key = _everyProviderGroup;
      final open = key == null ? null : state.groupPings[key];
      if (key != null && open != null) {
        open.stop();
        await open.done;
        _endGroupPing(key, open.done);
      }
      return const Ok(null);
    }
    if (_windowsKillSwitchHolds) return const Err(KillSwitchHolding());
    if (state.pinging.isNotEmpty) return const Ok(null);

    state = state.copyWith(pingingEveryProvider: true);
    _stopEveryProvider = false;
    try {
      final List<ProviderWithServers> groups;
      try {
        groups = await ref.read(configRepositoryProvider).loadProviders();
      } on StoreFailure catch (failure) {
        return Err(StoreUnavailable(failure));
      }

      for (final group in groups) {
        if (_stopEveryProvider || !ref.mounted) break;
        final key = ProviderGroupKey(group.provider.id);
        _everyProviderGroup = key;
        final measured = await _startGroupPing(key);
        if (_stopEveryProvider || !ref.mounted) break;
        if (measured case Err()) return measured;
      }
      return const Ok(null);
    } finally {
      _everyProviderGroup = null;
      _stopEveryProvider = false;
      if (ref.mounted) {
        state = state.copyWith(pingingEveryProvider: false);
      }
    }
  }

  bool get _windowsKillSwitchHolds => ref.read(windowsKillSwitchHoldsProvider);

  Future<Result<void, ConnectFailure>> connect() async {
    await _settleDefault();
    final selection = state.selection;
    if (selection == null) return const Err(NothingSelected());

    return _startTunnel(selection);
  }

  /// For a start the system made with no screen behind it: the selection is
  /// read from the store here, since nothing has restored it into state yet.
  Future<Result<void, ConnectFailure>> connectStoredSelection() async {
    await _restoreSelection();
    return connect();
  }

  /// The tunnel is recorded before the core is asked rather than after: the
  /// core answers a failed handshake through the status stream, and that
  /// arrives while this call is still awaiting.
  Future<Result<void, ConnectFailure>> _startTunnel(
    ServerSelection selection,
  ) async {
    final active = ref.read(activeConnectionProvider);
    // A throw would otherwise leave the record standing with no status event
    // coming to clear it, and every later delete of that server is refused.
    try {
      final result = await _connect(selection, active);
      switch (result) {
        case Err():
          active.ended();
        case Ok():
          active.settled();
      }
      return result;
    } catch (_) {
      active.ended();
      rethrow;
    }
  }

  Future<Result<void, ConnectFailure>> _connect(
    ServerSelection selection,
    ActiveConnection active,
  ) async {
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
      preferences = await ref.read(settingsRepositoryProvider).read();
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
      final cancelsAtStart = ref.read(sessionMoveProvider.notifier).cancels;
      available = await vpn.availableEngines();
      fingerprint = built.fingerprint ?? preferences.tlsFingerprint;
      final checked = await vpn.ensureLinkVerdicts(
        [for (final pooled in built.servers) pooled.parsed.rawLink],
        fingerprints: [fingerprint],
      );
      if (ref
          .read(sessionMoveProvider.notifier)
          .cancelledSince(cancelsAtStart)) {
        return const Ok(null);
      }
      switch (checked) {
        case Ok(:final value):
          verdicts = value;
        case Err():
          return const Err(LinkCheckFailed());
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
    await active.started(pool.serverIds);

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

    return ref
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
        );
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

  Future<void> disconnect() async {
    ref.read(sessionMoveProvider.notifier).cancel();
    final active = ref.read(activeConnectionProvider);
    await ref.read(vpnServiceProvider).disconnect();
    active.stoppedByUser();
    await active.recorded;
  }

  /// Another VPN app took the tunnel. The session ends, and this process
  /// does not remember a disconnect the user asked for.
  Future<void> takenByAnotherVpn() async {
    ref.read(sessionMoveProvider.notifier).cancel();
    final active = ref.read(activeConnectionProvider);
    await ref.read(vpnServiceProvider).disconnect();
    active.ended();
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
    if (!ref.mounted ||
        state.selection != null ||
        !groups.any((group) => group.servers.isNotEmpty)) {
      return;
    }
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

/// Stores a run's results as they arrive. A batch goes out at most once per
/// window, and one write is in flight: results that arrive during it wait
/// for the next window. Whatever is still held is written when the run ends,
/// including when it fails. A refusal that delivered nothing writes nothing.
class _ArrivingPings {
  _ArrivingPings({
    required List<SavedServer> servers,
    required Duration window,
    required Future<Result<void, RepositoryFailure>> Function(
      Iterable<ServerPing> pings,
    )
    save,
    required bool Function() mounted,
    Completer<void>? done,
    void Function(Set<int> serverIds)? onStored,
  }) : _servers = servers,
       _window = window,
       _save = save,
       _mounted = mounted,
       _done = done ?? Completer<void>(),
       _onStored = onStored;

  final List<SavedServer> _servers;
  final Duration _window;
  final Future<Result<void, RepositoryFailure>> Function(
    Iterable<ServerPing> pings,
  )
  _save;
  final bool Function() _mounted;
  final void Function(Set<int> serverIds)? _onStored;

  final _buffer = <ServerPing>[];
  final _seen = <int>{};
  final Completer<void> _done;
  Timer? _windowTimer;
  Future<void>? _saving;
  StreamSubscription<PingResult>? _subscription;
  var _closed = false;
  var _finishing = false;
  var _streamDone = false;
  var _stopRequested = false;
  RepositoryFailure? _saveFailure;
  Object? _unexpected;

  Future<void> get finished => _done.future;

  /// Ends the run. Results already taken are stored; nothing after is.
  void stop() {
    if (_closed || _finishing) return;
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

  Future<void> _cancel(StreamSubscription<PingResult> subscription) async {
    try {
      await subscription.cancel();
    } on Object {
      // A cancel the plugin refused still ends the run.
    }
    await _finish();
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
    if (_stopRequested) stop();
    await _done.future;
    final subscription = _subscription;
    _subscription = null;
    // A stream that has already ended is not cancelled. That cancel future
    // does not finish, and it would hold the run open after the probe is done.
    if (subscription != null && !_streamDone) {
      try {
        await subscription.cancel();
      } on Object {
        // The plugin refused the cancel. The run has ended.
      }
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
    _buffer.add(
      ServerPing(
        serverId: server.id,
        alive: result.alive,
        delayMs: result.delayMs,
      ),
    );
    _arm();
  }

  void _fail(Object error, StackTrace _) {
    if (error is! PingRunFailed) _unexpected = error;
  }

  void _arm() {
    if (_windowTimer != null || _closed || _buffer.isEmpty || _saving != null) {
      return;
    }
    _windowTimer = Timer(_window, () {
      _windowTimer = null;
      if (_closed) return;
      final write = _write();
      _saving = write;
      unawaited(
        write.whenComplete(() {
          if (identical(_saving, write)) _saving = null;
          if (_saveFailure != null || _unexpected != null) {
            unawaited(_finish());
            return;
          }
          if (!_closed && _buffer.isNotEmpty) _arm();
        }),
      );
    });
  }

  Future<void> _write() async {
    if (_buffer.isEmpty || _saveFailure != null) return;
    final batch = List<ServerPing>.of(_buffer);
    _buffer.clear();
    try {
      switch (await _save(batch)) {
        case Ok():
          if (_mounted()) {
            _onStored?.call({for (final ping in batch) ping.serverId});
          }
        case Err(:final failure):
          _saveFailure = failure;
      }
    } on Object catch (error) {
      // A closed store throws. Once the controller is gone there is nowhere
      // to report it, so the batch is dropped.
      if (_mounted()) _unexpected ??= error;
    }
  }

  Future<void> _finish() async {
    if (_closed || _finishing) {
      await _done.future;
      return;
    }
    _finishing = true;
    _closed = true;
    _windowTimer?.cancel();
    _windowTimer = null;
    final inFlight = _saving;
    if (inFlight != null) await inFlight;
    if (_saveFailure == null) {
      try {
        await _write();
      } on Object catch (error) {
        _unexpected ??= error;
      }
    }
    _buffer.clear();
    if (!_done.isCompleted) _done.complete();
  }
}

/// The handle a group's run publishes so a second press can stop it before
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
