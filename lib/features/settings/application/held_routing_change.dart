// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../data/connect_cause.dart' show deviceOfflineProvider;
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart' show RoutingRule;
import '../../../data/geo/geo_file_waits.dart';
import '../../../data/live_session.dart';
import '../../../data/repositories/config_repository.dart'
    show ProviderWithServers;
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/session_geo.dart' show GeoFileWaitsInForce;
import '../../../data/vpn/session_geo_lists.dart';
import '../../../data/vpn/session_routing.dart';
import '../../../data/vpn/vpn_service.dart'
    show
        ConfigsUnreadable,
        ConnectFailure,
        LinkCheckFailed,
        RulesWouldBeLost,
        SwitchFailed,
        SwitchRecordNotSaved;
import 'routing_reconnect.dart';

part 'held_routing_change.g.dart';

/// The interface over the running session, which a reconnect breaks the open
/// connections of.
abstract interface class HeldRoutingHost {
  /// Whether the person may still be making a change: a drawer, a sheet or a
  /// screen of its own is open in front of them, and they have touched the app a
  /// moment ago.
  bool get handAtWork;

  /// Tells why a change did not take hold.
  void report(ConnectFailure failure);
}

/// How long the store has to rest after a write before the app reconnects for
/// it, so that several changes cost one reconnect.
@Riverpod(keepAlive: true)
Duration changesRest(Ref ref) => const Duration(seconds: 2);

/// The longest a change waits for a hand that no longer moves, or for a file
/// that is still coming. With [changesRest] and the reconnect itself it is in
/// force within half a minute.
const changeHeldAtMost = Duration(seconds: 25);

/// What stands between the settings and the running session.
enum ChangeStanding {
  /// The session runs what is stored, or none runs.
  inForce,

  /// Something stored is not in force yet, and the app takes it up by itself.
  pending,

  /// Something stored is not in force, and the app does not try it again: the
  /// session with it did not come up, or runs in another mode than the chosen
  /// one. It ends with another change, the change taken back, or a new session.
  refused,
}

/// Compares what the running session took of the routing, the settings and its
/// servers with what a connect would take now, and reconnects by itself where
/// they differ. It looks once the store has rested after a write, whoever made
/// it, when a geo download ends and when a session is confirmed. While a file
/// for this session is coming or the hand is at work ([HeldRoutingHost]) it
/// waits, [changeHeldAtMost] at the longest.
///
/// Where all that differs is geo files the session waited for
/// ([SessionRouting.awaited]), the session is first changed in place
/// ([geoFilesReconnectProvider]).
///
/// A difference that came by itself, a mended geo file or an update of a
/// subscription, never costs the session a geo rule that is in force: it is then
/// left for the next connect, or for another file. One the person made goes
/// through, and the rules it is without say so.
///
/// Its state is the one answer to whether what the settings show is in force.
@Riverpod(keepAlive: true)
class HeldRoutingChange extends _$HeldRoutingChange {
  /// How many times the app begins to reconnect by itself for one change. Link
  /// losses, writes and starts put an attempt off, and may not do so for ever.
  @visibleForTesting
  static const attemptsPerChange = 3;

  HeldRoutingHost? _host;
  Timer? _rest;

  /// Runs while a change waits for a file, from the first look that found both.
  Timer? _filesWait;

  /// The digest of the session on record.
  String? _session;

  /// The first digest seen beside a session whose record says nothing of its
  /// routing, which stands for what that session took.
  String? _unrecorded;

  /// Whether that session is without a record because the core has not said if a
  /// change went through, so whether it runs what is stored is not known.
  var _unanswered = false;

  /// What the person has set of the digest's sources while the session on record
  /// had all of it: their own rules, the settings and which providers' groups are
  /// off. A difference that leaves it as it is came by itself. Null where nobody
  /// has seen that session in force.
  String? _own;

  /// Whether the last change was given up since it would have cost a rule. Other
  /// files can mend that.
  var _heldBack = false;

  /// The change that failed for a reason that passes and has had its one more
  /// try.
  String? _triedAgain;

