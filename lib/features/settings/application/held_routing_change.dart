// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart' show RoutingRule;
import '../../../data/geo/geo_file_waits.dart';
import '../../../data/live_session.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/session_geo.dart' show GeoFileWaitsInForce;
import '../../../data/vpn/session_routing.dart';
import 'routing_reconnect.dart';

part 'held_routing_change.g.dart';

/// Shows the one notice for the changes that wait for the next connection.
abstract interface class HeldRoutingNotice {
  /// [late] is a notice no press brought just now.
  void show({required bool late});

  void dismiss();
}

/// Compares what the running session took of the routing with what a connect
/// would take now, and has [HeldRoutingNotice] say when they differ. It looks
/// after a routing write ([changed]), when a geo download ends and when a
/// session is confirmed. While a file for this session is coming it waits, so
/// a Reconnect can always do what the notice offers.
///
/// Where all that differs is geo files the session waited for
/// ([SessionRouting.awaited]), the app reconnects by itself
/// ([geoFilesReconnectProvider]) and the notice stands only for what that could
/// not do.
@Riverpod(keepAlive: true)
class HeldRoutingChange extends _$HeldRoutingChange {
  /// How many times the app begins to reconnect one session by itself. Link
  /// losses and writes put an attempt off, and may not do so for ever.
  @visibleForTesting
  static const attemptsPerSession = 3;

  HeldRoutingNotice? _notice;

  /// What the notice was last shown for, which it does not repeat by itself.
  /// With no digest it repeats whatever still differs.
  ({String? digest})? _told;

  /// The digest of the session [_told] belongs to.
  String? _session;

  /// Whether a routing write landed, or a change was told, that no session has
  /// been seen to run. A session whose record says nothing of its routing is
  /// told of only then.
  var _changed = false;

  /// The session the app has begun to reconnect by itself, and how many times it
  /// may begin again. None are left once an attempt was not merely put off.
  SessionRouting? _tried;
  var _attemptsLeft = 0;
  var _reconnecting = false;

  /// Whether something asked for a check while [_reconnecting].
  var _missedCheck = false;

  /// Whether the store failed the check that raised the notice, so what differs
  /// is not known yet and is not news once it is.
  var _toldUnread = false;

  /// Whether the last routing write still waits for its answer.
  var _unanswered = false;
  var _checks = 0;

