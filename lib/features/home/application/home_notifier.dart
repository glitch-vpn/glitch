// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show PingResult;
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/l10n/notification_texts.dart';
import '../../../core/result.dart';
import '../../../core/ui/connect_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/geo/geo_pipeline.dart' show GeoAssets;
import '../../../data/net/first_fetch.dart';
import '../../../data/net/response_policy.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/sources/parse_failure.dart';
import '../../../data/sources/routing_link_import.dart';
import '../../../data/vpn/engine_support.dart' show EngineMode, engineFor;
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/routing_rules_service.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import 'live_node.dart';

part 'home_notifier.g.dart';

@Riverpod(keepAlive: true)
Stream<VpnStatusUpdate> vpnStatus(Ref ref) =>
    ref.watch(vpnServiceProvider).onStatusChanged;

@Riverpod(keepAlive: true)
Stream<VpnStats> vpnStats(Ref ref) =>
    ref.watch(vpnServiceProvider).onStatsChanged;

/// The core pushes the live pool as an event — on every balancer re-pick, and
/// again when `initialize()` re-registers the status port — and reports nothing
/// once a session ends, so the status stream is what clears the last report.
@Riverpod(keepAlive: true)
class ReportedSelectionController extends _$ReportedSelectionController {
  @override
  VpnServerSelection? build() {
    final service = ref.watch(vpnServiceProvider);

    final selections = service.onServerSelectionChanged.listen(
      (report) => state = report,
    );
    final statuses = service.onStatusChanged.listen((update) {
      if (update.status != VpnStatus.connected) state = null;
    });
    ref.onDispose(selections.cancel);
    ref.onDispose(statuses.cancel);

    return service.serverSelection;
  }
}

/// Which node the tunnel is on, which is not always the one it was started
/// from: a balancer moves its pick during a session, and a reconnect onto a new
/// selection lands before the app is told.
@riverpod
LiveConnection? liveConnection(Ref ref) {
  if (ref.watch(connectionPhaseProvider) != ConnectionPhase.connected) {
    return null;
  }

  return resolveLiveConnection(
    ref.watch(reportedSelectionControllerProvider),
    ref.watch(handedOverServersProvider),
    ref.watch(configGroupsProvider).value ?? const [],
  );
}

/// The ids the connect handed the core, which the core's own position is read
/// against. They survive the process, so a relaunch over a live tunnel has them
/// once the store answers.
@Riverpod(keepAlive: true)
class HandedOverServers extends _$HandedOverServers {
  @override
  List<int>? build() {
    final active = ref.watch(activeConnectionProvider);

    final changes = active.changes.listen((ids) => state = ids);
    ref.onDispose(changes.cancel);

    return active.handedOver;
  }
}

/// Last used first and never used last; a tie keeps the store's own order.
///
/// Not `whenData`: a stream that fails before its first value is loading with
/// the error attached, and `whenData` hands that on as plain loading.
@riverpod
AsyncValue<List<ProviderWithServers>> providersByLastUse(Ref ref) => switch (ref
    .watch(configGroupsProvider)) {
  AsyncValue(:final error?, :final stackTrace) => AsyncError(
    error,
    stackTrace ?? StackTrace.current,
  ),
  AsyncValue(:final value?) => AsyncData(_byLastUse(value)),
  _ => const AsyncLoading(),
};

List<ProviderWithServers> _byLastUse(List<ProviderWithServers> groups) {
  final ranked =
      groups.indexed.toList()..sort((a, b) {
        final (indexA, groupA) = a;
        final (indexB, groupB) = b;
        final byUse = _lastUsedFirst(
          groupA.provider.lastUsedAt,
          groupB.provider.lastUsedAt,
        );
        return byUse != 0 ? byUse : indexA.compareTo(indexB);
      });
  return [for (final (_, group) in ranked) group];
}

int _lastUsedFirst(DateTime? usedA, DateTime? usedB) => switch ((
  usedA,
  usedB,
)) {
  (null, null) => 0,
  (null, _) => 1,
  (_, null) => -1,
  (final DateTime a?, final DateTime b?) => b.compareTo(a),
};

/// The core reports the exit addresses only while a session is up and goes
/// silent when one ends, so the status stream is what clears the last report.
@Riverpod(keepAlive: true)
class ExternalAddressesController extends _$ExternalAddressesController {
  @override
  ExternalAddresses build() {
    final service = ref.watch(vpnServiceProvider);

    final addresses = service.onExternalIpChanged.listen(
      (report) => state = ExternalAddresses.from(report),
    );
    final statuses = service.onStatusChanged.listen((update) {
      if (update.status != VpnStatus.connected) {
        state = ExternalAddresses.pending;
      }
    });
    ref.onDispose(addresses.cancel);
    ref.onDispose(statuses.cancel);

    final reported = service.externalIp;
    return reported == null
        ? ExternalAddresses.pending
        : ExternalAddresses.from(reported);
  }
}

