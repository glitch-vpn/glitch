// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show GeoTagKind;
import '../repositories/geo_repository.dart';
import '../repositories/rule_repository.dart';
import '../net/address_policy.dart' show storedGeoAddressAllowed;
import 'geo_defaults.dart';
import 'geo_wanted_tags.dart';
import '../sources/routing_link_import.dart' show linkGeoAddressAllowed;
import 'geo_pipeline.dart';

/// How long a fetched file stands before the scheduler's tick revalidates it.
const geoRecheckInterval = Duration(hours: 12);

/// Fetches, in the background, the geo files a rule group names, so a tag is
/// checked when its profile arrives and a file is revalidated on the refresh
/// cadence.
///
/// A switched-off group fetches nothing. Every fetch goes through
/// [GeoPipeline.refreshSource], so it keeps the stored validators, and a
/// failure leaves the previous file standing. Nothing here
/// throws or is awaited by the caller: [idle] settles when the fetches started
/// so far are done.
///
/// [watchRules] keeps what is held in line with the rules as they change: a
/// rule that reads a category the held file lacks, a group switched on, or an
/// address never fetched starts a download, and a category no rule reads any
/// more is cut out of the held file without one.
class GeoGroupFetcher {
  GeoGroupFetcher({
    required GeoPipeline pipeline,
    required RuleRepository rules,
    required GeoRepository geo,
    required DateTime Function() nowUtc,
  }) : _pipeline = pipeline,
       _rules = rules,
       _geo = geo,
       _nowUtc = nowUtc;

  final GeoPipeline _pipeline;
  final RuleRepository _rules;
  final GeoRepository _geo;
  final DateTime Function() _nowUtc;

  /// The work on each address right now; a second job on one waits its turn.
  final Map<String, Future<void>> _running = {};
  final Set<Future<void>> _pending = {};

  /// When a download of each address last gave a file that is no geo list, so a
  /// file already held is not fetched again for the same answer until the
  /// interval is up.
  final Map<String, DateTime> _unparseableAt = {};

  /// Settles when every fetch started so far has finished.
  Future<void> get idle async {
    while (_pending.isNotEmpty) {
      await Future.wait(_pending.toList());
    }
  }

  /// The files of a provider's group. [allowed] judges each stored address
  /// against the origin the provider answered from, as when it was delivered.
  void scheduleProvider(
    int providerId, {
    required bool Function(String url) allowed,
  }) => _start(
    (group) => group.providerId == providerId,
    allowed: allowed,
    onlyDue: false,
  );

  /// The user's default group, whose addresses the user typed: after they
  /// change, or on the scheduler's tick with [onlyDue], which takes only the
  /// files not checked within [geoRecheckInterval].
  void scheduleDefaultGroup({bool onlyDue = false}) => _start(
    (group) => group.isDefault,
    allowed: (_) => true,
    onlyDue: onlyDue,
  );

  /// The groups the user made from routing links, whose addresses nothing but
  /// the link vouched for: each is dialled under the rule the link was held to.
  void scheduleImportedGroups({bool onlyDue = false}) => _start(
    (group) => group.providerId == null && !group.isDefault,
    allowed: linkGeoAddressAllowed,
    onlyDue: onlyDue,
  );

  /// Settles the held files of every group now and each time the groups or
  /// their rules change, until the subscription is cancelled. The scheduler
  /// holds it for as long as it runs.
  StreamSubscription<void> watchRules() => _rules.watchGroups().listen(
    (groups) => _track(_settle(groups)),
    onError: (Object _) {},
  );

  void _start(
    bool Function(RuleGroup group) wanted, {
    required bool Function(String url) allowed,
    required bool onlyDue,
  }) => _track(_run(wanted, allowed, onlyDue));

  void _track(Future<void> work) {
    late final Future<void> run;
    run = work.whenComplete(() => _pending.remove(run));
    _pending.add(run);
  }

