// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/geo/geo_file_waits.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/session_routing.dart';
import 'routing_reconnect.dart';

part 'held_routing_change.g.dart';

/// Shows the one notice for the changes that wait for the next connection.
abstract interface class HeldRoutingNotice {
  /// [late] is a notice no press brought just now. [missing] is why a Reconnect
  /// cannot take the changes up: a user's `block`, `proxy` or `route` rule has
  /// no geo file.
  void show({required bool late, GeoFileWait? missing});

  void dismiss();
}

/// Compares what the running session took of the routing with what a connect
/// would take now, and has [HeldRoutingNotice] say when they differ. It looks
/// after a routing write ([changed]), when a geo download ends and when a
/// session is confirmed. While a file for this session is coming it waits, so
/// a Reconnect can always do what the notice offers.
@Riverpod(keepAlive: true)
class HeldRoutingChange extends _$HeldRoutingChange {
  HeldRoutingNotice? _notice;

  /// What the notice was last shown for, which it does not repeat by itself.
  /// With no digest it repeats whatever still differs.
  ({String? digest, bool refused})? _told;

  /// The digest of the session [_told] belongs to.
  String? _session;

  /// Whether a routing write landed, or a change was told, that no session has
  /// been seen to run. A session whose record says nothing of its routing is
  /// told of only then.
  var _changed = false;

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
        (servers) => _followSession(
          active.routing?.digest,
          ended: servers == null && !sessionIsLive(vpn),
        ),
      ),
      vpn.onStatusChanged
          .where((update) => update.status == VpnStatus.connected)
          .listen((_) => unawaited(_check())),
      downloads.changes
          .where((url) => !downloads.of(url).coming)
          .listen((_) => unawaited(_check())),
    ];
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

  void _followSession(String? digest, {required bool ended}) {
    if (ended || digest != _session) _withdraw();
    if (ended) _changed = false;
    _session = digest;
    unawaited(_check());
  }

  Future<void> _check() async {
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
      if (_unanswered && _told != null) _told = (digest: null, refused: false);
      _unanswered = false;
      return;
    }
    if (session == null && !_changed) return;

    final AppPreferences preferences;
    final List<RuleGroupWithRules> groups;
    try {
      // The settings first: the watched groups hear of a write a turn after it
      // returns. The loader watches them from before this does, so the files a
      // write starts are already marked as coming.
      preferences = await ref.read(settingsRepositoryProvider).read();
      if (superseded()) return;
      groups = await ref.read(ruleRepositoryProvider).watchGroups().first;
    } on StoreFailure {
      if (!superseded() && _unanswered) _tell(notice, digest: null);
      return;
    }
    if (superseded()) return;

    final scope = session?.scope ?? const UnknownServers();
    final digest = routingDigest(
      groups: groups,
      scope: scope,
      preferences: preferences,
      runs: reachesNextSession,
    );
    if (digest == session?.digest) {
      _changed = _unanswered = false;
      return _withdraw();
    }

    final ruleIds = {
      for (final entry in groupsInForce(groups: groups, scope: scope))
        for (final rule in entry.rules) rule.id,
    };
    final waits = GeoFileWaits.read(
      groups,
      ref.read(geoPipelineProvider).downloads,
    );
    final waiting = waits.rules.where((wait) => ruleIds.contains(wait.rule.id));
    if (waiting.any((wait) => waits.file(wait.url)!.coming)) {
      _unanswered = false;
      return;
    }

    final missing = waits.ofRules({
      for (final wait in waiting)
        if (connectNeedsGeoFile(wait.group, wait.rule)) wait.rule.id,
    });
    if (!_unanswered && _told == (digest: digest, refused: missing != null)) {
      return;
    }
    _tell(notice, digest: digest, missing: missing);
  }

  void _tell(
    HeldRoutingNotice notice, {
    required String? digest,
    GeoFileWait? missing,
  }) {
    final late = !_unanswered;
    _changed = true;
    _unanswered = false;
    _told = (digest: digest, refused: missing != null);
    notice.show(late: late, missing: missing);
  }

  void _withdraw() {
    if (_told == null) return;
    _told = null;
    _notice?.dismiss();
  }
}