/// True from launch until the core has said what it is doing: `initialize()`
/// replays a live session's status once it has registered the status port, and
/// says nothing when there is no tunnel, so the end of that call is the signal,
/// not the first event. Until then [connectionPhase] answers `disconnected`
/// only because nothing has answered yet.
@riverpod
bool coreCollecting(Ref ref) =>
    ref.watch(vpnInitializationProvider).isLoading &&
    !ref.watch(vpnStatusProvider).hasValue;

@riverpod
ConnectionPhase connectionPhase(Ref ref) {
  final status = ref.watch(vpnStatusProvider).value?.status;
  return switch (status) {
    VpnStatus.connected => ConnectionPhase.connected,
    VpnStatus.connecting => ConnectionPhase.connecting,
    VpnStatus.disconnecting => ConnectionPhase.disconnecting,
    VpnStatus.error => ConnectionPhase.error,
    VpnStatus.disconnected || null => ConnectionPhase.disconnected,
  };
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
class RefreshRefusals {
  const RefreshRefusals({this.refused = const [], this.routingRefused});

  static const empty = RefreshRefusals();

  final List<ParseFailure> refused;
  final RoutingLinkRefusal? routingRefused;

  bool get isEmpty => refused.isEmpty && routingRefused == null;
  bool get isNotEmpty => !isEmpty;
}

class HomeState {
  const HomeState({
    this.selection,
    this.refreshing = const {},
    this.pinging = const {},
  });

  final ServerSelection? selection;
  final Set<int> refreshing;
  final Set<int> pinging;

  int? get selectedServerId => switch (selection) {
    SelectedServer(:final serverId) => serverId,
    SelectedBalancer() || SelectedAllProviders() || null => null,
  };

  int? get selectedBalancerProviderId => switch (selection) {
    SelectedBalancer(:final providerId) => providerId,
    SelectedServer() || SelectedAllProviders() || null => null,
  };

  bool get selectedAllProviders => selection?.choosesEveryProvider ?? false;

  /// Whether the selection is one of the balancers rather than a pinned server.
  bool get balanced => switch (selection) {
    SelectedBalancer() || SelectedAllProviders() => true,
    SelectedServer() || null => false,
  };

  HomeState copyWith({Set<int>? refreshing, Set<int>? pinging}) => HomeState(
    selection: selection,
    refreshing: refreshing ?? this.refreshing,
    pinging: pinging ?? this.pinging,
  );

  HomeState withSelection(ServerSelection? selection) =>
      HomeState(selection: selection, refreshing: refreshing, pinging: pinging);
}

/// The connect button lives in the shell, so every destination acts through
/// this notifier; an autoDispose lifetime would hand it a disposed ref halfway
/// through a connect.
@Riverpod(keepAlive: true)
class HomeController extends _$HomeController {
  @override
  HomeState build() {
    final statuses = ref
        .watch(vpnServiceProvider)
        .onStatusChanged
        .listen(_releaseOnDrop);
    ref.onDispose(statuses.cancel);
    final moves = ref
        .watch(configRepositoryProvider)
        .selectionMoves
        .listen((_) => unawaited(_followStoredSelection()));
    ref.onDispose(moves.cancel);
    unawaited(_restoreSelection());
    return const HomeState();
  }

  /// A tunnel that dies on its own carries nothing any more, so the guard over
  /// its servers has to lift without the user asking for anything.
  void _releaseOnDrop(VpnStatusUpdate update) {
    switch (update.status) {
      case VpnStatus.disconnected || VpnStatus.error:
        ref.read(activeConnectionProvider).dropped();
      case VpnStatus.connecting ||
          VpnStatus.connected ||
          VpnStatus.disconnecting:
        break;
    }
  }

  Future<Result<void, ConnectFailure>> selectServer(int serverId) =>
      _choose(SelectedServer(serverId));

  Future<Result<void, ConnectFailure>> selectBalancer(int providerId) =>
      _choose(SelectedBalancer(providerId));

  Future<Result<void, ConnectFailure>> selectAllProviders() =>
      _choose(const SelectedAllProviders());

  /// The selection is what the tunnel runs on, so picking another node while
  /// one is up moves the tunnel onto it. Leaving it to the next connect would
  /// keep traffic on a node the user has just navigated away from.
  Future<Result<void, ConnectFailure>> _choose(
    ServerSelection selection,
  ) async {
    final moves = state.selection != selection && _isLive();
    final stored = await _select(selection);
    if (stored case Ok()) await _stampProvider(selection);
    if (!moves) return stored;

    final moved = await _reconnect();
    return switch (moved) {
      Err() => moved,
      Ok() => stored,
    };
  }

  /// A stamp the store refuses costs the picker its order, not the pick: the
  /// store-failure path has logged it, and the selection and the move go on.
  Future<void> _stampProvider(ServerSelection selection) =>
      ref.read(configRepositoryProvider).markSelectionUsed(selection);

  int _moves = 0;

  /// Read off the service rather than off [connectionPhaseProvider]: that one
  /// is fed by the status stream alone and answers `disconnected` until the
  /// first event of the process arrives.
  ///
  /// A move in flight counts as live even though the service reports
  /// `disconnected` in the middle of one: a pick landing in that window would
  /// otherwise take the silent path and leave the tunnel on the node the move
  /// it interrupted was carrying.
  bool _isLive() {
    if (_moves > 0) return true;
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
  /// session carries.
  Future<Result<void, ConnectFailure>> _reconnect() async {
    _moves++;
    try {
      await ref.read(vpnServiceProvider).disconnect();
      final selection = state.selection;
      if (selection == null) return const Err(NothingSelected());
      return await _startTunnel(selection);
    } finally {
      _moves--;
    }
  }

  /// Drops the running session and starts one on the current selection, for a
  /// change that only a new session picks up.
  Future<Result<void, ConnectFailure>> reconnect() => _reconnect();

  Future<AddConfigOutcome> addConfigs(String blob) async {
    final result = await ref.read(configRepositoryProvider).addConfigs(blob);
    final added = result.added.firstOrNull;
    if (added != null) unawaited(_measureAfterAdd(added.providerId));
    return AddConfigOutcome(
      added: result.added.length,
      duplicates: result.duplicates,
      rejected: result.rejected,
      unstored: result.unstored,
    );
  }

  /// A server just added shows a ping without a tap on the pulse. The run
  /// happens beside the add, so a refused or failed one leaves the badges as
  /// they are and the add unaffected.
  Future<void> _measureAfterAdd(int providerId) async {
    try {
      await measurePings(providerId);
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
        : FirstFetchLanded(added);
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
          ),
        ),
        Err(:final failure) => Err(failure),
      };
    } finally {
      state = state.copyWith(
        refreshing: {...state.refreshing}..remove(providerId),
      );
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

  /// Latency is measured through the links themselves and needs no tunnel, so
  /// this works while disconnected.
  Future<Result<void, RepositoryFailure>> measurePings(int providerId) async {
    final List<ProviderWithServers> groups;
    try {
      groups = await ref.read(configRepositoryProvider).loadProviders();
    } on StoreFailure catch (failure) {
      return Err(StoreUnavailable(failure));
    }
    final group = groups.where((g) => g.provider.id == providerId).firstOrNull;
    if (group == null || group.servers.isEmpty) return const Ok(null);

    final EngineMode engineMode;
    try {
      engineMode =
          (await ref.read(settingsRepositoryProvider).read()).engineMode;
    } on StoreFailure catch (failure) {
      return Err(StoreUnavailable(failure));
    }

    state = state.copyWith(pinging: {...state.pinging, providerId});
    try {
      final run = await ref
          .read(vpnServiceProvider)
          .measurePings(
            group.servers.map((s) => s.rawLink).toList(),
            engine: engineFor(engineMode),
          );
      // A refused run measured nothing, so the badges keep what they showed.
      final List<PingResult> results;
      switch (run) {
        case Ok(:final value):
          results = value;
        case Err():
          return const Ok(null);
      }

      return await ref.read(configRepositoryProvider).savePings([
        for (final result in results)
          if (result.index < group.servers.length)
            ServerPing(
              serverId: group.servers[result.index].id,
              alive: result.alive,
              delayMs: result.delayMs,
            ),
      ]);
    } finally {
      state = state.copyWith(pinging: {...state.pinging}..remove(providerId));
    }
  }

  Future<Result<void, ConnectFailure>> connect() async {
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

    var pool = connectPoolFor(
      selection,
      groups,
      xrayBalancerStrategy: preferences.xrayBalancerStrategy,
      mihomoBalancerStrategy: preferences.mihomoBalancerStrategy,
    );
    if (pool == null) return const Err(NothingSelected());
    if (selection.choosesEveryProvider) {
      final available = await ref.read(vpnServiceProvider).availableEngines();
      final protocols = {
        for (final pooled in pool.servers) pooled.parsed.protocol,
      };
      pool = narrowToEngine(
        pool,
        available: available,
        mode: preferences.engineMode,
      );
      if (pool == null) {
        return Err(
          NoEngineCarriesGroup(protocols: protocols, available: available),
        );
      }
    }
    await active.started(pool.serverIds);

    final ServerScope scope =
        selection.choosesEveryProvider
            ? const EveryProviderServers()
            : ProviderServers(pool.providers.first.id);
    final inForce = groupsInForce(
      groups: ruleGroups,
      scope: scope,
      depth: routingDepthOf(preferences),
    );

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

  /// Slices the geo tags the session's rules reference out of their source
  /// files into a versioned directory the tunnel points at, and prunes the
  /// versions it replaces. No geo rule in play returns the empty path and
  /// builds nothing. A build that fails leaves the path empty and warns the
  /// shell, and a rule whose file is missing is left out of the session. A
  /// user's `block` or `proxy` rule without its file refuses the connect.
  Future<_GeoPreparation> _prepareGeo({
    required List<RuleGroupWithRules> groupsInForce,
  }) async {
    final included = groupsInForce;
    final inputs = resolveGeoInputs(included);
    if (inputs.geoip.isEmpty && inputs.geosite.isEmpty) {
      return _GeoPreparation(inputs: inputs, included: included);
    }

    final pipeline = ref.read(geoPipelineProvider);
    final built = await pipeline.buildAssets(
      geoipFiles: inputs.geoip,
      geositeFiles: inputs.geosite,
    );
    switch (built) {
      case Ok(:final value):
        if (value.unreadable.isNotEmpty) {
          ref.read(geoPrepWarningProvider.notifier).raise();
        }
        unawaited(pipeline.pruneStale(keep: value.directory));
        unawaited(
          ref
              .read(ruleRepositoryProvider)
              .geoUrlsInUse()
              .then(pipeline.pruneUnreferencedSources),
        );
        return _GeoPreparation(
          inputs: inputs,
          included: included,
          assets: value,
        );
      case Err():
        ref.read(geoPrepWarningProvider.notifier).raise();
        final namesUserMustHoldRule = [
          ...inputs.geoip,
          ...inputs.geosite,
        ].any((file) => file.userMustHoldTags.isNotEmpty);
        return _GeoPreparation(
          inputs: inputs,
          included: included,
          refusesConnect: namesUserMustHoldRule,
        );
    }
  }

  Future<void> disconnect() async {
    await ref.read(vpnServiceProvider).disconnect();
    ref.read(activeConnectionProvider).ended();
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
    if (!_isConnectable(selection, groups)) await _select(null);
  }

  /// A refresh, from the screen or the scheduler, that removed the selected
  /// server moved the stored pick to its group's Auto; the state follows what
  /// the store holds. A tap sets the state ahead of the store, so a pinned
  /// server is let go only once no group holds it.
  Future<void> _followStoredSelection() async {
    final pinned = state.selection;
    if (pinned is! SelectedServer) return;

    final ServerSelection? stored;
    final List<ProviderWithServers> groups;
    try {
      stored = await ref.read(settingsRepositoryProvider).readSelection();
      groups = await ref.read(configRepositoryProvider).loadProviders();
    } on StoreFailure {
      return;
    }
    if (!ref.mounted || state.selection != pinned) return;
    if (stored == pinned || _isConnectable(pinned, groups)) return;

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
      if (stored == null || !ref.mounted || state.selection != null) return;

      final groups = await ref.read(configRepositoryProvider).loadProviders();
      if (!ref.mounted || state.selection != null) return;

      if (_isConnectable(stored, groups)) {
        state = state.withSelection(stored);
      } else {
        await ref.read(settingsRepositoryProvider).setSelection(null);
      }
    } on StoreFailure {
      return;
    }
  }

  bool _isConnectable(
    ServerSelection selection,
    List<ProviderWithServers> groups,
  ) => switch (selection) {
    SelectedServer(:final serverId) => groups
        .expand((group) => group.servers)
        .any((server) => server.id == serverId),
    SelectedBalancer(:final providerId) => groups.any(
      (group) => group.provider.id == providerId && group.servers.isNotEmpty,
    ),
    SelectedAllProviders() => anyServers(groups),
  };
}

/// What a session's geo build leaves for the connect: the folder, and the tags
/// its files hold, which the session's geo rules are resolved against.
class _GeoPreparation {
  const _GeoPreparation({
    required this.inputs,
    required this.included,
    this.assets,
    this.refusesConnect = false,
  });

  final GeoInputs inputs;

  /// The rule groups the session reads.
  final List<RuleGroupWithRules> included;

  /// Null when nothing was built.
  final GeoAssets? assets;
  final bool refusesConnect;

  List<RuleGroupWithRules> resolve(List<RuleGroupWithRules> groups) =>
      resolveGeoRules(
        groups,
        inputs: inputs,
        geoipFiles: assets?.geoipFiles ?? const [],
        geositeFiles: assets?.geositeFiles ?? const [],
      );

  Set<int> get ruleIdsWithoutFile => geoRuleIdsWithoutFile(
    included,
    inputs: inputs,
    geoipFiles: assets?.geoipFiles ?? const [],
    geositeFiles: assets?.geositeFiles ?? const [],
  );
}