  /// Whether the device was without a network at some time during the attempt
  /// under way. What fails then says nothing of the change and costs no attempt.
  var _networkWent = false;

  /// The geo files the app has begun to take up in place, and how many times it
  /// may begin again. None are left once an attempt was not merely put off.
  AwaitedGeoFiles? _filesTried;
  var _filesAttemptsLeft = 0;

  /// The same for a reconnect onto what [_triedFor] is the digest of.
  String? _triedFor;
  var _attemptsLeft = 0;

  var _reconnecting = false;

  /// Whether something asked for a check while [_reconnecting].
  var _missedCheck = false;
  var _checks = 0;

  @override
  ChangeStanding build() {
    final active = ref.watch(activeConnectionProvider);
    final vpn = ref.watch(vpnServiceProvider);
    final downloads = ref.watch(geoPipelineProvider).downloads;
    final db = ref.watch(appDatabaseProvider);
    _session = active.routing?.digest;
    final subscriptions = [
      active.changes.listen(
        (servers) =>
            _followSession(ended: servers == null && !sessionIsLive(vpn)),
      ),
      vpn.onStatusChanged
          .where((update) => update.status == VpnStatus.connected)
          .listen((_) => unawaited(_check())),
      downloads.changes.where((url) => !downloads.of(url).coming).listen((url) {
        if (_heldBack && downloads.of(url).failure == null) {
          _triedFor = null;
          _heldBack = false;
        }
        unawaited(_check());
      }),
      vpn.onSessionMarkChanged.listen((_) => unawaited(_check())),
      db
          .tableUpdates(
            TableUpdateQuery.onAllTables([
              db.appSettings,
              db.providers,
              db.servers,
              db.ruleGroups,
              db.ruleGroupScopes,
              db.rules,
              db.ruleTargets,
              db.ruleTargetHops,
            ]),
          )
          .listen((_) => _written()),
    ];
    // What holds back a reconnect by itself has passed.
    ref.listen(sessionStartProvider, (_, start) {
      if (start == PendingStart.none) unawaited(_check());
    });
    ref.listen(reportedStatsProvider, (before, now) {
      if (before?.linkUp != now?.linkUp && now?.linkUp == true) {
        unawaited(_check());
      }
    });
    ref.listen(sessionGeoListsProvider, (_, _) => unawaited(_check()));
    ref.listen(deviceOfflineProvider, (_, offline) {
      if (offline) {
        _networkWent = true;
      } else {
        _checkAfterRest();
      }
    });
    ref.onDispose(() {
      _rest?.cancel();
      _filesWait?.cancel();
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
    });
    return ChangeStanding.inForce;
  }

  /// Reconnects under [host] from now on, until it is [detach]ed.
  void attach(HeldRoutingHost host) {
    _host = host;
    unawaited(_check());
  }

  void detach(HeldRoutingHost host) {
    if (!identical(_host, host)) return;
    _host = null;
    _rest?.cancel();
  }

  /// The hand may have left the settings: a container closed, or the app came
  /// back to the front.
  void handLifted() => unawaited(_check());

  /// The person turned to something else, so nothing more is coming.
  void appLeft() {
    _rest?.cancel();
    unawaited(_check());
  }

  void _written() {
    if (_host == null || !sessionIsLive(ref.read(vpnServiceProvider))) return;
    _checkAfterRest();
    // A refused change made again within the rest is told by what stands between.
    if (state == ChangeStanding.refused) unawaited(_check());
  }

  void _checkAfterRest() {
    _rest?.cancel();
    _rest = Timer(ref.read(changesRestProvider), () => unawaited(_check()));
  }

  void _followSession({required bool ended}) {
    // The record of a reconnect by itself is judged once it is over.
    if (_reconnecting && !ended) {
      _missedCheck = true;
      return;
    }
    final digest = ref.read(activeConnectionProvider).routing?.digest;
    if (ended || digest != _session) {
      _unrecorded = null;
      _unanswered = false;
      _own = null;
      _triedFor = null;
    }
    _session = digest;
    unawaited(_check());
  }