  @override
  void build() {
    final active = ref.watch(activeConnectionProvider);
    final vpn = ref.watch(vpnServiceProvider);
    final downloads = ref.watch(geoPipelineProvider).downloads;
    _session = active.routing?.digest;
    final subscriptions = [
      active.changes.listen(
        (servers) =>
            _followSession(ended: servers == null && !sessionIsLive(vpn)),
      ),
      vpn.onStatusChanged
          .where((update) => update.status == VpnStatus.connected)
          .listen((_) => unawaited(_check())),
      downloads.changes
          .where((url) => !downloads.of(url).coming)
          .listen((_) => unawaited(_check())),
      vpn.onSessionMarkChanged.listen((_) => _checkAwaited()),
    ];
    // What holds back a reconnect by itself has passed.
    ref.listen(sessionStartProvider, (_, start) {
      if (start == PendingStart.none) _checkAwaited();
    });
    ref.listen(reportedStatsProvider, (before, now) {
      if (before?.linkUp != now?.linkUp && now?.linkUp == true) _checkAwaited();
    });
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
    });
  }

  /// Shows what is held on [notice] from now on, until it is [detach]ed.
  void attach(HeldRoutingNotice notice) {
    _notice = notice;
    unawaited(_check());
  }

  void detach(HeldRoutingNotice notice) {
    if (identical(_notice, notice)) _notice = null;
  }

  /// A routing write of the user's landed.
  Future<void> changed() {
    _changed = _unanswered = true;
    return _check();
  }

  /// A write of a press failed. The writes before it stand, and are told where
  /// they change something for the session.
  Future<void> writeFailed() => _check();

  void _followSession({required bool ended}) {
    // The record of a reconnect by itself is judged once it is over.
    if (_reconnecting && !ended) {
      _missedCheck = true;
      return;
    }
    final digest = ref.read(activeConnectionProvider).routing?.digest;
    if (ended || digest != _session) _withdraw();
    if (ended) _changed = false;
    _session = digest;
    unawaited(_check());
  }

  void _checkAwaited() {
    if (ref.read(activeConnectionProvider).routing?.awaited != null) {
      unawaited(_check());
    }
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
    final notice = _notice;
    if (notice == null || !active.confirmed) {
      // The check that comes once the core has the session up answers the
      // write, as if nothing had been told before it.
      if (_unanswered && _told != null) _told = (digest: null);
      _unanswered = false;
      return;
    }
    if (session == null && !_changed) return;

    final apps = ref.read(installedAppsSourceProvider);
    final AppPreferences preferences;
    final List<RuleGroupWithRules> groups;
    try {
      // The settings first: the watched groups hear of a write a turn after it
      // returns. The loader watches them from before this does, so the files a
      // write starts are already marked as coming.
      preferences = await ref.read(settingsRepositoryProvider).read();
      if (superseded()) return;
      groups = await withoutIdleAppRules(
        await ref.read(ruleRepositoryProvider).watchGroups().first,
        apps,
      );
    } on StoreFailure {
      if (superseded()) return;
      if (_unanswered) {
        _tell(notice, digest: null);
      } else if (_told == null && session != null && _owesFiles(session)) {
        _tell(notice, digest: null);
        _toldUnread = true;
      }
      return;
    }
    if (superseded()) return;

    final scope = session?.scope ?? const UnknownServers();
    String digestWhere(bool Function(RoutingRule rule) runs) => routingDigest(
      groups: groups,
      scope: scope,
      preferences: preferences,
      runs: runs,
    );
    final digest = digestWhere(reachesNextSession);
    if (digest == session?.digest) {
      _changed = _unanswered = false;
      return _withdraw();
    }

    final waits = GeoFileWaits.read(
      groups,
      ref.read(geoPipelineProvider).downloads,
    );
    final waiting = waits.inForce(scope);
    if (waiting.any((wait) => waits.file(wait.url)!.coming)) {
      _unanswered = false;
      return;
    }

    if (session?.awaited case final awaited?
        when waiting.isEmpty &&
            (!identical(session, _tried) || _attemptsLeft > 0) &&
            digestWhere((_) => true) == awaited.asked) {
      final outcome = await _reconnect(session!);
      if (!ref.mounted) return;
      final missed = _missedCheck;
      _missedCheck = false;
      switch (outcome) {
        case GeoFilesReconnect.putOff || GeoFilesReconnect.ended:
          return _followSession(ended: false);
        case GeoFilesReconnect.waits || GeoFilesReconnect.needsPress
            when missed:
          return _check();
        case GeoFilesReconnect.waits:
          _unanswered = false;
          return;
        case GeoFilesReconnect.needsPress:
          break;
      }
    }

    if (!_unanswered && (_toldUnread || _told == (digest: digest))) {
      _told = (digest: digest);
      _toldUnread = false;
      return;
    }
    _tell(notice, digest: digest);
  }

  Future<GeoFilesReconnect> _reconnect(SessionRouting session) async {
    _reconnecting = true;
    if (!identical(session, _tried)) {
      _tried = session;
      _attemptsLeft = attemptsPerSession;
    }
    var outcome = GeoFilesReconnect.ended;
    try {
      return outcome = await ref.read(geoFilesReconnectProvider)(session);
    } finally {
      _reconnecting = false;
      switch (outcome) {
        case GeoFilesReconnect.waits || GeoFilesReconnect.needsPress:
          break;
        case GeoFilesReconnect.putOff:
          _attemptsLeft--;
        case GeoFilesReconnect.ended:
          _attemptsLeft = 0;
      }
    }
  }

  /// Whether [session] still lacks files it waited for, tried or not.
  bool _owesFiles(SessionRouting session) =>
      session.awaited != null || session.digest == _tried?.digest;

  void _tell(HeldRoutingNotice notice, {required String? digest}) {
    final late = !_unanswered;
    _changed = true;
    _unanswered = false;
    _told = (digest: digest);
    _toldUnread = false;
    notice.show(late: late);
  }

  void _withdraw() {
    if (_told == null) return;
    _told = null;
    _toldUnread = false;
    _notice?.dismiss();
  }
}
