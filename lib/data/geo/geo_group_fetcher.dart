// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:collection/collection.dart' show SetEquality;

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show GeoTagKind;
import '../net/address_policy.dart' show storedGeoAddressAllowed;
import '../net/background_download_gate.dart';
import '../net/update_routes.dart' show UpdateOwner, UserOwner, updateOwnerOf;
import '../repositories/geo_repository.dart';
import '../repositories/rule_repository.dart';
import '../sources/routing_link_import.dart' show linkGeoAddressAllowed;
import 'geo_defaults.dart';
import 'geo_fetch_result.dart' show GeoTransportFailed;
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
/// A switched-off group is fetched like any other, so switching it on needs no
/// download. A fetch the user did not ask for takes only an address a rule
/// reads: the app names the built-in ones itself, and contacting their host
/// for nobody is what the privacy policy rules out. Every fetch goes through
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
    BackgroundDownloadGate? backgroundAllowed,
    bool Function()? windowsAutomaticTrafficAllowed,
  }) : _backgroundAllowed = backgroundAllowed,
       _windowsAutomaticTrafficAllowed = windowsAutomaticTrafficAllowed,
       _pipeline = pipeline,
       _rules = rules,
       _geo = geo,
       _nowUtc = nowUtc;

  final GeoPipeline _pipeline;
  final RuleRepository _rules;
  final GeoRepository _geo;
  final DateTime Function() _nowUtc;

  /// Asked before a fetch nobody asked for; null lets every one run.
  final BackgroundDownloadGate? _backgroundAllowed;
  final bool Function()? _windowsAutomaticTrafficAllowed;

  /// The addresses a scheduled fetch is running for, so a second schedule for
  /// one is dropped rather than queued behind it.
  final Set<String> _fetching = {};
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

  /// The files of a provider's group that its rules read. [allowed] judges each stored address
  /// against the origin the provider answered from, as when it was delivered.
  ///
  /// [background] says the schedule started this, not the user, so the fetch
  /// waits for the network the user allows for downloads nobody asked for.
  void scheduleProvider(
    int providerId, {
    required bool Function(String url) allowed,
    bool background = false,
  }) => _start(
    (group) => group.providerId == providerId,
    allowed: allowed,
    onlyRead: true,
    onlyDue: false,
    background: background,
  );

  /// The user's default group, whose addresses the user typed: after they
  /// change, or on the scheduler's tick with [onlyDue], which takes only the
  /// files a rule reads that are due ([_due]). A tick's fetch is one nobody
  /// asked for, so it waits for the network the user allows for those. An
  /// address left blank is the built-in one while a rule reads it.
  void scheduleDefaultGroup({bool onlyDue = false}) => _start(
    (group) => group.isDefault,
    allowed: (_) => true,
    onlyRead: onlyDue,
    onlyDue: onlyDue,
    background: onlyDue,
  );

  /// The groups the user made from routing links, whose addresses nothing but
  /// the link vouched for: each is dialled under the rule the link was held to.
  void scheduleImportedGroups({bool onlyDue = false}) => _start(
    (group) => group.providerId == null && !group.isDefault,
    allowed: linkGeoAddressAllowed,
    onlyRead: onlyDue,
    onlyDue: onlyDue,
    background: onlyDue,
  );

  /// Fetches the files of [urls] again at once, whatever their last download
  /// gave: the person asked. An address no rule reads is left alone.
  Future<void> refreshRead(Set<String> urls) async {
    try {
      final addresses = _watchedAddressesOf(await _rules.loadGroups());
      await _downloadAll([
        for (final MapEntry(key: url, value: target) in addresses.entries)
          if (target.download && urls.contains(url))
            (url: url, kind: target.kind, owner: target.owner),
      ]);
    } on Object {
      // What the row says of the file is the answer.
    }
  }

  /// Settles every group's geo addresses at start and settles an address again
  /// only when its wanted categories, kind, owner or dial permission change,
  /// until the subscription is cancelled. A failed download is retried on the
  /// scheduler's tick or a provider refresh, not on the next rule write. The
  /// scheduler holds it for as long as it runs. A change to what the user's own
  /// groups read downloads at once. The settle at the start and a provider's new
  /// rules are nobody's request, so their downloads wait for the network the
  /// user allows for those and for the interval of a download that failed.
  StreamSubscription<void> watchRules() {
    var atStart = true;
    Map<String, _WatchedGeoAddress>? settled;
    var ownRead = const <String, Set<String>>{};
    return _rules.watchGroups().listen((groups) {
      final current = _watchedAddressesOf(groups);
      final toSettle =
          settled == null
              ? current
              : {
                for (final entry in current.entries)
                  if (settled![entry.key] != entry.value)
                    entry.key: entry.value,
              };
      settled = current;
      final previousOwn = ownRead;
      final own =
          ownRead = geoTagsWantedByUrl(
            groups.where((entry) => entry.group.providerId == null),
          );
      if (toSettle.isNotEmpty) {
        final asked = {
          if (!atStart)
            for (final url in toSettle.keys)
              if (!_sameTags.equals(own[url], previousOwn[url])) url,
        };
        _track(_settle(groups, toSettle, asked: asked));
      }
      atStart = false;
    }, onError: (Object _) {});
  }

  static const _sameTags = SetEquality<String>();

  void _start(
    bool Function(RuleGroup group) wanted, {
    required bool Function(String url) allowed,
    required bool onlyRead,
    required bool onlyDue,
    bool background = false,
  }) => _track(
    _run(
      wanted,
      allowed: allowed,
      onlyRead: onlyRead,
      onlyDue: onlyDue,
      background: background,
    ),
  );

  void _track(Future<void> work) {
    late final Future<void> run;
    run = work.whenComplete(() => _pending.remove(run));
    _pending.add(run);
  }

  Future<void> _run(
    bool Function(RuleGroup group) wanted, {
    required bool Function(String url) allowed,
    required bool onlyRead,
    required bool onlyDue,
    required bool background,
  }) async {
    try {
      // The files stay due, so the next tick takes them once the network allows.
      if (background && !await _mayRunInBackground()) return;
      final groups = await _rules.loadGroups();
      final tagsByAddress = geoTagsWantedByUrl(groups);
      final due = <_GeoDownloadTarget>[];
      for (final entry in groups) {
        final group = entry.group;
        if (!wanted(group)) continue;
        for (final (url, kind, builtIn) in [
          (group.geoipUrl, GeoTagKind.ip, defaultGeoipUrl),
          (group.geositeUrl, GeoTagKind.site, defaultGeositeUrl),
        ]) {
          var address = url?.trim() ?? '';
          if (address.isEmpty &&
              group.isDefault &&
              tagsByAddress.containsKey(builtIn)) {
            address = builtIn;
          }
          if (address.isEmpty || !allowed(address)) continue;
          final tags = tagsByAddress[address] ?? const {};
          if (onlyRead && tags.isEmpty) continue;
          if (background && _unreachableLately(address)) continue;
          if (onlyDue && !await _due(address, kind, tags)) continue;
          due.add((
            url: address,
            kind: kind,
            owner: updateOwnerOf(group.providerId),
          ));
        }
      }
      await _downloadAll(due);
    } on Object {
      // A background fetch reaches no caller; the file stands as it was.
    }
  }

  /// Downloads [targets] one after another, each shown as coming until its own
  /// is over.
  Future<void> _downloadAll(List<_GeoDownloadTarget> targets) =>
      _whileExpected([for (final target in targets) target.url], (index) async {
        if (!(_windowsAutomaticTrafficAllowed?.call() ?? true)) return;
        final target = targets[index];
        await refresh(target.url, target.kind, owner: target.owner);
      });

  /// Runs [work] for each of [urls] in turn. Every one of them is shown as
  /// coming from now on, and until its own turn is over.
  Future<void> _whileExpected(
    List<String> urls,
    Future<void> Function(int index) work,
  ) async {
    final downloads = _pipeline.downloads..expect(urls);
    var over = 0;
    try {
      while (over < urls.length) {
        await work(over);
        downloads.release(urls[over++]);
      }
    } finally {
      urls.skip(over).forEach(downloads.release);
    }
  }

  /// One download of [address] at a time, whatever its last one gave: a second
  /// asked for meanwhile is dropped.
  Future<void> refresh(
    String address,
    GeoTagKind kind, {
    required UpdateOwner owner,
  }) async {
    if (!_fetching.add(address)) return;
    try {
      final refreshed = await _pipeline.refreshSource(
        address,
        kind,
        owner: owner,
      );
      _unparseableAt.remove(address);
      _unreachableAt.remove(address);
      switch (refreshed) {
        case Err(failure: GeoDatUnparseable()):
          _unparseableAt[address] = _nowUtc();
        case Ok(value: GeoTransportFailed()):
          _unreachableAt[address] = _nowUtc();
        case Ok() || Err():
          break;
      }
    } finally {
      _fetching.remove(address);
    }
  }

  Map<String, _WatchedGeoAddress> _watchedAddressesOf(
    List<RuleGroupWithRules> groups,
  ) {
    final wanted = geoTagsWantedByUrl(groups);
    final addresses = <String, _WatchedGeoAddress>{};
    for (final entry in groups) {
      final group = entry.group;
      final allowed = _allowedFor(entry);
      for (final (url, kind) in [
        (group.geoipUrl, GeoTagKind.ip),
        (group.geositeUrl, GeoTagKind.site),
      ]) {
        final address = url?.trim();
        if (address == null || address.isEmpty) continue;
        final tags = wanted[address] ?? const <String>{};
        final download = tags.isNotEmpty && allowed(address);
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

    // A group naming no address reads the built-in one, which no group names.
    for (final (address, kind) in [
      (defaultGeoipUrl, GeoTagKind.ip),
      (defaultGeositeUrl, GeoTagKind.site),
    ]) {
      if (addresses.containsKey(address) || !wanted.containsKey(address)) {
        continue;
      }
      addresses[address] = _WatchedGeoAddress(
        kind: kind,
        owner: const UserOwner(),
        download: true,
        wanted: wanted[address]!,
      );
    }
    return addresses;
  }

  Future<void> _settle(
    List<RuleGroupWithRules> groups,
    Map<String, _WatchedGeoAddress> addresses, {
    required Set<String> asked,
  }) async {
    Future<void> settle(String url) => _settleAddress(
      url,
      addresses[url]!,
      groups: groups,
      background: !asked.contains(url),
    );

    try {
      final read = [
        for (final MapEntry(key: url, value: target) in addresses.entries)
          if (target.download) url,
      ];
      await _whileExpected(read, (index) => settle(read[index]));
      for (final url in addresses.keys) {
        if (!addresses[url]!.download) await settle(url);
      }
    } on Object {
      // A background settle reaches no caller; the files stand as they were.
    }
  }

  Future<void> _settleAddress(
    String address,
    _WatchedGeoAddress target, {
    required List<RuleGroupWithRules> groups,
    required bool background,
  }) async {
    final hold = await _pipeline.settleHeld(
      address,
      target.kind,
      groups: groups,
    );
    if (hold == GeoHold.needsDownload &&
        target.download &&
        (!background || await _backgroundTryAllowed(address)) &&
        (_windowsAutomaticTrafficAllowed?.call() ?? true)) {
      await refresh(address, target.kind, owner: target.owner);
    }
  }

  Future<bool> _backgroundTryAllowed(String address) async =>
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
  /// rule was added: a connect is refused until it lands, so it does not wait
  /// out the interval of the file already held.
  Future<bool> _due(String url, GeoTagKind kind, Set<String> tags) async {
    final source = await _geo.sourceByUrl(url);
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

typedef _GeoDownloadTarget = ({String url, GeoTagKind kind, UpdateOwner owner});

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