  Future<void> _check() async {
    if (_reconnecting) {
      _missedCheck = true;
      return;
    }
    final check = ++_checks;
    bool superseded() => !ref.mounted || check != _checks;

    final active = ref.read(activeConnectionProvider);
    await active.restored;
    if (superseded()) return;
    final session = active.routing;
    if (!active.confirmed) {
      if (!sessionIsLive(ref.read(vpnServiceProvider))) {
        state = ChangeStanding.inForce;
      }
      return;
    }
    if (_host == null) return;

    final apps = ref.read(installedAppsSourceProvider);
    final AppPreferences preferences;
    final List<RuleGroupWithRules> stored;
    final List<ProviderWithServers> providers;
    try {
      // The settings first: the watched groups hear of a write a turn after it
      // returns. The loader watches them from before this does, so the files a
      // write starts are already marked as coming.
      preferences = await ref.read(settingsRepositoryProvider).read();
      if (superseded()) return;
      providers = await ref.read(configRepositoryProvider).loadProviders();
      if (superseded()) return;
      stored = await withoutIdleAppRules(
        await ref.read(ruleRepositoryProvider).watchGroups().first,
        apps,
      );
    } on StoreFailure {
      // A connect could not read it either. The next event looks again.
      return;
    }
    if (superseded()) return;

    final scope = session?.scope ?? const UnknownServers();
    final mode =
        active.proxy?.mode ??
        active.heldSession.mode ??
        preferences.connectionMode;
    String digestWhere(
      bool Function(RoutingRule rule) runs, {
      List<RuleGroupWithRules>? groups,
    }) => routingDigest(
      groups: groups ?? stored,
      scope: scope,
      preferences: preferences,
      providers: providers,
      serverIds: active.handedOver ?? const [],
      mode: mode,
      engine: session?.engine,
      runs: runs,
    );
    final digest = digestWhere(reachesNextSession);
    final taken = session?.digest ?? (_unrecorded ??= digest);
    final inOtherMode = mode != preferences.connectionMode;
    // The digest holds the addresses of the files and not what is in them.
    final otherFiles = ref.read(sessionGeoListsProvider);
    final change = otherFiles == null ? digest : '$digest $otherFiles';
    final asked = digestWhere(
      (_) => true,
      groups: [
        for (final entry in stored)
          if (entry.group.providerId == null) entry,
      ],
    );
    final own =
        '$asked ${[for (final entry in stored)
          if (entry.group.providerId != null && !entry.group.enabled) entry.group.id]}';
    if (digest == taken) _own = own;
    // What is stored has moved on, so the same change made again is a new one.
    if (change != _triedFor) _triedFor = null;
    if (change != _triedAgain) _triedAgain = null;
    // After a start of the app its files are read a moment later than its digest.
    if (!(session?.refused ?? change).startsWith(change)) {
      active.changeRefused(null);
    }
    if (digest == taken && otherFiles == null) {
      _filesWait?.cancel();
      _filesWait = null;
      state =
          inOtherMode || (_unanswered && session == null)
              ? ChangeStanding.refused
              : ChangeStanding.inForce;
      return;
    }
    final spent =
        change == session?.refused ||
        (change == _triedFor && _attemptsLeft == 0);
    state = spent ? ChangeStanding.refused : ChangeStanding.pending;

    final waits = GeoFileWaits.read(
      stored,
      ref.read(geoPipelineProvider).downloads,
    );
    final waiting = waits.inForce(scope);
    if (waiting.any((wait) => waits.file(wait.url)!.coming)) {
      if (spent) return;
      final wait =
          _filesWait ??= Timer(changeHeldAtMost, () => unawaited(_check()));
      if (wait.isActive) return;
    }
    if (_rest?.isActive ?? false) return;
    // An engine that starts with no network can fail for that alone.
    if (ref.read(deviceOfflineProvider)) return;
    if (_host?.handAtWork ?? true) return;

    if (session?.awaited case final awaited?
        when waiting.isEmpty &&
            (!identical(awaited, _filesTried) || _filesAttemptsLeft > 0) &&
            digestWhere((_) => true) == awaited.asked) {
      final outcome = await _takeUpFiles(session!);
      if (!ref.mounted) return;
      final missed = _missedCheck;
      _missedCheck = false;
      switch (outcome) {
        case Err(:final failure):
          _session = active.routing?.digest;
          return _refuse(change, failure);
        case Ok(value: GeoFilesReconnect.putOff || GeoFilesReconnect.ended):
          return _followSession(ended: false);
        case Ok() when missed:
          return _check();
        case Ok(value: GeoFilesReconnect.waits):
          return;
        case Ok(value: GeoFilesReconnect.notInPlace):
          break;
      }
    }

    if (spent) return;
    if (_triedFor != change) {
      _triedFor = change;
      _attemptsLeft = attemptsPerChange;
    }
    await _reconnect(session, change, keepsRules: own == (_own ?? own));
  }

  /// The app does not try [change] again by itself, nor does a later process
  /// where [failure] is the change's. One that passes, over a session that goes
  /// on, is worth one more try before anybody is told.
  void _refuse(String change, ConnectFailure failure) {
    final active = ref.read(activeConnectionProvider);
    final live = sessionIsLive(ref.read(vpnServiceProvider));
    final passes =
        failure is LinkCheckFailed ||
        failure is ConfigsUnreadable ||
        failure is SwitchRecordNotSaved;
    final wentWithNetwork = _networkWent && (passes || failure is SwitchFailed);
    if (live && (wentWithNetwork || passes && _triedAgain != change)) {
      if (!wentWithNetwork) _triedAgain = change;
      return _checkAfterRest();
    }
    _triedFor = change;
    _attemptsLeft = 0;
    if (!passes) active.changeRefused(change);
    _host?.report(failure);
    if (!live) return;
    _unanswered = active.routing == null && _unrecorded == null;
    state = ChangeStanding.refused;
  }

  Future<void> _reconnect(
    SessionRouting? before,
    String change, {
    required bool keepsRules,
  }) async {
    final active = ref.read(activeConnectionProvider);
    _reconnecting = true;
    _networkWent = false;
    final Result<void, ConnectFailure>? answer;
    try {
      answer = await ref.read(routingReconnectProvider)(keepsRules: keepsRules);
    } finally {
      _reconnecting = false;
    }
    if (!ref.mounted) return;
    switch (answer) {
      case null:
        break;
      // Another start or a stop took over.
      case Ok() when identical(active.routing, before):
        if (!_networkWent) _attemptsLeft--;
      case Ok():
        _attemptsLeft = 0;
      case Err(failure: RulesWouldBeLost()):
        _attemptsLeft = 0;
        _heldBack = true;
        state = ChangeStanding.refused;
      case Err(:final failure):
        _refuse(change, failure);
    }
    _session = active.routing?.digest;
    final missed = _missedCheck;
    _missedCheck = false;
    if (missed) await _check();
  }

  Future<Result<GeoFilesReconnect, SwitchFailed>> _takeUpFiles(
    SessionRouting session,
  ) async {
    _reconnecting = true;
    _networkWent = false;
    if (!identical(session.awaited, _filesTried)) {
      _filesTried = session.awaited;
      _filesAttemptsLeft = attemptsPerChange;
    }
    Result<GeoFilesReconnect, SwitchFailed> outcome = const Ok(
      GeoFilesReconnect.ended,
    );
    try {
      return outcome = await ref.read(geoFilesReconnectProvider)(session);
    } finally {
      _reconnecting = false;
      switch (outcome) {
        case Ok(value: GeoFilesReconnect.waits || GeoFilesReconnect.notInPlace):
          break;
        case Ok(value: GeoFilesReconnect.putOff):
          _filesAttemptsLeft--;
        case Ok(value: GeoFilesReconnect.ended) || Err():
          _filesAttemptsLeft = 0;
      }
    }
  }
}