  Future<void> _run(
    bool Function(RuleGroup group) wanted,
    bool Function(String url) allowed,
    bool onlyDue,
  ) async {
    try {
      for (final entry in await _rules.loadGroups()) {
        final group = entry.group;
        if (!wanted(group) || !group.enabled) continue;
        for (final (url, kind) in [
          (group.geoipUrl, GeoTagKind.ip),
          (group.geositeUrl, GeoTagKind.site),
        ]) {
          final named = url?.trim();
          if (named == null || named.isEmpty || !allowed(named)) continue;
          if (onlyDue && !await _due(named)) continue;
          if (_running.containsKey(named)) continue;
          await _exclusive(named, () => _pipeline.refreshSource(named, kind));
        }
      }
    } on Object {
      // A background fetch reaches no caller; the file stands as it was.
    }
  }

  Future<void> _settle(List<RuleGroupWithRules> groups) async {
    try {
      final named = <String>{};
      for (final entry in groups) {
        final group = entry.group;
        final allowed = _allowedFor(entry);
        for (final (url, kind) in [
          (group.geoipUrl, GeoTagKind.ip),
          (group.geositeUrl, GeoTagKind.site),
        ]) {
          final address = url?.trim();
          if (address == null || address.isEmpty) continue;
          named.add(address);
          await _settleAddress(
            address,
            kind,
            download: group.enabled && allowed(address),
          );
        }
      }

      // A group naming no address reads the built-in one, which no group names.
      final wanted = geoTagsWantedByUrl(groups);
      for (final (address, kind) in [
        (defaultGeoipUrl, GeoTagKind.ip),
        (defaultGeositeUrl, GeoTagKind.site),
      ]) {
        if (named.contains(address) || !wanted.containsKey(address)) continue;
        await _settleAddress(
          address,
          kind,
          download: groups.any((entry) => entry.group.enabled),
        );
      }
    } on Object {
      // A background settle reaches no caller; the files stand as they were.
    }
  }

  Future<void> _settleAddress(
    String address,
    GeoTagKind kind, {
    required bool download,
  }) => _exclusive(address, () async {
    final hold = await _pipeline.settleHeld(address, kind);
    if (hold == GeoHold.needsDownload &&
        download &&
        !await _triedWithoutResult(address)) {
      final refreshed = await _pipeline.refreshSource(address, kind);
      if (refreshed case Err(failure: GeoDatUnparseable())) {
        _unparseableAt[address] = _nowUtc();
      }
    }
  });

  /// The rule a stored address is held to when no delivery or link is at hand to
  /// judge it by: the user's own are dialled as typed, a link's under the link's
  /// rule, and a provider's under the rule of the subscription it came from.
  bool Function(String url) _allowedFor(RuleGroupWithRules entry) {
    final group = entry.group;
    if (group.isDefault) return (_) => true;
    if (group.providerId == null) return linkGeoAddressAllowed;
    return (url) => storedGeoAddressAllowed(entry.subscriptionOrigin, url);
  }

  Future<void> _exclusive(String url, Future<void> Function() work) async {
    for (var active = _running[url]; active != null; active = _running[url]) {
      await active;
    }
    final finished = Completer<void>();
    _running[url] = finished.future;
    try {
      await work();
    } finally {
      _running.remove(url);
      finished.complete();
    }
  }

  /// Whether the last attempt at [url] gave nothing to keep and is younger than
  /// the interval. A file never held that has a time of fetch is such a one.
  Future<bool> _triedWithoutResult(String url) async {
    final unparseableAt = _unparseableAt[url];
    if (unparseableAt != null &&
        _nowUtc().difference(unparseableAt) < geoRecheckInterval) {
      return true;
    }
    final source = await _geo.sourceByUrl(url);
    if (source == null || source.sha256 != null) return false;
    final attemptedAt = source.fetchedAt;
    return attemptedAt != null &&
        !source.refusedTooLarge &&
        _nowUtc().difference(attemptedAt) < geoRecheckInterval;
  }

  Future<bool> _due(String url) async {
    final fetchedAt = (await _geo.sourceByUrl(url))?.fetchedAt;
    return fetchedAt == null ||
        _nowUtc().difference(fetchedAt) >= geoRecheckInterval;
  }
}
