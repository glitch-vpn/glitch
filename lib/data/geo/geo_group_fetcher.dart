// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:collection/collection.dart' show SetEquality;

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show GeoTagKind, RuleKind;
import '../net/address_policy.dart' show storedGeoAddressAllowed;
import '../net/background_download_gate.dart';
import '../net/update_routes.dart'
    show DownloadPermission, UpdateOwner, UserOwner, updateOwnerOf;
import '../repositories/geo_repository.dart';
import '../repositories/rule_repository.dart';
import '../repositories/store_failure.dart';
import '../sources/routing_link_import.dart' show linkGeoAddressAllowed;
import 'built_in_geo_renewal.dart';
import 'geo_defaults.dart';
import 'geo_fetch_result.dart' show GeoTransportFailed;
import 'geo_file_waits.dart';
import 'geo_pipeline.dart';
import 'geo_wanted_tags.dart';

/// How long a fetched file stands before the scheduler's tick revalidates it.
const geoRecheckInterval = Duration(hours: 12);

/// How long the schedule leaves an address alone once its download did not come
/// through, against a tick every quarter of an hour and one at every return to
/// the app.
const geoUnreachableInterval = Duration(hours: 1);

/// Fetches, in the background, the geo files a rule group names, so a tag is
/// checked when its profile arrives and a file is revalidated on the refresh
/// cadence.
///
/// It takes only an address that a rule of a group that is on reads. Every fetch
/// goes through [GeoPipeline.refreshSource], so it keeps the stored validators,
/// and a failure leaves the previous file standing. Nothing here throws or is
/// awaited by the caller: [idle] settles when the fetches started so far are done.
///
/// The files the app carries are not among these: nothing waits for them, and
/// [BuiltInGeoRenewal] fetches their newer releases on the same tick.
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
    BuiltInGeoRenewal? renewal,
    BackgroundDownloadGate? backgroundAllowed,
    bool Function()? windowsAutomaticTrafficAllowed,
  }) : _backgroundAllowed = backgroundAllowed,
       _windowsAutomaticTrafficAllowed = windowsAutomaticTrafficAllowed,
       _pipeline = pipeline,
       _rules = rules,
       _geo = geo,
       _renewal = renewal,
       _nowUtc = nowUtc;

  final GeoPipeline _pipeline;
  final RuleRepository _rules;
  final GeoRepository _geo;
  final DateTime Function() _nowUtc;
  final BuiltInGeoRenewal? _renewal;

  /// Asked before a fetch nobody asked for; null lets every one run.
  final BackgroundDownloadGate? _backgroundAllowed;
  final bool Function()? _windowsAutomaticTrafficAllowed;

  bool get _windowsAllowsTraffic =>
      _windowsAutomaticTrafficAllowed?.call() ?? true;

  /// The download under way for each address. A second asked for meanwhile is
  /// not started beside it.
  final Map<String, Future<void>> _fetching = {};
  final Set<Future<void>> _pending = {};

  /// When a download of each address last gave a file that is no geo list, so
  /// the schedule does not fetch it again for the same answer until
  /// [geoRecheckInterval] is up.
  final Map<String, DateTime> _unparseableAt = {};

  /// When a download of each address last failed on the way, which holds the
  /// schedule back for [geoUnreachableInterval].
  final Map<String, DateTime> _unreachableAt = {};

  /// Settles when every fetch started so far has finished.
  Future<void> get idle async {
    while (_pending.isNotEmpty) {
      await Future.wait(_pending.toList());
    }
  }

  /// The files of a provider's group that its rules read. [allowed] judges each
  /// stored address against the origin the provider answered from, as when it was
  /// delivered.
  ///
  /// [background] says the schedule started this, not the user, so the fetch
  /// waits for the network the user allows for downloads nobody asked for.
  /// Otherwise the files the group reads from an address it does not name come
  /// too, unless they are already held.
  void scheduleProvider(
    int providerId, {
    required bool Function(String url) allowed,
    bool background = false,
  }) => _track(
    _run(
      (group) => group.providerId == providerId,
      allowed: (_) => allowed,
      onlyDue: false,
      background: background,
    ),
  );

  /// The files of the user's own groups that are due ([_due]), on the
  /// scheduler's tick, and the newer releases of the files the app carries.
  void scheduleUserGroups() {
    _track(
      _run(
        (group) => group.providerId == null,
        allowed: _allowedFor,
        onlyDue: true,
        background: true,
      ),
    );
    if (_renewal case final renewal?) _track(renewal.renewDue());
  }

  /// Fetches the files of [urls] that rules wait for at once, whatever their
  /// last download gave: the person asked. Each is judged when its turn comes: one
  /// that another download has brought by then is left alone, and so is every one
  /// once [stillWanted] says no. A file the app carries is looked for in a newer
  /// release.
  Future<void> refreshAwaited(
    Set<String> urls, {
    bool Function()? stillWanted,
  }) async {
    await _whileExpected(
      urls.toList(),
      (url) async => switch (builtInGeoFileAt(url)) {
        final file? => await _renewal?.refresh(file),
        null => await _downloadIfRead(
          url,
          background: false,
          onlyAwaited: true,
          stillWanted: stillWanted,
        ),
      },
    );
  }

  /// Settles every group's geo addresses at start and settles an address again
  /// only when its wanted categories, kind, owner or dial permission change or a
  /// rule starts to wait for its file, until the subscription is cancelled. A
  /// failed download is retried on the scheduler's tick or a provider refresh, not
  /// on the next rule write. The scheduler holds it for as long as it runs. A rule
  /// the user adds, changes or switches on downloads at once, also where another
  /// rule was already waiting for the same category. The settle at the start and a
  /// provider's new rules are nobody's request, so their downloads wait for the
  /// network the user allows for those and for the interval of a download that
  /// failed.
  StreamSubscription<void> watchRules() {
    Map<String, _WatchedGeoAddress>? settled;
    var own = const <_ReadingRule>{};
    var disabled = const <int>{};
    var waited = const <_ReadingRule>{};
    return _rules.watchGroups().listen((groups) {
      final current = _watchedAddressesOf(groups);
      final waiting = GeoFileWaits.read(groups, _pipeline.downloads).rules;
      final asked = {
        if (settled != null)
          for (final wait in waiting)
            if (disabled.contains(wait.group.id) ||
                (wait.group.providerId == null &&
                    !own.contains(_readingOf(wait))))
              wait.url,
      };
      final toSettle = {
        for (final MapEntry(key: url, value: target) in current.entries)
          if (settled?[url] != target ||
              waiting.any(
                (wait) => wait.url == url && !waited.contains(_readingOf(wait)),
              ))
            url: target,
      };
      settled = current;
      disabled = {
        for (final entry in groups)
          if (!entry.group.enabled) entry.group.id,
      };
      own = _ownRulesOf(groups);
      waited = {for (final wait in waiting) _readingOf(wait)};
      if (toSettle.isNotEmpty) {
        _track(_settle(toSettle, asked: asked));
      }
    }, onError: (Object _) {});
  }

  static _ReadingRule _readingOf(GeoWaitingRule wait) => (
    url: wait.url,
    id: wait.rule.id,
    value: wait.rule.value,
  );

  /// The geo rules of the user's own groups that are on.
  static Set<_ReadingRule> _ownRulesOf(List<RuleGroupWithRules> groups) {
    final addressOf = geoAddresses(groups.map((entry) => entry.group));
    return {
      for (final entry in groups)
        if (entry.group.enabled && entry.group.providerId == null)
          for (final rule in entry.rules)
            if (rule.kind == RuleKind.geoip || rule.kind == RuleKind.geosite)
              (
                url: addressOf(entry.group, rule.kind),
                id: rule.id,
                value: rule.value,
              ),
    };
  }

  void _track(Future<void> work) {
    late final Future<void> run;
    run = work.whenComplete(() => _pending.remove(run));
    _pending.add(run);
  }

  Future<void> _run(
    bool Function(RuleGroup group) naming, {
    required bool Function(String url) Function(RuleGroupWithRules entry)
    allowed,
    required bool onlyDue,
    required bool background,
  }) async {
    try {
      final groups = await _rules.loadGroups();
      final addresses = _watchedAddressesOf(
        groups,
        naming: naming,
        allowed: allowed,
      );
      Future<bool> toFetch(String url, _WatchedGeoAddress target) async {
        try {
          return (!background || await _backgroundTryAllowed(url)) &&
              (!onlyDue || await _due(url, target.kind, target.wanted));
        } on StoreFailure {
          // The download meets the same store and says so.
          return true;
        }
      }

      final inheritedUrls = {
        if (!background)
          for (final url in _inheritedFilesOf(groups, naming).keys)
            if (!(addresses[url]?.download ?? false)) url,
      };
      await _whileExpected(
        [
          for (final MapEntry(key: url, value: target) in addresses.entries)
            if (target.download && await toFetch(url, target)) url,
          ...inheritedUrls,
        ],
        (url) =>
            inheritedUrls.contains(url)
                ? _downloadIfLacking(url, naming)
                : _downloadIfRead(
                  url,
                  background: background,
                  naming: naming,
                  allowed: allowed,
                ),
      );
    } on Object {
      // A background fetch reaches no caller; the file stands as it was.
    }
  }

  /// A group can be switched off or its address replaced while the previous
  /// file downloads. Check who still reads each file when its turn comes.
  Future<void> _downloadIfRead(
    String url, {
    required bool background,
    bool Function(RuleGroup group)? naming,
    bool Function(String url) Function(RuleGroupWithRules entry)? allowed,
    bool onlyAwaited = false,
    bool Function()? stillWanted,
  }) => _downloadWhenFree(
    url,
    () async {
      final groups = await _rules.loadGroups();
      final current =
          _watchedAddressesOf(groups, naming: naming, allowed: allowed)[url];
      if (current == null || !current.download) return null;
      if (onlyAwaited &&
          GeoFileWaits.read(groups, _pipeline.downloads).file(url) == null) {
        return null;
      }
      return (kind: current.kind, owner: current.owner);
    },
    mayBegin:
        () async =>
            (!background || await _backgroundTryAllowed(url)) &&
            (stillWanted?.call() ?? true),
  );

  /// Downloads [url] as [judge] answers, null for not at all, once [mayBegin]
  /// says yes, which is asked again right before the first request. A download
  /// under way took the categories read when it began, so after it only a file
  /// still lacking one is judged again and fetched.
  Future<void> _downloadWhenFree(
    String url,
    Future<({GeoTagKind kind, UpdateOwner owner})?> Function() judge, {
    required DownloadPermission mayBegin,
  }) async {
    var target = await judge();
    while (target != null && await mayBegin()) {
      if (!_windowsAllowsTraffic) return;
      final underWay = _fetching[url];
      if (underWay == null) {
        return _download(
          url,
          target.kind,
          owner: target.owner,
          mayBegin: mayBegin,
        );
      }
      await underWay;
      final hold = await _pipeline.settleHeld(
        url,
        target.kind,
        groups: await _rules.loadGroups(),
      );
      if (hold != GeoHold.needsDownload) return;
      target = await judge();
    }
  }

  /// Runs [work] for each of [urls] in turn, the next one also where one throws.
  /// Every one of them that is [shown] is shown as coming from now on, and until
  /// its own turn is over.
  Future<void> _whileExpected(
    List<String> urls,
    Future<void> Function(String url) work, {
    bool Function(String url)? shown,
  }) async {
    final expected = urls.where(shown ?? (_) => true).toSet();
    final downloads = _pipeline.downloads..expect(expected);
    for (final url in urls) {
      try {
        await work(url);
      } on Object {
        // A store that will not answer. The rows say what is known of the file.
      } finally {
        if (expected.remove(url)) downloads.release(url);
      }
    }
  }

  /// Fetches the file the groups of [naming] read at [url] without naming it,
  /// unless the held one lacks nothing the rules read from it.
  Future<void> _downloadIfLacking(
    String url,
    bool Function(RuleGroup group) naming,
  ) => _downloadWhenFree(
    url,
    () async {
      final groups = await _rules.loadGroups();
      final kind = _inheritedFilesOf(groups, naming)[url];
      if (kind == null) return null;
      final hold = await _pipeline.settleHeld(url, kind, groups: groups);
      if (hold != GeoHold.needsDownload) return null;
      return (kind: kind, owner: const UserOwner());
    },
    mayBegin:
        () async =>
        // The group can be switched off while the held file is read.
        _inheritedFilesOf(await _rules.loadGroups(), naming).containsKey(url),
  );

  /// The addresses that the enabled groups of [naming] read without naming: the
  /// user's own.
  Map<String, GeoTagKind> _inheritedFilesOf(
    List<RuleGroupWithRules> groups,
    bool Function(RuleGroup group) naming,
  ) {
    final allGroups = groups.map((entry) => entry.group);
    final files = <String, GeoTagKind>{};
    for (final entry in groups) {
      if (!entry.group.enabled || !naming(entry.group)) continue;
      for (final (ruleKind, kind) in [
        (RuleKind.geoip, GeoTagKind.ip),
        (RuleKind.geosite, GeoTagKind.site),
      ]) {
        final address = inheritedGeoAddress(allGroups, ruleKind);
        if (namedGeoAddress(entry.group, ruleKind) == null &&
            builtInGeoFileAt(address) == null &&
            geoTagsRead(entry, ruleKind).isNotEmpty) {
          files[address] = kind;
        }
      }
    }
    return files;
  }

  /// Fetches [address] at once, whatever its last download gave.
  Future<void> refresh(
    String address,
    GeoTagKind kind, {
    required UpdateOwner owner,
  }) => _whileExpected(
    [address],
    (_) async => switch (builtInGeoFileAt(address)) {
      final file? => await _renewal?.refresh(file),
      null => await _download(address, kind, owner: owner),
    },
  );

  /// One download of [address] at a time: a second asked for meanwhile is dropped.
  Future<void> _download(
    String address,
    GeoTagKind kind, {
    required UpdateOwner owner,
    DownloadPermission? mayBegin,
  }) {
    if (_fetching.containsKey(address)) return Future.value();
    return _fetching[address] = _refreshAndRecord(
      address,
      kind,
      owner: owner,
      mayBegin: mayBegin,
    ).whenComplete(() {
      _fetching.remove(address);
    });
  }

  Future<void> _refreshAndRecord(
    String address,
    GeoTagKind kind, {
    required UpdateOwner owner,
    required DownloadPermission? mayBegin,
  }) async {
    final refreshed = await _pipeline.refreshSource(
      address,
      kind,
      owner: owner,
      // Windows is looked at last: it can stop letting traffic out meanwhile.
      mayBegin:
          () async => (await mayBegin?.call() ?? true) && _windowsAllowsTraffic,
    );
    if (refreshed == null) return;
    _unparseableAt.remove(address);
    _unreachableAt.remove(address);
    switch (refreshed) {
      case Err(failure: GeoDatUnparseable()):
        _unparseableAt[address] = _nowUtc();
      case Ok(value: GeoTransportFailed()) ||
          Err(failure: GeoFileNotPrepared()):
        _unreachableAt[address] = _nowUtc();
      case Ok() || Err():
        break;
    }
  }

  /// The addresses the groups of [naming] name, every group when it is null, but
  /// for those of the files the app carries.
  Map<String, _WatchedGeoAddress> _watchedAddressesOf(
    List<RuleGroupWithRules> groups, {
    bool Function(RuleGroup group)? naming,
    bool Function(String url) Function(RuleGroupWithRules entry)? allowed,
  }) {
    final wanted = geoTagsWantedByUrl(groups);
    final named = groups.where((entry) => naming?.call(entry.group) ?? true);
    final addresses = <String, _WatchedGeoAddress>{};
    for (final entry in named) {
      final group = entry.group;
      final mayDial = (allowed ?? _allowedFor)(entry);
      for (final (url, kind) in [
        (group.geoipUrl, GeoTagKind.ip),
        (group.geositeUrl, GeoTagKind.site),
      ]) {
        final address = url?.trim();
        if (address == null ||
            address.isEmpty ||
            builtInGeoFileAt(address) != null) {
          continue;
        }
        final tags = wanted[address] ?? const <String>{};
        final download = group.enabled && tags.isNotEmpty && mayDial(address);
        final owner = updateOwnerOf(group.providerId);
        final existing = addresses[address];
        if (existing == null || (!existing.download && download)) {
          addresses[address] = _WatchedGeoAddress(
            kind: kind,
            owner: owner,
            download: download,
            wanted: tags,
          );
        }
      }
    }
    return addresses;
  }

  Future<void> _settle(
    Map<String, _WatchedGeoAddress> addresses, {
    required Set<String> asked,
  }) async {
    Future<void> settle(String url) async {
      final groups = await _rules.loadGroups();
      final target = _watchedAddressesOf(groups)[url];
      if (target == null) return;
      final hold = await _pipeline.settleHeld(url, target.kind, groups: groups);
      if (hold == GeoHold.needsDownload &&
          target.download &&
          addresses[url]!.download) {
        await _downloadIfRead(url, background: !asked.contains(url));
      }
    }

    await _whileExpected(
      [
        for (final read in [true, false])
          for (final MapEntry(key: url, value: target) in addresses.entries)
            if (target.download == read) url,
      ],
      settle,
      shown: (url) => addresses[url]!.download,
    );
  }

  Future<bool> _backgroundTryAllowed(String address) async =>
      _windowsAllowsTraffic &&
      !_unreachableLately(address) &&
      !await _triedWithoutResult(address) &&
      await _mayRunInBackground();

  /// The rule a stored address is held to when no delivery or link is at hand to
  /// judge it by: the user's own are dialled as typed, a link's under the link's
  /// rule, and a provider's under the rule of the subscription it came from.
  bool Function(String url) _allowedFor(RuleGroupWithRules entry) {
    final group = entry.group;
    if (group.isDefault) return (_) => true;
    if (group.providerId == null) return linkGeoAddressAllowed;
    return (url) => storedGeoAddressAllowed(entry.subscriptionOrigin, url);
  }

  /// Whether the last attempt at [url] gave nothing to keep and is younger than
  /// the interval. A file never held that has a time of fetch is such a one.
  Future<bool> _triedWithoutResult(String url) async {
    if (_unparseableLately(url)) return true;
    final source = await _geo.sourceByUrl(url);
    if (source == null || source.sha256 != null) return false;
    final attemptedAt = source.fetchedAt;
    return attemptedAt != null &&
        !source.refusedTooLarge &&
        _nowUtc().difference(attemptedAt) < geoRecheckInterval;
  }

  Future<bool> _mayRunInBackground() async {
    final gate = _backgroundAllowed;
    return gate == null || await gate();
  }

  bool _unparseableLately(String url) =>
      _within(geoRecheckInterval, _unparseableAt[url]);

  bool _unreachableLately(String url) =>
      _within(geoUnreachableInterval, _unreachableAt[url]);

  bool _within(Duration interval, DateTime? failedAt) =>
      failedAt != null && _nowUtc().difference(failedAt) < interval;

  /// Never fetched, not checked within [geoRecheckInterval], or held without a
  /// category of [tags] it lists. The last is a download that failed after a
  /// rule was added: sessions run without that rule until it lands, so it does
  /// not wait out the interval of the file already held.
  Future<bool> _due(String url, GeoTagKind kind, Set<String> tags) async {
    final source = await _pipeline.heldSource(url);
    final fetchedAt = source?.fetchedAt;
    if (source == null ||
        fetchedAt == null ||
        _nowUtc().difference(fetchedAt) >= geoRecheckInterval) {
      return true;
    }
    if (source.sha256 == null ||
        source.refusedTooLarge ||
        _unparseableLately(url)) {
      return false;
    }
    final missing = await _geo.wantedButNotHeld(source.id, tags, kind: kind);
    return missing.isNotEmpty;
  }
}

/// A rule and the file it reads. One switched off and on again is another rule.
typedef _ReadingRule = ({String url, int id, String value});

final class _WatchedGeoAddress {
  const _WatchedGeoAddress({
    required this.kind,
    required this.owner,
    required this.download,
    required this.wanted,
  });

  final GeoTagKind kind;
  final UpdateOwner owner;
  final bool download;
  final Set<String> wanted;

  @override
  bool operator ==(Object other) =>
      other is _WatchedGeoAddress &&
      kind == other.kind &&
      owner == other.owner &&
      download == other.download &&
      const SetEquality<String>().equals(wanted, other.wanted);

  @override
  int get hashCode => Object.hash(kind, owner, download, wanted.length);
}
